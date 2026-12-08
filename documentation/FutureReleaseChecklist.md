# Future Release Checklist


## 1. Update Version & Changelog Locally

1. Update ## Version: X.Y.Z in AccountConsumes.toc.
2. Add a matching top section (## [vX.Y.Z] - YYYY-MM-DD) in CHANGELOG.md.
3. Run your local unit tests to verify everything passes before pushing:
	``` bash
	lua tests/Runner.lua
	```

## 2. Commit, Tag & Push to GitHub

	```bash
	git add .
	git commit -m "Release vX.Y.Z"
	git push origin main

	git tag vX.Y.Z
	git push origin vX.Y.Z
	```
*(Important: Always push main before creating the tag so the tag points to your latest commit).*

## 3. Trigger the GitHub Release Workflow

	1. Open your repository on GitHub -> **Actions** tab -> **Test & Package Release**.
	2. Click **Run workflow**.
	3. Change **Use workflow from** (Branch: main) to **Tags -> vX.Y.Z**.
	4. Check **Publish GitHub / CurseForge release (true)** and click **Run workflow**.
	5. Download your clean ```AccountConsumes-vX.Y.Z-classic.zip``` from the **Releases page** on your repo's main sidebar (ignore GitHub's two automatic Source code archives at the bottom).


# Troubleshooting Guide (If a Release Fails or Doesn't Appear)


| **Symptom** | **Cause**	| **Fix** |
|--|--|--|
| **Workflow passes green, but no release appears** | You ran **Run workflow** on Branch: main instead of ```Tags -> vX.Y.Z```, or left publish_release unchecked. | Re-run Run workflow, switch the dropdown to Tags -> vX.Y.Z, and ensure publish_release is checked.
| **Release page was created on main (tagged main instead of vX.Y.Z)** | ```github.ref_name``` resolved to main because the workflow ran from the branch dropdown. | Delete the ```main``` release + ```main``` tag on GitHub, then run the workflow from **Tags -> vX.Y.Z**.
| **403 Resource not accessible by integration on upload** | GitHub's default token lacks write permissions for Releases. | Go to repo Settings -> Actions -> General -> Workflow permissions, select Read and write permissions, and click Save.
| **BigWigsMods/packager fails fetching libs/** | Temporary network hiccup or an external URL in .pkgmeta was altered. | Re-run the failed job; verify sudo apt-get install -y subversion is in release.yml and .pkgmeta URLs end with their full repo paths.
| **Unwanted dev files appear inside the .zip** | New files/folders were added to the repo root without being excluded. |Add the file/folder name under ignore: in .pkgmeta, re-tag (git tag -f vX.Y.Z && git push -f origin vX.Y.Z), and re-run.
| **Tag points to an older commit (missing recent fixes)** | git tag was run before committing your latest changes. |Move the tag to HEAD with git tag -f vX.Y.Z && git push -f origin vX.Y.Z, delete the old GitHub release if needed, and re-run.

### If publish did not work for various reasons

run the following:

```bash
git tag -f vX.Y.Z
git push -f origin vX.Y.Z
```
