# KINI / TalentSphere: production database update and backend deployment

Prepared 2026-12-17. **Nothing in this guide has been run on production.** The script and the backend changes
were tested only on an isolated local MySQL 8.4.9 loaded with a copy of the **2026-11-19** live backup.
Production may have changed since then, so the script is **pending production verification**: always run step 4
(check-only) first and read its output before applying anything.

Placeholders: `<db-host>`, `<db-user>`, `<backup-dir>`, `<public-host>`. Never paste passwords into commands
that are saved in shell history or logs: let `mysql` / `mysqldump` prompt with `-p`.

---

## 1. What is wrong and what this fixes

The backend contains 43 EF Core migrations. The live database records only the first two of them, plus
`20261025145217_AddBatchModuleCompletion`, a migration from another branch. Nothing in the Docker image runs
migrations, so every feature added since mid-November fails at runtime. For example:

| Error in the backend log | Missing object | Added by migration |
|---|---|---|
| `Unknown column 'l.ClassType'` | `LiveClasses.ClassType` varchar(20) NOT NULL DEFAULT 'Regular' | `20261206080547_AddModuleProgressTracking` |
| `Unknown column 's.DeadlineAt'` | `StudentAssessments.DeadlineAt` datetime(6) NULL + index `IX_StudentAssessments_Status_DeadlineAt` | `20261130110317_AddExamSecurity` |
| `Table 'TalentSphereDB.AssistantConversations' doesn't exist` | `AssistantConversations`, `AssistantMessages` | `20261206050637_AddKiniCopilotConversations` |

Against the November 19 backup, the gap was 41 migrations: 89 tables, 114 columns, 27 indexes, 12 foreign keys,
2 column changes and 2 index replacements. On top of that, 37 seed or backfill statements had not run.

`ClassReminderBackgroundService` had no error handling. Its first failed query crashed the whole backend: an
unhandled `BackgroundService` exception stops the host. The `TaskCanceledException` messages from the other
services were only a side effect of that shutdown.

### Files

| File | Purpose |
|---|---|
| `database/KINI_Production_Database_Update.sql` | Brings the database to all 43 migrations. It only adds or widens objects and never deletes rows. It can be run again safely, and it stops on anything unexpected. |
| `database/PRODUCTION_DEPLOYMENT.md` | This guide. |
| `backend/Program.cs` | A startup check runs before the seeders, background jobs and endpoints. If migrations are pending or tables or columns are missing, it logs a full list and exits with code 1. It retries 5 times (about 1 minute) if MySQL is unreachable. It never migrates anything. |
| `backend/Services/ClassReminderBackgroundService.cs` | Error handling, and each reminder is claimed atomically before it is sent, so no duplicates. It also holds the shared `BackgroundJobErrors` helper, which separates schema errors from transient errors and handles retry delays. |
| `backend/Services/EmployeeAttendanceBackgroundService.cs`, `backend/Services/Billing/SubscriptionLifecycleJobs.cs`, `backend/Services/Operations/OperationsJobs.cs` | Clean shutdown with no cancellation errors, structured logging, retries with growing delays for transient errors, and a single critical log followed by a stop for schema errors. Intervals and business rules are unchanged. |

Background job behaviour after the change:

- **Schema error** (MySQL 1146 missing table, 1054 unknown column, 1109, 1049): the affected job logs **one**
  `crit` line naming the object and stops. The API and the other jobs keep running. Restart the backend once the
  database is fixed.
- **Transient error** (connection lost, timeout, deadlock): `fail` line, then retry after 5 s, 10 s, 20 s …, never
  longer than the job's normal interval. The job recovers by itself.
- **Shutdown**: every job stops quietly, with no `TaskCanceledException`.

---

## 2. Downtime and risks

- **Downtime**: stop the backend container for the whole database update. The jobs and API would otherwise fail
  against a half-updated schema. On the November copy (2.8 MB, 61 tables) the update took **about 45 s**.
  Plan for a **15–30 minute window**: backup, check-only, update, verification and container rebuild. The
  frontend container can stay up; API calls fail while the backend is down.
- **DDL is not transactional in MySQL.** Each table or column change is committed at once. If the run stops
  part-way, the changes made so far stay. They are all additive, so the old code is not broken by them. Fix the
  cause and **run the same script again**: it continues where it stopped. Each migration's seed rows and its
  history row are committed together in one transaction.
- **Locks**: `ALTER TABLE` on large tables (`Notifications`, `StudentAssessments`, `LiveClasses` …) takes metadata
  locks. With the backend stopped, nothing waits on them. The script sets `lock_wait_timeout = 120`.
