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
