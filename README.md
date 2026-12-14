# Ma Boutique

**L'application de gestion pour une commerçante qui ne lit pas.**

Ma Boutique est une application Android hors ligne pour une vendeuse de condiments. Aujourd'hui, elle garde de tête son stock, ses prix et ce que lui doivent ses clients. L'application note tout cela à sa place, avec des photos, de gros boutons et une voix qui parle français. Elle n'a pas besoin de lire un seul mot.

> **Statut : développement du 14 au 27 décembre 2026.**
> Le code Flutter part de [Mini-POS-Inventory-Flutter](https://github.com/cod95/Mini-POS-Inventory-Flutter) (MIT), importé puis nettoyé (voir [ADR 0001](docs/adr/0001-stack-et-architecture.md)). Les écrans actuels sont encore ceux de Mini-POS ; l'interface sans lecture arrive avec le jalon M1.

---

## Sommaire

- [Pourquoi cette application](#pourquoi-cette-application)
- [Principes de conception](#principes-de-conception)
- [Fonctionnalités de la version 1](#fonctionnalités-de-la-version-1)
- [Commandes vocales](#commandes-vocales)
- [Les huit écrans](#les-huit-écrans)
- [Architecture technique](#architecture-technique)
- [Feuille de route](#feuille-de-route)
- [Organisation du dépôt](#organisation-du-dépôt)
- [Contribuer](#contribuer)

---

## Pourquoi cette application

Les applications de caisse classiques supposent qu'on sait lire : des menus, des listes, des formulaires. Notre utilisatrice vend des condiments au marché, ne lit ni n'écrit, et ne veut pas d'une application classique.

Elle s'en sert surtout **le soir, au calme, après le marché**, et parfois dans la journée pour noter une vente ou un crédit.

**Objectif de la version 1 :** en 14 jours, livrer sur son téléphone une application qui marche au toucher, sans internet, pour gérer ses produits, ses prix, ses quantités, ses ventes et ses crédits. La voix en français sert à aller plus vite.

## Principes de conception

Chaque écran doit être utilisable sans lire.

| # | Principe | En pratique |
| --- | --- | --- |
| 1 | **L'image d'abord** | Un produit se reconnaît à sa photo, une catégorie à son sticker, un client à sa photo ou à un dessin. |
| 2 | **Tout se fait au toucher** | La voix accélère, elle n'est jamais le seul chemin. |
| 3 | **L'application parle** | Chaque écran a un bouton haut-parleur qui lit le nom, le prix ou le montant. |
| 4 | **Rien sans confirmation** | Photo, quantité et montant affichés en grand, puis bouton vert ou « oui ». |
| 5 | **Tout s'annule** | Un gros bouton « retour » corrige la dernière action. |
| 6 | **Peu de choix** | 4 à 6 gros boutons par écran, aucun menu caché. |

**Langage visuel :** 🟢 vert = argent reçu ou stock suffisant · 🔴 rouge = dette ou stock bas · ⬆️⬇️ flèche = prix en hausse ou en baisse. La couleur est toujours doublée d'un sticker ou d'une forme.

## Fonctionnalités de la version 1

| Domaine | Ce qu'elle peut faire |
| --- | --- |
| **Catalogue** | Produits classés par catégorie, 1 à 3 photos, unité (tas, mesure, sachet, kilo), nom enregistré avec sa voix |
| **Prix** | Chaque changement crée une ligne datée ; l'ancien prix n'est jamais effacé. Historique avec l'écart en FCFA, courbe d'évolution |
| **Stock** | Entrées de stock, sorties par les ventes, correction d'inventaire, alerte de stock bas, inventaire guidé du soir |
| **Ventes** | Un ou plusieurs produits, prix proposé et modifiable, payé, à crédit ou payé en partie, point du jour lu à haute voix |
| **Crédits** | Fiche client, montant dû, déjà payé, reste, date de rappel avec notification, total de ce que les clients doivent |
| **Voix** | Commandes en français (Deepgram, avec internet), lecture à haute voix hors ligne |
| **Sécurité** | Sauvegarde et restauration en un fichier, code PIN facultatif sur les crédits |

**Règle de calcul :** les montants sont des entiers en FCFA. Le stock, le reste dû et le prix actuel **se calculent à partir des événements enregistrés**. Ils ne sont jamais saisis à la main.

**Pas dans la version 1 :** langue fon, synchronisation cloud, comptabilité, code-barres, reçus imprimés, SMS automatiques, Play Store. La version 2 prévoit une voix hors ligne (Vosk), puis le fon.

## Commandes vocales

Elle appuie sur le micro, dit une phrase courte, vérifie l'écran, puis confirme.

| Elle dit | L'application |
| --- | --- |
| « Vendu trois sachets de piment à deux cents » | Montre la photo, 3 sachets, total 600 |
| « Reçu dix mesures de gingembre » | Montre le stock avant et après |
| « Le piment passe à deux cent vingt-cinq » | Montre l'ancien et le nouveau prix |
| « Crédit Maman Afi deux mille, rappel vendredi » | Montre la cliente, le montant et la date |
| « Maman Afi a payé cinq cents » | Montre le reste dû |
| « Qui me doit » | Liste les clients et les montants |
| « Point du jour » | Lit le total vendu et reçu |
| « Annule » | N'enregistre rien ou annule la dernière action |

Par défaut, le **mode guidé** pose une question à la fois. La phrase complète est un raccourci.

Aucun grand modèle de langage : la phrase est comprise grâce à des mots-clés, à la liste des produits et des clients, et à un lecteur de nombres français. Si le produit est douteux, l'application montre les 3 photos les plus proches. Après deux échecs, elle passe aux boutons. Sans réseau, le micro est grisé et tout reste possible au toucher.

## Les huit écrans

| Écran | Contenu |
| --- | --- |
| **Accueil** | Vendre, Produits, Crédits, Point du jour ; micro central ; rappels du jour en rouge |
| **Produits** | Stickers de catégories, puis cartes avec photo, prix et quantité |
| **Fiche produit** | Photos, prix actuel, stock, historique et courbe |
| **Vendre** | Toucher les photos, choisir la quantité, voir le total, payé ou crédit |
| **Confirmation** | Photo, quantité, montant en très grand ; vert = oui, rouge = non |
| **Crédits** | Clients avec photo et reste dû ; paiements et date de rappel |
| **Point du jour** | Argent reçu, ventes par photo, nouveaux crédits |
| **Inventaire du soir** | Un produit à la fois, barre d'avancement en images |

*Exemple, vente à crédit :* Vendre → toucher le piment → 3 → « Crédit » → toucher la cliente → choisir le jour du rappel → confirmer.

## Architecture technique

Une seule application Flutter, une base SQLite sur le téléphone, **aucun serveur applicatif**. Le module vocal est séparé pour pouvoir ajouter le fon plus tard sans refaire l'application.

| Brique | Choix |
| --- | --- |
| Application | Flutter 3.x, Material 3, Android d'abord |
| État et navigation | `flutter_bloc` (Cubit), `go_router` |
| Base locale | SQLite avec Drift |
| Voix vers texte | Deepgram Nova-3, français, sur l'enregistrement terminé |
| Lecture à haute voix | `flutter_tts`, voix française du téléphone, hors ligne |
| Photos | `image_picker`, `photo_view`, images réduites avant stockage |
| Courbes et rappels | `fl_chart`, `flutter_local_notifications` |
| Sauvegarde | Un fichier (base + photos), partagé avec `share_plus` |

**Organisation du code** (feature-first, reprise de Mini-POS) :

```
lib/
  app/        # MaterialApp, injection de dépendances, routes, thème
  core/       # erreurs, widgets communs, formatage, TTS, voix
  data/       # Drift et dépôts concrets
  domain/     # entités et contrats
  features/   # home, products, sales, credits, inventory, voice, backup
```

**Données :** `categorie`, `produit`, `photo`, `prix`, `mouvement_stock`, `vente`, `ligne_vente`, `client`, `credit`, `paiement`, `commande_vocale`. Les tables `prix`, `mouvement_stock` et `paiement` ne font qu'ajouter des lignes.

**Clé Deepgram :** elle n'est **jamais** dans l'APK. Un petit service à part ([`services/deepgram_tokens`](services/deepgram_tokens/)) délivre des jetons temporaires (30 secondes), réservés à son téléphone et limités en nombre.

Les détails et les raisons de ces choix sont dans l'[ADR 0001](docs/adr/0001-stack-et-architecture.md).

## Feuille de route

L'application doit être utilisable au toucher dès le jour 8 ; la voix vient ensuite.

| Jours | Dates | Livrable |
| --- | --- | --- |
| J1 | 14 déc. | Liste des produits avec elle, test de 30 phrases avec Deepgram |
| J2 | 15 déc. | Service de jetons, maquettes, schéma de la base |
| J3–J4 | 16–17 déc. | Catalogue, catégories, photos, noms enregistrés |
| J5 | 18 déc. | Prix datés, historique, entrées de stock |
| J6 | 19 déc. | Ventes et confirmation |
| J7–J8 | 20–21 déc. | Crédits, paiements, rappels ; **premier essai au toucher** |
| J9–J11 | 22–24 déc. | Commandes vocales, lecture à haute voix |
| J12 | 25 déc. | Point du jour, inventaire du soir, courbe, sauvegarde |
| J13–J14 | 26–27 déc. | Essai complet, APK installé, données réelles |

**Livraison acceptée si :**

1. Elle réussit seule, après 2 démonstrations : trouver un prix, vendre, noter un crédit, noter un paiement, faire le point.
2. Au moins 8 commandes vocales sur 10 sont comprises du premier coup.
3. Aucune donnée n'est enregistrée sans confirmation.
4. Tout marche au toucher en mode avion, et une sauvegarde a été restaurée avec succès.

Le détail des stories est dans le [backlog](docs/backlog.md) et le [plan](tasks/plan.md).

## Lancer le projet

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # code Drift
flutter test
flutter build apk --release
```

**Intégration continue** (`.github/workflows/ci.yml`) : chaque pull request et chaque push sur `main` vérifient le code Drift généré, l'analyse et les tests, puis construisent l'APK (artefact téléchargeable du run). Pousser un tag `v*` (par exemple `git tag v0.1.0 && git push origin v0.1.0`) publie une release GitHub avec l'APK.

L'APK release est encore signé avec la clé de debug. Avant d'installer chez l'utilisatrice pour de bon, il faudra un keystore de production fourni par des secrets GitHub.

## Organisation du dépôt

| Chemin | Contenu |
| --- | --- |
| [`PRD — Ma Boutique …md`](<PRD — Ma Boutique catalogue, stock, ventes, crédits et voix en français.md>) | Spécification produit complète : la source de vérité |
| [`docs/adr/`](docs/adr/) | Décisions d'architecture |
| [`docs/backlog.md`](docs/backlog.md) | Epics et stories, avec priorités et dépendances |
| [`tasks/plan.md`](tasks/plan.md) | Plan d'implémentation par phases et checkpoints |
| [`docs/agents/`](docs/agents/) | Conventions pour les agents de code : tickets, labels, vocabulaire |
| [`AGENTS.md`](AGENTS.md) | Règles du dépôt pour les assistants de code |
| [`skills-lock.json`](skills-lock.json) | Skills d'agents, à restaurer avec `npx skills install -a cursor` |
| [`LICENSE-MINI-POS`](LICENSE-MINI-POS) | Licence MIT du code repris de Mini-POS (© 2026 Amr Nabil) |

## Contribuer

Les règles de travail, le vocabulaire et le circuit d'une contribution sont décrits dans [CONTRIBUTING.md](CONTRIBUTING.md).
