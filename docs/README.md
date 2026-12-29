# Implementation guides

These guides cover implementation of Spanish source-language support (LOS) and
its interaction with the play language (LOP) in the pinned Inform 10.2
compiler. Project planning is tracked in GitHub:

- [Milestones](https://github.com/mig42/I7-Spanish-Grammar/milestones)
- [Issues](https://github.com/mig42/I7-Spanish-Grammar/issues)
- [Baseline manifest](../BASELINE.md)
- [Repository README](../README.md)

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
project planning are tracked in the GitHub milestones and issues rather than in
this directory. The technical phasing in the LOS plan is background rationale;
the GitHub milestones are authoritative for sequencing and status.
