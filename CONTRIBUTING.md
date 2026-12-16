# Contributing to the Aggrega documentation

Thank you for helping. This page says how to build the site, which checks a change
to a page needs, how to write its commit, and where to ask a question or report a
problem.

## Building the site

The site is an Astro and Starlight project in [`site/`](site/README.md). Its
[Develop section](site/README.md#develop) installs the dependencies, builds the site
and previews it locally.

## Checks

A pull request runs the `examples` job of [`.github/workflows/checks.yml`](.github/workflows/checks.yml).
That job holds these checks to the pages and examples they read:

- `scripts/check-build-commands-parity.sh` and `scripts/check-fenced-block-parity.sh`,
  which hold the two readers of the command blocks to one reading;
- `scripts/check-quoted-blocks-cases.sh`, which holds the quoted-block checker to its cases;
- `scripts/gen-examples-index.sh --check`, which checks each example's header and sections,
  and the examples page;
- `node scripts/check-getting-started-commands.mjs`, which checks the Getting started page
  and the quickstart scripts.

A block that quotes a file is marked with a line reading `<!-- quotes: <path> -->` directly
above its opening fence. `scripts/check-quoted-blocks.sh` compares the block with the file;
its header gives the marker's full form, including the `[… omitted: …]` gaps.

An example in [`language-reference/examples/`](language-reference/examples/) builds its Releases
through `build-release.sh`. Its `check.sh` builds each one and checks the outcome against the
example's README. Run it with `AGGREGA_BIN` set to the `aggrega` binary you want to test.

## Writing and translation

Pages are written in English. The translated copies are produced by the translation tool
from the translation memory, so change the English page; see [`l10n/README.md`](l10n/README.md)
for how a translation is made.

## Commits

One subject line, `type(scope): summary`, in the terms of the pages you changed, for example:

```text
docs(examples): match the quoted output of the examples to their builds
docs(errors): a re-published alias chain that loops is an authoring fault with a fix
```

The types in use are `docs`, `fix`, `build`, `ci`, `feat` and `chore`. The scope names the
area of the documentation the change touches.

## Questions

Ask in [Discussions, Q&A](https://github.com/aggrega-ai/aggrega-docs/discussions/categories/q-a).

## Reporting a problem

Open an issue with the [documentation problem form](https://github.com/aggrega-ai/aggrega-docs/issues/new?template=bug_report.yml)
and give the address of the page. For a page or topic that is missing, use the
[missing page form](https://github.com/aggrega-ai/aggrega-docs/issues/new?template=feature_request.yml).

Report a vulnerability through the
[security policy](https://github.com/aggrega-ai/aggrega-docs/security/policy), not in a public issue.

## License

The documentation is released under the Apache License, Version 2.0 ([`LICENSE`](LICENSE)).
Section 5 of that license says:

> 5. Submission of Contributions. Unless You explicitly state otherwise,
>    any Contribution intentionally submitted for inclusion in the Work
>    by You to the Licensor shall be under the terms and conditions of
>    this License, without any additional terms or conditions.
>    Notwithstanding the above, nothing herein shall supersede or modify
>    the terms of any separate license agreement you may have executed
>    with Licensor regarding such Contributions.
