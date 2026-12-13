# PRD — Ma Boutique : catalogue, stock, ventes, crédits et voix en français

Dec 13, 2026 · @SINDA SARL

## 1. Contexte, objectif et utilisatrice

Ma Boutique (nom provisoire) est une application Android qui remplace le stock, les prix et les crédits que ma mère garde aujourd'hui de tête. Elle vend des condiments, ne lit ni n'écrit, et ne veut pas d'une application classique.

**Objectif de la version 1.** En 14 jours, du 14 au 27 décembre 2026, livrer sur son téléphone une application qui marche au toucher sans internet. Elle gère les produits, les prix, les quantités, les ventes et les crédits, au toucher ou à la voix en français.

**Utilisation.** Surtout le soir, au calme, après le marché. Ponctuellement dans la journée pour noter une vente ou un crédit.

La voix de cette version est en français. Le fon viendra dans une version suivante.

## 2. Principes de conception

Chaque écran doit être utilisable sans lire un seul mot.

1. **Image d'abord.** Un produit se reconnaît à sa photo, une catégorie à son sticker, un client à sa photo ou à un dessin choisi.
2. **Tout se fait aussi au toucher.** La voix accélère, elle n'est jamais le seul chemin.
3. **L'application parle.** Chaque écran a un bouton haut-parleur qui lit le nom, le prix ou le montant.
4. **Rien n'est enregistré sans confirmation.** Elle voit la photo, la quantité et le montant, puis touche le bouton vert ou dit « oui ».
5. **Tout s'annule.** Un gros bouton « retour » corrige la dernière action.
6. **Peu de choix à l'écran.** 4 à 6 gros boutons, aucun menu caché.

**Langage visuel.** Vert = argent reçu ou stock suffisant. Rouge = dette ou stock bas. Flèche montante ou descendante = prix en hausse ou en baisse. La couleur est toujours doublée d'un sticker ou d'une forme.

## 3. Périmètre de la version 1

La version 1 garde toutes les fonctions demandées ; seuls la langue fon et ce qui exige un serveur attendent.

| Dans la version 1 | Hors version 1 |
| --- | --- |
| Catalogue : produits, catégories, 3 photos maximum | Langue fon et autres langues locales |
| Prix actuel, historique daté, courbe d'évolution | Synchronisation cloud, plusieurs utilisateurs |
| Quantités : entrées, sorties, stock bas | Comptabilité, bénéfices, factures |
| Ventes et point du jour | Code-barres, reçus imprimés |
| Crédits : montant, payé, reste, date de rappel | Envoi automatique de SMS ou WhatsApp au client |
| Commandes vocales en français (Deepgram, avec internet) et notes vocales | Conversation libre avec une IA |
| Inventaire guidé du soir | Reconnaissance des produits par la caméra |
| Toucher hors ligne, sauvegarde et restauration | Publication sur le Play Store |

**Version 2 envisagée :** voix hors ligne avec un modèle installé sur le téléphone (Vosk), puis le fon.

## 4. Fonctionnalités et règles

Priorité : **P1** = indispensable à la livraison, **P2** = prévue, retirée en premier si le planning glisse.

### Catalogue et photos

| Réf. | Exigence | Priorité |
| --- | --- | --- |
| C1 | Créer, modifier, archiver un produit : nom, catégorie, unité (tas, mesure, sachet, kilo), prix | P1 |
| C2 | Liste par catégorie ; chaque carte montre photo, nom, catégorie et prix actuel en grand | P1 |
| C3 | Ajouter 1 à 3 photos, prises avec l'appareil ou choisies dans la galerie | P1 |
| C4 | Toucher une photo l'agrandit ; zoom à deux doigts, remplacer, supprimer, choisir la principale | P2 |
| C5 | Enregistrer le nom du produit avec sa voix, rejoué par le haut-parleur | P1 |

### Prix

| Réf. | Exigence | Priorité |
| --- | --- | --- |
| T1 | Chaque changement de prix crée une ligne datée ; l'ancien prix n'est jamais écrasé | P1 |
| T2 | La fiche produit liste les prix avec la date de chacun et l'écart en FCFA | P1 |
| T3 | Courbe d'évolution, vue 1 mois, 3 mois, 1 an | P2 |
| T4 | Une hausse de 10 % ou plus est marquée en rouge sur la courbe (seuil réglable) | P2 |

### Quantités

| Réf. | Exigence | Priorité |
| --- | --- | --- |
| Q1 | Entrée de stock (réapprovisionnement), avec prix d'achat facultatif | P1 |
| Q2 | Une vente diminue le stock ; une correction d'inventaire le remet à la quantité comptée | P1 |
| Q3 | Alerte « stock bas » par produit | P2 |
| Q4 | Inventaire guidé du soir : photo du produit, quantité, prix, confirmer, produit suivant | P1 |

