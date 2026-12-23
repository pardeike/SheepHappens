# Build, package, and install

Run `env -u RIMWORLD_MOD_DIR ./scripts/build-quiet.sh` for a local build.
It builds the main DLL and the matching companion, writes the public package and runs the delivery tests.
The default configuration is Release.
If `RIMWORLD_MOD_DIR` is set, the command installs the pair and creates a verified public ZIP instead of the local package and tests.
The supplied directory must already exist and must logically and physically be named Mods.

```sh
RIMWORLD_MOD_DIR="/path/to/RimWorld/Mods" ./scripts/build-quiet.sh
```

The paired destinations derive from that single root:

- `Mods/SheepHappens/1.7/Assemblies/SheepHappens.dll`
- `BridgeTools/SheepHappens/SheepHappens.BridgeTools.dll`, beside the selected Mods directory
- `Mods/SheepHappens.zip`, verified against the complete installed public mod

On macOS, use the RimWorld 1.7 game-root Mods directory.
`scripts/rimworld_deploy_guard.py` is the deploy guard that the mods share. Its source is the steam-mods template.
It rejects the old app-bundle alias, an ambiguous UserData alias and symlinked destinations.
It holds a global lock for the physical Mods path and the mod name, and it checks inside the lock that RimWorld is stopped.
Then it runs the `_CopyToRimworldUnlocked` target, which calls `scripts/package.py deploy`.
This workflow never starts or stops the game.

Both projects target .NET 10 and AnyCPU with SDK 10.0.400.
The main project automatically builds the companion after the main DLL exists.
Local outputs are `1.7/Assemblies/` and `artifacts/BridgeTools/SheepHappens/`.
An ordinary `dotnet build Source/SheepHappens.csproj -c Release` uses the same targets.
Pass `RIMWORLD_MOD_DIR` through the environment when using the quiet wrapper.

## Published SDK dependency

The companion restores the published `RimBridgeServer.Sdk` 2.0.0 package from NuGet.org.
The companion references the SDK with `PrivateAssets="all"` and `ExcludeAssets="runtime"`.
RimBridgeServer supplies the runtime SDK assembly.
The companion output and deployed bundle must contain only `SheepHappens.BridgeTools.dll`.

The project files own the package versions.

## Local package and checks

A local build writes `.builds/package/SheepHappens/` and `.builds/package/SheepHappens.zip`.
The public ZIP contains no companion or SDK DLL.
The tests use disposable Mods and sibling BridgeTools directories under `.builds/`.
The native integration tests simulate process lists and cover the refusal of a running game.
They do not launch, stop, or connect to the game.

The command prints `ok` only after every step succeeds.
Full output goes to `.builds/build.log`.
Failures identify the failed step, diagnostic, and log path.
Cancellation stops the active build process.

## Frozen published payload

The published Steam payload matches the GitHub v1.7.0.0 release ZIP byte-for-byte.
The repository's 1.6 main DLL matches that baseline. Its generated README differs.
The repository also retains older version folders that the current public package does not contain.
Never publish a raw copy of the checkout.

Packaging uses the published archive with SHA-256 `963ea6e02e4eebfa77d37ba9ff19501b855bd260d366f792f38a35cf2be57573`.
The first package operation downloads it into `.builds/published-v1.7.0.0.zip`.
An unavailable or mismatched archive stops packaging.
Only About metadata, load folders, and README are replaced with current metadata or documentation.
All other published files remain byte-for-byte unchanged in staging, installation, and ZIP.
`scripts/frozen-payload.json` guards the original repository's older DLLs, defs, media, symbols, and artwork before and after builds.
Neither packaging nor installation writes published bytes over those repository files.

For a fresh installation, the complete staged public payload is installed through one directory rename.
For an existing installation, every frozen published file must match before any installed payload changes.
The installer rejects missing, differing, or additional older files.
It never rewrites, replaces, or deletes matching frozen files.
Changed current files and the ZIP use atomic replacement.
Verification compares installed bytes, staging, ZIP, and the matching companion.

The published `1.6/Assemblies/RimBridgeServer.Annotations.dll` remains frozen.
Removing it would change the published 1.6 payload.
The 1.7 DLL has no bridge dependency, and its development tools live only in the separate companion.
RimWorld 1.7 loads the unchanged root media and `1.7/`; it does not load `1.6/`.

The MBA ref `refs/mba/branches/rimbridge-extraction` supplied the source move, SDK namespace change, and public Constants class.
Its 1.6 binary changes were not applied.
Live startup, new-game validation, and companion discovery remain untested until the runtime owner checks them.
