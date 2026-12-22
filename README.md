# tiller-policy-preview

This tool shows if a change to a [Tiller](https://github.com/MavenRain/tiller-lang) policy keeps all the checks that depend on it. It does not change your policy or your store.

It adds the base files to a scratch store, then runs the Tiller command `affected` on the change. The host code is written in [errand-lang](https://github.com/MavenRain/errand-lang).

## Command

```
tiller-policy-preview BASE.tl [MORE.tl ...] CHANGE.tl
```

Give the base files in the order in which Tiller must load them. The last file is the change.

The tool prints one JSON line with the schema `tiller-policy-preview-v1`. The fields are `accepted`, `code`, `definition` and `counts`.
If Tiller accepts the change, `code` and `definition` are `null`. If Tiller refuses it, they give the diagnostic code and the definition that failed, and `counts` is `null`.

| Exit code | Meaning |
|---|---|
| 0 | Tiller accepted the change |
| 1 | Tiller refused the change |
| 3 | The tool failed, or a file is missing, or a base did not load |

A change that does not parse gives 1.

## Include the recorded outcomes

The preview knows only the files that you give it. In `examples`, the change `allow-gap.tl` lets a review with a gap pass as complete:

```
tiller-policy-preview examples/review.tl examples/observed.tl examples/allow-gap.tl
```

Tiller refuses this with `PATH_BOUNDARY` at `check_explicitGap`, because `observed.tl` records that a gap is not complete.

```
tiller-policy-preview examples/review.tl examples/allow-gap.tl
```

Tiller accepts this, because no base file records the outcome. Thus, always include your recorded outcomes in the base files.

## Install

You must have the errand-lang and tiller-lang compilers. Run this from the repository directory:

```
langc run install.lang install
```

Here `langc` is the errand-lang compiler.

| Variable | Default |
|---|---|
| `PREFIX` | `~/.local` |
| `ERRAND` | `~/Documents/errand-lang/build/langc` |
| `TILLER` | `~/Documents/tiller-lang/build/langc` |

## Test

```
langc check laws.lang
langc run test.lang test
```

## Limits

- An accepted change agrees with the recorded checks. This does not show that the change is a good policy.
- If the tool fails, it can leave a scratch directory in `TMPDIR`.
- It was tested only on macOS, with Tiller 0.13.0-s13.

## License

MIT or Apache-2.0, at your option.