### Ventes

| Réf. | Exigence | Priorité |
| --- | --- | --- |
| V1 | Vente d'un ou plusieurs produits : quantité, prix unitaire proposé et modifiable, total calculé | P1 |
| V2 | La vente est payée, à crédit, ou payée en partie | P1 |
| V3 | Point du jour : produits vendus, quantités, total vendu, argent reçu, nouveaux crédits ; lu à haute voix | P1 |
| V4 | Saisie groupée le soir pour les ventes non notées ; le point reste indiqué comme partiel | P2 |

### Crédits (créances)

| Réf. | Exigence | Priorité |
| --- | --- | --- |
| D1 | Fiche client : nom enregistré à la voix, photo ou dessin, téléphone facultatif | P1 |
| D2 | Pour chaque crédit : produits, quantités, montant dû, déjà payé, reste, date du crédit, date de rappel | P1 |
| D3 | Paiement partiel ou total ; chaque paiement est daté et le reste recalculé | P1 |
| D4 | Le jour du rappel, notification et carte rouge à l'accueil, avec bouton d'appel | P1 |
| D5 | Total de ce que les clients doivent, trié par retard | P1 |
| D6 | Note vocale facultative sur un crédit | P2 |

**Règles de calcul.** Les montants sont des entiers en FCFA. Le stock, le reste dû et le prix actuel se calculent à partir des événements enregistrés, jamais saisis à la main.

## 5. Commandes vocales en français

Elle appuie sur le micro, dit une phrase courte, vérifie l'écran, puis confirme. Deepgram transcrit ; sans réseau, les boutons prennent le relais.

| Action | Exemple de phrase | Réponse de l'application |
| --- | --- | --- |
| Ajouter un produit | « Nouveau produit piment sec » | Demande la catégorie, le prix et la photo, un par un |
| Vendre | « Vendu trois sachets de piment à deux cents » | Montre la photo, 3 sachets, total 600 |
| Réapprovisionner | « Reçu dix mesures de gingembre » | Montre le stock avant et après |
| Changer un prix | « Le piment passe à deux cent vingt-cinq » | Montre l'ancien et le nouveau prix |
| Demander un prix | « Prix du piment » | Lit le prix et sa date |
| Voir l'évolution | « Évolution du piment » | Ouvre la courbe |
| Demander le stock | « Stock d'huile » | Lit la quantité restante |
| Noter un crédit | « Crédit Maman Afi deux mille, rappel vendredi » | Montre la cliente, le montant et la date |
| Noter un paiement | « Maman Afi a payé cinq cents » | Montre le reste dû |
| Voir les dettes | « Qui me doit » | Liste les clients et les montants |
| Faire le point | « Point du jour » | Lit le total vendu et reçu |
| Corriger | « Annule » ou « Non » | N'enregistre rien ou annule la dernière action |

**Deux modes.** Le mode guidé, par défaut, pose une question à la fois : quel produit, combien, quel prix. La phrase complète est un raccourci quand elle est à l'aise.

**Règles.**

- La phrase est comprise par des mots-clés, la liste des produits et des clients, et un lecteur de nombres français. Aucun grand modèle de langage.
- En cas de doute sur le produit, l'application montre les 3 photos les plus proches.
- Un prix très différent du dernier connu demande une deuxième confirmation.
- Après deux échecs, l'écran passe aux boutons : photos, puis clavier à grosses touches.
- Chaque commande garde son audio, le texte compris et la décision, sur le téléphone.

**Noms locaux.** Les noms des produits et des clients sont envoyés à Deepgram comme mots-clés pour être mieux reconnus, mais un nom local peut encore échouer. Chaque produit a donc un « nom à dire » en français, ou se choisit par sa photo.

## 6. Écrans et parcours

Huit écrans suffisent, avec le micro au même endroit sur chacun.

| Écran | Contenu |
| --- | --- |
| Accueil | Gros boutons : Vendre, Produits, Crédits, Point du jour ; micro central ; rappels du jour en rouge |
| Produits | Stickers de catégories, puis cartes avec photo, prix et quantité |
| Fiche produit | Photos, prix actuel, stock, historique et courbe, boutons « changer le prix » et « ajouter du stock » |
| Vendre | Toucher les photos, choisir la quantité, voir le total, choisir payé ou crédit |
| Confirmation | Photo, quantité, montant en très grand ; vert = oui, rouge = non |
| Crédits | Clients avec photo et reste dû ; fiche avec paiements et date de rappel |
| Point du jour | Argent reçu, ventes par photo, nouveaux crédits |
| Inventaire du soir | Un produit à la fois, barre d'avancement en images |

