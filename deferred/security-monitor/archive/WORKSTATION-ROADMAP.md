# NixOS 26.11 Workstation — Project Roadmap

> **Project status:** Architecture and configuration development in progress.
>
> **Target:** A fresh, secure, fast, reliable and maintainable NixOS 26.11 workstation.
>
> **Primary principle:** Build a reproducible system that works reliably without requiring constant maintenance or troubleshooting.

---

## 1. Project Goals

Build a complete daily-driver Linux workstation optimized for:

- Heavy programming and development.
- General browsing and productivity.
- Media consumption.
- Strong security and privacy.
- Excellent desktop integration.
- Low resource consumption.
- Long-term maintainability.
- Reproducible installation and recovery.

The system should be powerful without becoming unnecessarily complicated.

### Design priorities

1. Reliability and stability.
2. Security and privacy.
3. Performance and responsiveness.
4. Reproducibility.
5. Maintainability.
6. Desktop usability.
7. Controlled customization.

Avoid unnecessary services, excessive hardening that creates usability problems, and complicated solutions without a clear benefit.

---

## 2. Installation and Data Strategy

The target is a completely fresh NixOS 26.11 installation.

This is not an upgrade or migration of the existing operating system.

### Fresh installation requirements

- Recreate the operating system from scratch.
- Recreate the home environment.
- Reinstall and configure applications.
- Recreate services and system configuration.
- Do not migrate the old `/var/lib` or legacy application state.
- Do not depend on manually preserved configuration or hidden system state.
- Restore only selected personal files and data from backups.

### Storage architecture

- LUKS encryption.
- ext4 filesystem for the root installation.
- EFI system partition using VFAT.
- No Btrfs snapshot dependency.
- Repository remains the authoritative source for system configuration.

### Backup strategy

- Preserve existing backups.
- Maintain the separate Vorta backup.
- Restore personal files selectively.
- Verify backup integrity before relying on restored data.
- Document recovery procedures.

---

## 3. System Architecture

### Base system

- NixOS 26.11 stable.
- Flakes for reproducible configuration.
- Home Manager 26.11.
- Modular Nix configuration.
- Declarative system and user configuration.

### Desktop environment

- Niri compositor.
- Noctalia shell 5.6.0.
- Wayland.
- greetd with tuigreet.
- Wayland-compatible application portals.
- GTK and Qt integration.
- Consistent fonts, themes and cursors.

### Audio

- PipeWire.
- WirePlumber.
- ALSA compatibility.
- PulseAudio compatibility where needed.

### Networking

- NetworkManager.
- dnscrypt-proxy with maintained public resolver configuration.
- OpenSnitch for network monitoring and control.
- Explicit firewall policy.
- Avoid unnecessary exposed services.

### Applications

- Native Nix packages as the default.
- Flatpak selectively for applications where it offers a practical advantage.
- Rootless containers where useful.
- Keep application configuration declarative where possible.

### Development environment

Support development with:

- Python.
- Rust.
- JavaScript and TypeScript.
- PostgreSQL.
- Redis.
- Node.js.
- Docker-compatible container workflows.
- Git.
- VS Code and terminal-based development tools.

Use project-specific development shells instead of unnecessarily installing every development dependency globally.

---

## 4. Repository and Configuration Structure

The Git repository is the source of truth.

Expected organization:

- `flake.nix` and `flake.lock`: inputs, outputs and reproducibility.
- `hosts/`: machine-specific configuration.
- `modules/`: reusable system modules.
- `home/`: Home Manager configuration.
- `niri/`: Niri configuration.
- `tests/`: isolated testing environments.
- `docs/`: architecture, roadmap and investigation reports.

### Configuration principles

- Keep modules focused and understandable.
- Separate host-specific settings from reusable modules.
- Avoid duplicated configuration.
- Use explicit options and dependencies.
- Document non-obvious decisions.
- Keep secrets out of Git.
- Pin and review external inputs.
- Avoid relying on imperative post-install configuration.

### Change management

Before making changes:

1. Inspect the relevant files.
2. Understand existing configuration.
3. Make a narrowly scoped change.
4. Evaluate the affected Nix expressions.
5. Review generated configuration.
6. Build before activation.

Do not activate an unverified candidate configuration on the existing host.

Preserve staged and unstaged Git changes. Never stage, commit, reset or discard changes without explicit approval.

---

## 5. Security Architecture

Security should be layered, practical and maintainable.

### Core security

- LUKS disk encryption.
- Restricted administrative privileges.
- Secure sudo configuration.
- Root account locked where appropriate.
- Firewall enabled.
- Minimal exposed services.
- Secure systemd service defaults.
- Regular security updates.
- Sensible kernel hardening.

### Security tools

