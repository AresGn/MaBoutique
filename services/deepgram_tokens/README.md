# Service de jetons Deepgram (E6-S0)

Petit serveur HTTP pour le développeur. Il garde la clé Deepgram et délivre au téléphone des jetons temporaires (~30 s). **L’APK ne contient jamais la clé.**

Pas de base de données : un compteur d’appels par jour UTC suffit pour plafonner l’usage.

## Endpoints

| Méthode | Chemin | Auth | Rôle |
| --- | --- | --- | --- |
| `POST` | `/v1/token` | en-tête `X-Device-Secret` | Demande un jeton Deepgram |
| `GET` | `/health` | aucune | Compteur du jour et plafond |

Réponse typique de `/v1/token` :

```json
{
  "access_token": "eyJ…",
  "expires_in": 30,
  "calls_today": 1,
  "daily_limit": 200
}
```

Le téléphone utilise ensuite `Authorization: Bearer <access_token>` sur `POST https://api.deepgram.com/v1/listen`.

## Configuration

```bash
cd services/deepgram_tokens
cp .env.example .env
# ou réutiliser le .env à la racine du dépôt
```

| Variable | Obligatoire | Défaut | Sens |
| --- | --- | --- | --- |
| `DEEPGRAM_API_KEY` | oui | — | Clé **Member** (ou plus) côté serveur uniquement — une clé « Member » est obligatoire pour `POST /v1/auth/grant` |
| `DEVICE_SECRET` | oui | — | Secret partagé avec le téléphone |
| `DAILY_TOKEN_LIMIT` | non | `200` | Plafond d’appels / jour UTC |
| `TTL_SECONDS` | non | `30` | Durée de vie demandée à Deepgram (max 3600) |
| `HOST` | non | `127.0.0.1` | Adresse d’écoute |
| `PORT` | non | `8787` | Port |

Générez un secret fort, par exemple :

```bash
openssl rand -hex 32
```

## Lancer

```bash
cd services/deepgram_tokens
dart pub get
dart run bin/server.dart
```

## Vérifier la clé serveur

```bash
dart run bin/probe_grant.dart
```

Si Deepgram répond `403 Insufficient permissions`, créez une clé avec au moins la permission **Member** (console Deepgram → API Keys → Advanced).

## Vérifier qu’un jeton ouvre `/v1/listen`

Avec le serveur démarré, une clé Member, et un fichier audio (ex. corpus du banc d’essai) :

```bash
dart run bin/verify_listen.dart --audio ../../tool/voice_bench/corpus/audio/p01.mp3
```

## Tests

```bash
dart test
```

## Sécurité

- La clé Deepgram ne sort jamais du serveur.
- Seul un client qui connaît `DEVICE_SECRET` obtient un jeton.
- Au-delà du plafond journalier, le service répond `429`.
- Ne committez jamais `.env`.
