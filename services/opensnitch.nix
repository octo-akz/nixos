# OpenSnitch: per-application outbound firewall. DefaultAction is "deny"; the rules below
# are the minimum that keeps the system working, and the UI (home/apps/privacy.nix)
# asks about anything else. These rules encode the DNS design in core/network.nix: if you
# change a resolver there, change its rule here.
{ lib, pkgs, ... }:

{
  services.opensnitch = {
    enable = true;

    settings = {
      DefaultAction = "deny";
    };
  };

  services.opensnitch.rules = {
    # Allow local IPv4 communication.
    "000-allow-localhost-v4" = {
      name = "000-allow-localhost-v4";
      enabled = true;
      precedence = true;
      action = "allow";
      duration = "always";

      operator = {
        type = "network";
        operand = "dest.network";
        sensitive = false;
        data = "127.0.0.0/8";
      };
    };

    # Allow local IPv6 communication.
    "001-allow-localhost-v6" = {
      name = "001-allow-localhost-v6";
      enabled = true;
      precedence = true;
      action = "allow";
      duration = "always";

      operator = {
        type = "network";
        operand = "dest.network";
        sensitive = false;
        data = "::1/128";
      };
    };

    # Allow DNSCrypt to AdGuard Unfiltered: 94.140.14.140:5443.
    "002-allow-dnscrypt-adguard" = {
      name = "002-allow-dnscrypt-adguard";
      enabled = true;
      action = "allow";
      duration = "always";

      operator = {
        type = "list";
        operand = "list";

        list = [
          {
            type = "regexp";
            operand = "process.path";
            sensitive = false;
            data = "^/nix/store/[^/]+-dnscrypt-proxy-[^/]+/bin/dnscrypt-proxy$";
          }
          {
            type = "simple";
            operand = "dest.ip";
            sensitive = false;
            data = "94.140.14.140";
          }
          {
            type = "simple";
            operand = "dest.port";
            sensitive = false;
            data = "5443";
          }
          {
            type = "regexp";
            operand = "protocol";
            sensitive = false;
            data = "^(tcp|udp)$";
          }
        ];
      };
    };

    # Allow systemd-timesyncd to communicate using NTP.
    "003-allow-systemd-timesyncd-ntp" = {
      name = "003-allow-systemd-timesyncd-ntp";
      enabled = true;
      action = "allow";
      duration = "always";

      operator = {
        type = "list";
        operand = "list";

        list = [
          {
            type = "simple";
            operand = "process.path";
            sensitive = false;
            data = "${lib.getBin pkgs.systemd}/lib/systemd/systemd-timesyncd";
          }
          {
            type = "simple";
            operand = "dest.port";
            sensitive = false;
            data = "123";
          }
          {
            type = "simple";
            operand = "protocol";
            sensitive = false;
            data = "udp";
          }
        ];
      };
    };

    # Allow DNSCrypt to dnscry.pt Singapore: 157.20.105.115:443.
    "004-allow-dnscrypt-singapore" = {
      name = "004-allow-dnscrypt-singapore";
      enabled = true;
      action = "allow";
      duration = "always";

      operator = {
        type = "list";
        operand = "list";

        list = [
          {
            type = "regexp";
            operand = "process.path";
            sensitive = false;
            data = "^/nix/store/[^/]+-dnscrypt-proxy-[^/]+/bin/dnscrypt-proxy$";
          }
          {
            type = "simple";
            operand = "dest.ip";
            sensitive = false;
            data = "157.20.105.115";
          }
          {
            type = "simple";
            operand = "dest.port";
            sensitive = false;
            data = "443";
          }
          {
            type = "regexp";
            operand = "protocol";
            sensitive = false;
            data = "^(tcp|udp)$";
          }
        ];
      };
    };

    # Allow DNSCrypt to refresh its resolver list from GitHub.
    "005-allow-dnscrypt-github-update" = {
      name = "005-allow-dnscrypt-github-update";
      enabled = true;
      action = "allow";
      duration = "always";

      operator = {
        type = "list";
        operand = "list";

        list = [
          {
            type = "regexp";
            operand = "process.path";
            sensitive = false;
            data = "^/nix/store/[^/]+-dnscrypt-proxy-[^/]+/bin/dnscrypt-proxy$";
          }
          {
            type = "simple";
            operand = "dest.host";
            sensitive = false;
            data = "raw.githubusercontent.com";
          }
          {
            type = "simple";
            operand = "dest.port";
            sensitive = false;
            data = "443";
          }
          {
            type = "simple";
            operand = "protocol";
            sensitive = false;
            data = "tcp";
          }
        ];
      };
    };

    # Allow DNSCrypt to refresh its resolver list from dnscrypt.info.
    "006-allow-dnscrypt-dnscrypt-info-update" = {
      name = "006-allow-dnscrypt-dnscrypt-info-update";
      enabled = true;
      action = "allow";
      duration = "always";

      operator = {
        type = "list";
        operand = "list";

        list = [
          {
            type = "regexp";
            operand = "process.path";
            sensitive = false;
            data = "^/nix/store/[^/]+-dnscrypt-proxy-[^/]+/bin/dnscrypt-proxy$";
          }
          {
            type = "simple";
            operand = "dest.host";
            sensitive = false;
            data = "download.dnscrypt.info";
          }
          {
            type = "simple";
            operand = "dest.port";
            sensitive = false;
            data = "443";
          }
          {
            type = "simple";
            operand = "protocol";
            sensitive = false;
            data = "tcp";
          }
        ];
      };
    };

  };
}
