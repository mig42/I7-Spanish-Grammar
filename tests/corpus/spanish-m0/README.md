# Spanish M0 expected-outcome corpus

This corpus records the Spanish target sentences for the M0 baseline. At M0 the
Spanish `Syntax.preform` is an English copy, so **no Spanish source case is
expected to pass**. The supported list is empty by design.

Each case is an isolated Inform project:

- `Source/story.ni` contains the target Spanish sentence and an English-syntax
  header with `(written in Spanish)`;
- `uuid.txt` holds the project UID;
- `<case>.materials/Languages` is a relative symlink to the Spanish language
  bundle at `../../../../I7-materials/Languages`.

The cases keep the language of play at its English default and require no
Spanish play kit or extension.

## Manifest

The top-level `supported` list records the case IDs expected to pass and must
match the manifest cases with `expected_outcome: "pass"`. It is empty at M0.

`manifest.json` is the machine-readable expected-outcome record. Each case
records:

- a stable `id`;
- the `project` path, relative to this directory;
- `expected_outcome` (`pass` or `fail`);
- `failure_category` for failing cases;
- `target_milestone`;
- a short `note` describing what the case exercises.

At M0 every case has `expected_outcome: "fail"` and
`failure_category: "unsupported-spanish-syntax"`. A failure only counts as
expected when it is a source-level translation or grammar failure. Missing
resources, compiler crashes, and internal errors are infrastructure failures,
not acceptable expected outcomes.

## Cases

| Case | Target | What it exercises |
|---|---|---|
| `m2-copular-assertion` | M2 | `La cocina es un room.` A copular assertion with Spanish articles and word order. The kind stays the English library word `room`, following the M2 stepping-stone slice. |
| `m4-vocabulary-copular` | M4 | `La cocina es una habitación.` The fully Spanish form of the same assertion; `habitación` needs a Spanish source-vocabulary mapping for `room`. The M4 boundary decides whether that is an alias or translated library source. |
| `m5-declarations-object-creation` | M5 | `Hay una mesa en la cocina.` An existential declaration with location. |
| `m5-properties-relations` | M5 | `La manzana está sobre la mesa.` `estar` with a support relation between author-named objects. |
| `m5-rules-phrases` | M5 | `Antes de examinar al jugador: decir "Hola".` A before rule about the built-in player and a say phrase; there is no declaration preamble. |
| `m5-actions-command-grammar` | M5 | A new action declared as `Acariciar es una acción que se aplica a una cosa.` and a command grammar line `Entender "acariciar [algo]" como acariciar.` |
| `m5-text-substitutions` | M5 | A `Para decir` text substitution used by an `Al empezar` rule. |

## Updating expectations

The exact diagnostic wording is not frozen. The M0 contract is only that each
case fails as an unsupported-Spanish-syntax translation failure. Change a case
from `fail` to `pass` only when the grammar or vocabulary work for its target
milestone has landed and the case has been verified. An expected failure that
becomes a pass must be updated deliberately; the baseline runner treats an
unexpected pass as an error so the corpus cannot silently rot.

The runner checks that a failing case is a normal source-level translation
failure; it does not require the diagnostic text to match `failure_category`,
because the wording is not frozen at M0.

Target sentences and milestones are provisional until their milestone defines
the supported subset. Update them together with the manifest and this README.
