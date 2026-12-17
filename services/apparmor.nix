# AppArmor: kernel LSM + upstream profile set. NixOS ships few profiles, so this confines
# little until you add your own. killUnconfinedConfinables stays off: it terminates
# processes that merely lack a profile.
{ pkgs, ... }:

{
  security.apparmor = {
    enable = true;
    killUnconfinedConfinables = false;
    packages = [ pkgs.apparmor-profiles ];
  };
  environment.systemPackages = [ pkgs.apparmor-utils ];
}
