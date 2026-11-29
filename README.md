**Note: These instructions are for Exercism admins only. Maintainers should ask an admin to create a new grammar repo for them. Please create a new topic on the [forum](https://forum.exercism.org).**

---

# Exercism CodeMirror Grammar Template

This repository is a [template repository](https://help.github.com/en/github/creating-cloning-and-archiving-repositories/creating-a-template-repository) for creating a [CodeMirror grammar][grammar] for [Exercism][exercism] tracks.

To create a new CodeMirror grammar, use the `bin/bootstrap.sh` script:

```shell
LANGUAGE="<LANGUAGE NAME>" SLUG="<LANGUAGE_SLUG>" bin/bootstrap.sh
```

For example:

```shell
LANGUAGE="Common Lisp" SLUG="common-lisp" bin/bootstrap.sh
```

The code names the language with a camelCase version of the slug, so `common-lisp` becomes `commonLisp()`.
If the slug starts with a digit, also set `IDENTIFIER` to a valid name, for example `IDENTIFIER="eighth"` for `8th`.

The script:

1. Creates the `exercism/codemirror-lang-<slug>` repository, with the track's name and slug in place of the placeholders.
1. Gives the `maintainers-admin`, `guardians` and track teams access.
1. Adds a ruleset that protects the default branch.
1. Turns off merge commits and rebase merges.

The new repo has a `Test` workflow that runs on every push to `main` and on every pull request.
It also has a `Publish` workflow that publishes the package to npm when a `v*` tag is pushed.
The `Publish` workflow needs an `NPM_TOKEN` secret that can publish to the `@exercism` scope.
The package starts at version 1.0.0.

## Deployment

After the grammar has been published to npm, follow the
[enable language instructions](https://exercism.org/docs/building/tracks/new/syntax-highlighting/dynamic#h-enable-language).

[grammar]: https://codemirror.net/examples/lang-package/
[exercism]: https://exercism.org
