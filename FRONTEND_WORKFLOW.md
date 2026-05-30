# Frontend Branch Pipeline

Use this guide when someone else commits frontend work for this repository.

## Goal

- `main` is the shared base branch.
- `frontend` is only for Flutter app work.
- The `frontend` branch must keep the full repository tree, including `health/`, but frontend commits should only change files under `frontend/`.
- Do not commit `.vscode/`, generated local files, or firmware changes from the `frontend` branch.

## Start New Frontend Work

```bash
git switch main
git pull origin main

git switch frontend
git pull origin main
```

## Commit Frontend Changes

```bash
git status --short

# Stage only the frontend folder.
git add frontend

# Confirm every staged file starts with frontend/.
git diff --cached --name-only

git commit -m "feat(frontend): describe the change"
git push origin frontend
```

Before committing, `git diff --cached --name-only` must show only paths like:

```text
frontend/...
```

## If Wrong Files Are Staged

```bash
git restore --staged .
git add frontend
git diff --cached --name-only
```

If `.vscode/`, `health/`, `backend/`, or root config files appear in the staged list, stop and unstage them before committing.

## Merge Back To Main

Prefer a pull request from `frontend` into `main`.

For a local merge:

```bash
git switch main
git pull origin main
git merge --no-ff origin/frontend
git push origin main
```

After merging, start the next frontend task by pulling `main` again.
