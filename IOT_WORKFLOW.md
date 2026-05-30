# IoT Branch Workflow

This workflow keeps firmware changes scoped to the `health/` directory before they are merged into `main`.

## Work On The IoT Branch

```bash
git switch iot
git pull origin iot

# Make firmware changes in health/...

git add health
git commit -m "Describe your firmware change"
git push origin iot
```

## Sync Firmware Into Main

```bash
git switch main
git pull origin main
git fetch origin

git restore --source refs/remotes/origin/iot --staged --worktree -- health
git diff --cached --name-only

git commit -m "Sync health firmware from iot branch"
git push origin main
```

## Branch Scope Pipeline

The `IoT Branch Scope` GitHub Actions workflow runs on normal pushes to `iot` and pull requests from `iot` into `main`. It fails when a firmware change touches anything outside `health/`.

Keep MQTT and WiFi credentials in `health/secrets.h`. That file is ignored by Git; commit `health/secrets.example.h` only.
