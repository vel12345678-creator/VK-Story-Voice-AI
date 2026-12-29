# Phone-only build guide (Android)

You can edit and manage this project from your Android phone. To compile the APK without installing the large Flutter/Android SDKs on a 4 GB phone, use GitHub Actions as a free cloud build runner.

## Phone-only steps

1. Download and extract `VK_Story_Voice_AI_MVP_0_1.zip` on your phone.
2. In Chrome, open https://github.com and sign in or create a free account.
3. Create a new **public** repository named `vk-story-voice-ai` (public repositories can use standard GitHub-hosted Actions minutes at no charge within GitHub's current limits; check GitHub's current plan limits).
4. In the repository, choose **Add file → Upload files** and upload the extracted project files and folders. Make sure `.github/workflows/android.yml` is included. If your file manager hides dot-folders, create `.github/workflows/android.yml` using GitHub's **Add file → Create new file** page and paste the workflow contents from this ZIP.
5. Commit the files to the `main` branch.
6. Open the repository's **Actions** tab. Select **Build VK Story Voice AI APK** and tap **Run workflow** if it has not started automatically.
7. Wait for the workflow to finish. Open the successful run, scroll to **Artifacts**, and download `vk-story-voice-ai-apk`.
8. Extract the artifact ZIP. Install `app-release.apk` on your phone. Android may ask you to allow installation from that browser/file manager.

## Notes
- A 4 GB RAM phone is better used for editing, testing, and installing the app, not running the full Android build toolchain locally.
- This workflow compiles the current Flutter starter into an APK in GitHub's cloud. It does not add cloud AI voice services.
- The app currently uses the Tamil TTS voices installed on the device. Available voices vary by device.
- Do not put private API keys in the repository. If a paid or private AI service is added later, keep its key on a secure backend.