- **Production differs from the November backup.** If someone changed the schema by hand since then, the
  check-only run reports it as `STOP` and nothing is changed. Send that output to the developers.
- **Back up first.** The update only adds objects; the backup is the way back.

---

## 3. Before the window: confirm the server

Run these as the database admin. They only read.

```sql
SELECT VERSION() AS version, @@version_comment AS distribution, @@version_compile_os AS os,
       @@lower_case_table_names AS lctn, @@sql_mode AS sql_mode,
       @@character_set_server, @@collation_server, @@log_bin AS binlog, @@innodb_lock_wait_timeout;
SELECT DEFAULT_CHARACTER_SET_NAME, DEFAULT_COLLATION_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = 'TalentSphereDB';
SHOW GRANTS FOR CURRENT_USER();
```

Expected values:

- `VERSION()` is **8.4.x**, MySQL Community, Linux. The script stops on MariaDB or anything older than 8.0.13,
  and only warns on other 8.x versions.
- `lower_case_table_names` is **0**. If it is 1 or 2, table names are not case-sensitive. The script still works,
  but report it to the developers.
- The account that runs the script needs SELECT, INSERT, UPDATE, CREATE, ALTER, INDEX, REFERENCES,
  CREATE TEMPORARY TABLES, CREATE ROUTINE, ALTER ROUTINE and EXECUTE on `TalentSphereDB`. It creates
  helper procedures and drops them again at the end.
- Binary logging on is fine: the script creates procedures only, no functions or triggers.

Also confirm the backend connects to the database you are about to change. Its name and host are in the
server's `.env` file as `MYSQL_DATABASE` and `MYSQL_HOST`. Don't print the file, it holds the password:

```bash
grep -E '^(MYSQL_HOST|MYSQL_PORT|MYSQL_DATABASE)=' /path/to/kini/.env
```

If the database is not called `TalentSphereDB`, change the one line
`SET @kx_expected_db = 'TalentSphereDB';` near the top of the script. The script refuses to run against any
other database.

### Verification queries before the update (save the output)

```sql
USE TalentSphereDB;
SELECT COUNT(*) AS tables_total FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE';
SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE '\_\_%migrationshistory';
SELECT MigrationId FROM `__EFMigrationsHistory` ORDER BY MigrationId;
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE FROM information_schema.COLUMNS
 WHERE TABLE_SCHEMA = DATABASE() AND ((TABLE_NAME = 'LiveClasses' AND COLUMN_NAME = 'ClassType')
                                   OR (TABLE_NAME = 'StudentAssessments' AND COLUMN_NAME = 'DeadlineAt'));
SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'Assistant%';
-- row counts of every table (exact), for comparison after the update
SELECT CONCAT('SELECT ''', TABLE_NAME, ''' AS t, COUNT(*) AS n FROM `', TABLE_NAME, '` UNION ALL')
  FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME;
```

The last query writes out one `SELECT … UNION ALL` line per table. Remove the final `UNION ALL`, run the
lines, and save the result as `rowcounts_before.txt`. The script also prints the before and after row counts
itself.

---

## 4. Deployment steps

Run every command on the production server, or on a host that can reach the database, from the folder
that contains `docker-compose.yml`.

### Step 1: Put the new code on the server (no restart yet)

Copy the updated repository, including `database/KINI_Production_Database_Update.sql`, to the server. **Do not**
copy any local `.env`, `appsettings.Development.json` or local database dumps. **Never import
`database/talentspheredb9*.sql` into production**: they hold local test data and lowercase table names,
and start with `DROP TABLE`.

### Step 2: Stop the backend only

```bash
docker compose ps
docker compose stop backend
docker compose ps            # backend must show "exited"; frontend may stay "running"
```

### Step 3: Back up (mandatory)

```bash
TS=$(date +%Y%m%d_%H%M%S)
mkdir -p <backup-dir> && chmod 700 <backup-dir>
mysqldump -h <db-host> -u <db-user> -p \
  --single-transaction --routines --triggers --events --hex-blob \
  --set-gtid-purged=OFF --default-character-set=utf8mb4 --no-tablespaces \
  TalentSphereDB > <backup-dir>/TalentSphereDB_before_update_$TS.sql
tail -1 <backup-dir>/TalentSphereDB_before_update_$TS.sql        # must end with "-- Dump completed on ..."
grep -c '^CREATE TABLE' <backup-dir>/TalentSphereDB_before_update_$TS.sql   # = tables_total from section 3
sha256sum <backup-dir>/TalentSphereDB_before_update_$TS.sql > <backup-dir>/TalentSphereDB_before_update_$TS.sql.sha256
gzip -k <backup-dir>/TalentSphereDB_before_update_$TS.sql
```

