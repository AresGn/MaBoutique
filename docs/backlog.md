# Backlog — Ma Boutique v1

Source : PRD. Priorité P1 = livraison 27 déc. 2026. P2 = retiré en premier si le planning glisse (courbe, zoom photos, phrases complètes, saisie groupée).

Les stories sont des **tranches verticales** (données + écran + confirmation). Réfs PRD entre parenthèses.

Statut tracker : les stories sont publiées en issues GitHub sur `AresGn/MaBoutique`. Ce fichier garde le cadrage initial.

---

## Epic E0 — Socle tactile (J2–J3)

Bloque tout le reste.

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E0-S1 | Import de Mini-POS nettoyé : plus de licence, barcode, PDF, rôles caisse | P1 | — |
| E0-S2 | Thème : 4–6 gros boutons, vert = OK/argent, rouge = dette/stock bas, forme en plus de la couleur | P1 | E0-S1 |
| E0-S3 | Shell : Accueil (Vendre, Produits, Crédits, Point du jour) + micro central grisé hors ligne | P1 | E0-S2 |
| E0-S4 | Schéma Drift PRD + dérivation stock / prix actuel / reste dû | P1 | E0-S1 |
| E0-S5 | Écran Confirmation : photo, quantité, montant ; vert oui / rouge non ; gros Retour | P1 | E0-S2 |
| E0-S6 | Bouton haut-parleur par écran (TTS français hors ligne) | P1 | E0-S3 |

## Epic E1 — Catalogue et photos (J3–J4) — C1 C2 C3 C5

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E1-S1 | Stickers de catégories, liste filtrée | P1 | E0-S3, E0-S4 |
| E1-S2 | Créer / modifier / archiver un produit (unité, catégorie, prix initial = 1ère ligne `prix`) | P1 | E1-S1, E0-S5 |
| E1-S3 | 1 à 3 photos (appareil ou galerie), principale, stockage réduit | P1 | E1-S2 |
| E1-S4 | Carte produit : photo, nom, catégorie, prix actuel en grand | P1 | E1-S3 |
| E1-S5 | Enregistrer le nom à la voix, le rejouer | P1 | E1-S2, E0-S6 |
| E1-S6 | Agrandir / zoom / remplacer / supprimer une photo | P2 | E1-S3 |

## Epic E2 — Prix datés (J5) — T1 T2 T3 T4

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E2-S1 | Changer le prix : nouvelle ligne datée, ancien jamais écrasé | P1 | E1-S2, E0-S5 |
| E2-S2 | Fiche produit : liste des prix, date, écart FCFA | P1 | E2-S1 |
| E2-S3 | Courbe 1 mois / 3 mois / 1 an ; hausse ≥ 10 % marquée | P2 | E2-S2 |

## Epic E3 — Quantités et inventaire (J5, J12) — Q1 Q2 Q4 Q3

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E3-S1 | Entrée de stock (+ prix d’achat facultatif) | P1 | E1-S4, E0-S5 |
| E3-S2 | Une vente diminue le stock ; une correction d’inventaire le remet au compté | P1 | E3-S1, E4-S1 |
| E3-S3 | Inventaire guidé du soir : un produit, barre d’images, confirmer, suivant | P1 | E3-S2, E0-S6 |
| E3-S4 | Alerte stock bas par produit | P2 | E3-S2 |

## Epic E4 — Ventes (J6) — V1 V2 V4

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E4-S1 | Vendre : toucher photos, quantité, prix proposé modifiable, total | P1 | E1-S4, E0-S5 |
| E4-S2 | Paiement : payé, à crédit, ou payé en partie | P1 | E4-S1, E5-S1 |
| E4-S3 | Saisie groupée du soir ; point marqué partiel | P2 | E4-S1, E7-S1 |

## Epic E5 — Crédits (J7–J8) — D1 à D5, D6

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E5-S1 | Fiche client : nom voix, photo ou dessin, téléphone facultatif | P1 | E0-S5, E0-S6 |
| E5-S2 | Crédit : produits, quantités, dû / payé / reste, date, rappel | P1 | E4-S2, E5-S1 |
| E5-S3 | Paiement partiel ou total, daté, reste recalculé | P1 | E5-S2 |
| E5-S4 | Jour du rappel : notif + carte rouge accueil + bouton d’appel | P1 | E5-S2, E0-S3 |
| E5-S5 | Total dû, trié par retard | P1 | E5-S3 |
| E5-S6 | PIN facultatif sur la partie crédits | P1 | E5-S1 |
| E5-S7 | Note vocale sur un crédit | P2 | E5-S2 |

## Epic E6 — Voix française (J9–J11)

Hors ligne : micro grisé, boutons seuls. Pas de LLM.

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E6-S1 | Enregistrement terminé + appel Deepgram (jeton temporaire, keyterms) | P1 | E0-S3 |
| E6-S2 | Lecteur de nombres FR + matching produits / clients | P1 | E6-S1, E1-S5 |
| E6-S3 | Mode guidé (une question à la fois) par défaut | P1 | E6-S2 |
| E6-S4 | Commandes P1 : vendre, stock, prix, crédit, paiement, point, annule | P1 | E6-S3, E4-S2, E5-S3, E7-S1 |
| E6-S5 | 2 échecs → boutons ; doute produit → 3 photos ; écart de prix → 2e confirmation | P1 | E6-S4 |
| E6-S6 | Journal local : audio + texte + décision | P1 | E6-S1 |
| E6-S7 | Phrase complète en raccourci | P2 | E6-S4 |

## Epic E7 — Point du jour et sauvegarde (J12) — V3

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E7-S1 | Point du jour : vendu, reçu, crédits ; lu à haute voix | P1 | E4-S2, E0-S6 |
| E7-S2 | Sauvegarde un fichier (base + photos) + restauration testée | P1 | E0-S4 |

## Epic E8 — Essais terrain (J1, J8, J13–J14)

Travail humain, pas agent seul.

| ID | Story | P | Bloquée par |
| --- | --- | --- | --- |
| E8-S1 | Liste produits / unités / photos avec elle ; 30 phrases Deepgram (J1) | P1 | — |
| E8-S2 | Premier essai toucher (J8) | P1 | E5-S5 |
| E8-S3 | Essai complet, APK, données réelles, 1re sauvegarde (J13–J14) | P1 | E7-S2, E6-S5 |

---

## Ordre de construction (frontier)

1. E8-S1 (humain, demain) en parallèle de E0-S1 (import de Mini-POS)
2. E0-S1 → E0-S4 → E0-S2 → E0-S3 → E0-S5 → E0-S6
3. E1-S1 … E1-S5  →  E2-S1, E3-S1  →  E4-S1  →  E5-*  →  E7-S1, E3-S3  →  E6-*  →  E7-S2
4. P2 seulement si J8 est vert
