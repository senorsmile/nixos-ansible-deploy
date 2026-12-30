#!/usr/bin/env nix-shell
#! nix-shell -i bash -p nvd

nix-check-upgrades-better () 
{ 
    if [[ $# -eq 0 ]]; then
        echo "ERROR: must be called with path.";
        echo "       e.g.";
        echo "${FUNCNAME[0]} "'$(pwd)';
        return 1;
    fi;
    #if [[ ! -n $(command -v nvd) ]]; then
    #    echo "This function requires nvd to be installed";
    #    echo 'You can install it temporarily with `nix-shell -p nvd`';
    #fi;
    local flakes_params='';
    local flakes_path="$1";
    shift
    local args="$@"
    #local flakes='True';
    local tempdir="$flakes_path";
    flakes_params='--flake .#';
    tempdir=$(echo "$tempdir" | perl -plane 's|^(.*)/$|\1|');
    pushd "$tempdir" &> /dev/null;
    if [[ -L "$tempdir/result" ]]; then
        rm "$tempdir/result";
    fi;
    # --keep-going: build everything not blocked by a failure, list errors at
    # the end. Supported by nixos-rebuild-ng (>= 26.11) only; the old bash
    # nixos-rebuild (<= 26.05) rejects unknown flags, so probe --help.
    local keep_going="";
    if nixos-rebuild --help 2>&1 | grep -q -- '--keep-going'; then
        keep_going="--keep-going";
    fi;
    eval time sudo nixos-rebuild build $keep_going "$flakes_params" "$args";
    if [[ ! -d "$tempdir/result" ]]; then
      echo -en "***************************** \nrun it again to create result dir after build-host success\n***************************** \n"
      eval time sudo nixos-rebuild build $keep_going "$flakes_params"
    fi
    nvd diff /run/current-system "$tempdir/result";
    popd &> /dev/null
}

time nix-check-upgrades-better "$@"
date
