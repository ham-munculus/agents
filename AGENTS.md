# Global agent rules

Defaults for every agent on every machine. A repo's own `AGENTS.md` / `CLAUDE.md` overrides them.

## About me

- My main code editors are Neovim and Zed.

## Git workflow for personal projects

`main` changes only through a reviewed, owner-approved pull request. Every unit of work follows these steps:

1. **Branch**: start from an up-to-date `main` on a new branch named `<type>/<topic>` (`feat`, `fix`, `docs`, `chore`, `refactor`). If uncommitted work is already sitting on `main`, move it onto the new branch before committing.
2. **Build**: commit on the branch as you go, in small and focused commits.
3. **Publish**: push the branch and open a PR into `main` once the work is ready for review. You don't need to ask first.
4. **Review**: run a code review of the PR (the `code-review` skill where available), fix real findings on the branch, and report the review and what you changed to the owner.
5. **Merge**: squash-merge (`gh pr merge --squash --delete-branch`) only after the owner explicitly approves that PR. One approval covers one PR. Then switch back to `main` and pull.

`main`'s published history is permanent: add to it only through merged PRs and leave existing commits as they are.

**Exception**: `~/.dotfiles` keeps small, single-topic commits directly on `main` (see its `dotfiles` skill).
