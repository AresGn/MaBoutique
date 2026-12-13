# Banc d'essai de transcription (E8-S1)

Fish Audio génère les phrases ; Deepgram les transcrit. Les clés restent dans `.env`.

## Modèle Fish Audio

La doc [Quick Start](https://docs.fish.audio/developer-guide/getting-started/quickstart) et [S3 Pro](https://docs.fish.audio/developer-guide/models-pricing/models/s3-pro) indiquent le palier gratuit :

- en-tête HTTP `model: s3-pro-free` (même modèle que `s3-pro`, 0 $ sous fair-use)
- ne pas envoyer `latency: low` (indisponible sur le palier gratuit)
- l'ancien `s2.1-pro-free` est remplacé par `s3-pro-free`

La clé se lit dans `FISH_AUDIO_API_KEY` (ou `FISH_API_KEY`).

## Commandes

Depuis la racine du dépôt :

```bash
dart run tool/voice_bench/generate_audio.dart
dart run tool/voice_bench/transcribe.dart
# Recalculer le rapport sans rappeler Deepgram :
dart run tool/voice_bench/rescore.dart
```

L'écran de test : `flutter run` (debug uniquement) → Réglages → Banc d'essai voix.

Deepgram : abonnement, `DEEPGRAM_API_KEY` dans `.env` ou `--dart-define=DEEPGRAM_API_KEY=…`.
