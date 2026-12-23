{
  inputs,
  pkgs,
  params,
  ...
}: let
  agePkgs = import inputs.nixpkgs-age {
    system = pkgs.stdenv.hostPlatform.system;
  };
  age-plugin-tpm = pkgs.callPackage ../pkgs/age-plugin-tpm {};

  proton-vpn-darwin = pkgs.callPackage ../darwin/modules/proton-vpn.nix {};
in rec {
  base = with pkgs; [
    agePkgs.age
    agePkgs.passage

    alejandra
    bc
    btop
    curl
    dig
    direnv
    dua
    dust
    eza
    fd
    ffmpeg
    fzf
    gcc
    gh
    gh-dash
    git
    git-crypt
    glow
    htop
    jq
    just
    mdbook
    neovim
    nil
    openssl
    parallel
    ripgrep
    rsync
    sccache
    timer
    tmux
    tree
    wget
  ];

  dev = with pkgs; [
    dotenvx
    cargo
    cargo-generate
    cargo-info
    cargo-modules
    dart
    go
    golangci-lint
    gopls
    hexedit
    hexyl
    mise
    ngrok
    nodejs
    oha
    opencode
    opentofu
    pnpm
    rustc
    rustfmt
    inputs.simple_http_server.packages.${pkgs.stdenv.hostPlatform.system}.default
    sqld
    tokei
    trunk
    turso-cli
    vhs
    wasm-pack
    websocat
    inputs.nixpkgs-zig.legacyPackages.${pkgs.stdenv.hostPlatform.system}.zig
  ];

  shared = with pkgs; [
    obsidian
    spotify
    brave
    localsend
  ];

  darwin = with pkgs;
    [
      docker
      # istat-menus Could not download from mirror
      keycastr
      proton-vpn-darwin
      raycast
      scroll-reverser
      secretive
      shottr
      tailscale
      terminal-notifier
      inputs.zen-browser.packages."${params.system}".default
      agePkgs.age-plugin-se
    ]
    ++ shared;

  linux = with pkgs;
    [
      age-plugin-tpm
      kitty
      busybox
      discord
      gparted
      nerd-fonts.meslo-lg
      vlc
      inputs.zen-browser.packages."${params.system}".default
      proton-pass
      proton-vpn
      picard
    ]
    ++ shared;
}
