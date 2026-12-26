# Contributing

Issues and PRs welcome. [`CODESTYLE.md`](./CODESTYLE.md) has the style, and
[`APPENDIX.md`](./APPENDIX.md) the reasons behind the design.

A PR needs these. CI checks all but the shape of a commit subject:

| What           | Shape                                                        | Example                                          |
|----------------|--------------------------------------------------------------|--------------------------------------------------|
| Branch         | `<feature, bugfix, chore or refactor>/#<issue>-<slug>`       | `chore/#12-tidy-readme`                          |
| Commit subject | `<type>(<scope>): [#<issue>] <subject>`, up to 82 characters | `fix(dialogs): [#46] iOS full-screen page route` |
| PR             | A body, 1 `sem-*` label, and no merge commits                |                                                  |

- **Commits follow [Conventional Commits](https://www.conventionalcommits.org/).** The scope is the
  area, `!` before the colon marks an API break, and `[#0]` means there's no issue.
- **Docs ride with the code.** Dartdoc, guideline links and README rows go in the last commit that
  changes `lib/`, not in one of their own.

The PR title becomes its line in the CHANGELOG, so write it for users. The label picks the section:

| Label           | Section    | When                             |
|-----------------|------------|----------------------------------|
| `sem-add`       | Added      | A new widget, field or feature   |
| `sem-change`    | Changed    | Different behaviour or signature |
| `sem-deprecate` | Deprecated | Marked for removal               |
| `sem-remove`    | Removed    | Gone                             |
| `sem-bugfix`    | Fixed      | A fix that changes no signature  |
| `sem-security`  | Security   | A security fix                   |
| `sem-skip`      | none       | Internal only: CI, docs, tests   |
