{inputs, pkgs, ...}: let
  agePkgs = import inputs.nixpkgs-age {
    system = pkgs.stdenv.hostPlatform.system;
  };
in {
  sh = pkgs.writeShellApplication {
    name = "pz";
    runtimeInputs = [agePkgs.passage pkgs.fzf];

    text = ''
      set +o nounset
      PREFIX="${PASSAGE_DIR:-$HOME/.passage/store}"
      FZF_DEFAULT_OPTS=""
      name="$(find "$PREFIX" -type f -name '*.age' | \
        sed -e "s|$PREFIX/||" -e 's|\.age$||' | \
        fzf --height 40% --reverse --no-multi)"
      passage "${@}" "$name"
    '';
  };
}
