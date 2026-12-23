---
name: create-pr
description: Create GitHub pull requests for the current repository (or a project created from rust-template) with branch and title conventions, a filled pull request template, validation, CI watch, and squash merge. Use when asked to open, create, or land a pull request.
---

# Create a Pull Request

Use this skill when finished work needs to land in the repository. The template ships for `XodiumSoftware/rust-template`, but its files are copied into new projects, so resolve the repository first and treat the workflow file, template and task runner as things to verify rather than assume.

Only run this workflow when the user has asked for a pull request: that request covers the commit, the push, and the merge it needs.

## Resolve the repository

Resolve the current repository once and use it for every command:

```bash
gh repo view --json nameWithOwner,defaultBranchRef,owner \
  --jq '{repo: .nameWithOwner, base: .defaultBranchRef.name, owner: .owner.login}'
```

Pass the resulting `owner/repo` to `gh --repo` and the default branch to `--base`. Never assume the template repository's slug or that the default branch is `main`.

## Access

- Verify authentication with `gh auth status`. Creating a PR needs the `repo` scope, which `gh auth login` grants by default.
- In Git Bash on Windows, omit the leading slash in `gh api` endpoints (`gh api repos/...`, not `/repos/...`), or the path is rewritten as a filesystem path.

## Branch and title

- Never open a pull request from the default branch. Branch from the current default branch:

  ```bash
  git fetch origin
  git switch -c <type>/<slug> origin/<default-branch>
  ```

- Name the branch `<type>/<kebab-slug>` with the type matching the change: `feat`, `fix`, `refactor`, `chore`, `docs`, `test`, `ci`, or `deps`. Lowercase words joined by hyphens; no spaces.
- The PR title must be a conventional commit: `<type>(<scope>): <description>`, using one of the types the check allows. A `deps` branch is titled `chore(deps): <description>` or `build(deps): <description>`. The scope is optional; write the description as the sentence that should appear in history. The template ships `enforce_pr_title.yml`, which fails a non-conforming title (except for Renovate and Dependabot PRs) and comments with the expected format; use the same format even when a derived repository removed it.
- Push before creating the PR. `gh pr create` fails with `No commits between <base> and <branch>` when the branch carries no commits of its own.

## PR body

Follow `.github/pull_request_template.md` when it exists:

- `## Description` — a short paragraph or bullet list: what changed and why, with file paths in backticks. Ground it in `git diff <default-branch>...HEAD`, not in memory of the session.
- End the description with `Closes #<number>` when the PR resolves that issue. Use `Part of #<number>` for partial work. Ask for the number if it is unclear; never guess.
- `## How Has This Been Tested?` — keep the four checkboxes and check only what actually ran:
  - `- [x] Unit tests` when `cargo test` ran,
  - `- [x] Integration tests` when integration-level coverage ran,
  - `- [x] Manual testing` when the change was exercised by hand,
  - `- [x] Other (please describe)` when relying on lint or a build.

  After the list, add one short paragraph naming the exact commands and what was checked by hand. Do not check a box for a check that did not run.
- Draft the body in `.pr-tmp/<slug>.md`, create with `--body-file`, and delete `.pr-tmp` at the end. The directory is gitignored; never commit it.

## Verification

Run the project's task runner when it exists:

```bash
just validate
```

If the derived repository has no justfile, run the equivalent commands CI runs:

```bash
cargo clippy --all-targets --all-features -- -W clippy::pedantic -D warnings
cargo fmt --all -- --check
cargo test
cargo build --release
```

Adapt the commands to a renamed binary or a different MSRV; do not invent checks the workflow does not run.

## Workflow

1. Resolve the repository, default branch, and authentication.
2. Confirm the branch and its commits:

   ```bash
   git --no-optional-locks status --short --branch
   git --no-pager log --oneline origin/<default-branch>..HEAD
   ```

3. Run the verification above.
4. Commit any remaining work on the branch, then push:

   ```bash
   git push -u origin <type>/<slug>
   ```

5. Write the body to `.pr-tmp/<slug>.md`.
6. Create the pull request:

   ```bash
   gh pr create \
     --repo <owner>/<repo> \
     --base <default-branch> \
     --head <type>/<slug> \
     --title "<type>: <description>" \
     --body-file .pr-tmp/<slug>.md \
     --assignee @me
   ```

   Omit `--assignee @me` only when the repository forbids self-assignment.

7. Watch the checks until they finish:

   ```bash
   gh pr checks <number> --watch --interval 20
   ```

8. Finish with the squash merge once every check passes:

   ```bash
   gh pr merge <number> --squash --delete-branch
   ```

   If the user asked to leave the PR open, stop after the checks and report the URL.

9. Delete `.pr-tmp`, update the local checkout, and report the PR URL:

   ```bash
   git switch <default-branch>
   git pull --ff-only
   git branch -D <type>/<slug>
   git fetch --prune
   ```

Do not create the PR as a draft unless the user asks for one.

## Pitfalls

- A branch with no commits beyond the base is rejected; commit and push first.
- A title that is not a conventional commit fails the `enforce_pr_title.yml` check when the repository has it, which leaves an explanatory bot comment. Fix the title, not the branch.
- Never merge with a merge commit; the template history is squash-only.
- If a check fails, fix it on the same branch and push again. Do not open a second PR.
- Template repositories copy files and branches, not settings or workflows that were added outside the template; check `.github/workflows/` before assuming the title rule or the check names.
- `Closes` is a promise: do not add it for an issue the PR only advances.
