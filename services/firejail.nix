# Firejail is OFF by default. It installs a setuid-root binary, which is real
# attack surface, and with no application wrapped it protects nothing. Enable it
# (add to services/default.nix) only together with the first wrapped app, e.g.:
#   programs.firejail.wrappedBinaries.librewolf = {
#     executable = "${pkgs.librewolf}/bin/librewolf";
#     profile = "${pkgs.firejail}/etc/firejail/librewolf.profile";
#   };
{ ... }:

{
  programs.firejail.enable = true;
}
