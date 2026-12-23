---
name: create-issue
description: Create GitHub issues for the current repository with the project's content conventions, built-in Type/Priority/Effort fields when available, Xodium Planning Board linkage for XodiumSoftware repos, and self-assignment. Use when asked to file, create, or track a task, bug, improvement, or plan item as an issue.
---

# Create a GitHub Issue

Use this skill whenever work needs to be recorded as an issue. This skill is written for repositories created from the Rust template: resolve the repository first, and treat the fields and board below as optional when they are not available.

## Resolve the repository

Resolve the current repository once and use it for every command:

```bash
gh repo view --json nameWithOwner,owner --jq '{repo: .nameWithOwner, owner: .owner.login}'
```

Pass the resulting `owner/repo` to `gh --repo`. Never assume the template repository's slug.

## Access

- Verify authentication with `gh auth status`.
- Issue fields, issue types, and project operations need the `project` scope. Check with `gh api -i user | grep -i x-oauth-scopes`. If `project` is missing, ask the user to run `gh auth refresh -s project -h github.com` and approve it in the browser. Do not try to complete the device flow silently.
- In Git Bash on Windows, omit the leading slash in `gh api` endpoints (`gh api repos/...`, not `/repos/...`), or the path is rewritten as a filesystem path.

## Content conventions

- One independent task per issue.
- Title: imperative, sentence case, no trailing period, no conventional-commit prefix.
  Example: `Add a config file loader for the CLI`.
- Body structure:
  - A short context paragraph: what is wrong or missing today, with file paths in backticks.
  - `## Proposal` with concrete steps.
  - `## Acceptance criteria` as `- [ ]` checkboxes.
  - `## Verification` with the exact commands or manual checks.
- For this template, verification usually means `cargo test`, `cargo clippy --all-targets --all-features -- -W clippy::pedantic -D warnings`, and `cargo fmt --all -- --check`.
- Ground every claim in the current tree. Do not describe behavior from memory.
- Do **not** put Priority, Effort, or Type in the body. They are built-in fields, not prose.
- Query the repository's labels with `gh label list --repo <owner>/<repo> --limit 50`. Prefer the standard set:
  - `Bug`: something is broken or not working as intended.
  - `Feature`: new user-facing capability.
  - `Enhancement`: improvement to existing behavior or delivery.
  - `Refactor`: internal change with no intended behavior change.
  - `Documentation`: documentation-only change.
  - `CI`: GitHub Actions, builds, and delivery pipeline.
  - `Dependencies`: dependency and supply-chain updates.
  - `Testing`: tests and test infrastructure.

  If no label fits, omit `--label` and mention it; ask before creating a new one. New repositories do not inherit labels from templates; bootstrap them with `gh label clone <source-repo> --repo <owner>/<repo> --force` when the standard set is missing.
- Draft the body in `.issues-tmp/<slug>.md`, create with `--body-file`, and delete `.issues-tmp` at the end. Never commit these files.

## Built-in fields

When the repository exposes them:

| Field | Values |
| --- | --- |
| Type | `Task`, `Bug`, `Feature`, `Deps` |
| Priority | `P0`, `P1`, `P2`, `P3` |
| Effort | `Easy`, `Medium`, `Hard`, `Extreme`, `Dark Souls` |

- Check availability with the lookup queries in `references/graphql.md`.
- If a field or type is absent, skip it. Never guess IDs.
- The XodiumSoftware organization currently exposes both fields and all four types. Repositories outside it may not.

## Project board

Link the issue to the org project titled exactly `Xodium Planning Board` (#4) only when the repository owner is `XodiumSoftware`. For other owners, skip the board or ask which project to use. Never use `[TEMPLATE] Xodium Planning Board` (#8).

## Workflow

1. Resolve the repository and check authentication and the `project` scope.
2. Write the body to `.issues-tmp/<slug>.md`.
3. Create the issue:

   ```bash
   gh issue create \
     --repo <owner>/<repo> \
     --title "<imperative title>" \
     --body-file .issues-tmp/<slug>.md \
     --label "<label if available>" \
     --type Task \
     --assignee @me
   ```

   Omit `--type` if the repository has no issue types, and `--label` if no label fits.

4. Fetch the issue's node ID.
5. Set Priority and Effort with one `setIssueFieldValue` mutation when the fields exist.
6. Add the issue to Xodium Planning Board #4 when the owner is `XodiumSoftware`.
7. Verify type, assignee, fields, and project membership in one query.
8. Delete `.issues-tmp` and report the issue URL with its metadata.

For several issues, batch independent GraphQL mutations with aliases in one request, one alias per issue number.

## Pitfalls

- Missing `project` scope fails with `INSUFFICIENT_SCOPES`; refresh the token before retrying.
- `setIssueFieldValue` takes the issue node ID plus a list of `issueFields`; single-select fields use `singleSelectOptionId`. One mutation can set Priority and Effort together.
- `updateIssue` takes the issue node ID and `issueTypeId`; use it only when the type was not set at creation.
- Field, option, type, and project IDs are opaque. Re-query them if a mutation rejects an ID.
- Template repositories copy files and branches, not labels or settings. New repositories start with GitHub's stock labels; bootstrap the standard set explicitly.
- Verify project membership through `issue.projectItems`; the project's `items` connection can lag.
