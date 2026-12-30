#!/usr/bin/env bash

set -euo pipefail

set_flake='--flake .#'
if [[ "$#" -eq 0 ]]; then
	args="switch"
elif [[ "$*" == *"--build-host"* ]]; then
  set_flake=""
	args="$@"
else
	args="$@"
fi


script_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "${script_dir}"

# --keep-going: build everything not blocked by a failure, list errors at
# the end. Supported by nixos-rebuild-ng (>= 26.11) only; the old bash
# nixos-rebuild (<= 26.05) rejects unknown flags, so probe --help.
keep_going=""
if nixos-rebuild --help 2>&1 | grep -q -- '--keep-going'; then
	keep_going="--keep-going"
fi

set -x
#time sudo nixos-rebuild "$args" --flake .#
eval time sudo nixos-rebuild "$args" "$set_flake" $keep_going
date
