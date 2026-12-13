# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root, or
- **`GLOSSARY-MAP.md`** at the repo root if it exists: it points at one `GLOSSARY.md` per context. Read each one relevant to the topic.
- **`docs/adr/`**: read ADRs that touch the area you're about to work in. In multi-context repos, also check `src/<context>/docs/adr/` for context-scoped decisions.
- **Le PRD** à la racine : source de vérité produit pour la version 1.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture`) creates them lazily when terms or decisions actually get resolved.

## File structure

Single-context repo:

```
/
├── GLOSSARY.md
├── docs/adr/
└── lib/
```

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly avoids.

Vocabulaire déjà fixé par le PRD, à reprendre tel quel :

- **produit**, **catégorie**, **unité** (tas, mesure, sachet, kilo)
- **nom à dire** (français, pour Deepgram)
- **prix** (entier FCFA, historique daté, jamais écrasé)
- **mouvement de stock** (entrée, vente, correction d’inventaire)
- **vente**, **ligne de vente**
- **client**, **crédit** (créance), **paiement**, **date de rappel**
- **point du jour**, **inventaire du soir**
- **commande vocale** (audio + texte compris + décision)

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding.
