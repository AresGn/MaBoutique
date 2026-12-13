# Implementation Plan: Ma Boutique v1

Source spec: `PRD — Ma Boutique catalogue, stock, ventes, crédits et voix en français.md`

## Overview

Livrer en 14 jours (14–27 déc. 2026) une app Android hors ligne, utilisable sans lire, au toucher d’abord. Le code part d’un **fork Mini-POS** (architecture feature-first, Cubit, Drift, go_router). On retire la caisse classique et on ajoute photos-first, historique de prix, crédits avec rappel, confirmation, TTS, puis voix Deepgram.

## Architecture Decisions

Voir `docs/adr/0001-stack-et-architecture.md`.

- Fork Mini-POS, pas un projet Flutter vide dans ce dossier.
- Event-sourcing léger : prix, stock, reste dû dérivés des événements.
- Module voix isolé (fon plus tard).
- Clé Deepgram hors APK.
- Tracker GitHub dès que le remote du fork existe ; backlog local jusque-là (`docs/backlog.md`).

## Task List

Index : `docs/backlog.md`. Pas de `tasks/todo.md` dupliqué.

### Phase 1: Foundation (J2–J3)

- [ ] E0-S1 Fork Mini-POS nettoyé
- [ ] E0-S4 Schéma Drift PRD
- [ ] E0-S2 Thème tactile
- [ ] E0-S3 Shell accueil
- [ ] E0-S5 Confirmation
- [ ] E0-S6 TTS

### Checkpoint: Foundation

- [ ] `flutter test` et `flutter build apk` passent sur le fork
- [ ] Accueil : 4 gros boutons, micro visible, rien d’écrit d’obligatoire
- [ ] Review humaine avant le catalogue

### Phase 2: Core tactile (J3–J8)

- [ ] E1 Catalogue photos
- [ ] E2 Prix datés (sans courbe)
- [ ] E3 Entrées de stock
- [ ] E4 Ventes + confirmation
- [ ] E5 Crédits, paiements, rappels
- [ ] E8-S2 Essai toucher avec elle

### Checkpoint: Core Features (jour 8)

- [ ] Elle trouve un prix, vend, note un crédit, note un paiement
- [ ] Mode avion : tout marche au toucher
- [ ] Si retard : retirer courbe, zoom photos, phrases complètes

### Phase 3: Voix, point, sauvegarde (J9–J14)

- [ ] E6 Commandes vocales guidées
- [ ] E7-S1 Point du jour
- [ ] E3-S3 Inventaire du soir
- [ ] E7-S2 Backup / restore
- [ ] E8-S3 APK + données réelles

### Checkpoint: Complete

- [ ] 8/10 commandes comprises (seuil PRD)
- [ ] Rien d’écrit sans confirmation
- [ ] Restauration testée

## Risks and Mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Fork Mini-POS trop chargé (licence, barcode) | Med | Nettoyer E0-S1 avant toute feature |
| Accents / noms locaux mal transcrits | High | Test J1, keyterms, mode guidé, boutons |
| Remote GitHub pas prêt | Low | Backlog local 2 h, issues après le fork |
| Stock Mini-POS mutable vs événements PRD | High | ADR 0001, tests de dérivation dès E0-S4 |

## Open Questions (PRD §10, à trancher avant J2)

- Quel téléphone Android, et a-t-il internet là où elle s’en sert ?
- Quels mots français pour chaque produit ?
- Les prix changent-ils à l’achat, à la vente, ou les deux ?
- Note-t-elle chaque vente dans la journée, ou tout le soir ?
- Quelqu’un l’aide-t-il pour les sauvegardes ?

## Next skill after this plan

Dès le fork : invoquer **`to-tickets`** pour publier E0 sur GitHub, puis **`implement`** / **`incremental-implementation`** sur E0-S1.
