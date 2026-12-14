# Nada (නාද) — Offline Music Player

A free, ad-free, offline music player for Android, built with Flutter.

"Nada" (නාද) means "sound" in Sinhala.

> 🚧 Work in progress — built stage by stage.

---

## Features

### MVP (v1.0)
- [ ] Show all songs on the phone
- [ ] Player: play, pause, next, previous, seek bar
- [ ] Shuffle and repeat
- [ ] Mini player
- [ ] Background play + notification controls
- [ ] Play only the folders you choose
- [ ] Sleep timer (15 / 30 / 45 / 60 min)

### v1.1
- [ ] Choose which audio formats to show
- [ ] Folder view
- [ ] Play the sound of short videos
- [ ] Sinhala + English
- [ ] Search, Favorites, Recently played, Queue
- [ ] Custom cover photo for any song

### v1.2
- [ ] Lyrics (.lrc files)
- [ ] Animations

---

## Tech stack

| Part | Tool |
|---|---|
| Framework | Flutter |
| State management | Bloc (`flutter_bloc`) |
| Architecture | Light Clean Architecture (data / domain / presentation) |
| Audio | `just_audio` + `audio_service` |
| Finding songs | Own Kotlin code (Android MediaStore) |
| Settings | `shared_preferences` |

- Min Android: 7.0 (API 24)
- Target Android: 16 (API 36)
- No internet permission. Nothing leaves your phone.

---

## Run it

```bash
flutter pub get
flutter run
```

---

## Author

**Sandaruwan Chandrasena**
- YouTube: [@SandaruwanChandrasena-98](https://youtube.com/@SandaruwanChandrasena-98)
- LinkedIn: [sandaruwanchandrasena](https://linkedin.com/in/sandaruwanchandrasena)