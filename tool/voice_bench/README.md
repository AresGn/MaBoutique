# Banc d'essai de transcription (E8-S1)

Fish Audio génère les phrases ; Deepgram les transcrit. Les clés restent dans `.env` pour les scripts, et en `--dart-define` pour l'app.

## Modèle Fish Audio

La doc [Quick Start](https://docs.fish.audio/developer-guide/getting-started/quickstart) et [S3 Pro](https://docs.fish.audio/developer-guide/models-pricing/models/s3-pro) indiquent le palier gratuit :

- en-tête HTTP `model: s3-pro-free` (même modèle que `s3-pro`, 0 $ sous fair-use)
- ne pas envoyer `latency: low` (indisponible sur le palier gratuit)
- l'ancien `s2.1-pro-free` est remplacé par `s3-pro-free`

La clé se lit dans `FISH_AUDIO_API_KEY` (ou `FISH_API_KEY`).

Les MP3 du corpus sont **commités** (`tool/voice_bench/corpus/audio/`) pour que tout le monde rejoue les mêmes fichiers. Ils ne sont **pas** des assets Flutter : l'APK release ne les embarque pas.

## Commandes (poste de travail)

Depuis la racine du dépôt :

```bash
dart run tool/voice_bench/generate_audio.dart
dart run tool/voice_bench/transcribe.dart
# Recalculer le rapport sans rappeler Deepgram :
dart run tool/voice_bench/rescore.dart
```

`generate_audio.dart` saute les MP3 déjà présents.

## Téléphone (build debug uniquement)

Le corpus n'est pas dans l'APK. Copiez-le sur l'appareil, puis ouvrez l'écran Réglages → Banc d'essai voix.

```bash
flutter run --dart-define=DEEPGRAM_API_KEY=…
adb push tool/voice_bench/corpus /sdcard/Download/ma_boutique_voice_bench
```

Dans l'écran : **Choisir le dossier du corpus** → `ma_boutique_voice_bench` (celui qui contient `phrases.json` et `audio/`).

Pour recharger sans rechoisir le dossier :

```bash
adb push tool/voice_bench/corpus /sdcard/Android/data/com.maboutique.app/files/voice_bench/corpus
```

(chemin des documents de l'app ; selon l'appareil, le dossier peut s'appeler `app_flutter`.)

La clé Deepgram **n'est pas** lue depuis `.env` dans l'app : uniquement `--dart-define=DEEPGRAM_API_KEY=…`.