**Parcours type, vente à crédit.** Vendre → toucher le piment → 3 → « Crédit » → toucher la cliente → choisir le jour du rappel sur un calendrier simple → confirmer.

### Formulaires, avec ou sans connexion

Chaque action a son formulaire et s'enregistre sans internet. Elle remplit avec des photos, des dessins et un clavier à gros chiffres, sans rien écrire.

| Formulaire | Champs | Comment elle remplit |
| --- | --- | --- |
| Nouveau produit | Photos, nom, catégorie, unité, prix | Appareil photo, nom dit à voix haute, stickers, clavier |
| Changer un prix | Produit, nouveau prix | Photo, clavier |
| Ajouter du stock | Produit, quantité, prix d'achat facultatif | Photo, boutons + et −, clavier |
| Vente | Produits, quantités, prix, payé ou crédit | Photos, boutons, clavier |
| Nouveau client | Nom, photo ou dessin, téléphone facultatif | Voix, appareil photo, clavier |
| Crédit | Client, produits, montant déjà payé, date de rappel | Photos, clavier, calendrier |
| Paiement | Client, crédit, montant | Photo, clavier |

**Nom écrit.** Deepgram a besoin du nom en texte pour ses mots-clés. L'application le tire de l'enregistrement dès qu'il y a du réseau ; un proche peut le corriger.

## 7. Données et architecture technique

Une seule application Flutter, une base SQLite sur le téléphone, aucun serveur. Le moteur vocal est un module séparé, pour ajouter le fon plus tard sans refaire l'application.

&#91;embedded content: De la commande à l'enregistrement\]

