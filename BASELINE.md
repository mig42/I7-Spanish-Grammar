# Baseline manifest

This is the M0 baseline manifest for the Spanish grammar. It records the
revisions, build/test commands, environment state, and known limitations that
exist before Spanish grammar work starts.

At this baseline the language bundle supports **written** (language of syntax)
only. The grammar is an English copy relabelled `language Spanish`; Spanish
source syntax is not supported yet. The language of play remains English and
Sebastian Arg's Spanish play kit/extension is not wired.

This manifest is part of the M0 baseline. No Spanish syntax, Spanish source
vocabulary, or new compiler semantics are included in M0; those are later
epics. The existing conjugation-filter fix and regression test are retained
from earlier work.

## Pinned revisions

| Component | Revision | Notes |
|---|---|---|
| `inform` fork | `mig42/inform`, branch `fix-conjugation-language-filter`, commit `1f14b4730` | Based on upstream `ganelson/inform` master at `5c7ba42b7`; contains the language-filter fix and `verbs2` regression test |
| Inform version | `10.2.0-beta+6Y13 'Krypton'` (24 June 2026) | Version string in the compiler checkout |
| `inweb` | Commit `43c9a871` | Detached checkout |
| `intest` | Branch `master`, commit `00857f4` | Has a local platform modification, described below |
| `I7-Spanish` | Branch `r10.1`, commit `927cd46` | Has one local uncommitted modification, described below; no 10.2 branch or release upstream |
| `I7-Spanish-Grammar` | Base `main` at `50a0b88`; E0-T03 fixture `b0a320b` on `e0-t03-english-control`; this manifest on `e0-t01-baseline-manifest` | The language bundle is unchanged from `50a0b88` |

The workspace root is not a Git repository. The `Prueba.inform` project,
`Prueba.materials`, and the workspace `docs/` are outside version control.

## Local environment changes

These are present in the working tree at baseline:

- `intest/inprint/inprint.mk` is modified for Linux and this workspace. It is a
  generated platform makefile, not an upstream source change.
- `I7-Spanish/Spanish/Inter/SpanishLanguageKit/Contents.w` has
  `Web Syntax Version: 2` removed. The modification is uncommitted and belongs
  to the deferred LOP port. A fresh clone of `I7-Spanish` will not contain this
  edit; reapply it before attempting play-kit work.
- `I7-Spanish-Grammar` has the E0-T03 English control fixture added. It is not a
  change to the Spanish language data.

Outside these changes, no other uncommitted modifications were present in
`inform`, `inweb`, or `I7-Spanish` when this manifest was written.

## Toolchain bootstrap

The current baseline was validated in an already bootstrapped workspace with
built Inform tools. A from-scratch toolchain rebuild remains a useful
verification for the M0 gate.

The upstream build path is:

1. Build Inweb at `43c9a871` using its own instructions. On Linux from the
   workspace root, the upstream first-build command is
   `bash inweb/scripts/first.sh linux`. See
   <https://github.com/ganelson/inweb>.
2. Build Intest at `00857f4` using its own instructions. From the workspace
   root, upstream's first-build command is `bash intest/scripts/first.sh`. See
   <https://github.com/ganelson/intest>.
3. Build Inform from the `fix-conjugation-language-filter` branch with
   `bash scripts/first.sh` from inside `inform/`. See
   <https://github.com/ganelson/inform> and the checkout's `README.md`.

The platform prerequisites are Git, Bash, Make, and a C compiler. The Inform
README recommends Clang in preference to GCC. The local `intest/inprint/inprint.mk`
records this workspace's Linux/Clang settings.

## Baseline commands and observed results

Run these from the workspace root unless noted. `$WORKSPACE` denotes the
`inform7-es` checkout containing `inform/` and `I7-Spanish-Grammar/`.

### Compiler regression tests

```bash
cd "$WORKSPACE/inform"
make -f services/inflections-test/inflections-test.mk test
```

Expected and observed: **all 7 tests succeeded**. This is the baseline for the
compiler fix that filters person-table lookup by the language being conjugated.

### English control

```bash
cd "$WORKSPACE"
inform/inbuild/Tangled/inbuild \
  -project I7-Spanish-Grammar/tests/controls/english-basic/english-basic.inform \
  -internal inform/inform7/Internal \
  -build
```

Expected and observed: the translation succeeds and produces
`I7-Spanish-Grammar/tests/controls/english-basic/english-basic.inform/Build/output.ulx`.

Do not trust the process exit code alone; inbuild can report a failed build and
still exit 0. The control README records this command and the expected story
file:
[tests/controls/english-basic/README.md](tests/controls/english-basic/README.md).

### Build graph

```bash
cd "$WORKSPACE"
inform/inbuild/Tangled/inbuild \
  -project I7-Spanish-Grammar/tests/controls/english-basic/english-basic.inform \
  -internal inform/inform7/Internal \
  -build-needs
```

Expected and observed: the graph contains the English kits and English
Language, plus `language: Spanish`; it contains no `SpanishLanguageKit` and no
Spanish extension. This confirms that the baseline is written-only.

### Spanish cases

The Spanish expected-outcome corpus is planned in E0-T04 and is not part of
this commit. At M0, every Spanish source case is expected to fail because the
current grammar is still English; no Spanish source case is expected to pass.
The English control is the only expected-success control in the baseline.

## Known limitations

- The Spanish `Syntax.preform` is an exact copy of the English grammar except
  for its `language` line. It does not yet accept Spanish source.
- The language bundle supports only `written`.
- The language of play is English. `SpanishLanguageKit` and Sebastian Arg's
  `Spanish Language` extension are not needed and are not wired.
- Spanish source vocabulary for kinds, actions, relations, rules, and
  properties is not translated; English library identifiers remain in use.
- The Spanish expected-outcome corpus and the baseline runner are not yet
  implemented (E0-T04 and E0-T05).
- The Spanish play-language track is M6; it is not part of M0 and is not
  required for the written-only baseline.
- The current Spanish bundle has no `Index.txt`. Builds log a non-fatal
  "Failed to load localisation file" diagnostic in the debug log even when
  translation succeeds; the baseline runner must classify this warning
  explicitly.
- No CI job is configured for this baseline yet.
- The English Preform reference is not pinned in this commit; E0-T02 adds it.
- The workspace root, the current `Prueba` project, and the design docs are not
  under version control.

## Follow-up baseline updates

E0-T04 and E0-T05 add the Spanish expected-outcome corpus command, its expected
results, and the runner's success-detection method to this manifest. Those are
follow-up updates after E0-T01, not prerequisites for accepting this manifest.

## Changing the baseline

Change a pin only deliberately and record the reason in this file. When
updating Inform, diff the new English grammar and adapt the Spanish grammar
deliberately; do not regenerate it and silently discard Spanish changes. When a
compiler fix becomes part of a new branch or upstream commit, update the
revision table and the expected results in the same change.
