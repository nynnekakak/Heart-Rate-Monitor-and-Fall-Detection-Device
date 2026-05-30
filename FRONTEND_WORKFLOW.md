# Frontend Branch Workflow

This workflow keeps Flutter app changes scoped to the `frontend/` directory before they are merged into `main`.

## Work On The Frontend Branch

```bash
git switch frontend
git pull origin frontend

# Make frontend changes...

git add frontend
git commit -m "Describe your frontend change"
git push origin frontend
```

## Sync Frontend Into Main

```bash
git switch main
git pull origin main
git fetch origin

git restore --source refs/remotes/origin/frontend --staged --worktree -- frontend
git diff --cached --name-only

git commit -m "Sync frontend folder from frontend branch"
git push origin main
```

## Checks

Run these from `frontend/` before opening or merging a PR:

```bash
flutter pub get
flutter analyze --no-pub
```

## Notes

- Keep changes in `frontend/` unless the app needs a matching firmware payload/topic update.
- For matching firmware changes, update `health/` in the same PR or document the required firmware change clearly.
- Check `git diff --cached --name-only` before committing to confirm only intended files are staged.