Copy the backup off the server, for example to S3 or another machine, before continuing. If the hosting
provider offers a disk or RDS snapshot, take one as well.

**Test the backup.** Restore it into a new scratch database and compare table counts. This never touches
`TalentSphereDB`:

```bash
mysql -h <db-host> -u <db-user> -p -e "CREATE DATABASE TalentSphereDB_restore_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
mysql -h <db-host> -u <db-user> -p TalentSphereDB_restore_test < <backup-dir>/TalentSphereDB_before_update_$TS.sql
mysql -h <db-host> -u <db-user> -p -e "SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='TalentSphereDB_restore_test'"
```

Remove the scratch database only when the deployment is finished and confirmed. That is a deliberate,
separate decision.

### Step 4: Check-only run (changes nothing)

```bash
mysql -h <db-host> -u <db-user> -p --table --init-command="SET @kx_check_only=1" \
  TalentSphereDB < database/KINI_Production_Database_Update.sql > check_only_$TS.txt 2>&1
echo "exit code: $?"; grep -A3 '| RESULT' check_only_$TS.txt
```

- `RESULT` = **`CHECK ONLY - nothing was changed`** and exit code 0: read the plan. It lists the tables, columns,
  indexes and foreign keys it would add and the migrations it would record. Two `WARN` lines are expected on
  this database: the unknown history id `20261025145217_AddBatchModuleCompletion`, and the duplicate lowercase
  `__efmigrationshistory` table. Neither is changed.
- `RESULT` = **`STOPPED - pre-checks failed; nothing was changed`** and the run ends with an error naming
  `STOP_pre_checks_failed_nothing_changed_see_issues`: **do not continue.** Send `check_only_$TS.txt` to the
  developers. Each `STOP` line names the object and the problem. Typical causes: a table in different letter
  case, a column with an unexpected type, or duplicate rows that would break a new unique index.

### Step 5: Apply

```bash
mysql -h <db-host> -u <db-user> -p --table \
  TalentSphereDB < database/KINI_Production_Database_Update.sql > apply_$TS.txt 2>&1
echo "exit code: $?"; grep -A3 '| RESULT' apply_$TS.txt
```

Success means exit code **0** and `RESULT` = **`SUCCESS`**, with `migrations recorded` = 43 in total. The output
also lists every change and the row counts before and after. Only `Permissions` (+4), `RolePermissions`
(+6 on the November copy) and `__EFMigrationsHistory` (+41) should gain rows. New tables start empty, except the
seeded platform tables.

**Run it a second time.** It must report `SUCCESS` with **0** changes, which proves the database is complete:

```bash
mysql -h <db-host> -u <db-user> -p --table TalentSphereDB < database/KINI_Production_Database_Update.sql > apply2_$TS.txt 2>&1
grep -A3 '| RESULT' apply2_$TS.txt
```

Use only the `mysql` command-line client. GUI tools such as Workbench or phpMyAdmin may carry on after an error.

### Step 6: Verification queries after the update

```sql
USE TalentSphereDB;
SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE='BASE TABLE';   -- 150 = 148 model tables + __EFMigrationsHistory + legacy lowercase __efmigrationshistory
SELECT COUNT(*) FROM `__EFMigrationsHistory`;                                     -- 44 (43 + AddBatchModuleCompletion)
SELECT MigrationId FROM `__EFMigrationsHistory` ORDER BY MigrationId DESC LIMIT 1; -- 20261213160311_AddHrmsAttendanceCorrections
SHOW COLUMNS FROM `LiveClasses` LIKE 'ClassType';           -- varchar(20) NO Regular
SHOW COLUMNS FROM `StudentAssessments` LIKE 'DeadlineAt';   -- datetime(6) YES
SHOW INDEX FROM `StudentAssessments` WHERE Key_name = 'IX_StudentAssessments_Status_DeadlineAt';
SHOW TABLES LIKE 'Assistant%';                              -- AssistantConversations, AssistantMessages
SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = DATABASE() AND ROUTINE_NAME LIKE 'kx\_%';  -- 0
```

Then rerun the row-count query from section 3 and compare it with `rowcounts_before.txt`. No existing table
may have fewer rows.

### Step 7: Rebuild and start the backend

```bash
docker compose build backend
docker compose up -d backend
docker compose ps
docker compose logs --since 5m backend | grep -E 'schema check|Now listening|crit:|fail:'
```

