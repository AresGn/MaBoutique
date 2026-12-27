# ADR 0001 — Stack et architecture (Mini-POS adapté)

- Statut : accepté
- Date : 2026-12-13
- Source : PRD v1 + [Mini-POS-Inventory-Flutter](https://github.com/cod95/Mini-POS-Inventory-Flutter) (MIT)

## Décision

Le code de Mini-POS est **importé** dans ce dépôt (`AresGn/MaBoutique`), en gardant sa licence MIT et sa mention de copyright. On garde l’organisation, la stack de base et les patterns, puis on retire ce qui n’est pas Ma Boutique et on ajoute le domaine du PRD.

On ne part pas d’un `flutter create` vide : le code Flutter arrive avec l’import (story E0-S1).

> **Révision du 13 déc. 2026.** La première version de cette ADR prévoyait un fork GitHub de Mini-POS. Le dépôt `AresGn/MaBoutique` a été créé neuf, avec la documentation, avant tout code. On importe donc le code au lieu de forker : l’historique, la doc et les issues restent dans un seul dépôt. Le lien avec l’amont se limite à la mention de licence et au commit source noté dans le message d’import.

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

Hors version 1, à retirer après l’import ou à ne pas brancher :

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

1. ✅ Code de Mini-POS importé (commit amont `03a92e0`, licence dans `LICENSE-MINI-POS`).
2. ✅ Code importé nettoyé (E0-S1, #12) : licence, code-barres, PDF/ESC-POS/CSV/Excel, impression Bluetooth, synchronisation LAN/fichier, comptes et rôles, arabe, plateformes autres qu'Android.
3. ✅ Schéma Drift du PRD (E0-S4, #13). Ensuite, le premier slice vertical : **accueil tactile + catalogue photos**.

## Précisions apportées par E0-S1

- **Base non chiffrée.** Mini-POS chiffrait la base avec SQLCipher, avec une clé gardée dans le Keystore et une copie protégée par les mots de passe administrateur. Sans comptes, une clé perdue (téléphone réinitialisé) rendrait les données irrécupérables. On passe à SQLite simple (`sqlite3_flutter_libs`). La sauvegarde reste protégée par mot de passe ; les crédits par le PIN facultatif (E5-S6).
- **Schéma provisoire.** Les tables de Mini-POS encore utiles (produits, catégories, mouvements, clients, ventes) sont gardées telles quelles, avec leurs montants `real` et leur stock modifiable, pour que l'application compile et fonctionne. Seules les tables des fonctions retirées sont supprimées, et le schéma repart à la version 1. E0-S4 remplace ce schéma par celui du PRD (entiers FCFA, événements) : voir ci-dessous.
- **Textes en français seulement**, réglages par défaut : « Ma Boutique », FCFA, `fr`.
- **Identifiant Android** : `com.maboutique.app`.

## Précisions apportées par E0-S4

- **Schéma 2** : les 11 tables du PRD, dans `lib/data/local/db/tables.dart`, plus `app_settings` (réglages). Le stock, le prix actuel, le reste dû et le total d'une vente se calculent dans `calculs_derives.dart`, sans colonne ni cache.
- **Ajout seul garanti par la base** : des déclencheurs SQLite refusent toute modification ou suppression sur `prix`, `mouvement_stock` et `paiement`. On corrige en ajoutant une ligne : nouveau prix, écart d'inventaire, ou paiement négatif qui désigne le paiement annulé.
- **Ordre des événements** : le prix actuel est la dernière ligne ajoutée, pas la plus récente par sa date, car l'horloge du téléphone peut reculer.
- **Crédit** : lié à une vente, son montant dû est le total de la vente ; sans vente, il porte son propre montant. Une vente annulée ne laisse aucun reste dû.
- **Produit archivé, jamais supprimé**, pour garder son historique.
- **Écrans de Mini-POS** : remises, articles offerts, retours partiels, moyens de paiement, bénéfices, référence et notes sont retirés, faute de place dans le schéma du PRD. L'annulation d'une vente entière reste.
- **Installations d'essai (schéma 1)** : les réglages sont gardés ; les anciennes tables restent dans le fichier mais ne sont pas reprises.

## Précisions apportées par E0-S2

- **Navigation** : la barre d'onglets de Mini-POS disparaît. Chaque écran est un enfant de l'accueil (`/`), donc le retour du téléphone y ramène. La barre du bas ne porte que la maison et le micro, toujours au centre.
- **Vert et rouge réservés** à leur sens du PRD. On passe par `EtatVisuel`, qui associe couleur et forme ; la couleur neutre de l'interface devient le bleu, car l'ancienne tirait sur le vert.
- **Images de l'accueil** : émojis du téléphone, sans fichier à embarquer. À remplacer par des dessins si les essais montrent qu'ils sont mal reconnus.
- **Réseau** : `connectivity_plus` dit s'il y a un réseau, pas si internet répond. Un forfait épuisé laisse le micro actif ; l'échec se traite à l'appel Deepgram (E6-S1).

## Précisions apportées par E0-S5

- **Confirmation** : un seul écran (`core/widgets/confirmation.dart`) pour tous les gestes qui enregistrent : vente, produit créé ou modifié, entrée et correction de stock, archivage, annulation de vente, et le bouton « retour » lui-même. Les réglages, les catégories, la période du point et la restauration, destinés au proche qui l'aide, gardent leurs écrans de Mini-POS.
- **Bouton « retour »** : il annule la **dernière** action seulement, par l'événement inverse (vente annulée, mouvement de correction, nouveau prix égal à l'ancien). Aucune ligne de `prix`, `mouvement_stock` ou `paiement` n'est effacée. Une annulation de vente depuis l'historique ne s'annule pas, et vide le journal.
- **Schéma 3** : table `derniere_action` (une ligne, hors PRD), écrite dans la même transaction que l'action, pour que « retour » survive à la fermeture de l'application.

## Précisions apportées par E0-S6

- **Haut-parleur** : dans la barre du bas, à gauche du micro, sur tous les écrans ; en haut à droite des feuilles de saisie. L'écran de secours, sans barre, l'a en haut à droite.
- **Voix** : `flutter_tts`, voix française **installée et sans réseau** seulement. Sans elle, le bouton montre un haut-parleur barré.
- **Texte lu** : chaque écran le déclare (`LectureEcran`) ; les montants et quantités sont écrits en toutes lettres par l'application, pas par le moteur vocal. Une liste est lue jusqu'à 30 éléments.
- **Réglages** : la roue dentée passe de l'accueil au « Point du jour », pour garder l'accueil à six touches avec le haut-parleur.
- **Confirmation lue** : elle se lit d'elle-même à l'ouverture (PRD §10) et se tait à la réponse ; le haut-parleur l'arrête ou la répète. Les montants s'entendent autour d'elle. Les autres écrans ne se lisent qu'au toucher.
