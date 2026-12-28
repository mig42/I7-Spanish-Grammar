# English basic control

This is the M0 control fixture for the Spanish language of syntax. Its source is
English; only the language-of-syntax selection is Spanish:

```inform7
"English basic control" by Miguel González (written in Spanish)
```

It exists to catch regressions in the bilingual grammar: if this fixture stops
building, English source compatibility has been damaged.

It deliberately does **not** use:

- `(played in Spanish)` or `(in Spanish)`;
- `SpanishLanguageKit`;
- Sebastian Arg's `Spanish Language` extension.

## Project UID

The project UID is in
[`english-basic.inform/uuid.txt`](english-basic.inform/uuid.txt). The language
bundle is reached through the relative symlink
`english-basic.materials/Languages -> ../../../../I7-materials/Languages`.

## Build

From a bootstrapped workspace containing this repository next to `inform/`:

```bash
cd /path/to/inform7-es   # the workspace root
inform/inbuild/Tangled/inbuild \
  -project I7-Spanish-Grammar/tests/controls/english-basic/english-basic.inform \
  -internal inform/inform7/Internal \
  -build
```

Expected result: the translation succeeds and
`I7-Spanish-Grammar/tests/controls/english-basic/english-basic.inform/Build/output.ulx`
is produced. Check the story file, not just the process exit code.

The fixture uses the current Spanish language bundle and keeps the language of
play at its English default.

The command builds in place: it writes ignored build products into the fixture
tree and may write `gameinfo.dbg` at the workspace root. Automated runs
(E0-T05) should build from a disposable copy or working directory rather than
polluting the source tree.

The current Spanish bundle has no `Index.txt`, so the build's debug log may
contain a non-fatal "Failed to load localisation file" diagnostic. The
translation can still succeed; the baseline runner must classify this warning
explicitly rather than treating any `Failed` string as a build failure.