| Component | Purpose |
|---|---|
| AppArmor | Mandatory access control |
| OpenSnitch | Network connection monitoring and control |
| Linux Audit | Security-relevant system event auditing |
| AIDE | File integrity monitoring |
| Firejail | Application sandboxing where appropriate |
| ClamAV | Malware scanning |
| systemd hardening | Service isolation and privilege reduction |
| journald | Centralized local system logs |

Avoid installing security tools merely for appearance. Each component must have a defined role, configuration, verification procedure and maintenance plan.

### Security validation

Verify:

- Services start correctly.
- Policies are actually enforced.
- Logs are retained.
- Failures are visible.
- Rules do not break normal desktop operation.
- Security tools do not introduce unacceptable resource overhead.

---

## 6. Linux Audit — Startup Ordering Investigation

**Status: Startup-ordering correction implemented and build-verified.**

An investigation identified an audit startup coordination problem.

### Original VM findings

The original VM experienced Linux Audit event loss during startup.

Historical kernel logs recorded:

- `audit_lost=33`
- `audit_lost=34`
- `audit_lost=35`
- `kauditd hold queue overflow`

The observed loss events occurred shortly before auditd reported that it was listening for events.

The original systemd unit configuration also showed that the NixOS audit rules service was not explicitly ordered after auditd.

### Corrected configuration

The production module now includes:

```nix
systemd.services.audit-rules-nixos = {
  requires = [ "auditd.service" ];
  after = [
    "systemd-tmpfiles-setup.service"
    "auditd.service"
  ];
};
```

This establishes an explicit dependency on auditd and ensures the audit rules service starts after it.

### Isolated VM validation

A separate audit test VM was created to investigate the change without modifying the production host.

Two consecutive normal boots with the corrected ordering showed:

- auditd successfully started.
- Audit rules loaded after auditd.
- `auditctl` reported zero lost events.
- Backlog returned to zero.
- No `audit_lost` or `kauditd hold queue overflow` messages appeared.
- The kernel tracing probes recorded no `audit_log_lost` calls.

The test VM also showed early `kauditd_hold_skb` calls returning `-111` before auditd became ready. These calls alone do not establish that audit records were lost.

### Production validation

The production configuration was evaluated and built successfully.

Verified:

- The generated audit rules unit contains `Requires=auditd.service`.
- The generated unit contains `After=auditd.service`.
- The complete NixOS system derivation evaluates.
- The complete system build succeeds.

**The existing host configuration has not been activated.**

### Remaining audit work

- Preserve the original VM and its historical evidence.
- Keep the isolated test VM available.
- Document the final investigation results.
- Verify the audit service after the fresh installation.
- Verify audit rules are loaded correctly.
- Monitor `auditctl -s` for lost events and backlog.
- Confirm service health and logging after normal reboots.

Do not conduct deliberate overload testing as part of ordinary validation.

Investigation report:

`docs/reports/AUDIT-STARTUP-ORDERING-INVESTIGATION.md`

---

## 7. Local Security Monitoring System

**Status: Required architectural work — not yet complete.**

Build a local-only, rule-based monitoring system integrated with Niri and Noctalia.

The goal is to make security and system-health problems visible without requiring the user to continuously inspect logs.

### Requirements

- Entirely local operation.
- No cloud services.
- No external monitoring services.
- No AI dependency.
- No autonomous destructive remediation.
- Low resource consumption.
- Actionable notifications.
- Clear logs and investigation procedures.
- Reproducible configuration.

### Existing components to reuse

- OpenSnitch.
- AIDE.
- Linux Audit.
- journald.
- systemd.
- `ss`.
- Existing firewall and networking configuration.

Avoid creating duplicate monitoring systems when an existing component already provides the required information.

### Monitoring categories

#### A. Security service health

Monitor:

- auditd.
- OpenSnitch.
- AppArmor.
- AIDE.
- Firewall.
- Critical systemd services.

Detect unexpected service failures, disabled protection and failed monitoring components.

#### B. Network activity

Monitor:

- Unexpected listening ports.
- Unexpected network connections.
- Changes in listening services.
- Relevant firewall events.
- Unusual connection patterns.

Use OpenSnitch and existing networking tools where possible.

#### C. File integrity and persistence

Monitor important system locations for unexpected changes.

Pay particular attention to:

- Systemd service definitions.
- Systemd timers.
- Startup configuration.
- Privileged executables.
- Important configuration files.
- Other security-sensitive locations.

Use AIDE and appropriate system audit rules.

#### D. Authentication and privilege changes

Monitor:

- Authentication failures.
- Successful privileged access.
- Sudo activity.
- User and group changes.
- Changes to privileged permissions.
- Relevant account configuration changes.

#### E. Application and process behaviour

