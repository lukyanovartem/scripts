#!/usr/bin/env nix-shell
#!nix-shell -i sh -p jq parallel

mkdir -p gc
nix search . ^ --json | jq -r 'keys_unsorted[]' \
  | parallel --jobs $NIX_BUILD_CORES \
    'echo "fetching {}" && nix develop --phase fetch --impure --profile gc/{} nixpkgs#{}'
