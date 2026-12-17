# Accounts, sudo, password quality.
{ config, pkgs, ... }:

{
  programs.fish.enable = true;             # login shell must exist system-wide

  users.users.akz = {
    isNormalUser = true;
    description = "akz";
    extraGroups = [ "wheel" "networkmanager" ];
    shell = pkgs.fish;
  };
  users.users.root.hashedPassword = "!";   # root login locked; use sudo

  security.sudo = {
    enable = true;
    execWheelOnly = true;
    extraConfig = ''
      Defaults timestamp_timeout=5
      Defaults passwd_timeout=1
      Defaults lecture=never
      Defaults logfile=/var/log/sudo.log
    '';
  };

  # Applies only when a password is changed.
  security.pam.services.passwd.rules.password.pwquality = {
    control = "required";
    modulePath = "${pkgs.libpwquality}/lib/security/pam_pwquality.so";
    order = config.security.pam.services.passwd.rules.password.unix.order - 10;
    settings = {
      retry = 3;
      minlen = 12;
      dcredit = -1;
      ucredit = -1;
      lcredit = -1;
      ocredit = -1;
      difok = 5;
    };
  };
}
