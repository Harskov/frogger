# Roadmap — Frogger

The project serves four purposes — preservation, recompilation, porting and learning — and orders its milestones by what helps other people soonest. Each milestone's exit is a file or a record, not a judgment. Generated from `config/milestones.json` and the match records; never edited by hand.

| # | Milestone | Status | Exit judged on |
|---|---|---|---|
| M1 | Contributable | done | public-build.json ok=True; matched outside their unit: 0 |
| M2 | Identified | done | name pass closed: True; unlabelled game functions: 0; review pending: 0 |
| M3 | Platform boundary | current | 6/19 platform functions matched; PLATFORM.md present |
| M4 | Core | later | 16/19 core functions matched; FORMATS.md present |
| M5 | Gameplay | done | 0/0 gameplay functions matched (no function carries the label) |
| M6 | Complete | later | 23/39 game functions matched; check ok=True |
| M7 | Documented | later | docs.py check on the tree as it stands: 8 gap(s), first: ARCHITECTURE.md cites 1 workbench-only file(s) the public tree does not carry (cite the source, a symbol, a string or...; last recorded ok=False (2026-11-26T08:19:31Z) |
| M8 | Behaviour-verified | not required | last behaviour compare ok=None at never |
| M9 | Reverse-engineered | done | names without checked evidence: 0; matches since the last name pass: 0; named types with two layouts: 0 |
| M10 | Designed | later | GAME-DESIGN-DOCUMENT.md Draft; gdd.py check ok=True; coverage current |

Readability debt: 0 function(s) carry a `// !FAKE:` body and 0 carry a lint finding (see CONTRIBUTING.md); a pull request that replaces one with plain source that still matches is welcome.

Reverse-engineering debt: 0 name(s) wait for a fact a script can check (M9); [docs/NAMES.md](docs/NAMES.md) lists every name with its evidence.
