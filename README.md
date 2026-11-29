# Linux System Administration & Automation Toolkit

Capstone project for SECSE002 - Linux System & Shell Scripting Lab (MCA, Semester I).
A menu-driven Bash toolkit that automates backup, monitoring, log analysis,
process/service/disk analysis and safe maintenance.

## Prerequisites
- Ubuntu/Linux terminal (tested on WSL2 Ubuntu)
- Bash and these utilities: tar, gzip, ps, free, df, du, grep, awk, sed, find, sort, date, git
- Optional: systemctl (service checks) and cron (scheduled maintenance)

## Setup

    git clone https://github.com/diyaposwal/Linux_Admin_Toolkit.git
    cd Linux_Admin_Toolkit
    chmod +x *.sh

## Run

    ./dashboard.sh

## Project structure

    Linux_Admin_Toolkit/
    |-- dashboard.sh         main menu
    |-- backup.sh            backup and restore
    |-- monitor.sh           live system dashboard
    |-- log_analyzer.sh      log analysis
    |-- process_monitor.sh   process, service and disk analysis
    |-- maintenance.sh       safe maintenance tasks
    |-- sample_data/         sample logs and StudentFiles (test data)
    |-- backups/ restored/ reports/ logs/
    `-- README.md

## Modules

| Menu | Script | What it does | Expected input |
|---|---|---|---|
| 1 | backup.sh backup | Timestamped .tar.gz backup of a directory, activity logged | source dir (sample_data/StudentFiles), destination (Enter = default) |
| 2 | backup.sh restore | Lists backups, verifies archive, restores to restored/ without overwriting | backup number |
| 3 | monitor.sh | CPU %, memory, disk, uptime, load, threshold warnings | none |
| 4 | log_analyzer.sh | Counts errors/warnings, shows latest 5, saves report | log path (Enter = sample_data/sample_log.txt) |
| 5 | process_monitor.sh | Process list, top 5, process search, service status | sub-option, name |
| 6 | process_monitor.sh disk | Disk usage, 80% threshold, largest dirs/files | directory (Enter = sample_data) |
| 7 | maintenance.sh | Dry-run scan, confirmed cleanup to review folder, log archiving, report | sub-option, y/n |
| 8 | all of the above | Complete system report saved in reports/ | none |
| 9 | - | Lists and opens saved reports and logs | file name |
| 10 | - | Exit | none |

## Safety
- Backup, restore and cleanup work only on project/sample folders.
- Restore never overwrites an existing folder.
- Cleanup only moves files from sample_data/demo_tmp to a review folder after confirmation. No rm -rf, dd or mkfs is used.

## Scheduled task (cron)

    sudo service cron start
    (crontab -l 2>/dev/null; echo "*/2 * * * * cd /path/to/Linux_Admin_Toolkit && ./maintenance.sh auto >> logs/cron_output.txt 2>&1") | crontab -

## Platform note
On WSL without systemd, service checks fall back to a process-based check.

## Testing
Each script was checked with bash -n and tested with valid and invalid inputs
(missing folder, invalid archive, empty log, missing process/service, invalid menu choice).
