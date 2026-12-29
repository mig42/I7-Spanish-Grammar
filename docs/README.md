# Implementation guides

These guides cover implementation of Spanish source-language support (LOS) and
its interaction with the play language (LOP) in the pinned Inform 10.2
compiler. Project planning is tracked in GitHub:

- [Milestones](https://github.com/mig42/I7-Spanish-Grammar/milestones)
- [Issues](https://github.com/mig42/I7-Spanish-Grammar/issues)
- [Baseline manifest](../BASELINE.md)
- [Repository README](../README.md)

## Settled direction

- The Spanish grammar is designed to stay bilingual: Basic Inform, Standard
  Rules, and English-syntax extensions and packages must remain usable once the
  Spanish layer is built. The current Spanish grammar is still an English copy.
- Source vocabulary will be a Spanish alias layer over English-canonical
  libraries; Basic Inform and Standard Rules will not be translated, so English
  extensions and packages will remain usable.
- The M6 target is Spanish for both the language of syntax and the language of
  play; English source + Spanish play is only an intermediate development
  configuration.

Tracking: [E4 source vocabulary](https://github.com/mig42/I7-Spanish-Grammar/issues/13)
and [M4](https://github.com/mig42/I7-Spanish-Grammar/milestone/5);
[E8 play-language integration](https://github.com/mig42/I7-Spanish-Grammar/issues/17),
[E8-T01](https://github.com/mig42/I7-Spanish-Grammar/issues/44), and
[M6](https://github.com/mig42/I7-Spanish-Grammar/milestone/7). The compiler
natural-language-value fix is [E7-T02](https://github.com/mig42/I7-Spanish-Grammar/issues/43).

## Guides

- [Working model](working-model.md) - language selection (LOS/LOP), Preform
  loading, language bundles, kits and extensions, natural-language values, and
  boot assumptions.
- [Building the bilingual grammar](bilingual-grammar.md) - production numbering,
  compiled semantics, and the safe way to add Spanish while keeping English.
- [Spanish LOS plan](spanish-los-plan.md) - constraints, what to inspect,
  pitfalls, and the technical phasing.
- [Cross-language extensions](cross-language-extensions.md) - whether Spanish
  source or play language prevents loading extensions in other languages.

## Scope

These are the implementation-focused guides. The play-language track (M6) and
project planning are tracked in the GitHub milestones and issues; this directory
records the implementation facts and the settled direction. The technical
phasing in the LOS plan is background rationale; the GitHub milestones are
authoritative for sequencing and status.
