#!/usr/bin/env bash
# Copie le corpus dans l'app debug et lance le banc d'essai.
# Ne jamais activer set -x : la clé Deepgram ne doit pas s'afficher.
set -eu

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

PACKAGE='com.maboutique.app'
TMP_REMOTE='/data/local/tmp/voice_bench_corpus'
CORPUS_SRC='tool/voice_bench/corpus'

deepgram_key_from_env() {
  local file="$ROOT/.env"
  if [[ ! -f "$file" ]]; then
    return 1
  fi
  local line key val
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ -z "$line" || "$line" == \#* ]] && continue
    key="${line%%=*}"
    val="${line#*=}"
    key="${key%"${key##*[![:space:]]}"}"
    key="${key#"${key%%[![:space:]]*}"}"
    val="${val%"${val##*[![:space:]]}"}"
    val="${val#"${val%%[![:space:]]*}"}"
    if [[ "$key" == 'DEEPGRAM_API_KEY' && -n "$val" ]]; then
      val="${val#\"}"
      val="${val%\"}"
      val="${val#\'}"
      val="${val%\'}"
      printf '%s' "$val"
      return 0
    fi
  done < "$file"
  return 1
}

KEY="$(deepgram_key_from_env || true)"
if [[ -z "$KEY" ]]; then
  echo 'DEEPGRAM_API_KEY absente dans .env' >&2
  exit 1
fi

if [[ ! -f "$CORPUS_SRC/phrases.json" ]]; then
  echo "Corpus introuvable : $CORPUS_SRC/phrases.json" >&2
  exit 1
fi

if ! command -v adb >/dev/null; then
  echo 'adb introuvable. Installez les platform-tools.' >&2
  exit 1
fi

device_count="$(adb devices | awk 'NR > 1 && $2 == "device" { c++ } END { print c+0 }')"
if [[ "$device_count" -eq 0 ]]; then
  echo 'Aucun appareil Android branché (adb devices).' >&2
  exit 1
fi

if ! adb shell pm path "$PACKAGE" >/dev/null 2>&1; then
  echo "Première installation debug de $PACKAGE (sans clé)…"
  flutter install --debug
fi

echo 'Copie du corpus dans le dossier interne de l’app…'
# Sans ce rm, un second push imbrique le corpus dans un sous-dossier.
adb shell rm -rf "$TMP_REMOTE"
adb push "$CORPUS_SRC" "$TMP_REMOTE" >/dev/null
# adb shell recolle ses arguments : toute la commande distante doit être
# une seule chaîne, sinon sh -c ne reçoit que « mkdir ».
adb shell "run-as $PACKAGE sh -c 'mkdir -p app_flutter/voice_bench && rm -rf app_flutter/voice_bench/corpus && cp -r $TMP_REMOTE app_flutter/voice_bench/corpus'"

echo 'Lancement debug. Cet APK contient la clé Deepgram : ne le partagez pas.'
exec flutter run --debug --dart-define=DEEPGRAM_API_KEY="$KEY"
