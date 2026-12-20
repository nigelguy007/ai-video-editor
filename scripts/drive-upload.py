#!/usr/bin/env python3
"""Resumable upload of one file to a Google Drive folder, for exports too big for the connector.

Usage: scripts/drive-upload.py <file> <parent_folder_id> [name]

No credentials live here. The session's network proxy adds the Authorization header for
www.googleapis.com. Safety checks before any bytes are sent:
  - the parent folder must be shared with nobody except its owner (no link sharing, no viewers)
  - a file with the same name must not already exist in the parent (never overwrite)
Prints the new file's id, size and private link. Uses only the standard library.
"""
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from typing import NoReturn

API ="https://www.googleapis.com/drive/v3"
UPLOAD = "https://www.googleapis.com/upload/drive/v3/files"
CHUNK = 8 * 1024 * 1024  # must be a multiple of 256 KiB


def call(
    url: str,
    method: str = "GET",
    data: bytes | None = None,
    headers: dict[str, str] | None = None,
) -> tuple[int, dict[str, str], bytes]:
    req = urllib.request.Request(url, data=data, method=method, headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return r.status, dict(r.headers), r.read()
    except urllib.error.HTTPError as e:
        return e.code, dict(e.headers), e.read()


def fail(msg: str) -> NoReturn:
    sys.exit(f"STOP: {msg}")


def check_parent_private(parent: str) -> None:
    q = urllib.parse.urlencode({"fields": "permissions(type,role,emailAddress)", "supportsAllDrives": "true"})
    status, _, body = call(f"{API}/files/{parent}/permissions?{q}")
    if status != 200:
        fail(f"cannot read permissions of parent folder (HTTP {status}): {body[:200]!r}")
    perms = json.loads(body).get("permissions", [])
    extra = [p for p in perms if p.get("role") != "owner"]
    if extra:
        fail(f"parent folder is shared beyond its owner: {extra}. Ask for an approved private folder.")


def check_no_duplicate(parent: str, name: str) -> None:
    safe = name.replace("\\", "\\\\").replace("'", "\\'")
    q = urllib.parse.urlencode({"q": f"'{parent}' in parents and name = '{safe}' and trashed = false", "fields": "files(id)"})
    status, _, body = call(f"{API}/files?{q}")
    if status != 200:
        fail(f"cannot check for an existing file (HTTP {status}): {body[:200]!r}")
    if json.loads(body).get("files"):
        fail(f"'{name}' already exists in the folder. Use a new versioned name; never overwrite.")


def main() -> None:
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    path, parent = sys.argv[1], sys.argv[2]
    name = sys.argv[3] if len(sys.argv) > 3 else os.path.basename(path)
    size = os.path.getsize(path)

    check_parent_private(parent)
    check_no_duplicate(parent, name)

    meta = json.dumps({"name": name, "parents": [parent]}).encode()
    status, headers, body = call(
        f"{UPLOAD}?uploadType=resumable&supportsAllDrives=true", "POST", meta,
        {"Content-Type": "application/json; charset=UTF-8", "X-Upload-Content-Type": "video/mp4",
         "X-Upload-Content-Length": str(size)})
    if status != 200:
        fail(f"could not start upload (HTTP {status}): {body[:300]!r}")
    session = next(v for k, v in headers.items() if k.lower() == "location")

    sent = 0
    with open(path, "rb") as f:
        while sent < size:
            chunk = f.read(CHUNK)
            end = sent + len(chunk) - 1
            status, _, body = call(session, "PUT", chunk, {
                "Content-Length": str(len(chunk)), "Content-Range": f"bytes {sent}-{end}/{size}"})
            if status in (200, 201):
                sent = size
                result = json.loads(body)
            elif status == 308:
                sent = end + 1
                print(f"uploaded {sent}/{size} bytes", flush=True)
            else:
                fail(f"upload interrupted at byte {sent} (HTTP {status}): {body[:300]!r}")

    q = urllib.parse.urlencode({"fields": "id,name,size,webViewLink", "supportsAllDrives": "true"})
    status, _, body = call(f"{API}/files/{result['id']}?{q}")
    info = json.loads(body)
    print(json.dumps(info, indent=2))
    if int(info["size"]) != size:
        fail(f"size mismatch: local {size}, Drive {info['size']}")
    print("size matches local file")


if __name__ == "__main__":
    main()
