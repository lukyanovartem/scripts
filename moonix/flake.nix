{
  inputs.nixpkgs.url = "/nix/store/2g8wdl6qgkpk9dhj9rir7zkf9nxnjqzw-source";
  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };
      # don't fetch packages under categories (like pythonPackages)
      topLevel = v: if (builtins.tryEval v).success then pkgs.lib.isDerivation v else false;
      # don't fetch unfree packages but allow unfree dependencies (if allowUnfree = true is set)
      free = v: !((v.meta or {}).unfree or false);
      # don't fetch binary packages but allow binary dependencies
      isSource' = v: pkgs.lib.attrsets.hasAttrByPath [ "meta" "sourceProvenance" ] v;
      isSource = v: if isSource' v then pkgs.lib.lists.any (x: x.isSource == true) v.meta.sourceProvenance else true;
      hydraPlatforms' = v: pkgs.lib.attrsets.hasAttrByPath [ "meta" "hydraPlatforms" ] v;
      hydraPlatforms = v: if hydraPlatforms' v then pkgs.lib.lists.any (x: x == system) v.meta.hydraPlatforms else true;
      nonBin = n: (builtins.match ".*-bin" n) ==  null;
    in {
      legacyPackages.${system} = pkgs.lib.attrsets.filterAttrs (n: v: topLevel v && free v && isSource v && hydraPlatforms v && nonBin n) pkgs;
    };
}
