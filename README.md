# CloudByte Linux Server Administration Project

## Project Overview

CloudByte is a practical Linux system administration project that demonstrates how to build, configure, automate, deploy, and monitor a multi-user Linux server.

The project was developed using Amazon Linux 2023, Bash scripting, Lima, and AWS EC2. It covers Linux user and group management, file permissions, automated onboarding, backup and restoration, log analysis, system health monitoring, and an integrated administration menu.

The project demonstrates practical Linux administration skills and the automation of routine server management tasks.

## Technical Skills Demonstrated

- Linux server administration (Amazon Linux 2023)
- User, group, and permission management
- Bash scripting and automation
- File ownership, setgid, and sticky-bit permissions
- Automated backups, cleanup, and restoration
- Cron job scheduling
- Linux log generation and analysis
- System health monitoring and reporting
- AWS EC2 deployment and SSH configuration
- File transfer using SCP
- Automated verification and testing
- Git and GitHub version control
- Lima virtual machine management

## Project Structure

```text
cloudbyte-linux-project/
├── data/
│   ├── cloudbyte-users.csv
│   └── new-hires.csv
├── docs/
│   ├── backup-automation-report.md
│   ├── differences-log.txt
│   ├── permissions-test-report.md
│   └── server-setup-log.txt
├── scripts/
│   ├── admin-menu.sh
│   ├── analyse-logs.sh
│   ├── backup-shared.sh
│   ├── cleanup-backups.sh
│   ├── log-generator.sh
│   ├── onboard-user.sh
│   ├── restore-backup.sh
│   └── system-health.sh
├── verify-backup.sh
├── verify-ec2.sh
├── verify-foundations.sh
├── verify-health.sh
├── verify-logs.sh
├── verify-menu.sh
├── verify-onboarding.sh
├── verify-permissions.sh
├── lima-al2023.yaml
└── README.md
```
## Section 1: Server Foundations

Created the CloudByte server environment on Amazon Linux 2023 using Lima.
Added twelve user accounts, four groups, shared team directories, and
company documentation directories with the required permissions.
A verification script checks the users, groups, and directory permissions.

## Section 2: File Management and Permissions

Configured team directories with setgid permissions to ensure new files
inherit the correct team group. Created a shared dropbox with the sticky
bit to prevent users from deleting files owned by others.
Tested hard links, symbolic links, and file ownership.
A permissions test report and verification script document the results.

## Section 3: User Onboarding Automation

Created an automated Bash script at `scripts/onboard-user.sh` to create
user accounts, assign team groups, set temporary passwords, and require
password changes at first login.

The script supports interactive onboarding, CSV-based bulk onboarding,
dry-run mode, duplicate-user protection, and input validation.

Tested the script with three sample users. The onboarding verification
script reported 17 checks passed and 0 failures.



## Section 4: Backup Automation

Created an automated backup script at `scripts/backup-shared.sh`
to create compressed backups of the shared team directories and
company documentation.

Added error handling and cleanup traps to remove incomplete archives
if a backup fails.

Configured daily automated backups at 02:00 using cron.

Created `scripts/cleanup-backups.sh` to remove backup archives older
than seven days. The script supports preview mode to check which
files would be deleted before performing cleanup.

Configured weekly cleanup every Sunday at 03:00.

Backup and cleanup logs are stored separately under `/var/log/`.

Created `verify-backup.sh` to check backup directory permissions,
scripts, archive contents, cron schedules, and service status.

The Section 4 verification script reported 17 checks passed
and 0 failures.
## Section 5: Backup Restoration

Created `scripts/restore-backup.sh` to restore files from previously created backup archives.

Implemented backup restoration as an additional challenge to complement the automated backup and cleanup functionality.

## Section 6: AWS EC2 Deployment

Deployed the CloudByte Linux server to AWS EC2 using Amazon Linux 2023.

Configured SSH access from the local Mac using an SSH alias and a private key.

Recreated the required users, groups, shared directories, ownership, and permissions on the EC2 server.

Transferred project scripts and data files from the local Mac to EC2 using SCP.

Documented the differences between the local Lima environment and the remote EC2 environment in `docs/differences-log.txt`.

Created and ran `verify-ec2.sh` to validate the EC2 deployment. The verification script reported 39 checks passed and 0 failures.

## Section 7: Log Analysis Tools

Created `scripts/log-generator.sh` to generate sample application log entries with four severity levels: INFO, WARN, ERROR, and CRITICAL.

Created `scripts/analyse-logs.sh` to analyse application logs, count severity levels, identify the busiest hour, and list critical events.

Generated reports under `/logs/reports/` and saved scheduled analysis output to `/var/log/cloudbyte-analysis.log`.

Configured cron to run log analysis automatically every hour.

Created `verify-logs.sh` to check the scripts, application log, severity levels, analysis report, and cron configuration.

The Section 7 verification script reported 13 checks passed and 0 failures.
## Section 8: System Health Dashboard

Created `scripts/system-health.sh` to monitor system uptime, load, memory, disk usage, CPU-consuming processes, services, and logged-in users.

Implemented health alerts for high disk usage, zombie processes, and inactive monitored services.

Generated timestamped health reports under `/logs/health-reports/` and configured automatic archiving of reports older than seven days.

Configured cron to run the system health dashboard automatically every two hours. Scheduled output is logged to `/var/log/cloudbyte-health.log`.

Created `verify-health.sh` to validate the health monitoring script, report sections, archive directory, cron configuration, and alert status.

The Section 8 verification script reported 14 checks passed and 0 failures.

## Section 9 – Integration and Polish: Admin Menu

Built a central command-line administration menu to bring the CloudByte Linux tools together in one place.

### Admin Menu Features

- Onboard new users using the onboarding script.
- Run shared-folder backups.
- Preview backup cleanup safely without deleting files.
- Generate application logs.
- Analyse application logs and generate reports.
- Display system health information.

### Safety and Reliability

- Requires root privileges for administrative operations.
- Supports `--help` and `-h` without requiring root.
- Locates the tools directory relative to the menu script.
- Checks whether each tool exists before executing it.
- Handles invalid menu choices.
- Keeps the menu running if an individual tool encounters an error.

### Verification

Added `verify-menu.sh` to test the menu automatically.

Verification result: **8 passed, 0 failed**.

### Files Added

- `scripts/admin-menu.sh` – central administration menu.
- `verify-menu.sh` – automated Section 9 verification script.