Expected startup lines:

```
Database lists migration 20261025145217_AddBatchModuleCompletion, which this build does not contain (ignored).
Database schema check passed: 43 of this build's migrations applied, 148 tables verified.
Now listening on: http://[::]:5000
```

If the database were still incomplete, the log would show
`Database schema does not match this backend build: N problem(s) …` with the complete list, and the container would
exit with code 1. With `restart: unless-stopped`, Docker keeps restarting it, with growing pauses, and it starts
cleanly once the database is fixed. Nothing is migrated automatically.

### Step 8: API verification

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://<public-host>/api/v1/assistant/profile    # 401 without a token (backend reachable)
```

Then, logged in through the website with a real student and a real mentor account:

| Check | Where | Expect |
|---|---|---|
| AI Assistant | Student → Kini Assistant: open it, start a conversation, send a message | Reply appears, conversation listed after reload (`/api/v1/assistant/conversations` 200) |
| Live classes | Mentor → Live classes, today's classes, open one class | Loads (`/api/v1/live-classes/today` 200); class type shows *Regular* for existing classes |
| Assessments | Student → Assessments | Available list loads (`/api/StudentAssessment/available` 200); start and submit a test assessment if one exists |
| Notifications | Any user → bell icon | Loads; no duplicates |

### Step 9: Monitor the logs (first 30 minutes, then daily for a week)

```bash
docker compose logs -f --since 10m backend | grep -E 'crit:|fail:|warn:'
docker compose logs --since 1h backend | grep -cE 'Unknown column|doesn.t exist'           # must be 0
docker compose logs --since 1h backend | grep -E 'TaskCanceledException|BackgroundService failed|StopHost'  # must be empty
docker inspect -f '{{.State.Status}} restarts={{.RestartCount}}' $(docker compose ps -q backend)
```

- `crit: … stopped: the database schema does not match` means a job stopped on a schema error. Run the
  section 6 queries, fix the database, then run `docker compose restart backend`.
- `fail: … transient failures in a row: N` means a temporary database problem. It recovers by itself; act only if
  N keeps growing.
- A restart count that keeps increasing means the startup check is failing. Read the `crit:` list.

---

## 5. Rollback and recovery

| Situation | Action |
|---|---|
| Check-only says `STOPPED` | Nothing was changed. Start the old backend again (`docker compose start backend`) and send the output to the developers. |
| Apply failed part-way (`RESULT = FAILED`, or the client stopped with an error) | Read the last `FAILED` line in `apply_$TS.txt`, fix the cause (for example a lock timeout or missing privilege), then **run the same script again**. It continues where it stopped. The changes already made are additive. |
| Apply succeeded but the new backend misbehaves | Keep the database. The update is additive, so the old image runs against it too. Redeploy the previous backend image or commit (`docker compose up -d backend` with the old build) while it is investigated. |
| Data must be returned to the pre-update state | Restore the backup into a **new** database (`TalentSphereDB_restored`), check it, then point the backend at it by changing `MYSQL_DATABASE` in `.env` and running `docker compose up -d backend`. That old schema reproduces the original errors, because the backend needs the new schema, so do this only to recover data. Dropping or overwriting `TalentSphereDB` itself is a separate decision, needing its own approval and a second backup. |

Restore command (into a new database only):

```bash
mysql -h <db-host> -u <db-user> -p -e "CREATE DATABASE TalentSphereDB_restored CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
gunzip -c <backup-dir>/TalentSphereDB_before_update_$TS.sql.gz | mysql -h <db-host> -u <db-user> -p TalentSphereDB_restored
```

---

## 6. Troubleshooting

| Message | Meaning / fix |
|---|---|
| `Table '…STOP_wrong_database_check_kx_expected_db' doesn't exist` | You are connected to another database than `@kx_expected_db`. Nothing changed. Pass the right database name, or edit that one line. |
| `STOP_pre_checks_failed_nothing_changed_see_issues` | A pre-check failed; see the `STOP` lines in the issues table. Nothing changed. |
| `STOP … exists next to …` / letter case | A table exists in two letter cases (for example `liveclasses` next to `LiveClasses`). This usually comes from importing a Windows dump. Do not continue; ask the developers. |
| `STOP … duplicate value group(s)` | Existing rows would break a new unique index. The issue lists the table and columns. Cleaning up the duplicates is a data decision for the business; the script never deletes rows. |
| `STOP … is <type>, expected …` | A column was created by hand with another type. Ask the developers. |
| `Lock wait timeout exceeded` during apply | Something else holds the table, most likely a backend that is still running. Stop it and run again. |
| `Access denied … CREATE ROUTINE` / `command denied` | The account lacks a privilege listed in section 3. |
| Backend: `Database not reachable (attempt n of 6)` then `Database check failed` | Wrong `MYSQL_HOST`/port/credentials, MySQL down, or a firewall. Check `.env` and `docker compose logs backend`. |
| Backend: `Database schema does not match this backend build` | The update was not applied, or was applied to another database. Run section 6. |

