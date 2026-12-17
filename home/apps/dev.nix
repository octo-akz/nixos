# Programming. Global toolchains for daily use; for per-project versions add a
# flake.nix and `use flake` in .envrc (direnv is enabled). Project databases and
# queues belong in rootless containers or project processes, not here.
{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    lfs.enable = true;
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = with pkgs; [
    go rustc cargo nodejs_22 python3
    gopls rust-analyzer typescript-language-server
    gofumpt gotools rustfmt prettier stylua
    gcc cmake pkg-config gdb
    lazygit
  ];
}
