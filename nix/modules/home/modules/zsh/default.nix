{
  inputs,
  pkgs,
  isDarwin,
  params,
  secrets,
  config,
  ...
}: let
  editor = "nvim";
  home = params.home;
  # herdrPkg = inputs.herdr.packages.${params.system}.default;

  # Envs
  default = import ./env {inherit editor pkgs isDarwin home;};
  age = import ./env/age.nix {inherit home;};
  ngrok = import ./env/ngrok.nix {};
  cargo = import ./env/cargo.nix {inherit pkgs home;};
  android_studio = import ./env/android_studio.nix {inherit home;};
  dart = import ./env/dart.nix {inherit home pkgs;};
  direnv = import ./env/direnv.nix {};
  docker = import ./env/docker.nix {inherit pkgs;};
  git = import ./env/git.nix {inherit pkgs;};
  go = import ./env/go.nix {inherit home;};
  node = import ./env/node.nix {inherit pkgs home;};
  tailscale = import ./env/tailscale.nix {inherit home isDarwin;};
  tmux = import ./env/tmux.nix {inherit pkgs home;};
  # herdr = import ./env/herdr.nix {inherit pkgs herdrPkg;};

  # Scripts
  git_contrib = import ./bin/git_contrib.nix {inherit pkgs;};
  key = import ./bin/key.nix {inherit pkgs;};
  pz = import ./bin/pz.nix {inherit pkgs inputs;};
  ngrokd = import ./bin/ngrokd.nix {inherit pkgs;};
  remind = import ./bin/remind.nix {inherit pkgs;};
  portscan = import ./bin/portscan.nix {inherit pkgs;};
  dummy_file = import ./bin/dummy_file.nix {inherit pkgs;};
  vmrss = import ./bin/vmrss.nix {inherit pkgs;};
  ntfy = import ./bin/ntfy.nix {inherit pkgs;};
  convert = import ./bin/convert.nix {inherit pkgs;};
  tmclean = import ./bin/tmclean.nix {inherit pkgs;};
  update_all_crates = import ./bin/update_all_crates.nix {inherit pkgs;};

  nsh = pkgs.writeShellApplication {
    name = "nsh";
    runtimeInputs = [];

    text = ''
      if [[ -z "$1" ]]; then
        echo "Usage: nsh <nix-package>"
        return 1
      fi

      impure="''${2:-}"
      if [[ ! -z "$impure" && "$impure" == "impure" ]]; then
        NIXPKGS_ALLOW_UNFREE=1 nix shell --impure "nixpkgs#$1"
      fi

      nix shell "nixpkgs#$1"
    '';
  };
in {
  programs = {
    zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";

      enableCompletion = true;
      autosuggestion = {
        enable = true;
        highlight = "fg=#737993";
      };
      syntaxHighlighting.enable = true;

      plugins = [
        {
          name = "fzf-tab";
          src = pkgs.zsh-fzf-tab;
          file = "share/fzf-tab/fzf-tab.plugin.zsh";
        }
      ];

      history = {
        save = 100000;
        size = 100000;
        expireDuplicatesFirst = true;
      };

      initContent = ''
        export GPG_TTY="$(tty)"

        # Remove stale GPG lock file on shell startup
        if [[ -f ~/.gnupg/public-keys.d/pubring.db.lock ]]; then
          rm -f ~/.gnupg/public-keys.d/pubring.db.lock
        fi

        autoload -Uz edit-command-line
        zle -N edit-command-line
        bindkey '^X^E' edit-command-line

        bindkey ' ' magic-space

        # Suffixe aliases
        alias -s json=jq
        alias -s md=bat
        alias -s go='$EDITOR'
        alias -s rs='$EDITOR'
        alias -s txt=bat
        alias -s log=bat
        alias -s py='$EDITOR'
        alias -s js='$EDITOR'
        alias -s ts='$EDITOR'
        # check how to integrate only on darwin
        # alias -s html=open
        # alias -s png=open
        # alias -s jpg=open
      '';

      shellGlobalAliases = {
        NE = "2>/dev/null";
        NO = ">/dev/null";
        NUL = ">/dev/null 2>&1";
        SILNO = "&>/dev/null &";
        C = "| pbcopy";
        J = "| jq";
      };

      shellAliases =
        default.aliases
        // docker.aliases
        // git.aliases
        // node.aliases
        // tailscale.aliases
        // tmux.aliases;
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    starship = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = false;

      settings = {
        add_newline = false;
        aws.disabled = true;

        nix_shell = {
          disabled = false;
          impure_msg = "";
          format = "[$symbol$state]($style) ";
        };
      };
    };
  };

  home = let
    darwinPackages = [
      remind.sh
    ];
  in {
    # Home Manager's boolean guards can preserve stale values from a parent
    # shell after a rebuild. Reset them when the session environment changes.
    # This must run before Home Manager's own .zshenv initialization.
    file."${config.lib.zsh.dotDirRel}/.zshenv".text = pkgs.lib.mkBefore ''
      if [[ "''${__HM_ZSH_SESSION_ENVIRONMENT-}" != "${config.home.sessionVariablesPackage}" ]]; then
        unset __HM_SESS_VARS_SOURCED __HM_ZSH_SESS_VARS_SOURCED
        export __HM_ZSH_SESSION_ENVIRONMENT="${config.home.sessionVariablesPackage}"
      fi
    '';

    sessionVariables =
      default.variables
      // ngrok.variables
      // cargo.variables
      // direnv.variables
      // go.variables
      // tmux.variables
      // age.variables
      // secrets.wtg.variables
      // pkgs.lib.optionalAttrs isDarwin {
        SSH_AUTH_SOCK = "${home}/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh";
      };

    sessionPath =
      pkgs.lib.optionals isDarwin [
        "/opt/homebrew/bin"
      ]
      ++ [
        "${home}/.local/bin"
      ]
      ++ cargo.path
      ++ go.path
      ++ android_studio.path
      ++ dart.path
      ++ node.path;

    packages =
      [
        nsh
        key.sh
        pz.sh
        git_contrib.sh
        ngrokd.sh
        portscan.sh
        dummy_file.sh
        vmrss.sh
        ntfy.sh
        convert.sh
        tmclean.sh
        update_all_crates.sh
        docker.denter
        git.gsync
        git.git_current_branch
        git.git_branch_main
        git.clean_worktrees
        tmux.kill_session
        tmux.tmux_sessionizer
        tmux.tmux_worktree_panizer
        # herdr.herdr_sessionizer
      ]
      ++ (
        if isDarwin
        then darwinPackages
        else []
      );
  };
}
