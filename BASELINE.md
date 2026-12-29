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
| `I7-Spanish-Grammar` | Verified E0 merged revision `43920b2` (E0-T01 through E0-T05 merged) | The language bundle is unchanged from `50a0b88` |
| English grammar reference | `grammar/english-10.2.preform`; SHA-256 `2caff389d72abcaadad40d1e8eb395b0f0fdf63f8aa9dc039762883f45307106` | Exact copy of the generated English grammar at `inform` commit `1f14b4730`; not loaded by Inform |

The workspace root is not a Git repository. The `Prueba.inform` project,
`Prueba.materials`, and the wider workspace design and plan notes are outside
version control. The implementation guides under
[docs/](docs/README.md) are versioned in this repository.

The E0 grammar-repository stack revisions are:

| Stage | Revision |
|---|---|
| `main` after E0-T04/T05 | `43920b2` |
| `e0-t03-english-control` | `b0a320b` |
| `e0-t01-baseline-manifest` | `742d4c5` |
| `e0-t02-english-grammar-baseline` | `6f12e21` |
| `e0-t04-spanish-corpus` | `b6b5797` |
| `e0-t05-baseline-runner` | `bc8675d` |

E0-T01 through E0-T05 were merged with merge commits; the verified merged
revision is `43920b2`. E0-T06 verified these pins at the M0 gate. If a future
stack is merged with squash or rebase, refresh this table with the resulting
`main` revision.

## English grammar baseline

The English grammar reference is:

```text
grammar/english-10.2.preform
```

The English grammar is generated during an Inform build, not tracked source.
It was copied from the generated artifact:

```text
inform/inform7/Tangled/Syntax.preform
```

produced by building `inform` at commit `1f14b4730`. The build script
`inform/scripts/inform.mkscript` copies that artifact to the English Language
extension's `Materials/Languages/English/Syntax.preform`; that extension copy is
also generated and is ignored by `inform/.gitignore`. The tracked grammar
source is the compiler's `.w` files.

The reference is outside `I7-materials`, so Inform does not load it as a
language resource. It is a reference artifact for diffs and for the
production-structure checks planned in E1. It intentionally retains the
generated file's whitespace; do not reformat it.

The current Spanish grammar is derived from this reference. Verify the
relationship with this command, run from the grammar repository root:

```bash
diff -u \
  <(sed 's/^language English$/language Spanish/' grammar/english-10.2.preform) \
  I7-materials/Languages/Spanish/Syntax.preform
```

The command must produce no differences. At this baseline the only textual
difference between the reference and the Spanish file is that language line.
Do not edit the reference to carry Spanish changes.

To compare against a future Inform release, build that revision and run from
the grammar repository root:

```bash
diff -u \
  grammar/english-10.2.preform \
  /path/to/new-inform/inform7/Tangled/Syntax.preform
```

When adopting the new reference, copy its generated grammar into
`grammar/english-10.2.preform` only if deliberately replacing the 10.2
baseline; otherwise add a version-named reference such as
`grammar/english-<version>.preform`, update the path and SHA-256 in this
manifest, and rerun the Spanish relationship diff before adapting the Spanish
grammar.

## Local environment changes

These are present in the working tree at baseline:

- `intest/inprint/inprint.mk` is modified for Linux and this workspace. It is a
  generated platform makefile, not an upstream source change.
- `I7-Spanish/Spanish/Inter/SpanishLanguageKit/Contents.w` has
  `Web Syntax Version: 2` removed. The modification is uncommitted and belongs
  to the deferred LOP port. Before M6 it must be captured as a committed patch
  in the maintained fork, or, only if maintaining a fork is not feasible,
  documented as a reproducible patching procedure; a fresh clone of
  `I7-Spanish` must not depend on this undocumented local edit.
- `I7-Spanish-Grammar` has the E0-T03 English control fixture added. It is not a
  change to the Spanish language data.

Outside these changes, no other uncommitted modifications were present in
`inform`, `inweb`, or `I7-Spanish` when this manifest was written.

## Toolchain bootstrap

The baseline was validated in the already bootstrapped workspace and again from
clean Git worktrees at the pinned revisions, bootstrapped from scratch, on
2026-12-29. The fresh checkouts were `inform` `1f14b4730`, `inweb` `43c9a871`,
`intest` `00857f4`, and `I7-Spanish-Grammar` `43920b2`. The three bootstrap
commands below succeeded, and
`tools/run-baseline.sh --workspace <fresh-workspace>` passed with the same
recorded results: compiler regression tests 7/7, English control passed, seven
expected Spanish failures, and zero unexpected results. The fresh bootstrap
regenerated the local
`intest/inprint/inprint.mk`; its content differs from the workspace copy only
in the absolute checkout paths. The `I7-Spanish` checkout is not needed for the
written-only baseline runner; its local `Contents.w` edit is deferred LOP work
and is not part of this bootstrap; the Local environment changes section records
the M6 reproducibility requirement. The full fresh-bootstrap and runner logs are
in the workspace M0 gate evidence under `docs/plan/gates/M0-gate/`.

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

