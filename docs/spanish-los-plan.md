# Spanish LOS plan

Goal: make Inform accept Spanish source text as its language of syntax (LOS).
This is the first target in making Inform multilingual. The initial target is a
compiling Spanish-syntax story, not a Spanish language of play. Play language
is a separate M6 track and is not required for the grammar work.

Nothing in this plan requires Sebastian's Spanish play kit or extension. Keep
the language of play English while developing the grammar.

The mechanics of adding Spanish without changing compiled semantics are in
[Building the bilingual grammar](bilingual-grammar.md).

The broader program scope and execution sequence are tracked in the
repository [milestones](https://github.com/mig42/I7-Spanish-Grammar/milestones)
and [issues](https://github.com/mig42/I7-Spanish-Grammar/issues).

Compiler paths under `inform/` refer to the pinned Inform checkout described in
[BASELINE.md](../BASELINE.md); `$WORKSPACE` is the workspace directory
containing `inform/`.

## The central constraint

A Spanish grammar cannot be isolated from the English source that Inform
always reads.

- The project loads English Preform and then the LOS Preform. The LOS grammar
  becomes the one active grammar.
- Preform matches only production lists for that active language. There is no
  per-nonterminal fallback to English.
- Basic Inform, Standard Rules, the mandatory English Language extension, and
  every included extension are parsed with that same active grammar.

So the practical starting point is a **production-preserving bilingual
grammar**: retain the English productions under `language Spanish` and add
Spanish surface forms inside those productions. Use slashed word alternatives
and helper nonterminals rather than appending new production lines; the compiled
C semantics are keyed by production number. Details are in
[Building the bilingual grammar](bilingual-grammar.md).

This keeps the English libraries and existing extensions compiling while
Spanish coverage grows. A Spanish-only grammar would need either translated
libraries and extensions or per-source-language compiler support; the project
keeps the grammar bilingual instead.

The current Spanish language bundle in this repository is the blank version of
this idea: the English grammar is active under `language Spanish`, and every
source word is still English.

## Scope that is easy to miss

The grammar only covers structural words and parsing rules. It does not
translate Inform's vocabulary.

`Basic Inform` and `Standard Rules` are English source text. They define the
named kinds (`room`, `thing`, `person`), relations, standard actions, rulebooks,
use options, and most of the language's nouns and verbs. The current 10.2 build
reads 11,614 words of Basic Inform and 35,434 words of Standard Rules. A Spanish
sentence such as `La cocina es una habitación.` needs both:

1. the structural grammar for articles, copulas, and assertions, and
2. a Spanish meaning for `habitación` that resolves to a kind.

Sebastian's `Spanish Language` extension translates runtime responses, command
grammar, and adaptive text. It is not a full Spanish source translation of
Basic Inform or Standard Rules, and it does not give source-level Spanish names
to the standard actions and rules.

The target is the bilingual grammar. Its scope has three levels:

- **Bilingual stepping stone:** Spanish sentence structure, but English library
  vocabulary in source. This is much smaller and useful for parser work.
- **Spanish source vocabulary:** add Spanish aliases for the library's kinds,
  actions, relations, and rule names. Basic Inform and Standard Rules remain in
  English. This is a separate, substantial workstream.
- **Full Spanish implementation:** Spanish LOS and LOP together, using the
  Spanish alias layer and the ported play pack. Libraries will not be translated.

Translated libraries are excluded: they would deny Spanish writers access to
English-syntax extensions and packages, and would be an unsustainable
translation and support burden. Do not promise a usable Spanish authoring
language on grammar work alone.

## What to inspect

### 1. Selection and loading

Start with [the working model](working-model.md). The key functions are:

- `Projects::set_languages`
  (`inform/inbuild/supervisor-module/Chapter 5/Project Services.w:457`)
- `Projects::read_source_text_for` (`Project Services.w:1115`)
- `Languages::find_for`
  (`inform/inbuild/supervisor-module/Chapter 5/Language Services.w:206`)
- `LoadPreform::load`
  (`inform/services/words-module/Chapter 4/Loading Preform.w:15`)
- the language filter in
  `inform/services/words-module/Chapter 4/Preform.w:105`

Confirmed in this checkout: loading English and then Spanish leaves Spanish as
`primary_Preform_language`, and only Spanish production lists match.

### 2. Preform itself

Read:

- `inform/services/words-module/Chapter 4/About Preform.w`
- `inform/services/words-module/Chapter 4/Loading Preform.w`
- the English grammar at
  `inform/inform7/Internal/Extensions/Graham Nelson/English Language.i7xd/Materials/Languages/English/Syntax.preform`

Also read
`inform/services/words-module/Chapter 4/Nonterminals.w` for the compiled
compositor layer and the production-number contract.

The 10.2 English file has 5,570 lines: 783 nonterminals, of which 146 are
marked `internal` and 637 have ordinary production definitions. The current
Spanish file is byte-for-byte the same apart from its `language` line.

The English file's header says it was generated by inweb. The canonical English
grammar lives in the compiler's `.w` files; the `.preform` is a generated
artefact. For Spanish there is no generated source of truth:

- treat `Syntax.preform` as a hand-maintained fork;
- do not blindly regenerate it, because that discards Spanish work;
- on each upstream Inform update, diff the new English file against the old
  one and merge changes into the Spanish fork;
- keep a record of which English version the Spanish grammar was based on.

Prefer production-preserving bilingual expansions over translating the whole
file up front. A translator does not need to rewrite all 637 rules before
testing: each Spanish word/helper form can be added and tested independently,
while the English rules keep the build alive. Do not append a new production
line unless the compiler's C semantics change with it.

### 3. Internal nonterminals and the tables they consume

An `internal` nonterminal is implemented in C. It cannot be replaced by a
Preform definition, but it often consumes language-specific tables that a
Spanish grammar must provide. Examples:

- `<article>` and its tables
  (`inform/services/linguistics-module/Chapter 2/Articles.w:158`): the table's
  row order is cases, and each row holds neuter singular/plural, masculine
  singular/plural, feminine singular/plural. The code sets number and gender
  from the column (`:179` and `:180`), and checks the row count against the
  language's number of declension cases (`:191`).
- pronoun tables, number words, and declensions
  (`services/linguistics-module/Chapter 2/Pronouns.w`,
  `services/linguistics-module/Chapter 1/Cardinals and Ordinals.w`);
- grammatical case names, noun declension, and article declension
  (`Syntax.preform`; `services/inflections-module/Chapter 3/Declensions.w`).

Read these table contracts before changing the corresponding words. A table
that parses but has the wrong shape fails later with an internal error or
mis-inflected output.

### 4. Inflection and agreement

The generic machinery is in:

- `inform/services/inflections-module/Chapter 2` (articles, adjectives,
  participles, pluralisation)
- `inform/services/inflections-module/Chapter 3` (declensions, verb
  conjugation)
- `inform/services/inflections-module/Chapter 4/English Inflections.w`
  (the English data)

Spanish needs its own preform trie/table data for articles, plurals, adjectives,
and verbs. Some is already available in the `language Spanish` block embedded
in Sebastian's extension at
`I7-Spanish/Spanish/Extensions/Sebastian Arg/Spanish Languagev2.i7x:2215`
(Spanish verb conjugation and irregular verbs). That block is not a full source
grammar; use it as source material and move/reuse what belongs to the grammar
bundle.

The existing compiler fix is in
`inform/services/inflections-module/Chapter 3/Verb Conjugation.w:530`: a
person-table loop must filter by `pl->definition_language`. Three other lookups
in the same file already filtered. Audit the rest of the module for similar
language-blind loops rather than assuming this was the only one.

### 5. Sentence parsing, not just sentence vocabulary

`<sentence>` is itself an internal nonterminal whose implementation is in
`inform/services/linguistics-module/Chapter 4/Verb Phrases.w`. It finds verbs
and noun phrases using heuristics tuned for English. Spanish introduces
problems those heuristics were not designed for, including:

- subject pronouns that are usually omitted;
- clitic object pronouns and their ordering;
- verb-subject ordering;
- adjectives normally following the noun and agreeing with it;
- two copular verbs (`ser` and `estar`) with different uses.

Expect parser work in C, not only new Preform rules. Use the syntax/linguistics
tests under `inform/services/` and small story files as a regression corpus.

### 6. Boot, copulas, and language values

These are compiler-level, not grammar-file, issues:

- The two bootstrap verbs are hard-wired as `be` and `mean`
  (`inform/inform7/assertions-module/Chapter 2/Booting Verbs.w:22`, `:129`).
  `PreformUtilities::merge`
  (`services/words-module/Chapter 4/Preform Utilities.w:18`) does not filter by
  language, so adding a Spanish `<bootstrap-verb>` can interact badly with the
  English one.
- Inform permits only one copular verb
  (`services/linguistics-module/Chapter 3/Verbs.w:59`, `:85`). Spanish has
  `ser` and `estar`, and Basic Inform's first sentences rely on the copula.
- The compiler creates natural-language values for only the primary Preform
  language and the LOP
  (`inform/inform7/assertions-module/Chapter 4/The Creator.w:1076`). With both
  the primary Preform language and the LOP non-English, the mandatory English
  Language extension loses its English value. A Spanish LOS with an English LOP
  is fine; a Spanish LOS + LOP setup needs a compiler fix here.

These issues should be tracked as compiler work, with tests, separate from
grammar translations.

### 7. The play-language pack as a source of Spanish data

`I7-Spanish` has useful Spanish material:

- adaptive text viewpoint (`Spanish Languagev2.i7x:178`);
- Spanish command grammar and actions (Volume 4);
- Spanish articles and pronouns in its kit;
- the verb-conjugation Preform block.

It is written in English syntax and targets 10.1.2. It is a reference and a
source of tables, not a drop-in Spanish LOS.

## Pitfalls

1. **Assuming English is a fallback.** Once Spanish is active, a nonterminal
   with no Spanish production fails even though it has an English definition.
   The current copy works only because it puts all English rules under
   `language Spanish`.
2. **Assuming the grammar supplies the vocabulary.** The libraries still name
   kinds, actions, and rules in English; the Spanish alias layer is separate
   work.
3. **Missing internal table contracts.** Internal nonterminals cannot be
   replaced by Preform rules; their tables must have the expected shape.
4. **Assuming Spanish is like English morphologically.** Gender, adjective
   agreement, clitic pronouns, and the ser/estar split need work in the parser
   and inflections module.
5. **Forgetting the bootstrap.** The first source sentence is parsed only after
   the two hard-wired verbs are conjugated. A Spanish grammar cannot localize
   that without compiler changes.
6. **Language-unaware loops.** The fixed `Conjugation::merge` bug is one
   instance. `PreformUtilities::merge` is another language-blind operation used
   for generated text and boot verbs. Audit all merge/table walkers.
7. **Grammar drift.** `Syntax.preform` is generated from English compiler
   source. The Spanish fork will diverge with every upstream update.
8. **Ambiguity from bilingual rules.** English and Spanish alternatives
   coexist. Production order, overlapping function words, and duplicate verb
   forms can change which parse wins. Test English source after every Spanish
   addition.
9. **Stale metadata examples.** In current code, a language bundle cannot list
   `needs`, and `translated-syntax-cue` is read but unused. Do not copy the
   guide's JSON examples unchanged.
10. **Building play kits from the wrong directory.** Inbuild invokes `inter`
    without `-internal`
    (`inform/inbuild/supervisor-module/Chapter 3/Inter Skill.w:38`). From the
    Inform workspace root, kit rebuilds fail on notation lookup. Run from
    `inform/` or pass `-internal` to `inter` directly.
11. **Expecting the play pack to make Spanish source work.** Sebastian's
    extension translates the game's runtime language, not the source language
    or its library vocabulary.
12. **Treating a new production as only a grammar change.** The `==>` actions
    are compiled into C and selected by production number. A new production has
    no compiled meaning until the compiler is extended; see
    [Building the bilingual grammar](bilingual-grammar.md).

## Technical phasing (background)

Delivery sequencing, epics, milestone gates, status, and effort estimates are
tracked in the repository
[milestones](https://github.com/mig42/I7-Spanish-Grammar/milestones) and
[issues](https://github.com/mig42/I7-Spanish-Grammar/issues). The phases below
record the technical rationale; the GitHub plan is authoritative for sequencing
and status.

### Phase 0 - Keep a compiling baseline

- Keep `(written in Spanish)` only.
- Keep the language bundle `supports: ["written"]`, no `needs`, no native cue.
- Keep the English control fixture (`tests/controls/english-basic`) compiling
  and keep the compiler regression test green.
- Keep the Spanish expected-outcome corpus and baseline runner current. Do not
  let the English smoke test be the only signal.
- Pin the English grammar revision used as the baseline.

Exit: the English control fixture builds, the Spanish expected-outcome corpus
matches its expectations, and the compiler tests pass.

### Phase 1 - Commit to the bilingual approach

- Keep the English productions in the Spanish grammar.
- Add Spanish forms inside those productions; do not append new productions
  unless the compiler C changes with them.
- Decide how to maintain the mix: a single hand-maintained bilingual
  `Syntax.preform`, or a production-aware generator. A naive concatenated
  overlay is not safe.
- Record the decision in the grammar repo so translators know which file to
  edit and which file is generated.

Exit: a documented rule for adding a Spanish form without changing production
numbering or removing its English counterpart.

### Phase 2 - First vertical slice

Pick one narrow source pattern, for example an assertion with a copula,
definite article, noun, and a kind, and make its **Spanish structural words**
parse while keeping English library vocabulary usable. Do not start with the
whole sentence grammar.

For M2 the frozen slice is `La cocina es un room.` (the M0 corpus case); do not
add more sentence families to M2.

For the first vertical slice, implement only the `ser` forms the slice requires;
`estar` is deferred unless a concrete compiler/bootstrap requirement forces it.
Any supported Spanish copula form maps to the existing `be` semantics only as a
temporary implementation simplification, not as semantic equivalence. The
copula is not assumed production-preserving; its compiler change belongs to the
[E7-T01 copula/bootstrap design](https://github.com/mig42/I7-Spanish-Grammar/issues/42).

- Add the Spanish word/helper forms and tables the slice needs; keep them
  production-preserving except for the copula change owned by E7-T01, which is
  recorded as a registry exception.
- Add or reuse the article, pronoun, and verb-conjugation tables needed by that
  pattern.
- Compile both a Spanish-structured test and an English control.
- Verify that English source and the compiler test suite still pass.

If the test needs an English kind name (`room` rather than `habitación`), keep
it and record the vocabulary debt; do not make the first grammar test depend on
a full Spanish vocabulary layer.

Exit: one Spanish sentence structure compiles using the required `ser` scope,
with the library vocabulary gap explicitly identified.

### Phase 3 - Inflections and agreement

- Port or adapt the Spanish verb-conjugation data.
- Add Spanish pluralisation, article forms, adjective agreement, and gender
  handling.
- Fix language-blind loops as they are found.
- Add a test for every table shape and for the `Conjugation::merge` case.

Exit: Spanish morphology works for the vertical slice without regressing
English.

### Phase 4 - Source vocabulary

Run this as a separate track, because it is mostly vocabulary design and alias
work rather than compiler work.

- Inventory the source-level names authors need: kinds, relations, standard
  actions, rulebooks, rule names, use options.
- Classify the vocabulary into temporary English gaps, intentionally retained
  English identifiers, and Spanish aliases required for M5; produce a
  prioritised M5 target and at least one working alias per required
  category/target (including the M4 corpus case, `habitación` -> `room`).
- Keep Basic Inform and Standard Rules in English and build the Spanish
  alias/vocabulary layer. Do not translate the libraries (see the
  [settled direction](README.md#settled-direction)). An alias layer does not
  remove the need to understand the English rule structure.
- Define how aliases are declared/loaded in a `(written in Spanish)` +
  English-LOP project and their semantic identity, collision, and precedence
  rules; test both names and keep English behavior unchanged.
- Keep English identifiers and English-syntax extensions and packages usable
  from Spanish-source games; test a representative extension.
- Keep Sebastian's runtime translations (LOP) separate from the source
  vocabulary layer; they solve different problems.

Exit: a documented, tested answer to "what words can a Spanish author write, and
what do they mean?"

### Phase 5 - Broaden source grammar

Add sentence families incrementally:

1. declarations and object creation;
2. properties and relations;
3. rules, phrases, and rulebooks;
4. actions and command grammar definitions;
5. text substitution, descriptions, and adaptive text.

Each family needs English regression tests, the representative English extension
fixtures, and a Spanish example.

M5 also needs at least one small integrated Spanish-authored acceptance story
as a versioned fixture, combining several supported features (for example rooms,
a door, an object with a property, a rule/description, and an action/response).
Choose the exact features after M3/M4. It must compile, pass semantic checks,
use the documented Spanish subset, keep English LOP, and leave English controls
and extension fixtures green. The M5 gate must require it.

### Phase 6 - Full Spanish LOP and maintenance

- Port the play-language kit and extension (M6).
- Before the port, capture the local `Contents.w` patch (removing
  `Web Syntax Version: 2`) as a committed patch in the maintained fork, or,
  only if maintaining a fork is not feasible, a documented reproducible
  procedure as a fallback; no fresh checkout depends on an undocumented local
  edit.
- Fix the compiler blockers for an LOS equal to a non-English LOP.
- Keep Basic Inform and Standard Rules in English; no translated libraries will
  be maintained. Maintain the Spanish source-vocabulary alias layer instead.
- Run the representative English extension fixtures from E1-T06, used from a
  Spanish-source, Spanish-play project, plus a named non-play English-syntax
  extension; the mandatory Spanish Language extension alone is not sufficient.
- Track each Inform release's English grammar changes and merge them.

Exit for a full Spanish implementation: a story can be written in Spanish,
played in Spanish, and uses Spanish names for the standard vocabulary. M6
requires both the Spanish language of syntax and the Spanish language of play;
English source + Spanish LOP is only an intermediate development configuration.

## Practical first steps

1. Read `Projects::set_languages` and `read_source_text_for`; confirm the active
   grammar in a build log.
2. Diff the Spanish `Syntax.preform` against the English file so the baseline is
   understood.
3. Pick one Spanish sentence pattern and list every nonterminal and table it
   reaches.
4. Add the smallest production-preserving Spanish form that changes its parse,
   while keeping the English sentence working.
5. Write down the vocabulary gap separately. Do not mix grammar and vocabulary
   work in the same change unless the change is small and testable.

This ordering keeps progress measurable: every stage should leave a compiling
project and a working English control.
