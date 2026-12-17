# NetworkManager, firewall, and the DNS design. They are coupled, so they live together.
#
# DNS POLICY (a deliberate decision, see docs/SECURITY.md): there is NO plaintext DNS
# anywhere. dnscrypt-proxy has no bootstrap resolvers and ignores the system resolver;
# it talks only to two pinned DNSCrypt providers. A signed resolver list is vendored in
# this repo so the very first start needs no lookup at all; afterwards the list refreshes
# itself through the encrypted resolvers. Consequence: captive-portal networks will not
# work. This machine is assumed to sit on a trusted network.
{ pkgs, ... }:

{
  networking.networkmanager = {
    enable = true;
    dns = "none";                          # dnscrypt-proxy owns DNS: no DHCP-supplied DNS
    wifi.macAddress = "random";
  };
  networking.modemmanager.enable = false;  # no 3G/4G modems
  networking.dhcpcd.enable = false;        # NetworkManager has its own DHCP client
  systemd.services.NetworkManager-wait-online.enable = false;   # faster boot

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ ];
    allowedUDPPorts = [ ];
    allowPing = false;
    logRefusedConnections = true;
    logRefusedPackets = false;
  };

  networking.nameservers = [ "127.0.0.1" "::1" ];
  services.resolved.enable = false;

  services.dnscrypt-proxy = {
    enable = true;
    upstreamDefaults = false;              # only the settings below; nothing inherited
    settings = {
      listen_addresses = [ "127.0.0.1:53" "[::1]:53" ];

      # Two independent providers (different operators and jurisdictions).
      server_names = [ "adguard-dns-unfiltered" "dnscry.pt-singapore-ipv4" ];
      ipv4_servers = true;
      ipv6_servers = false;
      dnscrypt_servers = true;
      doh_servers = false;
      odoh_servers = false;
      require_dnssec = true;
      require_nolog = true;
      require_nofilter = true;

      bootstrap_resolvers = [ ];           # no plaintext bootstrap
      ignore_system_dns = true;
      netprobe_timeout = 60;
      netprobe_address = "94.140.14.140:5443";   # a pinned DNSCrypt endpoint, not a plaintext probe

      cache = true;
      cache_size = 4096;

      sources.public-resolvers = {
        urls = [
          "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/master/v3/public-resolvers.md"
          "https://download.dnscrypt.info/resolvers-list/v3/public-resolvers.md"
        ];
        minisign_key = "RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3";
        cache_file = "/var/lib/dnscrypt-proxy/public-resolvers.md";
        refresh_delay = 72;
        cache_ttl = 168;
      };
    };
  };

  # First start only: seed the resolver cache from the vendored, signature-verified list.
  # To refresh the vendored copy (optional): download both files from the URLs above into
  # core/dnscrypt/ and rebuild.
  systemd.services.dnscrypt-proxy.preStart = ''
    cache="/var/lib/dnscrypt-proxy/public-resolvers.md"
    if [ ! -s "$cache" ]; then
      ${pkgs.minisign}/bin/minisign \
        -Vm ${./dnscrypt/public-resolvers.md} \
        -x ${./dnscrypt/public-resolvers.md.minisig} \
        -P "RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3"
      ${pkgs.coreutils}/bin/install -m 0644 ${./dnscrypt/public-resolvers.md} "$cache"
    fi
  '';
}
