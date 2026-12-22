{
  inputs,
  pkgs,
  ...
}: let
  agePkgs = import inputs.nixpkgs-age {
    system = pkgs.stdenv.hostPlatform.system;
  };
in {
  pz = pkgs.writeShellApplication {
    name = "pz";
    runtimeInputs = [agePkgs.passage pkgs.fzf];

    text = ''
      set +o nounset
      PREFIX="''${PASSAGE_DIR:-$HOME/.passage/store}"
      export FZF_DEFAULT_OPTS=""
      name="$(find "$PREFIX" -type f -name '*.age' | \
        sed -e "s|$PREFIX/||" -e 's|\.age$||' | \
        fzf --height 40% --reverse --no-multi)"
      passage "$@" "$name"
    '';
  };

  muraille = pkgs.writeShellApplication {
    name = "muraille";
    runtimeInputs = [agePkgs.passage pkgs.fzf];

    text = ''
      set +o nounset
      PREFIX="''${PASSAGE_DIR:-$HOME/.passage/store}"
      pushd "$PREFIX"
      git fetch origin main
      git pull --rebase
      git push origin --all --force-with-lease
      popd
    '';
  };
}