| Brique | Choix proposé |
| --- | --- |
| Application | Flutter, Android d'abord |
| Base locale | SQLite avec Drift |
| Voix vers texte | Deepgram [Nova-3](https://developers.deepgram.com/docs/models-languages-overview), modèle français, sur l'enregistrement terminé (pas de streaming) |
| Lecture à haute voix | flutter\_tts avec la voix française du téléphone, hors ligne |
| Photos | image\_picker et photo\_view ; images réduites avant stockage |
| Courbes, rappels | fl\_chart, flutter\_local\_notifications |

**Appel Deepgram.** `POST /v1/listen` avec `model=nova-3`, `language=fr`, `numerals=true` et un `keyterm` par nom de produit ou de client.

- Les [mots-clés](https://developers.deepgram.com/docs/keyterm) sont limités à 500 jetons par requête ; envoyer d'abord les 20 à 50 noms les plus utiles.
- Les [nombres français](https://developers.deepgram.com/changelog/2025/3/11) peuvent sortir en chiffres ; garder un lecteur de nombres en toutes lettres en secours.
- La clé API n'est jamais dans l'APK. Un petit service sur ton serveur délivre des [jetons temporaires](https://developers.deepgram.com/docs/token-based-authentication) (30 secondes par défaut), réservés à son téléphone et limités en nombre.
- Coût : environ 0,0043 $ la minute d'audio enregistré ([tarif relevé par un tiers](https://aistackguides.com/blog/deepgram-pricing-2026)). Avec 100 commandes de 5 secondes par jour, environ 1,10 $ par mois.

**Tables.** `categorie`, `produit` (nom, nom à dire, unité, seuil), `photo` (3 maximum), `prix` (produit, montant, date), `mouvement_stock`, `vente`, `ligne_vente` (quantité, prix du jour), `client`, `credit` (vente, date de rappel), `paiement`, `commande_vocale`.

**Exigences non fonctionnelles.**

- Tout se fait au toucher en mode avion ; seule la voix demande internet.
- Une commande vocale est comprise en 3 secondes au plus sur un réseau mobile correct.
- Sauvegarde en un bouton vers un fichier (base et photos), à envoyer hors du téléphone chaque semaine ; restauration testée.
- Les comptes restent sur le téléphone. L'audio des commandes et les noms envoyés en mots-clés partent chez Deepgram ; les clients enregistrés sont informés.
- Code PIN facultatif sur la partie crédits.

## 8. Réutiliser de l'open source

Partir d'un projet Flutter neuf et emprunter des morceaux : aucune base examinée ne réunit l'historique des prix, les échéances de crédit et la voix.

| Projet | Licence | Ce qu'il apporte | Ce qui manque ou bloque | Verdict |
| --- | --- | --- | --- | --- |
| [Mini-POS-Inventory-Flutter](https://github.com/cod95/Mini-POS-Inventory-Flutter) | MIT | Drift, catégories, mouvements de stock, ventes, solde client, photo produit | Historique des prix, date de rappel, voix ; interface de caisse avec écran d'activation de licence | Meilleure source de code à reprendre |
| [Inventory](https://github.com/mylife-plus/Inventory) | GPL-3.0 | Produits avec photo et catégorie, ventes, interface en français possible | Historique des prix, échéances ; toute version diffusée doit rester sous GPL | À regarder, sauf projet commercial futur |
| [OmniBiz](https://github.com/Marlon-Trujillo-Jaramillo/omnibiz) | Aucun fichier de licence | Ventes à crédit, paiements, sauvegarde chiffrée, assistant qui répond aux questions hors ligne | Code non réutilisable sans accord de l'auteur | S'en inspirer seulement |
| [SBILL](https://github.com/shinuXcode/shop-inventory-app) | Aucun fichier de licence | Facturation et stock hors ligne | Pensé pour la fiscalité indienne ; même blocage | Écarter |
| [Grocy](https://github.com/grocy/grocy) | MIT | Stock, photos, [courbe de prix](https://grocy.info/changelog) | Serveur web à héberger, pensé pour la maison | Référence pour la courbe |

**Une application existante à essayer d'abord.** La start-up béninoise Akonta propose une application [gratuite avec mode hors ligne](https://www.wearetech.africa/en/fils-uk/solutions/akonta-targets-benins-small-merchants-with-a-free-offline-management-app) : ventes, stock et crédits clients (article du 9 décembre 2026). L'article ne mentionne ni la voix, ni l'historique des prix, ni un usage sans lecture. Trente minutes d'essai diront quoi copier et ce qui justifie de construire.

## 9. Planning sur 14 jours et critères de livraison

L'application doit être utilisable au toucher dès le jour 8 ; la voix vient ensuite. Le planning suppose un développeur disponible la majeure partie de chaque journée, avec un assistant de code.

- [ ] **J1, 14 déc.** Liste des produits, unités et photos avec ma mère ; test de 30 phrases dites par elle et transcrites par Deepgram
- [ ] **J2, 15 déc.** Service de jetons Deepgram ; maquettes des 8 écrans ; schéma de la base
- [ ] **J3-J4, 16-17 déc.** Catalogue, catégories, photos, noms enregistrés
- [ ] **J5, 18 déc.** Prix datés, historique ; entrées de stock
- [ ] **J6, 19 déc.** Ventes et confirmation
- [ ] **J7-J8, 20-21 déc.** Crédits, paiements, rappels ; premier essai par ma mère au toucher
- [ ] **J9-J11, 22-24 déc.** Commandes vocales : nombres, puis vente, prix, stock, crédit ; lecture à haute voix
- [ ] **J12, 25 déc.** Point du jour, inventaire du soir, courbe, sauvegarde
- [ ] **J13, 26 déc.** Essai complet par ma mère, corrections
- [ ] **J14, 27 déc.** APK installé, données réelles saisies, première sauvegarde

**Si le retard apparaît au jour 8,** retirer dans l'ordre : courbe (garder la liste datée), zoom et gestion avancée des photos, phrases complètes (garder le mode guidé).

**Livraison acceptée si :**

1. Ma mère réussit seule, après 2 démonstrations : trouver un prix, vendre, noter un crédit, noter un paiement, faire le point.
2. Au moins 8 commandes sur 10 sont comprises du premier coup avec sa voix (seuil proposé).
3. Aucune donnée n'est écrite sans confirmation.
4. Tout marche au toucher en mode avion, et une sauvegarde a été restaurée avec succès.

## 10. Risques et questions ouvertes

Toutes les actions restent possibles au toucher : la voix ne bloque pas la livraison.

| Risque | Parade |
| --- | --- |
| Phrases mal comprises (accent, noms locaux) | Test au jour 1, mots-clés, mode guidé, boutons |
| Pas de réseau ou réseau lent | Toutes les actions au toucher ; micro grisé sans connexion |
| Clé Deepgram volée, crédits vidés | Clé sur le serveur seulement, jetons temporaires, plafond d'appels |
| Mauvais montant enregistré | Confirmation lue à haute voix, alerte d'écart de prix, annulation |
| Téléphone perdu ou cassé, crédits perdus | Sauvegarde hebdomadaire hors du téléphone |
| Elle abandonne après quelques jours | Inventaire du soir court, essais avec elle aux jours 8 et 13 |

**Questions à trancher avant le jour 2.**

- [ ] Quel téléphone Android a-t-elle, et a-t-il internet là où elle s'en sert ?
- [ ] Quels mots français utilise-t-elle pour chaque produit ?
- [ ] Les prix changent-ils à l'achat, à la vente, ou les deux ?
- [ ] Note-t-elle chaque vente dans la journée, ou tout le soir ?
- [ ] Quelqu'un l'aide-t-il à la maison pour les sauvegardes ?
