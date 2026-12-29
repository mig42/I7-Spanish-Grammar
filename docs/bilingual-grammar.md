# Building the bilingual Spanish grammar

This is the practical companion to the [Spanish LOS plan](spanish-los-plan.md).
It explains how to make one active Spanish grammar accept both Spanish and the
English used by Basic Inform, Standard Rules, and English-syntax extensions.

Compiler paths under `inform/` refer to the pinned Inform checkout described in
[BASELINE.md](../BASELINE.md).

## The trap: grammar lines are compiled semantics

`Syntax.preform` contains only grammar. The `==>` actions that give a grammar
line its meaning are compiled into C by inweb; they are stripped from the
preform file (`inform/services/words-module/Chapter 4/Loading Preform.w:60`).

Each regular nonterminal is registered together with a **compositor function**
and a helper such as:

```C
competitor_NTM = Nonterminals::find(Vocabulary::entry_for_text(U"<competitor>"));
competitor_NTM->compositor_fn = competitor_NTMC;
```

That is described in
`inform/services/words-module/Chapter 4/Nonterminals.w:41`. When a production
matches, `Preform.w` passes the production's match number into that function
(`inform/services/words-module/Chapter 4/Preform.w:211`). The function switches
on that number to set the semantic result.

For example, the compiler's grammar source says:

```Preform
<other-significant-phrase> ::=
    say ...            ==> { SAY_SIGF, - }
```

(`inform/inbuild/supervisor-module/Chapter 6/Control Structures.w:141`).

Inweb compiles a compositor which looks like this:

```C
int other_significant_phrase_NTMC(...) {
    switch(R[0]) {
        case 0: *X = SAY_SIGF; break;
        default: *X = R[0]; break;
    }
    return TRUE;
}
```

(current generated code: `inform/inform7/Tangled/inform7.c:164422`).

Production numbers are therefore part of the compiler ABI. Two consequences:

- If you append a new production such as `<other-significant-phrase> ::=
  decir ...`, it gets a new match number (1 in this example). The compositor has
  no case for it; its default returns `1`, not `SAY_SIGF`. The parser may
  recognise the sentence but the semantic meaning is wrong.
- If you insert a production before existing ones, every later English
  production number shifts, breaking English semantics.

This is why a bilingual grammar cannot be made by concatenating an English
grammar file and a Spanish grammar file, or by appending Spanish productions to
the existing list. The file loads, but the compiled meaning does not follow.

## The production-preserving method

Keep one production for each semantic case, and add Spanish words **inside**
that production. Preform supports slashed alternatives in one token:

```Preform
<other-significant-phrase> ::=
    say/decir ...
```

The loader makes this one production with a fixed-word token that has two
alternatives (`Loading Preform.w:283` and `:494`), not two productions. The
match number stays 0, and the compositor still returns `SAY_SIGF` for either
word. The same technique works for other fixed words, for example
`the/el`, `is/es`, etc., subject to the nonterminal's grammar contract.

For a Spanish form that needs more than one word where English has one, add a
grammar-only helper nonterminal and use it in the existing production:

```Preform
<instead-word> ::=
    instead |
    en su lugar |
    en cambio

<instead-keyword> ::=
    <instead-word> ... |
    ... <instead-word>
```

The parent still has the same two productions, with the same match numbers.
The helper itself has no C consumer; it only recognises words. This pattern can
accommodate multi-word Spanish keywords, but you must verify that the parent's
wildcard ranges (`GET_RW`) and the C consumer still see the shape they expect.
`en vez de` is not a standalone replacement for the trailing `instead` marker;
it belongs to the `instead of ...` construction.

For the data tables that the C code reads directly, the same principle applies
to table shape. For example, `<definite-article-table>` is consumed by
`Articles::add`
(`inform/services/linguistics-module/Chapter 2/Articles.w:158`), which expects
specific rows and columns. Keep that shape and add Spanish word alternatives in
the expected cells where the table reader permits it; do not add a row and
assume the C consumer will handle it.

The invariants for a low-risk bilingual grammar are:

1. keep every nonterminal's production count and order;
2. keep the wildcard/result shape consumed by C;
3. keep English words available in the same productions;
4. add Spanish only as word or helper-nonterminal alternatives.

If one of those changes, you are in compiler-change territory, not grammar-file
territory.

## What the language bundle can and cannot do

A language bundle can:

