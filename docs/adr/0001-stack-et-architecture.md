# ADR 0001 — Stack et architecture (Mini-POS adapté)

- Statut : accepté
- Date : 2026-12-13
- Source : PRD v1 + [Mini-POS-Inventory-Flutter](https://github.com/cod95/Mini-POS-Inventory-Flutter) (MIT)

## Décision

Le repo applicatif sera un **fork** de Mini-POS. On garde l’organisation, la stack de base et les patterns, puis on retire ce qui n’est pas Ma Boutique et on ajoute le domaine du PRD.

On ne part pas d’un `flutter create` vide dans ce dossier : le code Flutter arrive avec le fork.

## Ce qu’on reprend de Mini-POS

| Brique | Choix |
| --- | --- |
| UI | Flutter 3.x, Material 3, Android d’abord |
| État | `flutter_bloc` Cubit |
| Routes | `go_router` (shell + routes) |
| Base | Drift + SQLite locale, hors ligne |
| DI | `AppDependencies` + `AppScope` (InheritedWidget) |
| Couches | feature-first : `features/*` → `domain` → `data` |
| IDs | `uuid` |
| Égalité | `equatable` |
| Photos | `image_picker` |
| Courbes | `fl_chart` |
| Lints | `flutter_lints` + `build_runner` / `drift_dev` |

Organisation cible (comme le README Mini-POS) :

```
lib/
  app/          # MaterialApp, DI, router, thème
  core/         # erreurs, widgets, formatters, TTS, voix
  data/         # Drift + repos concrets
  domain/       # entités + contrats
  features/     # home, products, sales, credits, inventory, voice, backup
```

## Ce qu’on n’applique pas (baggage Mini-POS)

Hors version 1, à retirer du fork ou à ne pas brancher :

- écran d’activation de licence
- code-barres / `mobile_scanner`
- rôles Admin / Caissier et login PIN global (un PIN **optionnel** seulement sur les crédits)
- reçus PDF, ESC/POS, CSV, Excel, TVA égyptienne
- arabe / EGP / fournisseurs
- stock et prix **mutables** sur la fiche produit comme source de vérité

## Ce qu’on ajoute (PRD)

| Brique | Choix |
| --- | --- |
| TTS | `flutter_tts`, voix française du téléphone, hors ligne |
| Photos | `photo_view`, images réduites avant stockage, 3 max |
| Rappels | `flutter_local_notifications` |
| Voix | module séparé : enregistrement terminé → Deepgram Nova-3 `fr` |
| Jetons Deepgram | petit service hors APK (pas dans cette app) |
| Sauvegarde | un fichier (base + photos), partager via `share_plus` |
| PIN crédits | `flutter_secure_storage` (déjà dans Mini-POS) |

## Règle métier qui gagne sur Mini-POS

Le stock, le reste dû et le prix actuel se **dérivent des événements** :

- `prix` append-only
- `mouvement_stock` append-only
- `paiement` append-only

Mini-POS écrit un champ `stock` / `price` sur `products`. Ici, ces champs s’ils existent ne sont que du cache recalé, jamais la vérité.

## Tables (PRD)

`categorie`, `produit`, `photo`, `prix`, `mouvement_stock`, `vente`, `ligne_vente`, `client`, `credit`, `paiement`, `commande_vocale`.

## Conséquences

1. Après le fork : copier ici le PRD, `skills-lock.json`, `AGENTS.md`, `docs/`.
2. Nettoyer le fork (licence, barcode, POS lourd).
3. Adapter le schéma Drift, puis le premier slice vertical : **accueil tactile + catalogue photos**.
