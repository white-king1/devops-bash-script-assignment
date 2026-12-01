
# DevOps Bash Assignment

Three practical bash scripts for common DevOps tasks:

| Script | Problem Solved |
|---|---|
| `file_cleanup.sh` | Archives or deletes files older than X days |
| `db_maintenance.sh` | Automates DB dump, optimize, and dump rotation |
| `backup_home.sh` | Timestamped tar.gz backups with 7-day rotation |

## Usage

### file_cleanup.sh
```bash
./file_cleanup.sh <target_dir> <days> [archive|delete]
./file_cleanup.sh /tmp 30 archive

#db_maitenance.sh
bash -n db_maintenance.sh && echo "Syntax OK"

#backup_home.sh
SOURCE=/home/ubuntu/data DEST=/tmp/backups DAYS_TO_KEEP=7 ./backup_home.sh

#Cron Examples
0 2 * * * DB_NAME=mydb DB_USER=root DB_PASS=secret /home/ubuntu/devops-bash-assignment/db_maintenance.sh
0 3 * * * SOURCE=/home/ubuntu/data /home/ubuntu/devops-bash-assignment/backup_home.sh