- edit the production words in `Syntax.preform`;
- add helper nonterminals used by existing productions;
- provide Spanish language tables with the expected shape;
- add grammar-only rules that are reached from existing nonterminals.

It cannot:

- add a semantic action to a production;
- add a C case for a new production number;
- change the compiled compositor functions;
- make the compiler distinguish Spanish and English at runtime.

The compiler's C is built from the `.w` files before the language bundle is
loaded. A language package cannot supply new C semantics.

That is why the current Spanish file works as a compatibility layer: it is an
exact copy of the English productions under `language Spanish`, so every match
number maps to the same compiled meaning. English source parses because the
English productions and their numbers are present in that copy. The separate
English Preform loaded by Inbuild is inactive once Spanish becomes the primary
language.

## What "all existing extensions" means here

English-syntax extensions are parsed by the same active grammar. If their
English productions and production numbers remain intact, their parsing and
semantics stay intact as well. The safest way to preserve that is the
production-preserving method above: never remove English productions, and do
not shift their numbers.

This is a construction argument, not an absolute guarantee:

- adding Spanish words can create new ambiguities;
- a structural Spanish rule that needs a new production requires a compiler
  change for its meaning;
- English extensions that rely on a particular parse of an ambiguous sentence
  need regression testing.

Use a representative English extension corpus with every grammar change. The
English source of Basic Inform and Standard Rules is already the largest test
corpus, but it is not a substitute for extension tests.

## When compiler changes are required

Change the compiler when Spanish needs:

- a new production or a removed production in a nonterminal;
- a different production order;
- a different wildcard/result shape than the C consumer expects;
- a new language-specific semantic action;
- different meaning for a production number.

Do that in the compiler's `.w` grammar declarations with their `==>` actions,
then regenerate the C compositors and the preform grammar so their production
numbers agree. The English productions can remain; add Spanish productions and
C cases alongside them. A compiler-level bilingual grammar can therefore serve
both languages without throwing English support away.

For language-wide structural differences, a per-source-language design may
eventually be cleaner than one hybrid grammar, but it does not avoid this C
work: the compiler still needs correct semantics for the Spanish productions.
The production-number coupling is independent of how the compiler chooses the
grammar for a source file.

## Rough effort profile

- **Production-preserving bilingual layer:** no compiler C changes are required.
  This is language-bundle work: word alternatives, helper nonterminals, and
  compatible tables. Most early progress can happen here, and most of the
  effort is language design and vocabulary, not compiler programming.
- **Structural Spanish:** compiler patches. The English grammar's semantic
  surface is broad (783 nonterminals; 112 of 568 production `.w` files contain
  grammar actions, about 2,078 action sites), but those figures are not a list
  of required changes. Only rules whose production shape or compiled meaning
  must differ are touched. The word-order and agreement hotspots are
  `services/linguistics-module` Chapters 2-4 and
  `services/inflections-module`; assertion/value/action grammar files also need
  attention when their phrase order is translated structurally.
- A typical structural change is one grammar production, its C semantic case,
  the matching language-bundle update, and tests. It is localized, but the
  production numbers must stay synchronized.
- The already-known conjugation fix is a one-line filter plus a regression
  test. The missing English natural-language value matters only when neither
  source grammar nor LOP is English; it is a separate, localized compiler fix.
  Full per-source-language switching is a larger project and is not required
  for the bilingual grammar.

This is not a compiler rewrite. The main unknown is how many Spanish constructs
cannot be expressed within the existing production shapes; that needs a
prototype rather than an estimate from file counts.

## Recommended first experiment

1. Keep the English file at a known Inform version as the reference.
2. Keep a bilingual `Syntax.preform` whose production structure matches it.
3. Change one fixed word in one production to a slashed English/Spanish
   alternative.
4. Compile an English story and a representative English extension with
   `(written in Spanish)`. They should still parse.
5. Compile a minimal Spanish example that exercises that production.
6. Diff production counts and order against the English reference. Any
   difference that was not accompanied by a compiler patch is a bug.

Repeat this for table data and multi-word helpers. Only then decide whether the
next Spanish requirement can be met by a word alternative or needs a compiler
change.

## What this means for the plan

The first useful bilingual grammar is likely to use Spanish keywords and some
Spanish word order within the existing English production structure. That can
make a meaningful subset of Spanish source work while keeping English
libraries and extensions alive.

Full idiomatic Spanish syntax, including the word order and agreement the
existing productions were not shaped for, requires compiler work. The language
bundle is not a complete language-implementation API.