Identify suspicious or unexpected behaviour using practical, explainable rules.

Avoid excessive process monitoring that produces noise or consumes unnecessary resources.

#### F. System behaviour

Monitor:

- Critical service failures.
- Unexpected resource consumption.
- Disk space problems.
- Relevant kernel errors.
- System instability.

#### G. Monitoring health and event loss

This is mandatory.

The monitoring system must detect when monitoring itself stops working.

Include:

- Audit service health.
- Audit event loss.
- Audit backlog conditions.
- Log collection failures.
- AIDE execution failures.
- OpenSnitch health.
- Missing or stale monitoring results.

A monitoring system that silently stops collecting events is not acceptable.

### Notifications

Integrate notifications with Noctalia and the Niri desktop.

Notifications should:

- Explain what happened.
- Identify the affected component.
- Indicate severity.
- Provide a useful investigation command or log location.
- Avoid repetitive notifications.
- Distinguish warnings from critical events.

### Testing and tuning

Before considering monitoring complete:

1. Verify every monitoring component independently.
2. Test representative security events.
3. Verify event collection and notifications.
4. Test detection of monitoring failures.
5. Review false positives.
6. Tune thresholds and rules.
7. Measure CPU, RAM and disk overhead.
8. Document expected behaviour and troubleshooting.

No automatic destructive remediation.

---

## 8. Desktop Integration and Usability

The workstation should feel cohesive and responsive.

### Niri

- Clean and predictable configuration.
- Consistent keyboard shortcuts.
- Reliable window management.
- Proper application startup.
- Stable monitor and workspace behaviour.

### Noctalia

- System controls.
- Notifications.
- Launcher integration.
- Media controls.
- Power controls.
- Monitoring notifications.
- Consistent visual design.

### Desktop integration

Verify:

- GTK and Qt themes.
- Fonts and icons.
- Clipboard.
- Screenshots.
- Screen locking.
- Idle management.
- Audio controls.
- Bluetooth where required.
- Removable storage.
- File manager integration.
- Browser integration.
- Portals and screen sharing.

Avoid unnecessary visual effects and background services.

---

## 9. Performance and Resource Management

Performance should be measured rather than assumed.

### Priorities

- Fast boot.
- Responsive desktop.
- Low idle CPU usage.
- Sensible RAM usage.
- Efficient application startup.
- Reliable audio and video playback.
- Minimal background services.

### Validation

Measure:

- Boot time.
- Idle memory usage.
- CPU usage.
- Service startup time.
- Disk usage.
- Application responsiveness.
- Monitoring overhead.

Do not sacrifice reliability for insignificant performance gains.

---

## 10. Configuration Validation and Testing

Before the fresh installation, validate the complete configuration.

### Required checks

- Flake evaluation.
- NixOS configuration evaluation.
- Home Manager evaluation.
- Systemd unit generation.
- Security module validation.
- Networking configuration validation.
- Desktop configuration validation.
- Complete system build.

### Testing approach

Use isolated VMs for changes that can affect:

- Boot.
- Security services.
- Linux Audit.
- Networking.
- Systemd dependencies.
- Critical system configuration.

Do not use the existing host as an experimental environment.

### Build policy

A successful evaluation is not the same as a successful build.

A successful build is not the same as a successful boot.

A successful boot is not the same as a fully validated system.

Track these stages separately.

---

## 11. Fresh Installation Checklist

### Before installation

- [ ] Review the complete repository.
- [ ] Confirm the target NixOS release.
- [ ] Verify the flake lock.
- [ ] Validate the hardware configuration.
- [ ] Verify LUKS and ext4 installation design.
- [ ] Verify EFI configuration.
- [ ] Evaluate the complete system.
- [ ] Build the complete system.
- [ ] Review security services.
- [ ] Verify backup availability.
- [ ] Document installation and recovery procedures.

### Installation

- [ ] Boot the NixOS installer.
- [ ] Prepare encrypted storage.
- [ ] Create the EFI system partition.
- [ ] Create the ext4 root filesystem.
- [ ] Mount the installation filesystems.
- [ ] Generate hardware configuration.
- [ ] Install using the repository configuration.
- [ ] Reboot into the new installation.

### First boot

- [ ] Verify LUKS unlocking.
- [ ] Verify bootloader.
- [ ] Verify networking.
- [ ] Verify user login.
- [ ] Verify greetd and tuigreet.
- [ ] Verify Niri.
- [ ] Verify Noctalia.
- [ ] Verify audio.
- [ ] Verify portals.
- [ ] Verify storage.
- [ ] Verify critical systemd services.
- [ ] Verify Linux Audit.
- [ ] Verify firewall and OpenSnitch.
- [ ] Verify AppArmor.
- [ ] Verify logging.
- [ ] Verify backup access.

