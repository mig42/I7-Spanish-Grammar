# I7-Spanish-Grammar

This repository contains the Spanish grammar for Inform 7. It targets the
Inform 10.2 beta revision pinned in [BASELINE.md](BASELINE.md)
(`10.2.0-beta+6Y13 'Krypton'`, compiler revision `1f14b4730` on the pinned
`mig42/inform` fork); compatibility with later versions has not been verified.

It's an experimental grammar to build on top of the new capabilities of Inform to translate the programming language.
It's still in a very rough state.

The main goal is to enable people whose native language is Spanish to write interactive fiction in their own mother
tonge, hopefully lowering the entry barrier to the world of IF.

The grammar is designed to stay bilingual: English-syntax extensions and packages
must remain usable once the Spanish layer is built, so Spanish writers can keep
using the existing extension ecosystem.

For the Spanish language of play, it is intended to be used with Sebastián
Argañaraz's [Spanish extension](https://github.com/sarganar/I7-Spanish). The
current written-only baseline does not require that extension.

## Baseline and tests

The current M0 baseline is written-only: it provides a Spanish language of
syntax, not yet a Spanish language of play. See [BASELINE.md](BASELINE.md) for
the pinned revisions, build/test commands, current limitations, and the
out-of-scope items.

The frozen English-syntax control is
[tests/controls/english-basic](tests/controls/english-basic/README.md). It must
keep building while Spanish grammar work proceeds.

The Spanish expected-outcome corpus is
[tests/corpus/spanish-m0](tests/corpus/spanish-m0/README.md). The baseline
runner is [tools/run-baseline.sh](tools/run-baseline.sh); run it from this
repository root with `./tools/run-baseline.sh`.

The pinned English grammar reference is
[grammar/english-10.2.preform](grammar/english-10.2.preform); it is a reference
artifact and is not loaded by Inform.

## Implementation guides

See [docs/README.md](docs/README.md) for the working model and the guides used
to implement Spanish source grammar: the production-preserving bilingual
grammar method, the Spanish LOS plan, and extension compatibility notes.

## Planning

Milestones, epics, and tasks are tracked in the repository
[milestones](https://github.com/mig42/I7-Spanish-Grammar/milestones) and
[issues](https://github.com/mig42/I7-Spanish-Grammar/issues).
