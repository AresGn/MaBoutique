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

Le corpus n'est pas dans l'APK. Sur Android 11+, `adb push` vers Téléchargements ou `Android/data/…/files` ne donne pas le droit à l'app de lire les fichiers (propriétaire `shell`, ou SAF sans `dart:io`).

Méthode testée sur Android 16 (APK de debug, `run-as`). Les guillemets comptent : `adb shell` recolle ses arguments, la commande distante doit être une seule chaîne.

```bash
adb shell rm -rf /data/local/tmp/voice_bench_corpus
adb push tool/voice_bench/corpus /data/local/tmp/voice_bench_corpus
adb shell "run-as com.maboutique.app sh -c 'mkdir -p app_flutter/voice_bench && rm -rf app_flutter/voice_bench/corpus && cp -r /data/local/tmp/voice_bench_corpus app_flutter/voice_bench/corpus'"
```

Puis ouvrez Réglages → Banc d'essai voix. L'app lit uniquement `getApplicationDocumentsDirectory()/voice_bench/corpus`.

Pour tout lancer d'un coup (clé lue dans `.env`, jamais affichée) :

```bash
bash tool/voice_bench/telephone.sh
```

**L'APK de debug lancé ainsi contient la clé Deepgram. Ne le partagez pas.**
