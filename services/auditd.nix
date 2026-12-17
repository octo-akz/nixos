# Linux Audit: kernel audit events and the audit daemon. No custom rules are loaded yet.
# The ordering below is a validated fix: without it audit-rules-nixos could run before
# auditd, and its rules were lost at boot (see deferred/security-monitor/archive/).
{ ... }:

{
  security.audit = {
    enable = true;
    failureMode = "printk";
    backlogLimit = 1024;
    rateLimit = 0;
  };
  security.auditd.enable = true;

  systemd.services.audit-rules-nixos = {
    requires = [ "auditd.service" ];
    after = [
      "systemd-tmpfiles-setup.service"
      "auditd.service"
    ];
  };
}