---

## 7. Known issues to plan for (not changed by this deployment)

1. **The migrations cannot build a fresh database.** `get_in_touches`, `registrations` and `BatchModuleCompletions`,
   plus `Courses.IsArchived`, `Courses.IsPublic`, `LiveClasses.ModuleId`, index `IX_LiveClasses_ModuleId` and the
   foreign key `FK_LiveClasses_CourseModules_ModuleId`, were created outside the 43 migrations. `dotnet ef database
   update` on an empty database fails with "Table get_in_touches doesn't exist". New environments must start from a
   production schema dump. This needs a baseline migration in a later release.
2. **Two history tables on live.** `__EFMigrationsHistory` is the real one. The lowercase `__efmigrationshistory`
   (2 rows) is an old Windows leftover. EF and the script ignore it; leave it until a planned cleanup.
3. **Secrets in source.** `backend/appsettings.json` contains the production connection string (host, user and
   password), the JWT key and provider keys in plain text. `.gitignore` excludes neither it nor `.env`.
   Recommended: rotate those credentials, move them to environment variables or a secret store, and remove them
   from the file and the repository history. This deployment does not change them.
4. At startup `EmailService` logs the SMTP server and user name at Information level. The password is not
   logged, only its length.
5. No automated backend test project exists. The checks above are the regression test.
6. The class reminder matches classes starting exactly 15 minutes ahead, to the minute. This is existing behaviour
   and unchanged, but a reminder can be skipped if a run is delayed past that minute. Delays happen when the
   database is slow or down, or the backend restarts at that moment.

---

## 8. Test record (local, isolated)

Run on 2026-12-17. The database was a local MySQL 8.4.9 on port 33999, with a case-sensitive data directory
(`lower_case_table_names=0`) and loaded with the 2026-11-19 live backup. The backend was a Release build in a
`QA` environment, with email captured to a folder, no SMS/AI/payment keys and the email worker off.

| Test | Result |
|---|---|
| Check-only run on the November copy | PASS: plan as in section 1, nothing changed, no procedures left |
| Apply | PASS: `SUCCESS`, about 45 s, 43/43 migrations recorded |
| Second and third runs | PASS: `SUCCESS`, 0 changes |
| Result vs schema built by the EF migrations | PASS: 0 differences (columns, types, nullability, defaults, indexes, foreign keys) |
| Result vs EF model | PASS: all 148 tables, 1,848 columns |
| Data preservation (checksums of every original row) | PASS: 58 of 61 tables identical; only `Permissions`, `RolePermissions`, `__EFMigrationsHistory` gained rows; 0 rows lost or changed |
| Database where the November `production_migration.sql` was already applied | PASS: completes the remaining 37 migrations |
| Failure injected inside a migration, then rerun | PASS: that migration's seed rows rolled back and not recorded; rerun completes, seed rows exist once |
| Windows lowercase dump on a case-sensitive server | PASS: `STOPPED`, nothing changed |
| Conflicting column type, duplicate lowercase table, duplicate rows | PASS: `STOPPED` with all three listed, nothing changed |
| Wrong database | PASS: refused |
| Backend start on unmigrated copy | PASS: exit code 1, 244 problems listed (ClassType, DeadlineAt, AssistantConversations first) |
| Backend start with MySQL down | PASS: 5 retries (2–32 s), clear critical log, exit code 1 |
| Backend start on updated copy | PASS: schema check passed, API up |
| AI Assistant, live classes, assessments, logins | PASS (see section 4, step 8 list) |
| Class reminder | PASS: each due class reminded once (5 students + mentor), never repeated |
| Exam auto-submit | PASS: expired attempt graded and closed |
| Table or column removed while running | PASS: affected job logged one `crit` line and stopped; API kept serving |
| MySQL stopped for about 2 minutes while running | PASS: transient errors with growing delays; all jobs recovered; reminders after recovery sent once |
| Ctrl+C shutdown | PASS: stopped in about 2 s, no `TaskCanceledException` |
| Docker image build, Linux container, real production server | **NOT TESTED** (Docker is not available on the test machine; no production access by design) |
