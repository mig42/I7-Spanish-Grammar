# Inform language-selection working model

This document collects the stable technical facts behind the grammar
implementation. Compiler paths refer to the pinned `inform` checkout described
in [BASELINE.md](../BASELINE.md). The project plan, milestones, and issues are
tracked in the repository
[milestones](https://github.com/mig42/I7-Spanish-Grammar/milestones) and
[issues](https://github.com/mig42/I7-Spanish-Grammar/issues).

## Work streams and dependencies

There are three tracks, and only the third is blocked by both of the others:

| Track | What it does | Needs | Does not need |
|---|---|---|---|
| **LOS** | Spanish source grammar and source vocabulary; the game interface can stay English | Bilingual grammar; compiler changes identified in the LOS plan | Sebastian's kit or extension |
| **LOP** | Spanish runtime text and command parsing; source can stay English in the intermediate LOP-only configuration | A language bundle with `played` support; the ported kit and extension | New Spanish source grammar rules |
| **Both** | Source and play both in Spanish | Both tracks, plus the compiler fix for the missing English natural-language value | — |

The current bundle supports only `written`, so Inform does not pull in
`SpanishLanguageKit` or Sebastian's extension. That is not a pause on LOS work;
it is the normal configuration for developing the grammar while keeping the
language of play English. The English-source + Spanish-LOP setup is an
intermediate development configuration; the M6 target is the "Both" track, which
waits for the LOP port and the language-value fix.

The three header forms map to those tracks:

- `(written in Spanish)`: LOS track; English LOP; no play pack.
- `(in Spanish)`: LOP track; English source (intermediate development
  configuration); needs the ported play pack.
- `(written in Spanish, played in Spanish)`: both tracks; the M6 target,
  currently blocked by the play-kit port and the natural-language-value fix.

Milestones M0-M5 cover the LOS track. M6 covers the LOP track and the combined
Spanish LOS + LOP target; it is not a dependency for M0-M5.

Source vocabulary—the Spanish names for kinds, actions, relations, rules, and
properties—is a distinct workstream from source grammar, even though the
dependency table groups the two under the LOS side. The
[E4 epic](https://github.com/mig42/I7-Spanish-Grammar/issues/13) and
[M4 milestone](https://github.com/mig42/I7-Spanish-Grammar/milestones) track it
because it is mostly language design and alias/vocabulary work. The strategy is
a Spanish alias layer over English-canonical Basic Inform and Standard Rules;
the libraries will not be translated, and English-syntax extensions and packages
must remain usable from Spanish source.

## Working model

These are the facts the implementation relies on.

### Two separate language selections

Inform distinguishes:

- **LOS** (language of syntax): the language of the source text being compiled.
- **LOP** (language of play): the language of parser commands and printed
  responses in the running story.

`(written in Spanish)` sets LOS. `(played in Spanish)` and `(in Spanish)` set
LOP. The clauses are parsed by
`inform/inbuild/supervisor-module/Chapter 5/Project Services.w:1372` and
`:1390`. `Projects::set_languages` resolves both through
`Languages::find_for` and checks the bundle's declared support at
`Project Services.w:457`; support flags are read in
`inform/inbuild/supervisor-module/Chapter 5/Language Services.w:103`.

The two selections are not tied together by `set_languages`. The guide's
statement that a non-English LOS requires the same LOP is not enforced in this
checkout.

### Language bundles are found by English name

`Languages::find_for` (`Language Services.w:206`) turns a name such as
`Spanish` into:

1. an extension search for an extension titled `Spanish Language`, and
2. if that does not yield a language bundle, a direct search for a resource of
   genre `language` named `Spanish`.

An embedded bundle must therefore live under an extension titled
`<Language> Language`, in that extension's `Materials/Languages/<Language>`.
A standalone `Materials/Languages/Spanish` also works. The current grammar uses
the standalone layout.

### One active Preform grammar at a time

- `Projects::read_source_text_for`
  (`Project Services.w:1115`) loads the English Preform first, then the LOS
  Preform if LOS is not English.
- Every `LoadPreform::load` sets the global `primary_Preform_language`
  (`inform/services/words-module/Chapter 4/Loading Preform.w:15`).
- Preform matching only tries production lists whose definition language equals
  `primary_Preform_language` (`services/words-module/Chapter 4/Preform.w:105`).
  There is no "fall back to English per nonterminal" once Spanish is active.
- Grammar lines have compiled meaning. The `==>` actions are stripped from
  `Syntax.preform` and compiled into C compositor functions keyed by production
  number. Adding productions changes those numbers; see
  [Building the bilingual grammar](bilingual-grammar.md).
- Project source, Basic Inform, Standard Rules and included extensions are all
  parsed through that one active grammar. There is no per-file or per-extension
  language switch.

Consequently, a Spanish-only grammar cannot parse the English-syntax libraries
and extensions. The current grammar works because its English productions are
retained under `language Spanish`.

### Kits and extensions are selected automatically

- For a non-English LOP, Inbuild adds a kit named
  `<Language>LanguageKit` (`Language Services.w:158`, called from
  `Project Services.w:640`). A language bundle's own `needs` field is not what
  does this.
- The kit's metadata lists the play-language extension in its `needs`. For
  Sebastian's pack the chain is:

  ```text
  language: Spanish
    kit: SpanishLanguageKit
      extension: Spanish Language by Sebastian Arg
  ```

- `BasicInformKit` always needs both `Basic Inform` and `English Language`
  (`inform/inform7/Internal/Extensions/Graham Nelson/Basic Inform.i7xd/Materials/Inter/BasicInformKit/kit_metadata.json:7`).
  The English Language extension is therefore in every build, including a build
  with a Spanish LOP or LOS.

### Natural-language values

The compiler creates values of the built-in `natural language` kind for only
two languages: the primary Preform language and the LOP
(`inform/inform7/assertions-module/Chapter 4/The Creator.w:1076`). The English
Language extension sets `The language of play is usually the English language`
(`inform/inform7/Internal/Extensions/Graham Nelson/English Language.i7xd/Source/English Language.i7x:37`). If both primary
Preform and LOP are non-English, no English value is created and that mandatory
extension fails. A Spanish LOS with an English LOP creates both values; a
Spanish LOS with a Spanish LOP creates only Spanish and needs a compiler fix.
This is a real blocker for a full Spanish written-and-played setup, separate
from the kit port.

### Boot assumptions

- Inform hard-wires two bootstrap verbs, `be` and `mean`, before it can parse
  normal source (`inform/inform7/assertions-module/Chapter 2/Booting Verbs.w:22`
  and `:129`). It conjugates them using `DefaultLanguage`.
- Inform has one global copular verb
  (`inform/services/linguistics-module/Chapter 3/Verbs.w:59`, assigned only for
  the first copular verb at `:85`). Spanish `ser`/`estar` cannot both be that
  verb without a compiler change.
- `PreformUtilities::merge`
  (`inform/services/words-module/Chapter 4/Preform Utilities.w:18`) walks every
  production list without filtering by language. It is used for generated text
  and for the bootstrap verbs.

### The guide is provisional

`inform/inbuild/Manual/A Guide to Language Bundles.w` describes intended design,
not everything the 10.2 code does. In this checkout:

- `language_metadata.json` may not contain `needs`; the loader rejects it
  (`Language Services.w:76`). Non-English LOP kits are added by naming
  convention instead.
- `translated-syntax-cue` is read into `native_cue`
  (`Language Services.w:100`), but `Languages::find_by_native_cue`
  (`:252`) has no caller. Use explicit `(written in X)`/`(played in X)` clauses.
- The guide says non-English LOS requires matching LOP; `set_languages` does not
  enforce that.
- The guide's rule that a language bundle lists a kit in its own `needs` does
  not match the current loader.
