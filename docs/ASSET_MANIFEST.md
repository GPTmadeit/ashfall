# Ashfall — Asset Manifest

Every placeholder in the project gets a row here, added **in the same commit that introduces it**
(`CLAUDE.md §4.2`). A placeholder is a Godot primitive with the real material/shader applied — never
generated binary art.

This file is the shopping list handed to a modeller or used to shop CC0 packs (Kenney, Quaternius,
Poly Haven). It must be complete enough to source assets from without opening the project.

## Columns

| Column | Means |
|---|---|
| **ID** | Stable identifier used in scene names and commit messages |
| **Placeholder** | What is in the project *right now* |
| **Needs** | The real asset |
| **Tris** | Triangle budget (mid tier) |
| **Textures** | Map set and resolution |
| **Mats** | Material count — **≤ 3 per character**, hard limit |
| **Anims** | Clip count; names live in `docs/ANIMATIONS.md` |
| **Phase** | Phase that introduced the placeholder |
| **Status** | `placeholder` · `sourced` · `final` |

---

## Characters

| ID | Placeholder | Needs | Tris | Textures | Mats | Anims | Phase | Status |
|---|---|---|---|---|---|---|---|---|
| — | — | *nothing yet* | | | | | | |

## Props & environment

| ID | Placeholder | Needs | Tris | Textures | Mats | Phase | Status |
|---|---|---|---|---|---|---|---|
| — | — | *nothing yet* | | | | | |

## Textures, LUTs & VFX

| ID | Placeholder | Needs | Format | Size | Phase | Status |
|---|---|---|---|---|---|---|
| — | — | *nothing yet* | | | | |

## Audio

| ID | Placeholder | Needs | Format | Phase | Status |
|---|---|---|---|---|---|
| — | — | *nothing yet* | | | |

---

**Phase 0 introduced no placeholders** — no gameplay code, no scenes, no art. The first rows arrive
in Phase 1 (player capsule, greybox gym geometry).

## Style guidance (from the brief, §6)

Stylized low-poly with hand-painted-looking textures survives mobile far better than
semi-realistic — and it is what makes the toon shader sing. Source everything to that target;
mixing a semi-realistic pack into a stylized set costs more time to fix than it saves.
