# Project workflow

- Run `env -u RIMWORLD_MOD_DIR ./scripts/build-quiet.sh` for the local Release build and all checks. It never deploys.
- Set `RIMWORLD_MOD_DIR` to the RimWorld 1.7 `Mods` directory to also deploy and create the ZIP. A running game stops the deployment.
- The command prints `ok`, or the failed step and the log path.
- `.steam-mods.json` repeats the mod version, the package versions and the image sizes for `modctl validate` in steam-mods. Update it when they change.
- The local build writes the public package to `.builds/package/` and tests the installer in disposable folders.
- Keep `scripts/rimworld_deploy_guard.py` and `Source/BridgeTools/SheepHappens.BridgeTools.targets` as rendered from the steam-mods templates. Put mod-specific deploy logic in `scripts/package.py`.
- Read `scripts/README.md` for the published SDK 2.0.0 dependency and exact interfaces.
- Keep `1.2/`, `1.3/`, `1.4/`, `1.6/`, root media, and existing artwork unchanged. Build current code into `1.7/`.
- The repository's 1.6 DLL matches the published baseline. Stage older payloads from the checksum-pinned published v1.7.0.0 ZIP.
- Never replace existing frozen files during deployment. Reject missing, differing, or additional older payload files.
- Retain the published annotation DLL only under frozen `1.6/Assemblies/`. Do not remove it during companion extraction.
- Keep SDK and annotation assemblies out of the active 1.7 payload. Keep companion DLLs out of the public package.
- The MBA extraction ref supplies source and project intent only. Never cherry-pick its 1.6 binary changes.
- The workflow never starts or stops the game.
