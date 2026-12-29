# Do Spanish source or play languages block other extensions?

Compiler paths under `inform/` refer to the pinned Inform checkout described in
[BASELINE.md](../BASELINE.md).

Short answer:

- **Spanish language of play (LOP), English source syntax:** no. English-syntax
  extensions still parse and load normally. This is a normal upstream Inform
  setup and an intermediate development configuration for this project; the M6
  target also requires Spanish source.
- **Spanish language of syntax (LOS), current English-copy grammar:** no.
  The Spanish grammar still accepts English, so English-syntax libraries and
  extensions work.
- **Spanish LOS, Spanish-only grammar:** yes. There is one active Preform
  grammar for all source, and it would reject English-syntax Basic Inform,
  Standard Rules, the mandatory English Language extension, and every
  English-syntax extension.

The deciding factor is the language of syntax, not the language of play.

## Why

### There is no per-extension source language

Extension metadata has no "language of syntax" field. Inbuild currently says:

> At present all extensions are assumed to have English as the language of
> syntax.

That comment is in
`inform/inbuild/supervisor-module/Chapter 5/Extension Services.w:862`; the
function loads the English Preform at `:866`.

But "assumed English" does not mean each extension gets its own English parse.
The compiler has one active grammar:

- the project loads English Preform, then its LOS Preform
  (`inform/inbuild/supervisor-module/Chapter 5/Project Services.w:1115`);
- the last load sets `primary_Preform_language`
  (`inform/services/words-module/Chapter 4/Loading Preform.w:15`);
- matching only considers production lists for that language
  (`inform/services/words-module/Chapter 4/Preform.w:105`).

Project text, the implicit libraries, and included extension text are all read
through that grammar. There is no point at which reading a new extension
switches the grammar to that extension's source language, because no such
language is recorded.

### The English core is always present

`BasicInformKit` requires both `Basic Inform` and `English Language`
(`inform/inform7/Internal/Extensions/Graham Nelson/Basic Inform.i7xd/Materials/Inter/BasicInformKit/kit_metadata.json:7`).
Even a project with Spanish LOS and/or Spanish LOP reads those English-syntax
files. They are not optional extensions that can be excluded.

That gives two hard constraints:

1. A Spanish LOS grammar must accept the English syntax used by Basic Inform
   and Standard Rules. Those libraries must remain in English.
2. The mandatory English Language extension must run even in a Spanish build.
   Its default `The language of play is usually the English language`
   (`inform/inform7/Internal/Extensions/Graham Nelson/English Language.i7xd/Source/English Language.i7x:37`) requires an English
   natural-language value. That value is not created when neither the primary
   Preform language nor the LOP is English
   (`inform/inform7/assertions-module/Chapter 4/The Creator.w:1076`). A
   Spanish LOS with an English LOP is therefore still usable; Spanish LOS with
   Spanish LOP is not.

### The play-language extension is not a special case

Sebastian's `Spanish Language` extension is written in English source syntax.
It is the extension the Spanish LOP requires, and it is automatically pulled in
through the kit:

```text
Spanish LOP -> SpanishLanguageKit -> Spanish Language by Sebastian Arg
```

It is not parsed "in Spanish". It is parsed with the project's active grammar.
With the current English-copy Spanish grammar, it parses as English source. A
Spanish-only grammar would reject it; the grammar must remain bilingual.
Compatibility with 10.2 is a separate issue.

## Scenario table

| LOS | LOP | Active grammar | English-syntax extension parses? |
|---|---|---|---|
| English | Spanish | English | Yes. This is an intermediate development configuration for this project; the M6 target also requires Spanish source. |
| Spanish | English | Spanish (currently an English copy) | Yes, **because the copy still accepts English**. |
| Spanish | English | Spanish-only | Fails. Basic Inform and Standard Rules fail first. |
| Spanish | Spanish | Spanish-only | Fails for the same reason; additionally, the English Language extension's language value is missing. |
| Spanish | Spanish | Bilingual Spanish + English | English-syntax files can parse, but the natural-language value problem remains. |

The last row is why a bilingual grammar alone is not enough for a full Spanish
written-and-played build.

## What "extensions written in other languages" means

There are three different cases:

1. **An English-syntax extension loaded by an English-LOS project.** Normal.
   The play language can be Spanish without changing this.
2. **A Spanish-syntax extension loaded by an English-LOS project.** It fails,
   because the active grammar is English. There is no way to tag the extension
   as Spanish.
3. **A Spanish-syntax extension loaded by a Spanish-LOS project.** It works if
   the Spanish grammar covers its syntax and it is otherwise compatible with
   Inform 10.2.

Inform does not track an extension's source language, so there is no automatic
switch for any of these. The extension title and metadata do not encode it.

## What would change the answer

To load extensions from different source languages in the same project, one of
these is needed:

1. **A grammar that accepts every required source language.** This is the
   pragmatic option: start with Spanish plus the English already used by the
   libraries and extensions. It does not require compiler architecture changes,
   but the grammar is larger, ambiguity has to be tested, and production
   numbering must stay compatible with the compiled semantics; see
   [Building the bilingual grammar](bilingual-grammar.md).
2. **Per-extension source-language support in the toolchain.** Add a language
   field to extension metadata, then switch Preform language around the reading
   of each extension. This is a compiler/inbuild project, and each language's
   productions still need correct compiled semantics. The current source
   loading is built around one global grammar, so it is not a small change.
3. **Translate the whole corpus.** Translate Basic Inform, Standard Rules,
   Sebastian's extension, and any other extension into Spanish, then use a
   Spanish-only grammar. The project does not pursue this option: it would stop
   Spanish writers from using existing English-syntax extensions and packages,
   and would be an ongoing translation and support burden.

The project's direction is option 1: the bilingual grammar, which is still being
built.

## Practical position

- From a language standpoint, if you write source in English and play in
  Spanish, existing English-syntax extensions are fine (subject to their own
  10.2 compatibility). The only automatic additions are the Spanish play kit
  and its extension, which are supposed to be there.
- If you write source in Spanish, use the bilingual Spanish grammar and keep
  English available for libraries and extensions. That is the settled
  direction of this grammar repository, so Spanish writers can keep using
  English-syntax extensions and packages; the Spanish layer is not built yet.
- Do not switch to a Spanish-only grammar. It would reject English-syntax
  Basic Inform, Standard Rules, and extensions; the bilingual grammar is the
  supported direction.
- M6 requires Spanish for both LOS and LOP. The full build is currently blocked
  by the missing English natural-language value and the play-kit port; both are
  M6 work ([E7-T02](https://github.com/mig42/I7-Spanish-Grammar/issues/43) and
  [E8](https://github.com/mig42/I7-Spanish-Grammar/issues/17)).

For this repository, that means:

- `(written in Spanish)` + English LOP: valid current smoke setup; no Spanish
  kit or extension is pulled in.
- `(in Spanish)` + English LOS: the realistic route for porting Sebastian's
  play pack now.
- `(written in Spanish, played in Spanish)`: the M6 target; currently blocked
  until the compiler natural-language-value issue and the M6 play-kit port are
  resolved; see
  [the working model](working-model.md) and the
  [M6 milestone](https://github.com/mig42/I7-Spanish-Grammar/milestones).

The guide says a non-English LOS should use the same LOP. The current code does
not enforce that. The `(written in Spanish)` + English-LOP setup therefore
builds, but treat it as a development configuration until the combination has
more test coverage.
