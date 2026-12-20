Browser-only video editing

Run in Claude Code on the web. Do not require Claude Desktop, Drive for desktop, a local terminal, or access to the user's computer. Google Drive is the only persistent storage for media. This private GitHub repository is for instructions, scripts, and non-sensitive configuration or style notes. Treat the cloud session's working files as temporary.

Google Drive folders

Use only the user-approved AI Video Editor folder. Confirm the Google account and destination folder before the first transfer. If names are ambiguous, ask for the exact file or folder.
Folder	Rule
Raw/	Read only the source clips explicitly selected by the user. Download working copies. Never edit, rename, move, trash, delete, or change sharing on originals.
References/	Read only approved references, style notes, music, and sound effects. Use third-party reels for inspiration, not as assets. Do not copy footage, scripts, branding, or audio. Ask before saving or changing a style guide in Drive. If a reference is inaccessible, say so; do not infer its content.
Done/	Upload previews and finals as new files with unique, versioned names, such as project-preview-v01.mp4. Do not overwrite or replace earlier exports. Return the private Google Drive link to the uploaded file, not a cloud session path.

Storage and access safety

- Use an authenticated Drive connection only after proving it can download actual MP4 bytes into the cloud workspace and upload a new MP4 to the approved folder. A share link, preview page, transcript, or metadata response is not proof of file access.
- For a custom Drive API integration, prefer per-file drive.file access to app-created or explicitly authorised items. If existing permissions are insufficient, explain the gap and wait for approval. Do not switch accounts or storage providers as a workaround.
- Keep Drive sharing Restricted. Do not add viewers, grant link access, publish a preview, or change sharing settings. If the destination is already shared beyond the intended audience, stop and ask for an approved private folder instead of changing its permissions.
- Keep footage, audio, transcripts, intermediate renders, exports, credentials, and tokens out of Git and logs. Check the staged file list before any commit or push. Never ask for secrets in chat or print them. Use the approved authentication flow.
- Use FFmpeg and ffprobe for edits and checks, and run Whisper transcription inside the cloud session. Do not send footage, audio, or transcripts to a separate service. Use the smallest approved network scope; do not enable unrestricted network access to get around a failure.

Approval checklist

Before first setup or a setup change, show the plan and wait for explicit approval. Cover the following:

- [ ] Confirm the Google account, Drive folder, and authorised test clip.
- [ ] Show proposed repo files, dependency installs, and cloud setup changes.
- [ ] Explain the Drive permissions and network hosts required. Stop if broader access, external sharing, or a paid service would be needed.
- [ ] Confirm the test export destination and the new filename. Do not alter existing media or permissions.

Before each edit, confirm the source if it is ambiguous. Ask only about decisions not already covered by the brief or style guide: target length, must-keep moments, and whether to use approved music or sound effects. Wait for answers that affect the edit. Ask before cropping out faces, visible text, or screen content. Once the user approves the brief and destination, routine versioned previews need no separate confirmation. Never publish to a social platform as part of an edit.

Test and handoff

For initial setup, use a short, non-sensitive clip. Download it, inspect it with ffprobe, produce timestamped transcription, render a short vertical MP4, verify it decodes, and confirm the new upload exists in Done/. Ask the user to open and download it in their browser before marking setup complete.

For normal edits, trim dead air and false starts without rushing the delivery. Add readable captions timed to the edited audio and flag uncertain words. Keep any approved music below the voice. Default to a 1080 × 1920 MP4 preview unless the user requests another format.

For each export, report the filename, runtime, private Drive link, checks actually run, and timestamps the user should review. A decode check does not verify caption timing, cut quality, or sound balance. Wait for the user's review before marking a preview final. If a check fails, name the failing step and what is needed to proceed.

Cloud setup (non-secret)

- Drive folder: AI Video Editor, folder id 10c2t6v-jkE67hcX56L-gV6ZxGXm4y3Uq, with subfolders Raw/, References/ and Done/. Folder ids are not secrets; access is still controlled by Drive permissions.
- At the start of each cloud session, run scripts/setup-cloud.sh. It installs only what is missing: ffmpeg and ffprobe, and faster-whisper (CPU, int8, model base.en). It does not install Remotion, HyperFrames or yt-dlp; those are installed on request by scripts/setup-extras.sh (global CLIs, so no node_modules in the repo). Do not use yt-dlp on third-party media except to study references; never reuse third-party footage, audio or branding as assets. It pins av below 17 because newer versions break faster-whisper audio decoding. Fetching the Whisper model needs huggingface.co.
- Use the Drive connector in the session. Download writes real MP4 bytes into the session's tool-results folder; copy the file into a new, empty working directory outside the repository before use. Upload by file reference from a path on disk. A hook in this environment blocks tool inputs over 1 MB, so connector uploads larger than about 650 KB fail. Larger exports use the Drive API instead (see next item).
- Large exports (over about 650 KB): run scripts/drive-upload.py <file> <folder_id> [name]. It does a resumable upload and refuses to run if the destination folder is shared beyond its owner or a same-named file exists. The token is a short-lived drive.file access token from Google's OAuth Playground that the user saves through the secure credential form for host www.googleapis.com; it is injected by the proxy, never typed in chat, stored in Git or set as an environment variable. It lasts about an hour, so when the API returns 401, ask the user for a fresh one. drive.file only reaches files this app created, so API uploads go to the app-created folder AI Video Editor (API) / Done (folder id 1-1zu-4Q1eTUH9VZqFDEnNEHAkAuhYDLG), not the user's original Done/. API downloads of Raw/ clips are not possible with drive.file; use the connector for those and test large clips first.
- Before the first transfer in a session, read the permissions of AI Video Editor, Raw/, References/ and Done/. If any shows link sharing or any viewer other than the owner, stop and ask the user for an approved private folder. Do not change sharing yourself.
- scripts/roundtrip-test.sh <input.mp4> <outdir> [preview-name] runs ffprobe, a timestamped local transcript, a 1080 × 1920 preview render and a decode check. Keep <outdir> outside the repository.
- The Whisper base.en model is weak on fast or noisy speech. Flag uncertain caption words and consider the small.en model for real edits.
- Footage, audio, transcripts, previews and credentials never go in Git; .gitignore enforces this, but still check the staged file list before every commit.
