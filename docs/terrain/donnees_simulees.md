# Relevé terrain (#54) : données SIMULÉES

> **Tout ce qui suit est inventé.** Personne n'a été interrogé. Ces données permettent d'avancer ; elles ne valident rien. #54 reste à faire avec l'utilisatrice.

## Produits

| Produit | Nom à dire | Unité | Prix (FCFA) | Prix d'avant | Stock reçu | Seuil bas |
| --- | --- | --- | --- | --- | --- | --- |
| Piment | piment | tas | 200 | 150 | 30 | 5 |
| Gingembre | gingembre | tas | 150 | | 20 | 5 |
| Ail | ail | tas | 100 | | 25 | 5 |
| Oignon | oignon | kilo | 600 | 500 | 15 | 3 |
| Huile | huile | mesure | 300 | | 12 | 4 |
| Sel | sel | sachet | 50 | | 40 | 10 |
| Cube | cube | sachet | 25 | | 100 | 20 |
| Poivre | poivre | sachet | 100 | | 8 | 5 |
| Soumbala | soumbala | mesure | 250 | | 10 | 4 |

Photos : des images de remplacement marquées « SIMULÉ », dessinées sur le téléphone au chargement.

## Clients habituels à crédit

Maman Afi, Tante Koffi, Madame Adjovi (noms d'exemple).

## Questions du PRD §10 : hypothèses

| Question | Hypothèse | Ce qui change si elle est fausse |
| --- | --- | --- |
| Quel téléphone ? | Android 10 d'entrée de gamme, petit écran (360 × 640) | Tailles des boutons, voix française hors ligne disponible ou non |
| Internet là où elle s'en sert ? | Données mobiles, par moments seulement | La voix (Deepgram) peut être souvent indisponible |
| Les prix changent à l'achat, à la vente ? | Les deux | Écran d'entrée de stock et alerte d'écart de prix |
| Saisie dans la journée ou le soir ? | Dans la journée quand c'est calme, sinon le soir | Vente rapide contre saisie groupée |
| Une aide pour les sauvegardes ? | Un proche, une fois par semaine | Rappel de sauvegarde (E7) |

## Charger ces données

Version **debug** seulement : Point du jour → roue dentée → « Charger les données simulées » → bouton vert. La base doit être vide. Pour repartir de zéro, effacer les données de l'application dans les réglages Android.

Le chargement crée aussi des réceptions de stock, 7 ventes sur les 6 derniers jours, dont 3 à crédit, et des dates de rappel.

## Les remplacer par les vraies

Ce dépôt est **public** : aucun vrai nom de client, montant ou enregistrement ne doit y entrer (voir `CONTRIBUTING.md`).

1. Relever avec elle, **hors du dépôt**, pour chaque produit : nom, mot français qu'elle emploie, unité, prix, photo.
2. Relever les clients habituels à crédit, hors du dépôt. Ils se saisissent directement dans l'application.
3. Reporter les vrais **noms de produits** (pas les clients) dans `tool/voice_bench/corpus/phrases.json` et `lib/debug/donnees_simulees/donnees.dart` : un test vérifie qu'ils concordent.
4. Régénérer le corpus audio : voir `tool/voice_bench/README.md`.
5. Répondre aux questions du §10 dans le PRD.

Le corpus actuel n'est pas régénéré : les noms simulés sont ceux qu'il contient déjà.
