# Ma Boutique

Application Android Flutter hors ligne pour une vendeuse de condiments qui ne lit pas. Version 1 : catalogue, prix datés, stock, ventes, crédits, voix française. Spec : `PRD — Ma Boutique catalogue, stock, ventes, crédits et voix en français.md`.

## Agent skills

### Issue tracker

GitHub Issues sur `AresGn/MaBoutique`, organisées en jalons. `docs/backlog.md` et `tasks/plan.md` gardent le cadrage initial. See `docs/agents/issue-tracker.md`.

### Triage labels

Labels canoniques : `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context. See `docs/agents/domain.md`.

## Conventions de ce repo

- Répondre et commenter en français.
- Restaurer les skills avec `npx skills install -a cursor` (source : `skills-lock.json`).
- Architecture : feature-first clean architecture, code importé de [Mini-POS-Inventory-Flutter](https://github.com/cod95/Mini-POS-Inventory-Flutter), adaptée au PRD (voir `docs/adr/0001-stack-et-architecture.md`).
- Le stock, le reste dû et le prix actuel se calculent à partir des événements, jamais saisis à la main.
- Rien n’est enregistré sans écran de confirmation. Tout se fait au toucher sans internet ; la voix est un accélérateur.
