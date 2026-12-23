#!/usr/bin/env bash
# Builds the project in Source/, checks the frozen payload, writes the package and
# runs the delivery tests in disposable folders. The default configuration is Release.
# With RIMWORLD_MOD_DIR set, the deploy guard installs the mod instead of the tests.
# Prints "ok", or the failed step and the log path.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
export PYTHONDONTWRITEBYTECODE=1
project="$(ls Source/*.csproj)"
mkdir -p .builds
log="$root/.builds/build.log"
exec 3>&1
exec >"$log" 2>&1
step="arguments"
child=""
finish() {
	local status=$?
	if ((status == 0)); then
		printf 'ok\n' >&3
	else
		printf 'Failed: %s (exit %s). Log: %s\n' "$step" "$status" "$log" >&3
		tail -25 "$log" >&3
	fi
}
cancel() {
	if [[ -n "$child" ]]; then
		kill -TERM "$child" 2>/dev/null || true
		wait "$child" 2>/dev/null || true
	fi
	exit "$1"
}
run() {
	step="$1"
	shift
	"$@" &
	child=$!
	wait "$child"
	child=""
}
trap finish EXIT
trap 'cancel 130' INT
trap 'cancel 143' TERM

args=()
configuration=(-c Release)
for arg in "$@"; do
	case "$(printf '%s' "$arg" | tr '[:upper:]' '[:lower:]')" in
		*rimworld_mod_dir*)
			printf 'Set RIMWORLD_MOD_DIR in the environment, not as an MSBuild argument.\n'
			exit 2
			;;
		-c | -c[:=]* | --configuration* | *configuration=*) configuration=() ;;
	esac
	args+=("$arg")
done
build=(dotnet build "$project" --nologo -v:q ${configuration[@]+"${configuration[@]}"} ${args[@]+"${args[@]}"})

run "frozen payload" python3 scripts/package.py verify
if [[ -n "${RIMWORLD_MOD_DIR:-}" ]]; then
	run "deployment preflight" python3 scripts/rimworld_deploy_guard.py check-stopped
	run "build, deploy and package" "${build[@]}"
else
	run "build and package" "${build[@]}" -t:PackageMod
	run "delivery tests" python3 -m unittest discover -s scripts -p test_workflow.py
fi
run "frozen payload after the build" python3 scripts/package.py verify
