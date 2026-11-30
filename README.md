
# File Integrity Monitoring System (FIM)

## Project Overview

A Linux-based File Integrity Monitoring System developed
using Bash scripting and SHA-256 hashing to detect
unexpected file modifications, deletions and newly
created files.

The project demonstrates SOC monitoring, security event
logging, incident detection, automated reporting and
incident recovery in a controlled Ubuntu environment.

## Objectives

- Establish a trusted file integrity baseline.
- Detect unexpected file modifications.
- Identify deleted and newly created files.
- Classify security events by severity.
- Maintain timestamped security logs.
- Generate TXT and CSV security reports.
- Automate monitoring using systemd.
- Verify file integrity after incident recovery.

## Technologies Used

- Ubuntu Linux
- Bash Shell Scripting
- SHA-256 Hashing
- AWK and Grep
- Systemd Services and Timers
- VMware Workstation
- Linux File Permissions

## Key Features

- SHA-256 based integrity verification
- File modification detection
- File deletion detection
- New file detection
- Color-coded terminal alerts
- Severity-based event classification
- Persistent timestamped security logs
- Automated TXT and CSV reports
- User-level systemd automation
- Restricted baseline and report permissions
- Incident simulation and recovery testing

## Project Architecture

Monitored Files
    |
    v
SHA-256 Baseline Comparison
    |
    v
File Integrity Detection Engine
    |
    v
Severity Classification
    |
    v
Persistent Security Logs
    |
    v
TXT and CSV Security Reports

## Project Structure

    file-integrity-monitor/
    |-- baseline/
    |   `-- baseline.sha256
    |-- monitored_files/
    |-- scripts/
    |   |-- fim_monitor.sh
    |   `-- generate_report.sh
    |-- systemd/
    |   |-- fim-monitor.service
    |   `-- fim-monitor.timer
    |-- logs/
    |-- reports/
    |-- tests/
    |-- screenshots/
    |-- docs/
    |-- .gitignore
    `-- README.md

## Severity Classification

| Event | Severity |
|-------|----------|
| File Deleted | HIGH |
| File Modified | MEDIUM |
| New File | MEDIUM |
| File Unchanged | INFO |
| Scan Failure | ERROR |

Severity levels are predefined for this laboratory
environment.

## Usage

Run the following commands from the project directory.

### Configure Script Permissions

    chmod +x scripts/*.sh

### Verify Trusted Baseline

    sha256sum -c baseline/baseline.sha256

### Execute File Integrity Scan

    ./scripts/fim_monitor.sh

### Generate Security Reports

    ./scripts/generate_report.sh

### View Security Logs

    cat logs/fim_events.log

### Filter High-Severity Events

    grep ' | HIGH | ' logs/fim_events.log

## Automated Monitoring

The project includes a user-level systemd service and
timer configured to perform integrity scans approximately
every 60 seconds.

Place the project in ~/file-integrity-monitor before
installing the supplied systemd configurations.

    mkdir -p ~/.config/systemd/user
    cp systemd/*.service ~/.config/systemd/user/
    cp systemd/*.timer ~/.config/systemd/user/
    systemctl --user daemon-reload
    systemctl --user enable --now fim-monitor.timer

Verify the timer:

    systemctl --user status fim-monitor.timer

View service logs:

    journalctl --user -u fim-monitor.service

Disable automated monitoring:

    systemctl --user disable --now fim-monitor.timer

## Incident Simulation

Three security scenarios were simulated using fictional
company files in an isolated laboratory environment.

1. Modification of server configuration.
2. Deletion of a security policy file.
3. Creation of an unexpected script.

## Detection Test Results

| Test Case | Result |
|-----------|--------|
| Clean baseline scan | Passed |
| File modification detection | Passed |
| File deletion detection | Passed |
| New file detection | Passed |
| Severity classification | Passed |
| TXT report generation | Passed |
| CSV report generation | Passed |

Additional integration checks include systemd automation
and restoration of the original trusted files.

## Exit Codes

| Code | Description |
|------|-------------|
| 0 | No integrity violations detected |
| 1 | Integrity violation detected |
| 2 | Scan error or incomplete scan |

## Security Applications

- Security Operations Center monitoring
- Endpoint integrity verification
- Configuration tampering detection
- Security incident investigation
- Compliance monitoring
- Security auditing

## Limitations

- Monitoring is limited to regular files directly inside
  the monitored directory.
- Repeated detections are recorded as separate events.
- File changes between scheduled scans may be missed.
- Baseline and logs are not cryptographically authenticated.
- Log rotation is not implemented.
- Arbitrary filenames containing special delimiters are
  not fully supported.
- User-level monitoring depends on the systemd user session.
- Integrity changes do not necessarily indicate malicious
  activity.

## Future Enhancements

- Recursive directory monitoring
- Real-time monitoring using inotify
- Email and webhook notifications
- SIEM integration
- Centralized security dashboard
- Cryptographically protected baseline
- Automated log rotation
- Incident deduplication

## Disclaimer

This project was developed for educational and defensive
cybersecurity purposes. All security incidents were
simulated using fictional files in an isolated lab.

## Author

Ritu Bellary

Cybersecurity | SOC | Blue Team | Linux Security
