## Users and groups

CloudByte runs with twelve staff across three teams: Engineering, Marketing, and Operations. Each team has its own group, and two Operations staff also sit in the `admins` group for sysadmin work. Every user has a standard home directory and a shell login.

| Username | Full name | Group(s) | Department |
|---|---|---|---|
| alice | Alice Tan | engineering | Engineering |
| bob | Bob Patel | engineering | Engineering |
| carol | Carol O'Sullivan | engineering | Engineering |
| dave | Dave Yamamoto | engineering | Engineering |
| emma | Emma Kowalski | marketing | Marketing |
| frank | Frank Nguyen | marketing | Marketing |
| grace | Grace Okafor | marketing | Marketing |
| henry | Henry Mendez | operations | Operations |
| iris | Iris Brennan | operations | Operations |
| jack | Jack Hossain | operations | Operations |
| kate | Kate Reilly | operations, admins | Operations |
| leo | Leo Costa | operations, admins | Operations |

| Group | Members | Access |
|---|---|---|
| engineering | alice, bob, carol, dave | Read/write to `/shared/engineering` |
| marketing | emma, frank, grace | Read/write to `/shared/marketing` |
| operations | henry, iris, jack, kate, leo | Read/write to `/shared/operations` |
| admins | kate, leo | Write to `/shared/company-docs` and `/logs/reports`; read dropbox submissions |

Admins post to the company notice board and reports directories and triage the dropbox; team members write only to their own folder. Least-privilege as usual.


## Server overview

CloudByte server runs on Amazon Linux 2023. It's designed to avoid unauthorized content management. Each user has a working group assigned to them that provides access to their respective working group shared folder.
A backup system is in place that periodically saves the entire content from the `/shared/` folder into `shared/backups` - `shared/backups` is, obviously, excluded from the backup routine.

## Server Layout

| Path                  | Owner:Group        | Mode   | What's special |
|-----------------------|--------------------|--------|----------------|
| `/shared/engineering` | `root:engineering` | `2770` | setgid set |
| `/shared/marketing`   | `root:marketing`   | `2770` | setgid set |
| `/shared/operations`  | `root:operations`  | `2770` | setgid set |
| `/shared/dropbox`     | `root:admins`      | `1773` | sticky bit; others can write but not list |
| `/shared/backups`     | `root:admins`      | `2770` | setgid;

## Scripts Invetory

CloudByte server has a couple of scripts to manage user ondboarding and backups.
All CloudByte scripts live under `/host/scripts/`

========= Scripts List ==========

`scripts/onboard-user.sh` - Creates new users into the system based on data provided via CSV OR by manually typing user name, group and full name. Each user is created with a default password that must be changed on first login. 

Usage: sudo bash onboard-user.sh                              # interactive
Usage: sudo bash onboard-user.sh --csv path/to/new-hires.csv
Usage: sudo bash onboard-user.sh --dry-run                    # combinable
--------------------------------------------------------------------------------------- x

`scripts/backup-shared.sh` - Compresses the entirety of the `/shared/`directory into a tarball and places it under `/shared/backups` with the respective creation time.

Usage: sudo bash backup-shared.sh
--------------------------------------------------------------------------------------- x

`scripts/cleanup-backups.sh` - Cleans up backup files older than seven days.

sudo bash cleanup-backups.sh
--------------------------------------------------------------------------------------- x


`scripts/restore-backup.sh` - Restores a selected backup tarball and deploys it at `/tmp/`. It does not allow for deployment under `/shared/` to avoid overriding non-backedup files.

Usage: sudo bash scripts/restore-backup.sh
--------------------------------------------------------------------------------------- x


## Scheduled jobs

| Script                       | Schedule    | Log file                         |
|------------------------------|-------------|----------------------------------|
| `scripts/backup-shared.sh`   | `0 2 * * *` | `/var/log/cloudbyte-backup.log`  |
| `scripts/cleanup-backups.sh` | `0 3 * * 0` | `/var/log/cloudbyte-cleanup.log` |

## Common operations

Add new user:               bash onboard-user.sh

Verify logs:                cat `/var/log/cloudbyte-onboarding.log`
                            cat `/var/log/cloudbyte-backup.log`
                            cat `/var/logcloudbyte-cleanup.log`

Run unscheduled backup:     bash backup-shared.sh
Restore backup:             bash restore-backup.sh

## Self-checks

There are a couple of scripts to verify the server integrity.

/host
|--/verify-backup.sh
|--/verify-foundations.sh
|--/verify-oboarding.sh
|--/verify-permissions.sh