Do not restore all personal data immediately. First establish that the clean system is stable.

---

## 12. First-Boot Security Verification

After installation, verify the actual running system.

### Linux Audit

Check:

```bash
sudo auditctl -s
```

Confirm:

- Audit is enabled.
- Auditd is running.
- Lost events remain at zero.
- Backlog is healthy.
- Expected rules are loaded.

### AppArmor

Check:

```bash
sudo aa-status
```

Confirm the expected profiles are loaded and enforced.

### systemd

Check:

```bash
systemctl --failed
```

Investigate unexpected failed services.

### Listening services

Check:

```bash
sudo ss -tulpn
```

Review unexpected listening sockets.

### Disk and memory

Check:

```bash
df -h
free -h
```

### Logs

Review relevant boot and service logs.

Do not treat a clean command output as proof that every security control is working. Verify actual policy behaviour.

---

## 13. After-Stabilization Improvements

Only after the core system is stable:

- Complete local security monitoring.
- Tune Noctalia notifications.
- Improve system-health reporting.
- Review resource consumption.
- Improve backup automation.
- Review update and rollback procedures.
- Improve development environments.
- Refine desktop integration.
- Remove unused packages and services.

Prioritize reliability over adding more features.

---

## 14. Maintenance and Update Strategy

Updates should be controlled and reproducible.

### Routine maintenance

- Review NixOS and Home Manager updates.
- Review flake input changes.
- Update dependencies deliberately.
- Evaluate before building.
- Build before activation.
- Keep a known-good generation.
- Verify critical services after updates.
- Maintain backups.

### Recovery

Document:

- Bootloader recovery.
- LUKS recovery.
- NixOS generation rollback.
- Configuration restoration.
- Home data restoration.
- Backup recovery.
- Network recovery.

Never assume that a rollback replaces a backup.

---

## 15. Documentation Requirements

Maintain documentation for:

- Architecture decisions.
- Installation procedure.
- Storage and encryption.
- Repository organization.
- Security configuration.
- Linux Audit investigation.
- Monitoring architecture.
- Monitoring test procedures.
- Backup and recovery.
- Maintenance and updates.
- Troubleshooting.

### Reports currently maintained

- `docs/reports/README.md`
- `docs/reports/NIXOS-26.11-WORKSTATION-PROJECT-REPORT.md`
- `docs/reports/AUDIT-STARTUP-ORDERING-INVESTIGATION.md`

Keep documentation aligned with the actual implementation.

---

## 16. Project Completion Criteria

The project is not complete merely because the configuration builds.

The workstation is ready when:

- [ ] A fresh installation succeeds.
- [ ] No legacy system state is required.
- [ ] Configuration is reproducible from Git.
- [ ] Encrypted storage works correctly.
- [ ] Niri and Noctalia work reliably.
- [ ] Networking and audio work correctly.
- [ ] Critical security services are active.
- [ ] Linux Audit starts with the correct ordering.
- [ ] Audit event loss is monitored.
- [ ] Local security monitoring is implemented and tested.
- [ ] Monitoring failures are detectable.
- [ ] Notifications are useful and actionable.
- [ ] Resource consumption is acceptable.
- [ ] Backup and recovery procedures are verified.
- [ ] Documentation is complete.
- [ ] Routine maintenance is straightforward.

---

## 17. Operating Principles

1. Reliability before novelty.
2. Security without unnecessary complexity.
3. Declarative configuration wherever practical.
4. Reproducibility over manual system changes.
5. Test risky changes in isolated environments.
6. Never activate unverified configurations.
7. Preserve existing work and evidence.
8. Avoid unnecessary services and dependencies.
9. Monitor the health of security monitoring itself.
10. Document important decisions and their reasoning.
11. Keep the system understandable and maintainable.
12. Make changes incrementally.

---

## 18. Current Project Status

| Area | Status |
|---|---|
| Target architecture | Defined |
| Fresh-install strategy | Defined |
| Repository structure | In progress |
| Core NixOS configuration | In progress |
| Desktop configuration | In progress |
| Security configuration | In progress |
| Audit startup investigation | Completed |
| Audit ordering correction | Implemented |
| Production evaluation | Passed |
| Production system build | Passed |
| Production activation | Not performed |
| Local security monitoring | Required, pending |
| Fresh installation | Pending |
| First-boot validation | Pending |
| Recovery verification | Pending |

### Immediate priorities

1. Preserve the validated Linux Audit correction.
2. Continue reviewing the NixOS configuration.
3. Complete the local security monitoring architecture and implementation.
4. Validate the complete configuration.
5. Perform the fresh NixOS 26.11 installation.
6. Verify the system before restoring personal data.
7. Complete monitoring, backup and recovery validation.

---

**End of roadmap**
