{ pkgs, config, ... }:
{
  imports = [ ./modules/vdesk ];

  vdesk.enable = true;
  vdesk.xwayland = true;

  home.username = "passthem";
  home.homeDirectory = "/home/passthem";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  targets.genericLinux.enable = true;

  programs.git = {
    enable = true;
    signing = {
      key = "63CB76469C67C48A2A672A69AF324C0CB234D7F7";
      signByDefault = true;
    };
    lfs.enable = true;
    settings = {
      user.name = "passthem";
      user.email = "Passthem183@gmail.com";
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      pull.rebase = false;
      core.editor = "nvim";
      merge.conflictStyle = "zdiff3";
    };
  };
  programs.gh = {
    enable = true;
    settings.git_protocol = "https";
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableNushellIntegration = false;
    silent = true;
  };
  home.file.".config/direnv/direnvrc".text = ''
    # ~/.config/direnv/direnvrc
    # Adapted from https://rgoswami.me/posts/poetry-direnv/
    layout_poetry() {
      if [[ ! -f pyproject.toml ]]; then
        log_error 'No pyproject.toml found. Use `poetry new` or `poetry init` to create one first.'
        exit 2
      fi

      # create venv if it doesn't exist
      poetry run true

      export VIRTUAL_ENV=$(poetry env info --path)
      export POETRY_ACTIVE=1
      PATH_add "$VIRTUAL_ENV/bin"
    }
  '';

  home.file.".config/zsh/fzf-tab".source = pkgs.runCommand "fzf-tab-no-module" { } ''
    mkdir -p $out
    cp -r ${pkgs.zsh-fzf-tab}/share/fzf-tab/. $out/
    chmod -R u+w $out
    rm -rf $out/modules
  '';

  home.file.".config/zsh/plugins.zsh".text = ''
    source $HOME/.config/zsh/fzf-tab/fzf-tab.plugin.zsh
    source ${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    source ${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
  '';

  home.file.".npmrc".text = ''
    prefix=${config.home.homeDirectory}/.local
  '';

  home.file.".vimrc".source = ./dotfiles/vimrc;
  programs.tmux = {
    enable = true;
    package = null;
    sensibleOnTop = true;
    plugins = with pkgs.tmuxPlugins; [
      sensible
      vim-tmux-navigator
      onedark-theme
    ];
    extraConfig = builtins.readFile ./dotfiles/tmux/tmux.conf;
  };
  programs.zellij = {
    enable = true;
    extraConfig = builtins.readFile ./dotfiles/zellij/config.kdl;
  };

  home.packages = with pkgs; [
    # --- 构建 / 运行时 ---
    uv
    nodejs_24
    typescript
    go_latest
    clang-tools
    bun

    # formatter / lsp
    prettier
    eslint
    # vscode-eslint-language-server 等 vscode 系 LSP
    vscode-langservers-extracted
    typescript-language-server
    astro-language-server
    svelte-language-server
    vue-language-server
    tailwindcss-language-server
    yaml-language-server
    systemd-lsp
    taplo
    lua-language-server
    neocmakelsp
    nixd
    nixfmt
    gopls
    ruff
    basedpyright
    just-lsp
    tinymist
    dockerfile-language-server
    docker-compose-language-service

    # --- 开发工具 ---
    just
    git-lfs
    nvimpager
    neovim
    tea
    lldb
    lld
    cmake
    ninja
    pkg-config
    ansible
    devenv

    air
    entr

    packwiz

    aoc-cli

    # --- 其他工具 ---
    ffmpeg
    pandoc
    ripgrep
    fd
    btop
    fzf
    yazi
    starship
    imagemagick
    chafa
    timg
    python3Packages.vncdotool
  ];
}
