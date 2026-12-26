<p align="center">
  <img src="assets/icon/nada_icon.png" alt="Nada icon" width="120">
</p>

<h1 align="center">Nada (නාද) - Offline Music Player</h1>

<p align="center">
  A free, ad-free music player for Android, built with Flutter.<br>
  "Nada" (නාද) means "sound" in Sinhala.
</p>

<p align="center">
  <b>Status:</b> version 1.0.0, in closed testing on Google Play.
</p>

---

## Screenshots

<p align="center">
  <img src="store/screenshots/1_home.png" alt="Home screen" width="180">
  <img src="store/screenshots/2_songs.png" alt="Songs screen" width="180">
  <img src="store/screenshots/3_now_playing.png" alt="Now Playing screen" width="180">
</p>

<p align="center">
  <img src="store/screenshots/4_music_folders.png" alt="Music folders screen" width="180">
  <img src="store/screenshots/5_sleep_timer.png" alt="Sleep timer" width="180">
</p>

---

## Features

- Shows the songs on your phone
- Search songs in English and Sinhala
- Choose which music folders to play, and search folders
- Play all, shuffle and repeat
- Recently played songs and albums on the home screen
- Mini player while you browse
- Background play with notification controls
- Sleep timer: pick the clock time to stop the music
- Volume slider that follows the phone volume
- Dark teal design

---

## Privacy

- No ads
- No account
- No internet permission
- Your music never leaves your phone

[Privacy policy](https://sandaruwanchandrasena.github.io/nada-music-player/privacy.html)

---

## Tech stack

| Part | Tool |
|---|---|
| Framework | Flutter |
| State management | Bloc (`flutter_bloc`) |
| Architecture | Light Clean Architecture (data / domain / presentation) |
| Audio | `just_audio` + `audio_service` |
| Finding songs | Own Kotlin code (Android MediaStore) |
| Saved choices | `shared_preferences` |
| Volume | `volume_controller` |

- Minimum Android: 7.0 (API 24)
- Target Android: 16 (API 36)
- Tested on real phones with Android 11 and 12

---

## Project structure

```text
lib/
├── core/        theme, search, shared widgets
└── features/
    ├── home/
    ├── library/
    ├── permission/
    ├── player/
    ├── settings/
    ├── shell/
    └── sleep_timer/
```

---

## Run it

```bash
flutter pub get
flutter run
```

---

## License

[MIT](LICENSE)

---

## Author

**Sandaruwan Chandrasena**

- YouTube: [@SandaruwanChandrasena-98](https://youtube.com/@SandaruwanChandrasena-98)
- LinkedIn: [sandaruwanchandrasena](https://linkedin.com/in/sandaruwanchandrasena)