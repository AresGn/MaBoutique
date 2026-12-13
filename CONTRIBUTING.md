# Contribuer à Ma Boutique

Merci de votre aide. Ce projet a une utilisatrice précise : une commerçante qui ne lit pas. Chaque contribution se juge d'abord à une question : **pourra-t-elle s'en servir seule, sans lire ?**

Les échanges, les issues, les commits et les commentaires de code se font **en français**.

---

## Avant de commencer

1. Lisez le [PRD](<PRD — Ma Boutique catalogue, stock, ventes, crédits et voix en français.md>). C'est la source de vérité pour la version 1.
2. Lisez l'[ADR 0001](docs/adr/0001-stack-et-architecture.md) pour la stack et l'organisation du code.
3. Choisissez une story dans le [backlog](docs/backlog.md), ou dans les issues GitHub quand elles existeront. Vérifiez que ce qui la bloque est terminé.

## Les règles qui ne se discutent pas

Une contribution qui enfreint l'une de ces règles sera refusée, même si le code est bon.

1. **Rien n'est enregistré sans écran de confirmation.** Photo, quantité et montant en grand, puis vert = oui, rouge = non.
2. **Tout marche au toucher, en mode avion.** La voix est un accélérateur, jamais le seul chemin.
3. **On ne saisit jamais le stock, le reste dû ou le prix actuel.** On les calcule à partir des événements (`prix`, `mouvement_stock`, `paiement`). Ces tables ne font qu'ajouter des lignes : pas de mise à jour, pas de suppression.
4. **Les montants sont des entiers en FCFA.** Pas de nombres à virgule pour l'argent.
5. **Aucun texte obligatoire à lire.** Chaque information passe par une image, une couleur doublée d'une forme, ou le bouton haut-parleur.
6. **4 à 6 gros boutons par écran**, sans menu caché.
7. **Aucun secret dans le dépôt ni dans l'APK.** La clé Deepgram reste sur le serveur de jetons. Ne commitez jamais de `.env`, de clé ou de keystore.
8. **Pas de grand modèle de langage** pour comprendre les commandes vocales : mots-clés, listes de produits et de clients, lecteur de nombres français.

## Vocabulaire

Nommez le code, les tests et les issues avec les mots du PRD, sans synonymes :

`produit`, `catégorie`, `unité`, `nom à dire`, `prix`, `mouvement de stock`, `vente`, `ligne de vente`, `client`, `crédit`, `paiement`, `date de rappel`, `point du jour`, `inventaire du soir`, `commande vocale`.

La liste et les règles sont dans [docs/agents/domain.md](docs/agents/domain.md).

## Organisation du code

Le code suit l'organisation feature-first de Mini-POS :

```
lib/
  app/        # MaterialApp, injection de dépendances, routes, thème
  core/       # erreurs, widgets communs, formatage, TTS, voix
  data/       # Drift et dépôts concrets
  domain/     # entités et contrats (aucune dépendance Flutter)
  features/   # une feature par dossier : home, products, sales, credits…
```

- L'état passe par des **Cubits** (`flutter_bloc`), la navigation par `go_router`.
- Le **module voix** reste isolé dans `features/voice` et `core/`, pour pouvoir ajouter le fon sans toucher au reste.
- Le code repris de Mini-POS (licence MIT) garde sa mention de copyright.
- Si une contribution contredit une ADR, dites-le clairement dans la PR, ou proposez une nouvelle ADR dans `docs/adr/`.

## Circuit d'une contribution

### 1. Une story = une tranche verticale

Une story livre les données, l'écran et la confirmation d'un même geste. Évitez les PR qui ne touchent qu'une couche « pour plus tard ».

### 2. Branche

Partez de `main` et nommez la branche d'après la story :

```bash
git switch -c e1-s2-creer-produit
```

### 3. Tests

- Testez **chaque calcul dérivé** : stock, reste dû, prix actuel, total d'une vente.
- Testez le lecteur de nombres français avec des phrases réelles (« deux cent vingt-cinq », « mille cinq cents »).
- Avant de pousser :

```bash
dart format .
flutter analyze
flutter test
```

La CI refait ces vérifications sur chaque pull request, plus la construction de l'APK. Une PR dont la CI est rouge n'est pas relue.

### 4. Commits

Messages courts, en français, à l'impératif, avec la référence de la story :

```
E2-S1 : enregistrer chaque changement de prix comme une nouvelle ligne
```

Un commit = un changement cohérent. Ne mélangez pas reformatage et changement de comportement.

### 5. Pull request

La description dit :

- la story traitée (ex. `E4-S1`) et les exigences du PRD couvertes (ex. `V1`, `V2`) ;
- **comment l'avoir vérifié sur un téléphone**, en mode avion ;
- une capture ou une courte vidéo de chaque écran modifié ;
- ce qui reste à faire, s'il y a quelque chose.

### Checklist avant de demander une relecture

- [ ] L'écran se comprend sans lire.
- [ ] Le bouton haut-parleur lit ce qui compte à l'écran.
- [ ] Rien n'est enregistré sans confirmation, et la dernière action s'annule.
- [ ] Tout marche en mode avion.
- [ ] Les valeurs dérivées sont calculées et testées, pas stockées comme vérité.
- [ ] `flutter analyze` et `flutter test` passent.
- [ ] Aucun secret, aucune donnée réelle de cliente dans le commit.

## Issues et labels

Les tickets vivent dans [docs/backlog.md](docs/backlog.md) jusqu'à leur publication en issues GitHub. Labels utilisés :

| Label | Sens |
| --- | --- |
| `needs-triage` | À évaluer par le mainteneur |
| `needs-info` | En attente d'informations |
| `ready-for-agent` | Assez précis pour un agent de code autonome |
| `ready-for-human` | Demande un humain (essais terrain, choix produit) |
| `wontfix` | Ne sera pas traité |

Pour signaler un bug, décrivez : le téléphone, avec ou sans réseau, les gestes faits, ce qui était attendu, ce qui s'est passé.

## Assistants de code

Le dépôt est prévu pour travailler avec des agents de code. Leurs règles sont dans [AGENTS.md](AGENTS.md) et [docs/agents/](docs/agents/). Pour restaurer les skills :

```bash
npx skills install -a cursor
```

Le dossier `.agents/` est généré : il n'est pas versionné.

## Données personnelles

L'application gère les dettes de vrais clients. Ne mettez jamais de vraies données (noms, téléphones, montants, enregistrements audio) dans le dépôt, les tests ou les captures. Utilisez des exemples inventés, comme « Maman Afi » dans le PRD.
