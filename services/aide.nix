# AIDE: integrity check of /etc, /boot and /root. On NixOS these legitimately change on
# rebuilds, so the workflow is: read the weekly report, and after a change you caused,
# promote the new database. The Nix store is covered separately by `nix store verify --all`.
#
# One-time setup after install:
#   sudo aide --config /etc/aide.conf --init
#   sudo mv /var/lib/aide/aide.db.new /var/lib/aide/aide.db
# After a legitimate change: aide --config /etc/aide.conf --update, review, then move
# aide.db.new over aide.db again.
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.aide ];

  systemd.tmpfiles.rules = [ "d /var/lib/aide 0700 root root - -" ];

  environment.etc."aide.conf".text = ''
    database_in=file:/var/lib/aide/aide.db
    database_out=file:/var/lib/aide/aide.db.new
    gzip_dbout=yes
    verbose=5
    report_url=stdout

    NORMAL = p+i+n+u+g+s+m+c+sha256
    # /boot is FAT: it fakes inode numbers and ctime, so they are left out there.
    FATFS = p+u+g+s+m+sha256

    /etc NORMAL
    /boot FATFS
    /root NORMAL

    !/etc/mtab
    !/etc/resolv.conf
    !/etc/hostname
    !/etc/hosts
  '';

  systemd.services.aide-check = {
    description = "AIDE file integrity check";
    unitConfig.ConditionPathExists = "/var/lib/aide/aide.db";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.aide}/bin/aide --config=/etc/aide.conf --check";
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = "read-only";
      PrivateTmp = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      RestrictSUIDSGID = true;
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };

  systemd.timers.aide-check = {
    description = "Weekly AIDE integrity check";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
      Unit = "aide-check.service";
    };
  };
}