The platform prerequisites are Git, Bash, Make, python3, and a C compiler. The
baseline runner uses python3 to read the JSON corpus manifest. The Inform README
recommends Clang in preference to GCC. The local `intest/inprint/inprint.mk`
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

### Baseline runner

After the toolchain is bootstrapped, the baseline is one command. From the
grammar repository root:

```bash
cd "$WORKSPACE/I7-Spanish-Grammar"
./tools/run-baseline.sh
```

From anywhere, point it at the workspace:

```bash
I7-Spanish-Grammar/tools/run-baseline.sh --workspace "$WORKSPACE"
```

The runner verifies the English grammar reference against the SHA-256 in this
manifest, runs the compiler regression suite, builds the English control, and
builds every Spanish corpus case. It copies each project into a disposable
build directory, so the versioned fixtures are not built in place. On a
successful run the default temporary directory is removed; on a failure it is
kept, and `--keep` or `--build-dir DIR` leaves logs and build products for
inspection.

The runner also rejects a manifest whose case ids are unsafe path components,
whose `supported` list disagrees with the cases expected to pass, or whose
corpus directory contains an unlisted project.

Expected and observed at M0: the compiler suite passes, the English control
passes, and all seven Spanish corpus cases fail as expected. The summary prints
counts of passed, expected-failed, and unexpected results.

Success detection does not rely on the process exit code. A translation is
treated as successful only when the console reports `Translation succeeded:`
and a non-empty `Build/output.ulx` exists; inbuild has printed `Build failed`
while exiting 0. An expected failure must be a normal source-level translation
failure: exit code 0, `Translation failed:` in the console, a source-linked
`Problem.` in `Problems.html`, no non-empty story file, and none of the infrastructure
signatures the runner rejects (missing project files or language-bundle links,
missing extensions/kits/languages, Preform language-definition errors,
localisation load failures, crashes, or Inform internal errors). The known
non-fatal missing Spanish `Index.txt` localisation warning is counted in the
summary and ignored; any other localisation load failure fails the run.

### Spanish cases

The Spanish expected-outcome corpus is
[tests/corpus/spanish-m0](tests/corpus/spanish-m0/README.md), recorded in
`tests/corpus/spanish-m0/manifest.json`. It contains seven isolated projects:
the M2 copular assertion, the M4 fully Spanish vocabulary variant, and M5 cases
for declarations/object creation, properties/relations, rules/phrases,
actions/command grammar, and text substitutions.

At M0 every case is expected to fail with `unsupported-spanish-syntax`; no
Spanish source case is expected to pass, and the manifest's `supported` list is
empty by design. Expected failures are normal source-level translation
failures, not missing resources, crashes, or internal errors. The expected
outcomes are updated only when the corresponding grammar or vocabulary work
lands.

Run the corpus through the baseline runner described above. Expected and
observed at M0: the compiler suite passes, the English control passes, and all
seven Spanish cases fail as expected.

## M0 gate verification

The M0 gate was completed on 2026-12-29 against the merged E0 stack at
`43920b2`. The decision is **GO**. The captured runner output in the workspace
gate evidence shows:

- compiler `inflections-test`: all 7 cases succeeded;
- English control: passed;
- Spanish corpus: 7 expected failures, 0 unexpected;
- known Spanish `Index.txt` warnings: 1;
- overall result: PASS, exit 0.

The same result was reproduced from the fresh checkout described under
Toolchain bootstrap. The pinned revisions and local modifications were verified
against the table above. The full gate note records the residual risks and the
M1/E1 task plan; the gate evidence is outside this repository because the
workspace root is not under version control.

## Known limitations

- The Spanish `Syntax.preform` is an exact copy of the English grammar except
  for its `language` line. It does not yet accept Spanish source.
- The language bundle supports only `written`.
- The language of play is English. `SpanishLanguageKit` and Sebastian Arg's
  `Spanish Language` extension are not needed and are not wired.
- Spanish source vocabulary for kinds, actions, relations, rules, and
  properties has no alias layer yet, so English library identifiers remain in
  use. Basic Inform and Standard Rules remain English.
- The Spanish corpus has one representative case per target family; it is not a
  comprehensive Spanish syntax suite.
- The Spanish play-language track is M6; it is not part of M0 and is not
  required for the written-only baseline.
- The current Spanish bundle has no `Index.txt`. Builds log a non-fatal
  "Failed to load localisation file" diagnostic in the debug log even when
  translation succeeds; the baseline runner explicitly counts and ignores this
  warning while treating any other localisation load failure as an
  infrastructure error.
- No CI job is configured for this baseline yet.
- The workspace root and the current `Prueba` project are not under version
  control; the implementation guides in [docs/](docs/README.md) are versioned.

## Follow-up baseline updates

E0-T04 and E0-T05 added the Spanish expected-outcome corpus, its expected
results, and the runner's success-detection method to this manifest. E0-T06
refreshed the grammar-repository stack pins, recorded the fresh-checkout
validation, and closed the M0 gate.

## Changing the baseline

Change a pin only deliberately and record the reason in this file. When
updating Inform, diff the new English grammar and adapt the Spanish grammar
deliberately; do not regenerate it and silently discard Spanish changes. When a
compiler fix becomes part of a new branch or upstream commit, update the
revision table and the expected results in the same change.
