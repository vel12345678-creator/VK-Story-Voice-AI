# VK Story Voice AI — MVP 0.1

A Flutter starter app for Tamil multi-character story reading.

## Included in this first version
- Black & gold UI
- Paste/type Tamil story text
- Parse lines in `CharacterName: dialogue` format
- Lines without a character prefix are assigned to Narrator
- Detect character names from the formatted lines
- List Tamil voices exposed by the device TTS engine
- Assign a different available device voice to each character
- Play the story line by line
- Adjust speech rate and pitch
- Stop playback

## Important limitations
This is a local-device TTS MVP, not yet the full AI product.
- The number of Tamil voices depends on the phone/browser TTS engine. It does NOT guarantee 100+ voices.
- Automatic character detection is currently based on the `Name: dialogue` format, not semantic AI analysis.
- Voice variety, emotional acting, PDF/DOCX import, audio mixing, and MP3/WAV export are not implemented yet.
- iOS and web support depend on the platform implementation of `flutter_tts`; test each target separately.

## Run
1. Install Flutter SDK and Android Studio (Android SDK).
2. Create a project folder or extract this ZIP.
3. In this folder run:
   ```bash
   flutter pub get
   flutter run
   ```
4. On Android, install/select a Tamil text-to-speech voice in system Text-to-speech settings if none is available.
5. Use lines like:
   ```text
   Narrator: ஒரு நாள்...
   ராஜா: என் நாட்டைக் காப்பாற்றுங்கள்!
   ராணி: நான் உங்களுடன் வருகிறேன்.
   ```
   The app will create a voice assignment card for Narrator, ராஜா, and ராணி.

## Build Android APK
```bash
flutter build apk --release
```
The APK is normally generated at:
`build/app/outputs/flutter-apk/app-release.apk`

## Next development milestones
1. AI-based character and dialogue extraction from natural prose.
2. Voice catalog with 100+ options through a suitable Tamil-capable TTS provider.
3. Character voice continuity and emotion controls.
4. PDF/DOCX/TXT import.
5. Background music, sound effects, timeline editing, and audio export.
6. Secure backend for API keys and cloud generation.
