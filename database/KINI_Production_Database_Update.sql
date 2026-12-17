-- =====================================================================================================================
-- KINI / TalentSphere - Production database update  (KINI_Production_Database_Update.sql)
-- =====================================================================================================================
-- Brings an existing TalentSphereDB up to the backend's 43 EF Core migrations
-- (last: 20261213160311_AddHrmsAttendanceCorrections) WITHOUT deleting or rewriting existing records.
--
-- STATUS: candidate, tested only on a copy of the 2026-11-19 live backup. It is PENDING PRODUCTION VERIFICATION:
--         run it first with check-only mode (see below) against the current production schema and review the output.
--
-- Generated from the migrations themselves: every table, column, index and foreign key definition below is what EF
-- Core 8.0.18 + Pomelo 8.0.3 created on MySQL 8.4 (lower_case_table_names=0) when applying each migration in turn.
--   Expected schema after the update: 148 tables, 1848 columns, 476 indexes (incl. primary keys),
--   218 foreign keys. Creates 89 tables if they are missing, changes 2 column(s), replaces
--   2 index(es) by wider ones, runs 37 data statements (seed rows and backfills) exactly once.
--
-- HOW TO RUN (mysql command-line client only; GUI tools may continue after an error):
--   1. Stop the backend container and take a backup (see database/PRODUCTION_DEPLOYMENT.md).
--   2. Check only (changes nothing in the data; lists problems and the planned changes):
--        mysql -h <host> -u <user> -p --init-command="SET @kx_check_only=1" TalentSphereDB < KINI_Production_Database_Update.sql
--   3. Apply:
--        mysql -h <host> -u <user> -p TalentSphereDB < KINI_Production_Database_Update.sql
--      The last result set must say RESULT = SUCCESS. Running it again is safe (it then changes nothing).
--
-- SAFETY
--   * Stops before changing anything if: the connected database is not the one named below, MySQL is older than 8.0.13
--     or is MariaDB, __EFMigrationsHistory is missing or lacks the two base migrations, a table exists in a different
--     letter case (Linux), an existing object conflicts with the expected definition, a migration is recorded but its
--     objects are missing, or existing rows would break a new unique index / foreign key / narrower column.
--   * Every change is guarded (only made if missing), so a half-finished earlier run is completed, not repeated.
--   * Each migration's data statements and its __EFMigrationsHistory row are committed together in one transaction,
--     and only after that migration's tables/columns/indexes/foreign keys were verified.
--   * Never drops or truncates tables, never deletes rows. The only removals are two single-column indexes that
--     20261130110317_AddExamSecurity replaces with wider indexes starting with the same column.
--   * MySQL commits every schema change (DDL) immediately: a failure part-way leaves the earlier changes in place.
--     They are additive; fix the cause and run the script again, or restore the backup.
--   * Leaves no objects behind after a successful run (its helper procedures are dropped at the end).
-- =====================================================================================================================

SET NAMES utf8mb4;
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
SET SESSION foreign_key_checks = 1;
SET SESSION unique_checks = 1;
SET SESSION lock_wait_timeout = 120;
SET SESSION group_concat_max_len = 65535;
SET SESSION autocommit = 1;

-- >>> The database this script may change. Edit only if the production database has another name. <<<
SET @kx_expected_db = 'TalentSphereDB';

SET @kx_check_only = IF(IFNULL(@kx_check_only, 0) = 1, 1, 0);
SET @kx_failed = 0;
SET @kx_preflight_ok = 0;
SET @kx_in_data = 0;
SET @kx_lctn = @@lower_case_table_names;

-- Stop at once (before creating anything) when connected to another database.
SET @kx_s = IF(DATABASE() <=> @kx_expected_db, 'DO 0',
               'SELECT * FROM `STOP_wrong_database_check_kx_expected_db`');
PREPARE kx_stmt FROM @kx_s; EXECUTE kx_stmt; DEALLOCATE PREPARE kx_stmt;

DROP PROCEDURE IF EXISTS kx_stop_if_failed;
DROP PROCEDURE IF EXISTS kx_exec;
DROP PROCEDURE IF EXISTS kx_log_plan;
DROP PROCEDURE IF EXISTS kx_refresh_recorded;
DROP PROCEDURE IF EXISTS kx_snapshot;
DROP PROCEDURE IF EXISTS kx_check_objects;
DROP PROCEDURE IF EXISTS kx_check_data_blockers;
DROP PROCEDURE IF EXISTS kx_count_rows;
DROP PROCEDURE IF EXISTS kx_preflight;
DROP PROCEDURE IF EXISTS kx_create_table;
DROP PROCEDURE IF EXISTS kx_add_column;
DROP PROCEDURE IF EXISTS kx_modify_column;
DROP PROCEDURE IF EXISTS kx_add_index;
DROP PROCEDURE IF EXISTS kx_add_fk;
DROP PROCEDURE IF EXISTS kx_drop_index;
DROP PROCEDURE IF EXISTS kx_begin;
DROP PROCEDURE IF EXISTS kx_data;
DROP PROCEDURE IF EXISTS kx_record;
DROP PROCEDURE IF EXISTS kx_final;

-- ---------------------------------------------------------------------------------------------------- working tables
-- TEMPORARY tables: visible to this connection only, gone when it closes.
DROP TEMPORARY TABLE IF EXISTS kx_mig, kx_x_tbl, kx_x_col, kx_x_idx, kx_x_fk, kx_x_dropidx,
                               kx_cur_tbl, kx_cur_col, kx_cur_idx, kx_cur_fk, kx_issue, kx_log, kx_cnt_b, kx_cnt_a;

CREATE TEMPORARY TABLE kx_mig (mig_no INT PRIMARY KEY, migration_id VARCHAR(150) COLLATE utf8mb4_bin NOT NULL,
  recorded TINYINT NOT NULL DEFAULT 0) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_x_tbl (mig_no INT NOT NULL, tbl VARCHAR(64) NOT NULL, tkey VARCHAR(64) NULL,
  recorded TINYINT NOT NULL DEFAULT 0, PRIMARY KEY (tbl)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_x_col (mig_no INT NOT NULL, tbl VARCHAR(64) NOT NULL, col VARCHAR(64) NOT NULL,
  col_type VARCHAR(255) NOT NULL, is_nullable VARCHAR(3) NOT NULL, col_default TEXT NULL, charset_name VARCHAR(64) NOT NULL,
  collation_name VARCHAR(64) NOT NULL, extra VARCHAR(255) NOT NULL, alt_mig INT NULL, alt_type VARCHAR(255) NULL,
  alt_nullable VARCHAR(3) NULL, tkey VARCHAR(64) NULL, col_l VARCHAR(64) NULL, recorded TINYINT NOT NULL DEFAULT 0,
  alt_recorded TINYINT NOT NULL DEFAULT 0, KEY (tkey, col_l)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_x_idx (mig_no INT NOT NULL, tbl VARCHAR(64) NOT NULL, idx VARCHAR(64) NOT NULL,
  is_unique TINYINT NOT NULL, cols VARCHAR(2000) NOT NULL, tkey VARCHAR(64) NULL, idx_l VARCHAR(64) NULL,
  cols_l VARCHAR(2000) NULL, recorded TINYINT NOT NULL DEFAULT 0, KEY (tkey)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_x_fk (mig_no INT NOT NULL, tbl VARCHAR(64) NOT NULL, fk VARCHAR(64) NOT NULL,
  cols VARCHAR(2000) NOT NULL, ref_tbl VARCHAR(64) NOT NULL, ref_cols VARCHAR(2000) NOT NULL, delete_rule VARCHAR(20) NOT NULL,
  tkey VARCHAR(64) NULL, ref_tkey VARCHAR(64) NULL, fk_l VARCHAR(64) NULL, cols_l VARCHAR(2000) NULL,
  ref_cols_l VARCHAR(2000) NULL, recorded TINYINT NOT NULL DEFAULT 0, KEY (tkey)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_x_dropidx (mig_no INT NOT NULL, tbl VARCHAR(64) NOT NULL, idx VARCHAR(64) NOT NULL)
  ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_cur_tbl (tkey VARCHAR(64) NOT NULL PRIMARY KEY, tbl VARCHAR(64) NOT NULL)
  ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_cur_col (tkey VARCHAR(64) NOT NULL, col_l VARCHAR(64) NOT NULL, col_type VARCHAR(255) NOT NULL,
  is_nullable VARCHAR(3) NOT NULL, col_default TEXT NULL, charset_name VARCHAR(64) NULL, collation_name VARCHAR(64) NULL,
  extra VARCHAR(255) NULL, PRIMARY KEY (tkey, col_l)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_cur_idx (tkey VARCHAR(64) NOT NULL, idx_l VARCHAR(64) NOT NULL, is_unique TINYINT NOT NULL,
  cols_l VARCHAR(2000) NOT NULL, PRIMARY KEY (tkey, idx_l)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_cur_fk (tkey VARCHAR(64) NOT NULL, fk_l VARCHAR(64) NOT NULL, cols_l VARCHAR(2000) NOT NULL,
  ref_tkey VARCHAR(64) NOT NULL, ref_cols_l VARCHAR(2000) NOT NULL, delete_rule VARCHAR(20) NOT NULL,
  PRIMARY KEY (tkey, fk_l)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_issue (id INT AUTO_INCREMENT PRIMARY KEY, severity VARCHAR(5) NOT NULL, phase VARCHAR(200) NOT NULL,
  detail TEXT NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_log (id INT AUTO_INCREMENT PRIMARY KEY, mig_no INT NULL, action VARCHAR(40) NOT NULL,
  detail VARCHAR(500) NOT NULL, at_time DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6))
  ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_cnt_b (tbl VARCHAR(64) NOT NULL PRIMARY KEY, n BIGINT NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
CREATE TEMPORARY TABLE kx_cnt_a (tbl VARCHAR(64) NOT NULL PRIMARY KEY, n BIGINT NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

DELIMITER $$

CREATE PROCEDURE kx_stop_if_failed()
BEGIN
  IF @kx_failed = 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'KINI update: an earlier step failed; nothing further was run.';
  END IF;
  IF @kx_preflight_ok <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'KINI update: pre-checks have not passed; nothing further was run.';
  END IF;
END$$

-- Runs one statement; marks the run as failed (later steps refuse to run) and re-raises on error.
CREATE PROCEDURE kx_exec(IN p_mig INT, IN p_action VARCHAR(40) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_detail VARCHAR(500) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_sql LONGTEXT CHARSET utf8mb4 COLLATE utf8mb4_bin)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    SET @kx_failed = 1;
    RESIGNAL;
  END;
  SET @kx_sql = p_sql;
  PREPARE kx_stmt FROM @kx_sql;
  EXECUTE kx_stmt;
  DEALLOCATE PREPARE kx_stmt;
  INSERT INTO kx_log (mig_no, action, detail) VALUES (p_mig, p_action, p_detail);
END$$

CREATE PROCEDURE kx_log_plan(IN p_mig INT, IN p_action VARCHAR(40) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_detail VARCHAR(500) CHARSET utf8mb4 COLLATE utf8mb4_bin)
BEGIN
  INSERT INTO kx_log (mig_no, action, detail) VALUES (p_mig, CONCAT('PLANNED ', p_action), p_detail);
END$$

CREATE PROCEDURE kx_refresh_recorded()
BEGIN
  UPDATE kx_mig m SET m.recorded = IF(EXISTS (SELECT 1 FROM `__EFMigrationsHistory` h
                                              WHERE h.MigrationId = m.migration_id), 1, 0);
  UPDATE kx_x_tbl x JOIN kx_mig m ON m.mig_no = x.mig_no SET x.recorded = m.recorded;
  UPDATE kx_x_col x JOIN kx_mig m ON m.mig_no = x.mig_no SET x.recorded = m.recorded;
  UPDATE kx_x_col x JOIN kx_mig m ON m.mig_no = x.alt_mig SET x.alt_recorded = m.recorded;
  UPDATE kx_x_idx x JOIN kx_mig m ON m.mig_no = x.mig_no SET x.recorded = m.recorded;
  UPDATE kx_x_fk x JOIN kx_mig m ON m.mig_no = x.mig_no SET x.recorded = m.recorded;
END$$

-- Copies the current schema of DATABASE() into kx_cur_* (table keys follow the server's letter-case rule).
CREATE PROCEDURE kx_snapshot()
BEGIN
  DELETE FROM kx_cur_tbl; DELETE FROM kx_cur_col; DELETE FROM kx_cur_idx; DELETE FROM kx_cur_fk;
  INSERT INTO kx_cur_tbl (tkey, tbl)
    SELECT IF(@kx_lctn = 0, TABLE_NAME, LOWER(TABLE_NAME)), TABLE_NAME
    FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE';
  INSERT INTO kx_cur_col (tkey, col_l, col_type, is_nullable, col_default, charset_name, collation_name, extra)
    SELECT IF(@kx_lctn = 0, TABLE_NAME, LOWER(TABLE_NAME)), LOWER(COLUMN_NAME), COLUMN_TYPE, IS_NULLABLE,
           COLUMN_DEFAULT, CHARACTER_SET_NAME, COLLATION_NAME, EXTRA
    FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE();
  INSERT INTO kx_cur_idx (tkey, idx_l, is_unique, cols_l)
    SELECT IF(@kx_lctn = 0, TABLE_NAME, LOWER(TABLE_NAME)), LOWER(INDEX_NAME), 1 - MAX(NON_UNIQUE),
           LOWER(GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ','))
    FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() GROUP BY TABLE_NAME, INDEX_NAME;
  INSERT INTO kx_cur_fk (tkey, fk_l, cols_l, ref_tkey, ref_cols_l, delete_rule)
    SELECT IF(@kx_lctn = 0, k.TABLE_NAME, LOWER(k.TABLE_NAME)), LOWER(k.CONSTRAINT_NAME),
           LOWER(GROUP_CONCAT(k.COLUMN_NAME ORDER BY k.ORDINAL_POSITION SEPARATOR ',')),
           IF(@kx_lctn = 0, MAX(k.REFERENCED_TABLE_NAME), LOWER(MAX(k.REFERENCED_TABLE_NAME))),
           LOWER(GROUP_CONCAT(k.REFERENCED_COLUMN_NAME ORDER BY k.ORDINAL_POSITION SEPARATOR ',')), MAX(r.DELETE_RULE)
    FROM information_schema.KEY_COLUMN_USAGE k
    JOIN information_schema.REFERENTIAL_CONSTRAINTS r
      ON r.CONSTRAINT_SCHEMA = k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME = k.CONSTRAINT_NAME AND r.TABLE_NAME = k.TABLE_NAME
    WHERE k.TABLE_SCHEMA = DATABASE() AND k.REFERENCED_TABLE_NAME IS NOT NULL
    GROUP BY k.TABLE_NAME, k.CONSTRAINT_NAME;
END$$

-- Compares the expected objects with the snapshot and records problems in kx_issue.
--   p_mode 1: objects of RECORDED migrations must exist and match          (pre-check)
--   p_mode 2: objects of NOT-recorded migrations that already exist must match (pre-check)
--   p_mode 3: objects of migration p_mig must exist and match              (after its schema changes)
--   p_mode 4: every object must exist with its final definition            (final check)
-- A column changed by a later migration may still have its old type while that migration is not applied.
CREATE PROCEDURE kx_check_objects(IN p_mode INT, IN p_mig INT, IN p_phase VARCHAR(200) CHARSET utf8mb4 COLLATE utf8mb4_bin)
BEGIN
  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'STOP', p_phase, CONCAT('Missing table `', x.tbl, '` (', m.migration_id, ')')
    FROM kx_x_tbl x JOIN kx_mig m ON m.mig_no = x.mig_no
    LEFT JOIN kx_cur_tbl c ON c.tkey = x.tkey
    WHERE c.tkey IS NULL AND p_mode <> 2
      AND ((p_mode = 1 AND x.recorded = 1) OR (p_mode = 3 AND x.mig_no = p_mig) OR p_mode = 4);

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'STOP', p_phase, CONCAT('Missing column `', x.tbl, '`.`', x.col, '` ', x.col_type)
    FROM kx_x_col x LEFT JOIN kx_cur_col c ON c.tkey = x.tkey AND c.col_l = x.col_l
    WHERE c.tkey IS NULL AND p_mode <> 2
      AND ((p_mode = 1 AND x.recorded = 1) OR (p_mode = 3 AND x.mig_no = p_mig) OR p_mode = 4);

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'STOP', p_phase, CONCAT('Column `', x.tbl, '`.`', x.col, '` is ', c.col_type, ' ',
           IF(c.is_nullable = 'YES', 'NULL', 'NOT NULL'), '; expected ', x.col_type, ' ',
           IF(x.is_nullable = 'YES', 'NULL', 'NOT NULL'))
    FROM kx_x_col x JOIN kx_cur_col c ON c.tkey = x.tkey AND c.col_l = x.col_l
    WHERE ((p_mode = 1 AND x.recorded = 1) OR (p_mode = 2 AND x.recorded = 0) OR (p_mode = 3 AND x.mig_no = p_mig) OR p_mode = 4)
      AND NOT (c.col_type = x.col_type AND c.is_nullable = x.is_nullable)
      AND NOT (x.alt_mig IS NOT NULL AND c.col_type = x.alt_type AND c.is_nullable = x.alt_nullable
               AND ((p_mode IN (1, 2) AND x.alt_recorded = 0) OR (p_mode = 3 AND x.alt_mig > p_mig)));

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'WARN', p_phase, CONCAT('Column `', x.tbl, '`.`', x.col, '` default is ', IFNULL(CONCAT('''', c.col_default, ''''), 'NULL'),
           ', the migrations create ', IFNULL(CONCAT('''', x.col_default, ''''), 'NULL'), ' (data is not affected)')
    FROM kx_x_col x JOIN kx_cur_col c ON c.tkey = x.tkey AND c.col_l = x.col_l
    WHERE p_mode IN (1, 4) AND (p_mode = 4 OR x.recorded = 1)
      AND NOT (c.col_default <=> x.col_default) AND c.col_type = x.col_type;

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'WARN', p_phase, CONCAT('Column `', x.tbl, '`.`', x.col, '` collation is ', c.collation_name, ', expected ', x.collation_name)
    FROM kx_x_col x JOIN kx_cur_col c ON c.tkey = x.tkey AND c.col_l = x.col_l
    WHERE p_mode IN (1, 4) AND (p_mode = 4 OR x.recorded = 1) AND x.collation_name <> ''
      AND NOT (c.collation_name <=> x.collation_name);

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'STOP', p_phase, CONCAT('Missing index `', x.tbl, '`.`', x.idx, '` (', x.cols, ')')
    FROM kx_x_idx x
    WHERE p_mode <> 2 AND ((p_mode = 1 AND x.recorded = 1) OR (p_mode = 3 AND x.mig_no = p_mig) OR p_mode = 4)
      AND x.tkey IN (SELECT tkey FROM kx_cur_tbl)
      AND NOT EXISTS (SELECT 1 FROM kx_cur_idx c WHERE c.tkey = x.tkey
                      AND (c.idx_l = x.idx_l OR (c.is_unique = x.is_unique AND c.cols_l = x.cols_l)));

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'STOP', p_phase, CONCAT('Index `', x.tbl, '`.`', x.idx, '` exists with columns (', c.cols_l, ') unique=', c.is_unique,
           '; expected (', x.cols, ') unique=', x.is_unique)
    FROM kx_x_idx x JOIN kx_cur_idx c ON c.tkey = x.tkey AND c.idx_l = x.idx_l
    WHERE ((p_mode = 1 AND x.recorded = 1) OR (p_mode = 2 AND x.recorded = 0) OR (p_mode = 3 AND x.mig_no = p_mig) OR p_mode = 4)
      AND NOT (c.cols_l = x.cols_l AND c.is_unique = x.is_unique);

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'STOP', p_phase, CONCAT('Missing foreign key `', x.tbl, '`.`', x.fk, '` (', x.cols, ') -> `', x.ref_tbl, '`')
    FROM kx_x_fk x
    WHERE p_mode <> 2 AND ((p_mode = 1 AND x.recorded = 1) OR (p_mode = 3 AND x.mig_no = p_mig) OR p_mode = 4)
      AND x.tkey IN (SELECT tkey FROM kx_cur_tbl)
      AND NOT EXISTS (SELECT 1 FROM kx_cur_fk c WHERE c.tkey = x.tkey
                      AND (c.fk_l = x.fk_l OR (c.cols_l = x.cols_l AND c.ref_tkey = x.ref_tkey AND c.ref_cols_l = x.ref_cols_l)));

  INSERT INTO kx_issue (severity, phase, detail)
    SELECT 'STOP', p_phase, CONCAT('Foreign key `', x.tbl, '`.`', x.fk, '` differs: (', c.cols_l, ') -> ', c.ref_tkey, '(', c.ref_cols_l,
           ') ON DELETE ', c.delete_rule, '; expected (', x.cols, ') -> ', x.ref_tbl, '(', x.ref_cols, ') ON DELETE ', x.delete_rule)
    FROM kx_x_fk x JOIN kx_cur_fk c ON c.tkey = x.tkey AND c.fk_l = x.fk_l
    WHERE ((p_mode = 1 AND x.recorded = 1) OR (p_mode = 2 AND x.recorded = 0) OR (p_mode = 3 AND x.mig_no = p_mig) OR p_mode = 4)
      AND NOT (c.cols_l = x.cols_l AND c.ref_tkey = x.ref_tkey AND c.ref_cols_l = x.ref_cols_l AND c.delete_rule = x.delete_rule);
END$$

-- Existing rows that would make a pending change fail: duplicates for new unique indexes, rows without a parent for
-- new foreign keys, values too long / NULL for changed columns.
CREATE PROCEDURE kx_check_data_blockers()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_kind VARCHAR(10) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE v_tbl, v_ref VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE v_name VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE v_cols, v_refcols VARCHAR(2000) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE v_type VARCHAR(255) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE v_null VARCHAR(3) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE v_n, v_have, v_need INT;
  DECLARE v_i INT;
  DECLARE v_where, v_join TEXT CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE cur CURSOR FOR
    SELECT 'unique', tbl, idx, cols, '', '', '', '' FROM kx_x_idx WHERE recorded = 0 AND is_unique = 1 AND idx <> 'PRIMARY'
    UNION ALL SELECT 'fk', tbl, fk, cols, ref_tbl, ref_cols, '', '' FROM kx_x_fk WHERE recorded = 0
    UNION ALL SELECT 'modify', tbl, col, col, '', '', col_type, is_nullable FROM kx_x_col WHERE alt_mig IS NOT NULL AND alt_recorded = 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  OPEN cur;
  lp: LOOP
    FETCH cur INTO v_kind, v_tbl, v_name, v_cols, v_ref, v_refcols, v_type, v_null;
    IF v_done = 1 THEN LEAVE lp; END IF;
    -- only when the table and all columns already exist (otherwise the table/columns are new and empty)
    SELECT COUNT(*) INTO v_have FROM kx_cur_col
      WHERE tkey = IF(@kx_lctn = 0, v_tbl, LOWER(v_tbl)) AND FIND_IN_SET(col_l, LOWER(v_cols)) > 0;
    SET v_need = LENGTH(v_cols) - LENGTH(REPLACE(v_cols, ',', '')) + 1;
    IF v_have = v_need THEN
      SET v_n = 0;
      IF v_kind = 'unique' THEN
        SELECT COUNT(*) INTO v_have FROM kx_cur_idx
          WHERE tkey = IF(@kx_lctn = 0, v_tbl, LOWER(v_tbl)) AND (idx_l = LOWER(v_name) OR (is_unique = 1 AND cols_l = LOWER(v_cols)));
        IF v_have = 0 THEN
          SET v_where = CONCAT('`', REPLACE(v_cols, ',', '` IS NOT NULL AND `'), '` IS NOT NULL');
          SET @kx_s = CONCAT('SELECT COUNT(*) INTO @kx_n FROM (SELECT 1 FROM `', v_tbl, '` WHERE ', v_where,
                             ' GROUP BY `', REPLACE(v_cols, ',', '`,`'), '` HAVING COUNT(*) > 1) d');
          PREPARE kx_stmt FROM @kx_s; EXECUTE kx_stmt; DEALLOCATE PREPARE kx_stmt;
          SET v_n = @kx_n;
          IF v_n > 0 THEN
            INSERT INTO kx_issue (severity, phase, detail) VALUES ('STOP', 'pre-check data',
              CONCAT('`', v_tbl, '` has ', v_n, ' duplicate value group(s) in (', v_cols, '); new unique index `', v_name, '` cannot be created'));
          END IF;
        END IF;
      ELSEIF v_kind = 'fk' THEN
        SELECT COUNT(*) INTO v_have FROM kx_cur_fk
          WHERE tkey = IF(@kx_lctn = 0, v_tbl, LOWER(v_tbl)) AND (fk_l = LOWER(v_name) OR cols_l = LOWER(v_cols));
        SELECT COUNT(*) INTO v_need FROM kx_cur_tbl WHERE tkey = IF(@kx_lctn = 0, v_ref, LOWER(v_ref));
        IF v_have = 0 AND v_need = 1 AND INSTR(v_cols, ',') = 0 THEN
          SET @kx_s = CONCAT('SELECT COUNT(*) INTO @kx_n FROM `', v_tbl, '` c WHERE c.`', v_cols, '` IS NOT NULL AND NOT EXISTS ',
                             '(SELECT 1 FROM `', v_ref, '` p WHERE p.`', v_refcols, '` = c.`', v_cols, '`)');
          PREPARE kx_stmt FROM @kx_s; EXECUTE kx_stmt; DEALLOCATE PREPARE kx_stmt;
          SET v_n = @kx_n;
          IF v_n > 0 THEN
            INSERT INTO kx_issue (severity, phase, detail) VALUES ('STOP', 'pre-check data',
              CONCAT('`', v_tbl, '`.`', v_cols, '` has ', v_n, ' row(s) without a matching `', v_ref, '` row; foreign key `', v_name, '` cannot be created'));
          END IF;
        END IF;
      ELSE
        IF v_type REGEXP '^varchar\\([0-9]+\\)$' THEN
          SET @kx_s = CONCAT('SELECT COUNT(*) INTO @kx_n FROM `', v_tbl, '` WHERE CHAR_LENGTH(`', v_name, '`) > ',
                             REGEXP_SUBSTR(v_type, '[0-9]+'));
          PREPARE kx_stmt FROM @kx_s; EXECUTE kx_stmt; DEALLOCATE PREPARE kx_stmt;
          IF @kx_n > 0 THEN
            INSERT INTO kx_issue (severity, phase, detail) VALUES ('STOP', 'pre-check data',
              CONCAT('`', v_tbl, '`.`', v_name, '` has ', @kx_n, ' value(s) longer than ', v_type, '; the column cannot be changed without cutting data'));
          END IF;
        END IF;
        IF v_null = 'NO' THEN
          SET @kx_s = CONCAT('SELECT COUNT(*) INTO @kx_n FROM `', v_tbl, '` WHERE `', v_name, '` IS NULL');
          PREPARE kx_stmt FROM @kx_s; EXECUTE kx_stmt; DEALLOCATE PREPARE kx_stmt;
          IF @kx_n > 0 THEN
            INSERT INTO kx_issue (severity, phase, detail) VALUES ('STOP', 'pre-check data',
              CONCAT('`', v_tbl, '`.`', v_name, '` has ', @kx_n, ' NULL value(s) but becomes NOT NULL'));
          END IF;
        END IF;
      END IF;
    END IF;
  END LOOP;
  CLOSE cur;
END$$

CREATE PROCEDURE kx_count_rows(IN p_phase VARCHAR(10) CHARSET utf8mb4 COLLATE utf8mb4_bin)
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_tbl VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE cur CURSOR FOR SELECT tbl FROM kx_cur_tbl ORDER BY tbl;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  IF p_phase = 'before' THEN DELETE FROM kx_cnt_b; ELSE DELETE FROM kx_cnt_a; END IF;
  OPEN cur;
  lp: LOOP
    FETCH cur INTO v_tbl;
    IF v_done = 1 THEN LEAVE lp; END IF;
    SET @kx_s = CONCAT('SELECT COUNT(*) INTO @kx_n FROM `', REPLACE(v_tbl, '`', '``'), '`');
    PREPARE kx_stmt FROM @kx_s; EXECUTE kx_stmt; DEALLOCATE PREPARE kx_stmt;
    IF p_phase = 'before' THEN INSERT INTO kx_cnt_b (tbl, n) VALUES (v_tbl, @kx_n);
    ELSE INSERT INTO kx_cnt_a (tbl, n) VALUES (v_tbl, @kx_n); END IF;
  END LOOP;
  CLOSE cur;
END$$

CREATE PROCEDURE kx_preflight()
BEGIN
  DECLARE v_hist INT DEFAULT 0;
  DECLARE v_stop INT DEFAULT 0;
  IF IS_FREE_LOCK('kini_schema_update') = 0 OR GET_LOCK('kini_schema_update', 0) <> 1 THEN
    INSERT INTO kx_issue (severity, phase, detail) VALUES ('STOP', 'pre-check', 'Another session is running this update (lock kini_schema_update is taken).');
  END IF;
  IF VERSION() LIKE '%MariaDB%' OR CAST(SUBSTRING_INDEX(VERSION(), '.', 1) AS UNSIGNED) < 8
     OR (CAST(SUBSTRING_INDEX(VERSION(), '.', 1) AS UNSIGNED) = 8 AND CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(VERSION(), '.', 2), '.', -1) AS UNSIGNED) = 0
         AND CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(VERSION(), '-', 1), '.', -1) AS UNSIGNED) < 13) THEN
    INSERT INTO kx_issue (severity, phase, detail) VALUES ('STOP', 'pre-check', CONCAT('Unsupported server ', VERSION(), '; MySQL 8.0.13 or later is required (tested on 8.4).'));
  ELSEIF VERSION() NOT LIKE '8.4.%' THEN
    INSERT INTO kx_issue (severity, phase, detail) VALUES ('WARN', 'pre-check', CONCAT('Server is ', VERSION(), '; the script was tested on MySQL 8.4.'));
  END IF;
  CALL kx_snapshot();
  SELECT COUNT(*) INTO v_hist FROM kx_cur_tbl WHERE tbl = '__EFMigrationsHistory';
  IF v_hist = 0 THEN
    INSERT INTO kx_issue (severity, phase, detail) VALUES ('STOP', 'pre-check',
      'Table `__EFMigrationsHistory` (exact letter case) does not exist: this is not a migrated TalentSphere database.');
  ELSE
    CALL kx_refresh_recorded();
    INSERT INTO kx_issue (severity, phase, detail)
      SELECT 'STOP', 'pre-check', CONCAT('Base migration ', migration_id, ' is not recorded in `__EFMigrationsHistory`; this script expects a database already at it.')
      FROM kx_mig WHERE mig_no < 2 AND recorded = 0;
    INSERT INTO kx_issue (severity, phase, detail)
      SELECT 'WARN', 'pre-check', CONCAT('`__EFMigrationsHistory` lists ', MigrationId, ', which is not one of the 43 backend migrations (left as is).')
      FROM `__EFMigrationsHistory` WHERE MigrationId NOT IN (SELECT migration_id FROM kx_mig);
  END IF;
  -- letter case: on Linux a table name that differs only in case is a different table
  INSERT INTO kx_issue (severity, phase, detail)
    SELECT IF(c.tbl = '__efmigrationshistory', 'WARN', 'STOP'), 'pre-check',
           CONCAT('Table `', c.tbl, '` exists next to the expected `', IFNULL(x.tbl, '__EFMigrationsHistory'), '` (letter case differs)',
                  IF(c.tbl = '__efmigrationshistory', '; it is an old duplicate and is left untouched.',
                     '; probably imported from a Windows dump. Resolve manually before running this script.'))
    FROM kx_cur_tbl c LEFT JOIN kx_x_tbl x ON LOWER(x.tbl) = LOWER(c.tbl)
    WHERE @kx_lctn = 0 AND (x.tbl IS NOT NULL OR c.tbl = '__efmigrationshistory')
      AND c.tbl <> IFNULL(x.tbl, '__EFMigrationsHistory');
  IF v_hist = 1 THEN
    CALL kx_check_objects(1, NULL, 'pre-check recorded migrations');
    CALL kx_check_objects(2, NULL, 'pre-check existing objects');
    CALL kx_check_data_blockers();
  END IF;
  IF @kx_check_only = 0 AND EXISTS (SELECT 1 FROM information_schema.PROCESSLIST WHERE DB = DATABASE() AND ID <> CONNECTION_ID()) THEN
    INSERT INTO kx_issue (severity, phase, detail)
      SELECT 'WARN', 'pre-check', CONCAT('Other connections use this database (', COUNT(*), '). Stop the backend before applying.')
      FROM information_schema.PROCESSLIST WHERE DB = DATABASE() AND ID <> CONNECTION_ID();
  END IF;
  CALL kx_count_rows('before');
  SELECT COUNT(*) INTO v_stop FROM kx_issue WHERE severity = 'STOP';
  SET @kx_preflight_ok = IF(v_stop = 0, 1, 0);
END$$

CREATE PROCEDURE kx_create_table(IN p_mig INT, IN p_tbl VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_sql LONGTEXT CHARSET utf8mb4 COLLATE utf8mb4_bin)
kx_body: BEGIN
  DECLARE v_t VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin DEFAULT IF(@kx_lctn = 0, p_tbl, LOWER(p_tbl));
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
                 AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)) THEN
    IF @kx_check_only = 1 THEN CALL kx_log_plan(p_mig, 'create table', p_tbl);
    ELSE CALL kx_exec(p_mig, 'create table', p_tbl, p_sql);
    END IF;
  END IF;
END$$

CREATE PROCEDURE kx_add_column(IN p_mig INT, IN p_tbl VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin,
                               IN p_col VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_def TEXT CHARSET utf8mb4 COLLATE utf8mb4_bin)
kx_body: BEGIN
  DECLARE v_t VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin DEFAULT IF(@kx_lctn = 0, p_tbl, LOWER(p_tbl));
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
                 AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)
                 AND LOWER(COLUMN_NAME) = LOWER(p_col)) THEN
    IF @kx_check_only = 1 THEN
      -- columns of a table that is itself still to be created are part of its CREATE TABLE
      IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
                 AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)) THEN
        CALL kx_log_plan(p_mig, 'add column', CONCAT(p_tbl, '.', p_def));
      END IF;
    ELSE
      CALL kx_exec(p_mig, 'add column', CONCAT(p_tbl, '.', p_col),
                   CONCAT('ALTER TABLE `', p_tbl, '` ADD COLUMN ', p_def));
    END IF;
  END IF;
END$$

CREATE PROCEDURE kx_modify_column(IN p_mig INT, IN p_tbl VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin,
                                  IN p_col VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_def TEXT CHARSET utf8mb4 COLLATE utf8mb4_bin,
                                  IN p_type VARCHAR(255) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_null VARCHAR(3) CHARSET utf8mb4 COLLATE utf8mb4_bin)
kx_body: BEGIN
  DECLARE v_t VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin DEFAULT IF(@kx_lctn = 0, p_tbl, LOWER(p_tbl));
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
                 AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)
                 AND LOWER(COLUMN_NAME) = LOWER(p_col) AND COLUMN_TYPE = p_type AND IS_NULLABLE = p_null) THEN
    IF @kx_check_only = 1 THEN CALL kx_log_plan(p_mig, 'change column', CONCAT(p_tbl, '.', p_def));
    ELSE CALL kx_exec(p_mig, 'change column', CONCAT(p_tbl, '.', p_col, ' -> ', p_type),
                      CONCAT('ALTER TABLE `', p_tbl, '` MODIFY COLUMN ', p_def));
    END IF;
  END IF;
END$$

CREATE PROCEDURE kx_add_index(IN p_mig INT, IN p_tbl VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin,
                              IN p_idx VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_unique INT,
                              IN p_cols VARCHAR(2000) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_def TEXT CHARSET utf8mb4 COLLATE utf8mb4_bin)
kx_body: BEGIN
  DECLARE v_t VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin DEFAULT IF(@kx_lctn = 0, p_tbl, LOWER(p_tbl));
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  IF NOT EXISTS (SELECT 1 FROM (SELECT INDEX_NAME, 1 - MAX(NON_UNIQUE) AS u,
                                       LOWER(GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX SEPARATOR ',')) AS c
                                FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE()
                                  AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)
                                GROUP BY INDEX_NAME) i
                 WHERE LOWER(i.INDEX_NAME) = LOWER(p_idx) OR (i.u = p_unique AND i.c = LOWER(p_cols))) THEN
    IF @kx_check_only = 1 THEN
      IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
                 AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)) THEN
        CALL kx_log_plan(p_mig, 'add index', CONCAT(p_tbl, '.', p_idx));
      END IF;
    ELSE
      CALL kx_exec(p_mig, 'add index', CONCAT(p_tbl, '.', p_idx), CONCAT('ALTER TABLE `', p_tbl, '` ADD ', p_def));
    END IF;
  END IF;
END$$

CREATE PROCEDURE kx_add_fk(IN p_mig INT, IN p_tbl VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin,
                           IN p_fk VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_cols VARCHAR(2000) CHARSET utf8mb4 COLLATE utf8mb4_bin,
                           IN p_ref VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_refcols VARCHAR(2000) CHARSET utf8mb4 COLLATE utf8mb4_bin, IN p_def TEXT CHARSET utf8mb4 COLLATE utf8mb4_bin)
kx_body: BEGIN
  DECLARE v_t VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin DEFAULT IF(@kx_lctn = 0, p_tbl, LOWER(p_tbl));
  DECLARE v_r VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin DEFAULT IF(@kx_lctn = 0, p_ref, LOWER(p_ref));
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  IF NOT EXISTS (SELECT 1 FROM (SELECT k.CONSTRAINT_NAME AS n, LOWER(GROUP_CONCAT(k.COLUMN_NAME ORDER BY k.ORDINAL_POSITION)) AS c,
                                       MAX(k.REFERENCED_TABLE_NAME) AS r,
                                       LOWER(GROUP_CONCAT(k.REFERENCED_COLUMN_NAME ORDER BY k.ORDINAL_POSITION)) AS rc
                                FROM information_schema.KEY_COLUMN_USAGE k
                                WHERE k.TABLE_SCHEMA = DATABASE() AND k.REFERENCED_TABLE_NAME IS NOT NULL
                                  AND (CASE WHEN @kx_lctn = 0 THEN k.TABLE_NAME = v_t ELSE LOWER(k.TABLE_NAME) = v_t END)
                                GROUP BY k.CONSTRAINT_NAME) f
                 WHERE LOWER(f.n) = LOWER(p_fk)
                    OR (f.c = LOWER(p_cols) AND f.rc = LOWER(p_refcols)
                        AND (CASE WHEN @kx_lctn = 0 THEN f.r = v_r ELSE LOWER(f.r) = v_r END))) THEN
    IF @kx_check_only = 1 THEN
      IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
                 AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)) THEN
        CALL kx_log_plan(p_mig, 'add foreign key', CONCAT(p_tbl, '.', p_fk));
      END IF;
    ELSE
      CALL kx_exec(p_mig, 'add foreign key', CONCAT(p_tbl, '.', p_fk), CONCAT('ALTER TABLE `', p_tbl, '` ADD ', p_def));
    END IF;
  END IF;
END$$

-- Removes an index that a migration replaces, only while that migration is not recorded and only when the
-- replacement (an index starting with the same first column) already exists, so foreign keys stay covered.
CREATE PROCEDURE kx_drop_index(IN p_mig INT, IN p_tbl VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin,
                               IN p_idx VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin)
kx_body: BEGIN
  DECLARE v_t VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin DEFAULT IF(@kx_lctn = 0, p_tbl, LOWER(p_tbl));
  DECLARE v_first VARCHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_bin;
  DECLARE v_rec INT DEFAULT 0;
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  SELECT recorded INTO v_rec FROM kx_mig WHERE mig_no = p_mig;
  SELECT MAX(COLUMN_NAME) INTO v_first FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE()
    AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)
    AND LOWER(INDEX_NAME) = LOWER(p_idx) AND SEQ_IN_INDEX = 1;
  IF v_first IS NOT NULL AND v_rec = 0 THEN
    IF NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE()
                   AND (CASE WHEN @kx_lctn = 0 THEN TABLE_NAME = v_t ELSE LOWER(TABLE_NAME) = v_t END)
                   AND LOWER(INDEX_NAME) <> LOWER(p_idx) AND SEQ_IN_INDEX = 1 AND COLUMN_NAME = v_first) THEN
      IF @kx_check_only = 0 THEN
        SET @kx_failed = 1;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'KINI update: replacement index missing; index was not removed.';
      END IF;
    END IF;
    IF @kx_check_only = 1 THEN CALL kx_log_plan(p_mig, 'drop replaced index', CONCAT(p_tbl, '.', p_idx));
    ELSE CALL kx_exec(p_mig, 'drop replaced index', CONCAT(p_tbl, '.', p_idx),
                      CONCAT('ALTER TABLE `', p_tbl, '` DROP INDEX `', p_idx, '`'));
    END IF;
  ELSEIF v_first IS NOT NULL THEN
    INSERT INTO kx_issue (severity, phase, detail) VALUES ('WARN', 'apply',
      CONCAT('Index `', p_tbl, '`.`', p_idx, '` still exists although its migration is recorded; left untouched.'));
  END IF;
END$$

-- After a migration's schema changes: verify them, then open the transaction for its data + history row.
CREATE PROCEDURE kx_begin(IN p_mig INT, IN p_id VARCHAR(150) CHARSET utf8mb4 COLLATE utf8mb4_bin)
kx_body: BEGIN
  DECLARE v_rec INT DEFAULT 0;
  DECLARE v_stop INT DEFAULT 0;
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  SET @kx_in_data = 0;
  SELECT recorded INTO v_rec FROM kx_mig WHERE mig_no = p_mig;
  IF v_rec = 0 AND @kx_check_only = 0 THEN
    CALL kx_snapshot();
    DELETE FROM kx_issue WHERE phase = CONCAT('verify ', p_id);
    CALL kx_check_objects(3, p_mig, CONCAT('verify ', p_id));
    SELECT COUNT(*) INTO v_stop FROM kx_issue WHERE phase = CONCAT('verify ', p_id) AND severity = 'STOP';
    IF v_stop > 0 THEN
      SET @kx_failed = 1;
      SELECT severity, phase, detail FROM kx_issue WHERE phase = CONCAT('verify ', p_id);
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'KINI update: schema verification of a migration failed; it was NOT recorded.';
    END IF;
    START TRANSACTION;
    SET @kx_in_data = 1;
  ELSEIF v_rec = 0 THEN
    CALL kx_log_plan(p_mig, 'record migration', p_id);
  END IF;
END$$

CREATE PROCEDURE kx_data(IN p_mig INT, IN p_sql LONGTEXT CHARSET utf8mb4 COLLATE utf8mb4_bin)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET @kx_in_data = 0;
    SET @kx_failed = 1;
    RESIGNAL;
  END;
  IF @kx_in_data = 1 THEN
    SET @kx_sql = p_sql;
    PREPARE kx_stmt FROM @kx_sql;
    EXECUTE kx_stmt;
    INSERT INTO kx_log (mig_no, action, detail) VALUES (p_mig, 'data', CONCAT(ROW_COUNT(), ' row(s): ', LEFT(REPLACE(p_sql, '\n', ' '), 300)));
    DEALLOCATE PREPARE kx_stmt;
  ELSEIF @kx_check_only = 1 AND @kx_preflight_ok = 1 AND (SELECT recorded FROM kx_mig WHERE mig_no = p_mig) = 0 THEN
    CALL kx_log_plan(p_mig, 'data', LEFT(REPLACE(p_sql, '\n', ' '), 300));
  END IF;
END$$

CREATE PROCEDURE kx_record(IN p_mig INT, IN p_id VARCHAR(150) CHARSET utf8mb4 COLLATE utf8mb4_bin)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET @kx_in_data = 0;
    SET @kx_failed = 1;
    RESIGNAL;
  END;
  IF @kx_in_data = 1 THEN
    INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`) VALUES (p_id, '8.0.18');
    COMMIT;
    SET @kx_in_data = 0;
    INSERT INTO kx_log (mig_no, action, detail) VALUES (p_mig, 'recorded migration', p_id);
    CALL kx_refresh_recorded();
  END IF;
END$$

CREATE PROCEDURE kx_final()
kx_body: BEGIN
  IF @kx_preflight_ok <> 1 THEN LEAVE kx_body; END IF;
  CALL kx_stop_if_failed();
  IF @kx_check_only = 0 THEN
    CALL kx_snapshot();
    CALL kx_refresh_recorded();
    CALL kx_check_objects(4, NULL, 'final check');
    INSERT INTO kx_issue (severity, phase, detail)
      SELECT 'STOP', 'final check', CONCAT('Migration not recorded: ', migration_id) FROM kx_mig WHERE recorded = 0;
    CALL kx_count_rows('after');
    INSERT INTO kx_issue (severity, phase, detail)
      SELECT 'STOP', 'final check', CONCAT('Row count of `', b.tbl, '` went down from ', b.n, ' to ', IFNULL(a.n, 0))
      FROM kx_cnt_b b LEFT JOIN kx_cnt_a a ON a.tbl = b.tbl
      WHERE IFNULL(a.n, 0) < b.n;
  END IF;
END$$

DELIMITER ;

-- ------------------------------------------------------------------------------------------- expected final schema

INSERT INTO kx_mig (mig_no, migration_id) VALUES
(0,'20261022092454_InitialCreate'),
(1,'20261027123432_AddPublicCourseVisibility'),
(2,'20261118090000_AdoptCourseEnrollmentUpiWorkflow'),
(3,'20261118100000_AddLeaveRequestAttachments'),
(4,'20261118110000_AddCoursePosterUrl'),
(5,'20261118120000_AddOrganizationLogoUrl'),
(6,'20261124163754_AddSuperAdminMfaAndPlatformAuditLog'),
(7,'20261124172441_AddOrganizationLifecycle'),
(8,'20261125005743_AddOrganizationProfileAndTenantCatalogs'),
(9,'20261125015207_AddPlatformSubscriptionBilling'),
(10,'20261125181714_AddFeatureAccessAndPlatformRoles'),
(11,'20261126013534_AddPlatformOperations'),
(12,'20261126142703_AddSubscriptionPaymentSource'),
(13,'20261126154534_AddOrganizationYoupiMerchants'),
(14,'20261127082216_AddEnquirySourceAndOrganization'),
(15,'20261127101846_AddInstituteWebsites'),
(16,'20261128155243_AddWebsiteTestimonialsAndMentorProfiles'),
(17,'20261130101622_AddWebsiteEnquiryStatus'),
(18,'20261130103237_AddStudentSingleSession'),
(19,'20261130110317_AddExamSecurity'),
(20,'20261130115443_AddWebsiteEnquiryWork'),
(21,'20261130121626_AddEnquiryConversion'),
(22,'20261205050149_AddWebsiteTheme'),
(23,'20261205062615_AddCertificateSignatory'),
(24,'20261205130745_AddOrganizationBranding'),
(25,'20261205154909_AddCareerProfiles'),
(26,'20261205165005_AddInterviewCoachFoundation'),
(27,'20261206050637_AddKiniCopilotConversations'),
(28,'20261206080547_AddModuleProgressTracking'),
(29,'20261207055654_AddPublicAssistant'),
(30,'20261210165742_AddCoursePlanningAvailability'),
(31,'20261210172359_AddClassScheduling'),
(32,'20261210174515_AddClassSessions'),
(33,'20261211055550_AddTeachingReviews'),
(34,'20261212211118_AddHrmsShifts'),
(35,'20261212211151_AddHrmsWorkCalendar'),
(36,'20261212211225_AddHrmsAttendancePolicy'),
(37,'20261212211305_AddHrmsAttendanceDaySummary'),
(38,'20261212211404_AddHrmsStaffSecurity'),
(39,'20261212211449_AddHrmsEmploymentDates'),
(40,'20261213073805_AddHrmsDailyProcessing'),
(41,'20261213111228_AddHrmsMonthStatements'),
(42,'20261213160311_AddHrmsAttendanceCorrections');
INSERT INTO kx_x_tbl (mig_no, tbl) VALUES
(0,'AssessmentOptions'),
(0,'AssessmentQuestions'),
(0,'Assessments'),
(27,'AssistantConversations'),
(27,'AssistantMessages'),
(42,'AttendanceChangeLogs'),
(42,'AttendanceCorrectionAttachments'),
(42,'AttendanceCorrectionRequests'),
(37,'AttendanceDaySummaries'),
(41,'AttendanceMonthEvents'),
(37,'AttendanceMonthLocks'),
(41,'AttendanceMonthStatements'),
(36,'AttendancePolicies'),
(0,'AttendanceSessions'),
(0,'Attendances'),
(2,'BatchAssignmentHistory'),
(28,'BatchModuleAssignments'),
(0,'BatchModuleCompletions'),
(0,'Batches'),
(0,'Branches'),
(25,'CareerGoals'),
(25,'CareerProfiles'),
(0,'ChatAttachments'),
(0,'ChatConversations'),
(0,'ChatMessages'),
(28,'ClassCompletionReportTopics'),
(28,'ClassCompletionReports'),
(33,'ClassSessionCorrections'),
(32,'ClassSessions'),
(0,'Competencies'),
(0,'Coupons'),
(2,'CourseEnrollments'),
(0,'CourseLessons'),
(0,'CourseModules'),
(2,'CoursePayments'),
(28,'CourseSyllabusVersionModules'),
(28,'CourseSyllabusVersions'),
(0,'CourseTopics'),
(0,'Courses'),
(0,'Departments'),
(0,'EmployeeAttendances'),
(0,'EmployeeDocuments'),
(0,'EmployeeEducations'),
(0,'EmployeePerformances'),
(0,'EmployeePermissions'),
(0,'EmployeeProfiles'),
(0,'EmployeeSkills'),
(35,'EmployeeWeeklyOffs'),
(0,'EmployeeWorkExperiences'),
(0,'Employees'),
(2,'EnrollmentApprovalHistory'),
(10,'FeatureChangeHistory'),
(0,'Goals'),
(35,'Holidays'),
(0,'HrAnnouncements'),
(0,'HrCalendarEvents'),
(0,'HrResources'),
(0,'HrSettings'),
(26,'InterviewAnswers'),
(26,'InterviewEvaluations'),
(26,'InterviewMentorReviews'),
(26,'InterviewQuestionBank'),
(26,'InterviewQuestions'),
(26,'InterviewReports'),
(26,'InterviewSessions'),
(0,'Invoices'),
(3,'LeaveRequestAttachments'),
(0,'LeaveRequests'),
(31,'LiveClassScheduleChanges'),
(0,'LiveClasses'),
(0,'MeetingEvents'),
(0,'MeetingPlatforms'),
(30,'MentorAvailabilityExceptions'),
(30,'MentorAvailabilitySlots'),
(33,'MentorWorkLogs'),
(0,'Mentors'),
(28,'ModuleProgressAuditLogs'),
(0,'Notifications'),
(0,'Orders'),
(24,'OrganizationBrandings'),
(10,'OrganizationFeatureOverrides'),
(2,'OrganizationPaymentSettings'),
(15,'OrganizationSlugRedirects'),
(16,'OrganizationTestimonials'),
(10,'OrganizationUsageLimits'),
(15,'OrganizationWebsites'),
(13,'OrganizationYoupiMerchants'),
(0,'Organizations'),
(0,'OtpVerifications'),
(2,'PasswordSetupTokens'),
(0,'Payments'),
(0,'Permissions'),
(10,'PlanFeatures'),
(11,'PlatformAnnouncementReads'),
(11,'PlatformAnnouncementTargets'),
(11,'PlatformAnnouncements'),
(6,'PlatformAuditLogs'),
(11,'PlatformEmailOutbox'),
(10,'PlatformFeatures'),
(11,'PlatformNotificationPreferences'),
(9,'PlatformPaymentSettings'),
(10,'PlatformPermissions'),
(10,'PlatformRolePermissions'),
(10,'PlatformRoles'),
(11,'PlatformSettings'),
(11,'PlatformSupportAttachments'),
(11,'PlatformSupportMessages'),
(11,'PlatformSupportSlaPolicies'),
(11,'PlatformSupportTicketHistory'),
(11,'PlatformSupportTickets'),
(10,'PlatformUserRoles'),
(29,'PublicAssistantFaqs'),
(29,'PublicAssistantMessages'),
(29,'PublicAssistantSessions'),
(29,'PublicAssistantSettings'),
(0,'RoleCompetencies'),
(0,'RolePermissions'),
(0,'Roles'),
(34,'ShiftAssignments'),
(34,'Shifts'),
(0,'Skills'),
(38,'StaffDevices'),
(0,'StudentAssessmentAnswers'),
(0,'StudentAssessments'),
(0,'StudentEnrollments'),
(28,'StudentModuleProgress'),
(0,'Students'),
(9,'SubscriptionHistory'),
(9,'SubscriptionInvoices'),
(9,'SubscriptionNotifications'),
(9,'SubscriptionOrders'),
(9,'SubscriptionPayments'),
(9,'SubscriptionPlans'),
(0,'Subscriptions'),
(0,'SuperAdmins'),
(32,'TeachingPolicies'),
(0,'Teams'),
(0,'UserPermissions'),
(0,'Users'),
(35,'WeeklyOffPolicies'),
(19,'assessment_attempt_events'),
(0,'get_in_touches'),
(0,'registrations'),
(38,'staff_sessions'),
(18,'student_login_events'),
(18,'student_sessions'),
(20,'website_enquiry_activities'),
(20,'website_enquiry_follow_ups');
INSERT INTO kx_x_col (mig_no, tbl, col, col_type, is_nullable, col_default, charset_name, collation_name, extra, alt_mig, alt_type, alt_nullable) VALUES
(0,'AssessmentOptions','IsCorrect','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AssessmentOptions','OptionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'AssessmentOptions','OptionText','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'AssessmentOptions','QuestionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AssessmentQuestions','AssessmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AssessmentQuestions','CorrectAnswer','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'AssessmentQuestions','Difficulty','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'AssessmentQuestions','Marks','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AssessmentQuestions','OrderNo','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AssessmentQuestions','QuestionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'AssessmentQuestions','QuestionText','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'AssessmentQuestions','QuestionType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Assessments','AssessmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Assessments','AssessmentType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'Assessments','AutoSubmitAfterViolations','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Assessments','DurationMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','EndDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(19,'Assessments','MaxAttempts','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','PassingMarks','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'Assessments','ShuffleOptions','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(19,'Assessments','ShuffleQuestions','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(0,'Assessments','StartDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'Assessments','SuspiciousThreshold','int','NO','5','','','',NULL,NULL,NULL),
(0,'Assessments','Title','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Assessments','TotalMarks','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Assessments','UpdatedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantConversations','AssistantConversationId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(27,'AssistantConversations','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantConversations','DeletedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantConversations','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantConversations','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantConversations','Role','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantConversations','Title','varchar(120)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantConversations','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantConversations','UserId','int','YES',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantConversations','UserKey','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantMessages','AssistantConversationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantMessages','AssistantMessageId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(27,'AssistantMessages','BlocksJson','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantMessages','CompletionTokens','int','YES',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantMessages','Content','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantMessages','CostUsd','decimal(12,6)','YES',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantMessages','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantMessages','FailureCode','varchar(40)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantMessages','Feedback','int','NO',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantMessages','Model','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantMessages','PageType','varchar(40)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantMessages','PromptTokens','int','YES',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantMessages','Sender','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(27,'AssistantMessages','SupersededAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(27,'AssistantMessages','ToolCallsJson','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','Actor','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','ActorUserId','int','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','AfterJson','text','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','AtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','AttendanceChangeLogId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','BeforeJson','text','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','CorrectionRequestId','int','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','Date','date','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','Reason','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceChangeLogs','Source','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','AttendanceCorrectionAttachmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','AttendanceCorrectionRequestId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','ContentType','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','OriginalFileName','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','Sha256','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','SizeBytes','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','StoragePath','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','UploadedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionAttachments','UploadedByUserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','AppliedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','AttendanceCorrectionRequestId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','Date','date','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','DecisionReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','EmployeeAttendanceId','int','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','OriginalCheckIn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','OriginalCheckOut','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','OriginalDayStatus','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','OriginalStatus','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','PendingKey','varchar(40)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','Reason','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','ReplacedOverride','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','RequestedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','RequestedByUserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','RequestedCheckIn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','RequestedCheckOut','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','RequestedDayStatus','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','ReviewedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','ReviewedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','ReviewedByUserId','int','YES',NULL,'','','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','ReviewerLevel','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(42,'AttendanceCorrectionRequests','Type','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','AttendanceDaySummaryId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','ComputedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','Date','date','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','EarlyMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','IsEarlyLeave','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','IsFinal','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','IsLate','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','LateMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(40,'AttendanceDaySummaries','OverrideAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','OverrideBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','OverrideReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','PayableFraction','decimal(3,2)','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','RuleVersion','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','ScheduledMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','ShiftId','int','YES',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','Source','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','TeachingMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','WorkedMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceDaySummaries','WorkedOnOffDay','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','ActorName','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','ActorRole','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','ActorUserId','int','YES',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','AtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','AttendanceMonthEventId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','DetailsJson','text','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','Event','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','Month','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','Reason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','SnapshotVersion','int','YES',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthEvents','Year','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceMonthLocks','AttendanceMonthLockId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(37,'AttendanceMonthLocks','LockedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceMonthLocks','LockedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(37,'AttendanceMonthLocks','Month','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceMonthLocks','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(37,'AttendanceMonthLocks','Year','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','AbsentDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','ActiveKey','tinyint(1)','YES',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','AttendanceMode','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','AttendanceMonthStatementId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','BasePayableDays','decimal(6,2)','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','CreditedTeachingMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','DayHash','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','EarlyLeaveDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','EarlyMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','HalfDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','HeldClasses','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','HolidayDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','IncompleteDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','LateDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','LateDeductionDays','decimal(6,2)','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','LateMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','LockedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','LockedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','MissedClasses','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','Month','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','NoClassDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','NotEmployedDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','OverrideDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','PaidLeaveDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','PayableDays','decimal(6,2)','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','PolicyJson','text','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','PresentDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','RuleVersion','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','SandwichDeductionDays','decimal(6,2)','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','ScheduledClasses','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','ScheduledDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','ScheduledMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','ScheduledTeachingMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','StatementJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','SupersededAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','SupersededBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','UnpaidLeaveDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','VerifiedClasses','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','Version','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','WeeklyOffDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','WorkedMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','WorkedOnOffDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(41,'AttendanceMonthStatements','Year','int','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','CheckInIpAllowListJson','varchar(2000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(40,'AttendancePolicies','DailyProcessingFrom','date','YES',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','HolidayPaid','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','IncompleteIsPayable','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','LatesPerHalfDay','int','YES',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','MissedCheckoutGraceMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','RequireApprovedDevice','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','SandwichRule','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','SingleStaffSession','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(36,'AttendancePolicies','UpdatedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(36,'AttendancePolicies','WeeklyOffPaid','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AttendanceSessions','AttendanceId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AttendanceSessions','AttendanceSessionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'AttendanceSessions','DurationMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AttendanceSessions','IsCompleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AttendanceSessions','JoinedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'AttendanceSessions','LeftAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'AttendanceSessions','MeetingParticipantId','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'AttendanceSessions','ParticipantEmail','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'AttendanceSessions','ParticipantName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Attendances','AttendanceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Attendances','AttendancePercentage','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Attendances','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','FirstJoinTime','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','IsAutoMarked','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','IsLate','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','IsSynced','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','LastLeaveTime','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','LastSyncedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','LeftEarly','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','LiveClassId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Attendances','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Attendances','TotalDurationMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','ActionBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','Actor','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','CourseEnrollmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','NewBatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','PreviousBatchId','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'BatchAssignmentHistory','Remarks','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'BatchModuleAssignments','AssignedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(28,'BatchModuleAssignments','AssignedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'BatchModuleAssignments','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'BatchModuleAssignments','BatchModuleAssignmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(28,'BatchModuleAssignments','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'BatchModuleAssignments','ModuleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','BatchModuleCompletionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'BatchModuleCompletions','CompletedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','CompletedByMentorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(28,'BatchModuleCompletions','ConcurrencyVersion','int','NO','0','','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','IsCompleted','tinyint(1)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','ModuleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','Notes','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'BatchModuleCompletions','Status','varchar(20)','NO','Pending','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'BatchModuleCompletions','SyllabusVersionId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'BatchModuleCompletions','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','BatchId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Batches','BatchName','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Batches','BatchType','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','Capacity','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','Description','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Batches','EndDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','EnrolledStudents','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','LiveClasses','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','ModifiedDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','RecordedClasses','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','StartDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Batches','Status','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'Batches','SyllabusVersionId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Branches','BranchId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Branches','BranchName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Branches','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Branches','Description','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Branches','Location','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Branches','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Branches','Status','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerGoals','CareerGoalId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(25,'CareerGoals','CareerProfileId','int','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerGoals','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerGoals','IsPrimary','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerGoals','Notes','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerGoals','SortOrder','int','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerGoals','TargetRole','varchar(120)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerGoals','Timeframe','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerGoals','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','CareerInterestsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','CareerProfileId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(25,'CareerProfiles','CertificationsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','College','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','CurrentRole','varchar(120)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','Education','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','ExpectedSalaryMax','decimal(12,2)','YES',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','ExpectedSalaryMin','decimal(12,2)','YES',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','ExperienceYears','decimal(4,1)','YES',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','FrameworksJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','GraduationYear','int','YES',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','PreferredLocationsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','PreferredTechnologiesJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','ProgrammingLanguagesJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','ProjectsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','Qualification','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','SalaryCurrency','varchar(3)','NO','INR','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','TechnicalSkillsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','ToolsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(25,'CareerProfiles','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(25,'CareerProfiles','WorkMode','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatAttachments','AttachmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'ChatAttachments','ChatConversationConversationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'ChatAttachments','ConversationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatAttachments','FileSize','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatAttachments','FileType','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatAttachments','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatAttachments','MessageId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'ChatAttachments','OriginalFileName','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatAttachments','StoragePath','varchar(1000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatAttachments','StoredFileName','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatAttachments','UploadedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatAttachments','UploadedBy','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatAttachments','UploadedByType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatConversations','ConversationId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'ChatConversations','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatConversations','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatConversations','LastMessageAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'ChatConversations','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatConversations','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatConversations','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatMessages','AttachmentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'ChatMessages','ConversationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatMessages','IsRead','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatMessages','Message','varchar(5000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatMessages','MessageId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'ChatMessages','ReadAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'ChatMessages','SenderId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'ChatMessages','SenderType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'ChatMessages','SentAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReportTopics','ClassCompletionReportId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReportTopics','ClassCompletionReportTopicId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(28,'ClassCompletionReportTopics','TopicId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReports','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReports','ClassCompletionReportId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(28,'ClassCompletionReports','ClassType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ClassCompletionReports','LiveClassId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReports','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReports','ModuleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReports','ModuleStatusAfter','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ClassCompletionReports','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReports','Remarks','varchar(2000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ClassCompletionReports','Status','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ClassCompletionReports','SubmittedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ClassCompletionReports','SubmittedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','ClassSessionCorrectionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(33,'ClassSessionCorrections','LiveClassId','int','NO',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','OriginalEndUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','OriginalStartUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','Reason','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','RequestedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','RequestedEndUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','RequestedStartUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','ReviewNote','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','ReviewedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','ReviewedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'ClassSessionCorrections','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','ActiveMentorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','ActualMinutes','int','YES',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','ClassSessionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(32,'ClassSessions','CreditedMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','EndDevice','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','EndIp','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','EndedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','EndedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','Flags','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','FollowUpRequired','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','Homework','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','LiveClassId','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','Notes','varchar(2000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','ReviewNote','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','ReviewedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','ReviewedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','ScheduledMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','StartDevice','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','StartIp','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','StartedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','StartedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(32,'ClassSessions','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(32,'ClassSessions','Verification','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Competencies','CompetencyId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Competencies','CompetencyName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Competencies','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Competencies','Description','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Competencies','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Coupons','CouponCode','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Coupons','DiscountAmount','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Coupons','DiscountPercentage','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Coupons','ExpiryDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Coupons','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Coupons','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','AccountStatus','varchar(30)','NO','NotCreated','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','Address','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','CollegeName','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','ConcurrencyStamp','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','CourseFee','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','CurrentBatchId','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','Email','varchar(254)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','EnrollmentAccessKeyExpiresAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','EnrollmentAccessKeyHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','EnrollmentNumber','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','EnrollmentStatus','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','FullName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(2,'CourseEnrollments','IdempotencyKeyHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','MobileNumber','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','PaymentReference','varchar(100)','NO','','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','PaymentStatus','varchar(30)','NO','NotSubmitted','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','Qualification','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','RejectionReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','ReviewedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','ReviewedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CourseEnrollments','StudentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','TermsAcceptedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','UpdatedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CourseEnrollments','UserId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'CourseLessons','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'CourseLessons','LessonId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'CourseLessons','LessonName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'CourseLessons','LessonNumber','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'CourseLessons','TopicId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'CourseModules','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'CourseModules','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'CourseModules','EstimatedDurationMinutes','int','YES',NULL,'','','',NULL,NULL,NULL),
(28,'CourseModules','IsArchived','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(0,'CourseModules','ModuleId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'CourseModules','ModuleName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'CourseModules','ModuleNumber','int','NO',NULL,'','','',NULL,NULL,NULL),
(30,'CourseModules','PlannedClassCount','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CoursePayments','Amount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CoursePayments','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CoursePayments','EnrollmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CoursePayments','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(2,'CoursePayments','IdempotencyKeyHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','PaymentDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'CoursePayments','PaymentMethod','varchar(30)','NO','','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','PaymentStatus','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','RejectionReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','Remarks','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','ReviewedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','ScreenshotContentType','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','ScreenshotPath','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','ScreenshotSha256','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','ScreenshotSizeBytes','bigint','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CoursePayments','UTRNumber','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'CoursePayments','VerifiedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'CoursePayments','VerifiedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersionModules','ModuleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersionModules','SequenceNumber','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersionModules','SyllabusVersionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersionModules','SyllabusVersionModuleId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','ApprovedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','ApprovedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','CreatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','CreatedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','Notes','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','SubmittedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','SubmittedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','SyllabusVersionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(28,'CourseSyllabusVersions','VersionNumber','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'CourseTopics','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'CourseTopics','IsArchived','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(28,'CourseTopics','IsMandatory','tinyint(1)','NO','1','','','',NULL,NULL,NULL),
(0,'CourseTopics','ModuleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'CourseTopics','TopicId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'CourseTopics','TopicName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'CourseTopics','TopicNumber','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Courses','CourseCode','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Courses','CourseId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Courses','CourseName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Courses','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Courses','Duration','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Courses','IsArchived','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(0,'Courses','IsPublic','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(0,'Courses','Level','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Courses','MentorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Courses','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Courses','PdfUrl','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(4,'Courses','PosterUrl','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Courses','Price','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Courses','Status','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Departments','BranchId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Departments','DepartmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Departments','Description','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Departments','ManagerId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Departments','Name','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Departments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeAttendances','AttendanceDate','date','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeAttendances','CheckIn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(38,'EmployeeAttendances','CheckInDeviceId','int','YES',NULL,'','','',NULL,NULL,NULL),
(38,'EmployeeAttendances','CheckInIp','varchar(45)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeAttendances','CheckOut','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(38,'EmployeeAttendances','CheckOutDeviceId','int','YES',NULL,'','','',NULL,NULL,NULL),
(38,'EmployeeAttendances','CheckOutIp','varchar(45)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeAttendances','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeAttendances','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeAttendances','EmployeeAttendanceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeeAttendances','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeAttendances','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeAttendances','IsLateCheckout','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeAttendances','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(42,'EmployeeAttendances','OriginalCheckIn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(42,'EmployeeAttendances','OriginalCheckOut','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeAttendances','Remarks','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(34,'EmployeeAttendances','ShiftId','int','YES',NULL,'','','',NULL,NULL,NULL),
(42,'EmployeeAttendances','Source','varchar(20)','NO','Punch','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeAttendances','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeAttendances','WorkingHours','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeDocuments','Category','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeDocuments','ContentType','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeDocuments','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeDocuments','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeDocuments','DocumentType','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeDocuments','EmployeeDocumentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeeDocuments','EmployeeProfileId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeDocuments','FileSize','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeDocuments','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeDocuments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeDocuments','OriginalFileName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeDocuments','StoredFileName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeDocuments','StoredFilePath','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeDocuments','UploadedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeEducations','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeEducations','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeEducations','EmployeeEducationId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeeEducations','EmployeeProfileId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeEducations','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeEducations','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeEducations','Percentage','decimal(5,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeEducations','Qualification','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeEducations','Specialization','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeEducations','University','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeEducations','Year','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePerformances','Attendance','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePerformances','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeePerformances','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePerformances','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePerformances','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePerformances','Notes','varchar(4000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeePerformances','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePerformances','PerformanceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeePerformances','PerformanceScore','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePerformances','Period','varchar(7)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeePerformances','TargetCompletion','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePermissions','CanAccess','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePermissions','CanAdd','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePermissions','CanDelete','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePermissions','CanEdit','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePermissions','CanView','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePermissions','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeePermissions','EmployeePermissionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeePermissions','PermissionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','AadhaarNumber','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','AccountHolderName','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','AccountNumber','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','AnnualCtc','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','BankName','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','BasicSalaryMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','BloodGroup','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','BranchName','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','CityVillage','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','ConveyanceAllowanceMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','Country','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','CustomerId','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','DateOfBirth','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','DepartmentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','Designation','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','District','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','EmployeeCode','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','EmployeePfMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','EmployeeProfileId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeeProfiles','EmployerPfMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','Gender','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','HouseNumber','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','HraMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','IFSCCode','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','JoiningDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','MaritalStatus','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','MedicalAllowanceMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','MiddleName','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','OtherDeductionMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','PFAccountNumber','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','PanNumber','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','Pincode','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','ProfessionalTaxMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','SpecialAllowanceMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','State','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','StreetArea','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','TdsMonthly','decimal(18,2)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeProfiles','UANNumber','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeProfiles','UpdatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeSkills','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeSkills','EmployeeSkillId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeeSkills','Level','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeSkills','SkillId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeSkills','Verified','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(35,'EmployeeWeeklyOffs','EffectiveFrom','date','NO',NULL,'','','',NULL,NULL,NULL),
(35,'EmployeeWeeklyOffs','EffectiveTo','date','YES',NULL,'','','',NULL,NULL,NULL),
(35,'EmployeeWeeklyOffs','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(35,'EmployeeWeeklyOffs','EmployeeWeeklyOffId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(35,'EmployeeWeeklyOffs','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(35,'EmployeeWeeklyOffs','WeeklyOffPolicyId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','CompanyName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','Description','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','Designation','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','EmployeeProfileId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','EmployeeWorkExperienceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','FromDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','ReasonForLeaving','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','ToDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'EmployeeWorkExperiences','YearsOfExperience','decimal(6,2)','YES',NULL,'','','',NULL,NULL,NULL),
(39,'Employees','AttendanceMode','varchar(20)','NO','Office','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Employees','DepartmentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Employees','Email','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','EmployeeId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Employees','EmployeeType','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(39,'Employees','ExitDate','date','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Employees','FirstName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','GoogleSubjectId','varchar(255)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Employees','LastName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Employees','PasswordHash','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','Phone','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','ProfilePhotoUrl','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','Role','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Employees','UserId','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','Action','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','ActionBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','Actor','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','EnrollmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','FromStatus','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','Remarks','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'EnrollmentApprovalHistory','ToStatus','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','ChangeType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','ChangedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','FeatureCode','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','FeatureId','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(10,'FeatureChangeHistory','NewValue','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','PlanId','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','PreviousValue','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'FeatureChangeHistory','Reason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Goals','GoalId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Goals','OwnerId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Goals','Quarter','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Goals','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Goals','Title','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(35,'Holidays','CreatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(35,'Holidays','CreatedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(35,'Holidays','Date','date','NO',NULL,'','','',NULL,NULL,NULL),
(35,'Holidays','DepartmentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(35,'Holidays','HolidayId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(35,'Holidays','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(35,'Holidays','Name','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(35,'Holidays','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(35,'Holidays','Type','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrAnnouncements','AnnouncementId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'HrAnnouncements','Audience','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrAnnouncements','Content','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrAnnouncements','CreatedBy','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrAnnouncements','CreatedByEmployeeId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrAnnouncements','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrAnnouncements','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrAnnouncements','ExpiryDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrAnnouncements','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrAnnouncements','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrAnnouncements','PublishDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrAnnouncements','Status','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrAnnouncements','Title','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','AllDay','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','BatchId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','Color','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','CourseId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','CreatedBy','varchar(255)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','Description','varchar(4000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','EmployeeId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','EndDateTime','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','EventId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'HrCalendarEvents','EventType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','Location','varchar(255)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','MeetingLink','varchar(2000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','StartDateTime','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','StudentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrCalendarEvents','Title','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrCalendarEvents','UpdatedDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrResources','Category','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrResources','Description','varchar(4000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','FileSize','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrResources','FileType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrResources','Name','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrResources','OriginalFileName','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','ResourceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'HrResources','StoredFileName','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','StoredFilePath','varchar(1000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','UploadedBy','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrResources','UploadedByEmployeeId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrResources','UploadedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','AccentColor','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrSettings','AttendanceAlerts','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','BatchScheduleUpdates','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','CompactView','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','DarkMode','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrSettings','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','EmployeeUpdates','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','HrSettingsId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'HrSettings','InstituteAnnouncements','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','LeaveRequests','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','PerformanceUpdates','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','PhotoUrl','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'HrSettings','SidebarCollapsedByDefault','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','TwoFactorEnabled','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'HrSettings','UpdatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewAnswers','AnswerText','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewAnswers','InterviewAnswerId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(26,'InterviewAnswers','InterviewQuestionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewAnswers','IsSkipped','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewAnswers','SubmittedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewAnswers','TimeTakenSeconds','int','YES',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewEvaluations','AiModel','varchar(120)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','AiPromptVersion','varchar(40)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','AiProvider','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','AiScore','decimal(5,2)','YES',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewEvaluations','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewEvaluations','CriteriaJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','Feedback','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','FinalScore','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewEvaluations','InterviewAnswerId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewEvaluations','InterviewEvaluationId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(26,'InterviewEvaluations','MatchedConceptsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','MissingConceptsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','RubricScore','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewEvaluations','ScoringVersion','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewEvaluations','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','Comment','varchar(4000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','InterviewMentorReviewId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(26,'InterviewMentorReviews','InterviewSessionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','IsReviewed','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','RecommendedDifficulty','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','RecommendedMode','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','RecommendedTopic','varchar(120)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewMentorReviews','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','Category','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','Difficulty','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','ExpectedConceptsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','FollowUpGuidance','varchar(2000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','InterviewQuestionBankId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(26,'InterviewQuestionBank','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','JobRolesJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','Mode','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','QuestionText','varchar(2000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','ReferenceExplanation','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','RubricJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','Technology','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestionBank','Version','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestions','AskedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestions','BankQuestionId','int','YES',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestions','Category','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestions','Difficulty','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestions','ExpectedConceptsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestions','InterviewQuestionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(26,'InterviewQuestions','InterviewSessionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestions','IsFollowUp','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestions','ParentQuestionId','int','YES',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestions','QuestionText','varchar(2000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestions','ReferenceExplanation','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestions','RubricJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewQuestions','Sequence','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewQuestions','Technology','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewReports','AiAverage','decimal(5,2)','YES',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','AreaScoresJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewReports','CompletionStatus','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewReports','GeneratedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','InterviewReportId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(26,'InterviewReports','InterviewSessionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','MissingConceptsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewReports','OverallScore','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','QuestionsAnswered','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','QuestionsAsked','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','QuestionsSkipped','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','RecommendedTopicsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewReports','RubricAverage','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewReports','ScoringVersion','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewReports','StrongAreasJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewReports','WeakAreasJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewSessions','CompletedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewSessions','Difficulty','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewSessions','FollowUpLimit','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','FollowUpsAsked','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','InterviewSessionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(26,'InterviewSessions','JobRole','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewSessions','LastActivityAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','Mode','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewSessions','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','PlannedQuestionCount','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','PlannedQuestionIdsJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewSessions','StartedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(26,'InterviewSessions','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(26,'InterviewSessions','TechnologiesJson','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','BalanceAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','BillingAddress','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','CancellationReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','CancelledDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','Currency','varchar(3)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','DiscountAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','DueDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','InvoiceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Invoices','InvoiceNumber','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','IssueDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','Notes','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','PaidAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','PaidDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','PlaceOfSupply','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','SubTotal','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','TaxAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','TaxPercentage','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','TaxType','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Invoices','TaxableAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Invoices','TotalAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','ContentType','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','LeaveRequestAttachmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','LeaveRequestId','int','NO',NULL,'','','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','OriginalFileName','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','Sha256','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','SizeBytes','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','StoragePath','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','UploadedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(3,'LeaveRequestAttachments','UploadedByUserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','AppliedOn','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','ApprovedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','ApprovedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LeaveRequests','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','EndDate','date','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','LeaveRequestId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'LeaveRequests','LeaveType','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LeaveRequests','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','Reason','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LeaveRequests','RejectionReason','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LeaveRequests','StartDate','date','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LeaveRequests','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','ChangeType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','ChangedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','ChangedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','FromDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','FromEndTime','time(6)','YES',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','FromStartTime','time(6)','YES',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','LiveClassId','int','NO',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','LiveClassScheduleChangeId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','Reason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','ToDate','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','ToEndTime','time(6)','YES',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClassScheduleChanges','ToStartTime','time(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','ClassTitle','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'LiveClasses','ClassType','varchar(20)','NO','Regular','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(31,'LiveClasses','Classroom','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClasses','DeliveryMode','varchar(20)','NO','Online','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','EndTime','time(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','HostLink','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','LiveClassId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'LiveClasses','MeetingId','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','MeetingLink','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','MeetingPassword','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','MeetingPlatform','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','ModuleId','int','NO','0','','','',NULL,NULL,NULL),
(0,'LiveClasses','ModulePdfName','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','ModulePdfPath','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','RecordingEnabled','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','RecordingName','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','RecordingPath','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','RecordingUploadedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','RecordingUrl','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','ReminderSent','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClasses','ScheduleVersion','int','NO','0','','','',NULL,NULL,NULL),
(0,'LiveClasses','ScheduledDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(31,'LiveClasses','SeriesId','varchar(36)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'LiveClasses','StartTime','time(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'LiveClasses','TopicId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'LiveClasses','UpdatedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'MeetingEvents','EventId','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'MeetingEvents','EventTime','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'MeetingEvents','EventType','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'MeetingEvents','IsProcessed','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'MeetingEvents','LiveClassId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'MeetingEvents','MeetingEventId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'MeetingEvents','MeetingId','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'MeetingEvents','ParticipantEmail','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'MeetingEvents','ParticipantId','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'MeetingEvents','ParticipantName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'MeetingEvents','StudentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'MeetingPlatforms','MeetingPlatformId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'MeetingPlatforms','PlatformName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','CreatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','CreatedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','EndDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','EndTime','time(6)','YES',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','Kind','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','MentorAvailabilityExceptionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','Reason','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','StartDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilityExceptions','StartTime','time(6)','YES',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','DayOfWeek','int','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','EndTime','time(6)','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','Kind','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','MentorAvailabilitySlotId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','StartTime','time(6)','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(30,'MentorAvailabilitySlots','UpdatedBy','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'MentorWorkLogs','Activity','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'MentorWorkLogs','CreatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(33,'MentorWorkLogs','Description','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'MentorWorkLogs','MentorId','int','NO',NULL,'','','',NULL,NULL,NULL),
(33,'MentorWorkLogs','MentorWorkLogId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(33,'MentorWorkLogs','Minutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(33,'MentorWorkLogs','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(33,'MentorWorkLogs','ReviewNote','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'MentorWorkLogs','ReviewedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(33,'MentorWorkLogs','ReviewedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'MentorWorkLogs','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(33,'MentorWorkLogs','WorkDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Mentors','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Mentors','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Mentors','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Mentors','Email','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Mentors','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Mentors','FirstName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Mentors','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Mentors','LastName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Mentors','MentorId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Mentors','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Mentors','PasswordHash','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Mentors','Phone','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(16,'Mentors','PublicBio','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(16,'Mentors','PublicTitle','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(16,'Mentors','ShowOnWebsite','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(0,'Mentors','Status','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','Action','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','Actor','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','AtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','Details','varchar(4000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','EntityId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','EntityType','varchar(50)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','ModuleProgressAuditLogId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(28,'ModuleProgressAuditLogs','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','CreatedByMentorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'Notifications','DedupKey','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Notifications','EmployeeId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','IsRead','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'Notifications','Link','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Notifications','MentorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','Message','varchar(1000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Notifications','NotificationId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Notifications','NotificationType','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','ReadAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','ReferenceId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','ReferenceType','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','StudentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'Notifications','SuperAdminId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Notifications','Title','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Orders','Amount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Orders','CouponCode','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Orders','CreatedOn','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Orders','Currency','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Orders','Discount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Orders','FinalAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Orders','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Orders','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Orders','UserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(24,'OrganizationBrandings','AccentColor','varchar(7)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(24,'OrganizationBrandings','ApplyToPortals','tinyint(1)','NO','1','','','',NULL,NULL,NULL),
(24,'OrganizationBrandings','BackgroundColor','varchar(7)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(24,'OrganizationBrandings','OrganizationBrandingId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(24,'OrganizationBrandings','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(24,'OrganizationBrandings','PrimaryColor','varchar(7)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(24,'OrganizationBrandings','SecondaryColor','varchar(7)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(24,'OrganizationBrandings','Tagline','varchar(120)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(24,'OrganizationBrandings','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(24,'OrganizationBrandings','UpdatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','CreatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','ExpiresAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','FeatureId','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','Mode','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','OverrideId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','Reason','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'OrganizationFeatureOverrides','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','PayeeName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','QrCodePath','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','UpdatedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'OrganizationPaymentSettings','UpiId','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(15,'OrganizationSlugRedirects','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(15,'OrganizationSlugRedirects','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(15,'OrganizationSlugRedirects','OldSlug','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(15,'OrganizationSlugRedirects','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','AuthorDetail','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','AuthorName','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','ConcurrencyStamp','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','CreatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(16,'OrganizationTestimonials','IsPublished','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','Quote','varchar(600)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','SortOrder','int','NO',NULL,'','','',NULL,NULL,NULL),
(16,'OrganizationTestimonials','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxBatches','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxBranches','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxConcurrentClasses','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxCourses','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxEmployees','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxMentors','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxStorageMb','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','MaxStudents','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','Reason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'OrganizationUsageLimits','UpdatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(15,'OrganizationWebsites','ConcurrencyStamp','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(15,'OrganizationWebsites','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(15,'OrganizationWebsites','DraftJson','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(15,'OrganizationWebsites','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(15,'OrganizationWebsites','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(15,'OrganizationWebsites','PublishedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(15,'OrganizationWebsites','PublishedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(15,'OrganizationWebsites','PublishedJson','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(15,'OrganizationWebsites','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(15,'OrganizationWebsites','TemplateCode','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(22,'OrganizationWebsites','ThemeDraftJson','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(22,'OrganizationWebsites','ThemePublishedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(22,'OrganizationWebsites','ThemePublishedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(22,'OrganizationWebsites','ThemePublishedJson','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(22,'OrganizationWebsites','ThemeUpdatedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(15,'OrganizationWebsites','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','ConcurrencyStamp','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','IsEnabled','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','LinkedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','LinkedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','MerchantId','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','MerchantKeyProtected','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','RouteKey','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','VerifiedUpiId','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(13,'OrganizationYoupiMerchants','WebhookSecretProtected','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','ActivationTokenExpiresAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(7,'Organizations','ActivationTokenHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','Address','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Organizations','AlternatePhone','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','ApprovedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(8,'Organizations','ArchivedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(23,'Organizations','CertificateSignatoryName','varchar(120)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(23,'Organizations','CertificateSignatoryTitle','varchar(120)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(23,'Organizations','CertificateSignaturePath','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','City','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','Country','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(8,'Organizations','Currency','varchar(3)','NO','INR','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Organizations','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','Email','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','GoogleSubjectId','varchar(255)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','GstNumber','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','Industry','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(5,'Organizations','LogoUrl','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Organizations','OrganizationCode','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','OrganizationId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Organizations','OrganizationName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Organizations','OrganizationType','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','OwnerName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','PasswordHash','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','Phone','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Organizations','PinCode','varchar(10)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(15,'Organizations','Slug','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','State','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','Status','varchar(30)','NO','Active','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(7,'Organizations','StatusChangedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(7,'Organizations','StatusReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'Organizations','SubscriptionPolicy','varchar(20)','NO','Enforced','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Organizations','TimeZone','varchar(60)','NO','Asia/Kolkata','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Organizations','Website','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'OtpVerifications','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'OtpVerifications','ExpiryTime','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'OtpVerifications','Identifier','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'OtpVerifications','IsUsed','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'OtpVerifications','IsVerified','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'OtpVerifications','Otp','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'OtpVerifications','OtpType','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'OtpVerifications','OtpVerificationId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(2,'PasswordSetupTokens','CourseEnrollmentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(2,'PasswordSetupTokens','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'PasswordSetupTokens','ExpiresAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(2,'PasswordSetupTokens','PasswordSetupTokenId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(2,'PasswordSetupTokens','Purpose','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'PasswordSetupTokens','RevokedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'PasswordSetupTokens','TokenHash','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(2,'PasswordSetupTokens','UsedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(2,'PasswordSetupTokens','UserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Payments','Amount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Payments','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Payments','OrderId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Payments','PaidOn','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Payments','PaymentId','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Payments','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Permissions','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Permissions','Module','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Permissions','PermissionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(10,'PlanFeatures','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlanFeatures','FeatureId','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlanFeatures','PlanFeatureId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(10,'PlanFeatures','PlanId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncementReads','AnnouncementId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncementReads','ReadAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncementReads','ReaderId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncementReads','ReaderType','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncementTargets','AnnouncementId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncementTargets','TargetId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncementTargets','TargetType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','AnnouncementId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(11,'PlatformAnnouncements','AttachmentName','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','AttachmentPath','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','AttachmentType','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','AudienceJson','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','Body','varchar(5000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','CreatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','ExpiresAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','NotifiedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','Priority','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','PublishAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','PublishedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','TargetScope','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','Title','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','Type','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformAnnouncements','UpdatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','Action','varchar(80)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','ActorEmail','varchar(256)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','ActorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','ActorType','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','Details','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','IpAddress','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','PlatformAuditLogId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(6,'PlatformAuditLogs','TargetId','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(6,'PlatformAuditLogs','TargetType','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','Attempts','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','DedupKey','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','HtmlBody','mediumtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','LastError','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','NextAttemptAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','SentAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','Status','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','Subject','varchar(250)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformEmailOutbox','ToEmail','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformFeatures','Category','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformFeatures','Code','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformFeatures','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformFeatures','Description','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformFeatures','FeatureId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(10,'PlatformFeatures','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformFeatures','IsCore','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformFeatures','Name','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformFeatures','SortOrder','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformFeatures','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformNotificationPreferences','Email','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformNotificationPreferences','InApp','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformNotificationPreferences','NotificationType','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformNotificationPreferences','RecipientId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformNotificationPreferences','RecipientType','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformNotificationPreferences','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','AccountHolderName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','AccountNumberLast4','varchar(4)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','AccountNumberProtected','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','BankName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','BusinessAddress','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','BusinessName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','Currency','varchar(3)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','GstNumber','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','Id','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','Ifsc','varchar(11)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','Instructions','varchar(2000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','InvoicePrefix','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','NextInvoiceSequence','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','OwnerName','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','QrCodePath','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','ShowBankDetails','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','TaxEnabled','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','TaxLabel','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','TaxPercent','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','UpdatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'PlatformPaymentSettings','UpiId','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformPermissions','Action','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformPermissions','Code','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformPermissions','Description','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformPermissions','Module','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformPermissions','PermissionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(10,'PlatformRolePermissions','PermissionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformRolePermissions','RoleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformRoles','Code','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformRoles','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformRoles','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformRoles','Description','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformRoles','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformRoles','IsSystem','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformRoles','Name','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(10,'PlatformRoles','RoleId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(10,'PlatformRoles','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSettings','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSettings','Key','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSettings','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSettings','UpdatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSettings','ValueJson','varchar(8000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','AttachmentId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','ContentType','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','IsInternal','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','MessageId','bigint','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','OriginalFileName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','ScanStatus','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','Sha256','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','SizeBytes','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','StoragePath','varchar(300)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','TicketId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','UploadedById','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportAttachments','UploadedByType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportMessages','AuthorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportMessages','AuthorName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportMessages','AuthorType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportMessages','Body','varchar(8000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportMessages','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportMessages','IsInternal','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportMessages','MessageId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(11,'PlatformSupportMessages','TicketId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportSlaPolicies','FirstResponseMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportSlaPolicies','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportSlaPolicies','Priority','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportSlaPolicies','ResolutionMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportSlaPolicies','RoundTheClock','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportSlaPolicies','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportSlaPolicies','UpdatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','Action','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','ActorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','ActorName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','ActorType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','FromValue','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','HistoryId','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','Note','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','TicketId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTicketHistory','ToValue','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','AssignedToSuperAdminId','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','Category','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','ClosedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','ContactEmail','varchar(150)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','CreatedById','int','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','CreatedByName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','CreatedByType','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','Description','varchar(8000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','FirstResponseAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','FirstResponseDueAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','LastActivityAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','Priority','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','RelatedModule','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','ReopenCount','int','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','ResolutionDueAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','ResolvedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','SlaPausedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','SlaPausedSeconds','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','Status','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','Subject','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','TicketId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(11,'PlatformSupportTickets','TicketNumber','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(11,'PlatformSupportTickets','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformUserRoles','AssignedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformUserRoles','AssignedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformUserRoles','RoleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'PlatformUserRoles','SuperAdminId','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','Answer','varchar(1500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','IsPublished','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','Question','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','SortOrder','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantFaqs','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','CardsJson','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','CompletionTokens','int','YES',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','Content','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','CostUsd','decimal(12,6)','YES',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','FailureCode','varchar(40)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','Feedback','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(29,'PublicAssistantMessages','Intent','varchar(40)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','Model','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','PromptTokens','int','YES',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','Sender','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantMessages','SessionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','EnquiryId','int','YES',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(29,'PublicAssistantSessions','LastActiveAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','LeadCount','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','MessageCount','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','TokenHash','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSessions','VisitorHash','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','AccentColor','varchar(7)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','AdmissionInfo','varchar(3000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','AssistantName','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(29,'PublicAssistantSettings','IsEnabled','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','LeadCaptureEnabled','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','Placeholder','varchar(80)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','PrimaryColor','varchar(7)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','ShowSyllabus','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','Subtitle','varchar(80)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','SuggestedQuestionsJson','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','UpdatedBy','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(29,'PublicAssistantSettings','WelcomeMessage','varchar(400)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'RoleCompetencies','CompetencyId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RoleCompetencies','RequiredLevel','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RoleCompetencies','RoleCompetencyId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'RoleCompetencies','RoleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','CanAccess','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','CanAdd','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','CanDelete','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','CanEdit','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','CanView','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','PermissionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'RolePermissions','Role','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'RolePermissions','RolePermissionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Roles','Description','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Roles','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Roles','RoleId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Roles','RoleName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(34,'ShiftAssignments','AssignedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'ShiftAssignments','AssignedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(34,'ShiftAssignments','EffectiveFrom','date','NO',NULL,'','','',NULL,NULL,NULL),
(34,'ShiftAssignments','EffectiveTo','date','YES',NULL,'','','',NULL,NULL,NULL),
(34,'ShiftAssignments','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'ShiftAssignments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'ShiftAssignments','ShiftAssignmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(34,'ShiftAssignments','ShiftId','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','BreakMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','CreatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','CreatedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(34,'Shifts','CrossesMidnight','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','EarlyLeaveMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','EndTime','time(6)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','FullDayMinMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','GraceMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','HalfDayMinMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','IsDefault','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','Name','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(34,'Shifts','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','ShiftId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(34,'Shifts','StartTime','time(6)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(34,'Shifts','UpdatedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Skills','Category','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Skills','Name','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(8,'Skills','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Skills','SkillId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'Skills','Type','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'StaffDevices','DecidedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(38,'StaffDevices','DecidedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'StaffDevices','DeviceIdHash','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'StaffDevices','EmployeeId','int','NO',NULL,'','','',NULL,NULL,NULL),
(38,'StaffDevices','Label','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'StaffDevices','LastSeenAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(38,'StaffDevices','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(38,'StaffDevices','RegisteredAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(38,'StaffDevices','StaffDeviceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(38,'StaffDevices','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'StaffDevices','UserAgent','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'StudentAssessmentAnswers','AnswerId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'StudentAssessmentAnswers','AnswerText','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'StudentAssessmentAnswers','IsCorrect','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessmentAnswers','MarksAwarded','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessmentAnswers','QuestionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'StudentAssessmentAnswers','SavedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessmentAnswers','SelectedOptionId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessmentAnswers','StudentAssessmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'StudentAssessments','ActiveMarker','tinyint unsigned','YES',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessments','AssessmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'StudentAssessments','AttemptNo','int','NO','1','','','',NULL,NULL,NULL),
(19,'StudentAssessments','DeadlineAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessments','Percentage','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessments','Result','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'StudentAssessments','ReviewNote','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'StudentAssessments','ReviewStatus','varchar(20)','NO','None','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'StudentAssessments','ReviewedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(19,'StudentAssessments','ReviewedBy','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'StudentAssessments','Score','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(19,'StudentAssessments','SessionId','varchar(32)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'StudentAssessments','ShuffleSeed','int','NO','0','','','',NULL,NULL,NULL),
(0,'StudentAssessments','StartedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessments','Status','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',19,'longtext','NO'),
(0,'StudentAssessments','StudentAssessmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'StudentAssessments','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentAssessments','SubmittedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(19,'StudentAssessments','SubmittedBy','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'StudentAssessments','SuspiciousEvents','int','NO','0','','','',NULL,NULL,NULL),
(19,'StudentAssessments','TotalEvents','int','NO','0','','','',NULL,NULL,NULL),
(0,'StudentEnrollments','ActiveCourseId','int','YES',NULL,'','','STORED GENERATED',NULL,NULL,NULL),
(0,'StudentEnrollments','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentEnrollments','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentEnrollments','EndedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'StudentEnrollments','EnrolledAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentEnrollments','EnrollmentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'StudentEnrollments','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentEnrollments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'StudentEnrollments','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','CompletedAtUtc','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','CoveredMandatoryTopics','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','ModuleId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','RequiredMandatoryTopics','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(28,'StudentModuleProgress','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(28,'StudentModuleProgress','StudentModuleProgressId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(28,'StudentModuleProgress','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Students','AssessmentsCleared','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Students','Attendance','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Students','BatchId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Students','CourseDates','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','CourseId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Students','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Students','Email','varchar(255)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','FirstName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','GoogleSubjectId','varchar(255)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Students','LastName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','MentorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Students','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Students','PasswordHash','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','Phone','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','ProfilePhotoUrl','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','Status','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Students','StudentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'SubscriptionHistory','Action','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionHistory','ActorId','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','ActorType','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionHistory','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','FromPlanId','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','FromStatus','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionHistory','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'SubscriptionHistory','Notes','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionHistory','OrderId','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','PeriodEnd','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','PeriodStart','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','SubscriptionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','ToPlanId','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionHistory','ToStatus','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','BaseAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','BillingCycle','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','BuyerAddress','varchar(700)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','BuyerCode','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','BuyerEmail','varchar(256)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','BuyerGstNumber','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','BuyerName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','Currency','varchar(3)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','DiscountAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','EmailedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','InvoiceId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'SubscriptionInvoices','InvoiceNumber','varchar(40)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','IssuedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','OrderId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','PaymentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','PaymentReference','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','PeriodEnd','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','PeriodStart','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','PlanName','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','SellerAddress','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','SellerGstNumber','varchar(20)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','SellerName','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','TaxAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','TaxLabel','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','TaxPercent','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionInvoices','TotalAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionNotifications','Channel','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionNotifications','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'SubscriptionNotifications','Kind','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionNotifications','PeriodEnd','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionNotifications','SentAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionNotifications','SubscriptionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','AccessKeyHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','BaseAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','BillingCycle','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','CreatedBySuperAdminId','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','CreditDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','Currency','varchar(3)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','DiscountAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','ExpiresAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','IdempotencyKeyHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','Kind','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','OrderId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'SubscriptionOrders','OrderNumber','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','PeriodMonths','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','PlanCode','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','PlanId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','PlanName','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','Status','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','SubscriptionId','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','TaxAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','TaxLabel','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionOrders','TaxPercent','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','TotalAmount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionOrders','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','ActiveUtrKey','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','Amount','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(12,'SubscriptionPayments','GatewayPaymentId','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','OrderId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','PaidOn','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','PaymentId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'SubscriptionPayments','ProofContentType','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','ProofPath','varchar(500)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','ProofSha256','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','ProofSizeBytes','bigint','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','RejectionReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(12,'SubscriptionPayments','Source','varchar(20)','NO','Manual','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','Status','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','SubmittedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','Utr','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPayments','VerifiedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','VerifiedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPayments','VerifiedOrderKey','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','AnnualPrice','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','Code','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPlans','ConcurrencyStamp','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPlans','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','Currency','varchar(3)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPlans','Description','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPlans','DiscountPercent','decimal(5,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','FeaturesJson','varchar(4000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPlans','GraceDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MaxBatches','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MaxBranches','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MaxCourses','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MaxEmployees','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MaxMentors','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MaxStorageMb','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MaxStudents','int','YES',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','MonthlyPrice','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','Name','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPlans','PlanId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'SubscriptionPlans','SortOrder','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'SubscriptionPlans','TrialDays','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'SubscriptionPlans','UpdatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'Subscriptions','BillingCycle','varchar(20)','NO','Monthly','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'Subscriptions','CancelReason','varchar(500)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'Subscriptions','CancelledAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(9,'Subscriptions','ConcurrencyStamp','varchar(32)','NO','','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(9,'Subscriptions','CreatedAt','datetime(6)','NO','0001-01-01 00:00:00.000000','','','',NULL,NULL,NULL),
(9,'Subscriptions','Currency','varchar(3)','NO','INR','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Subscriptions','DurationInMonths','int','NO',NULL,'','','',NULL,NULL,NULL),
(10,'Subscriptions','EntitledFeaturesJson','varchar(4000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Subscriptions','ExpiryDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'Subscriptions','GraceEndsAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Subscriptions','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Subscriptions','MaxUsers','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Subscriptions','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(9,'Subscriptions','PlanId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Subscriptions','PlanName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Subscriptions','Price','decimal(18,2)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'Subscriptions','ScheduledChangeAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(9,'Subscriptions','ScheduledPlanId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Subscriptions','StartDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(9,'Subscriptions','Status','varchar(30)','NO','Active','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Subscriptions','SubscriptionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(9,'Subscriptions','UpdatedAt','datetime(6)','NO','0001-01-01 00:00:00.000000','','','',NULL,NULL,NULL),
(10,'SuperAdmins','CreatedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'SuperAdmins','Email','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(6,'SuperAdmins','FailedLoginCount','int','NO','0','','','',NULL,NULL,NULL),
(10,'SuperAdmins','FullName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'SuperAdmins','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(6,'SuperAdmins','LastLoginAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(6,'SuperAdmins','LockoutUntil','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(6,'SuperAdmins','MfaEnabled','tinyint(1)','NO','0','','','',NULL,NULL,NULL),
(6,'SuperAdmins','MfaEnabledAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(6,'SuperAdmins','MfaLastUsedStep','bigint','YES',NULL,'','','',NULL,NULL,NULL),
(6,'SuperAdmins','MfaSecretEncrypted','varchar(512)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'SuperAdmins','PasswordHash','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'SuperAdmins','SuperAdminId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(32,'TeachingPolicies','AutoVerifyCleanSessions','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','EarlyStartMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','LateStartGraceMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','MinDurationMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','MinDurationPercent','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','MissedCheckoutGraceMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','OvertimeAllowanceMinutes','int','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','RequireAttendance','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','SingleDevice','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(32,'TeachingPolicies','UpdatedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Teams','DepartmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Teams','ManagerId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Teams','Name','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Teams','TeamId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'UserPermissions','CanAccess','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'UserPermissions','CanAdd','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'UserPermissions','CanDelete','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'UserPermissions','CanEdit','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'UserPermissions','CanView','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'UserPermissions','PermissionId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'UserPermissions','UserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(0,'UserPermissions','UserPermissionId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(38,'Users','ActiveStaffSessionId','varchar(32)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'Users','ActiveStudentSessionId','varchar(32)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Users','DeletedBy','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','DeletedOn','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Users','Email','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','FirstName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','IsDeleted','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Users','IsEmailVerified','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Users','IsPhoneVerified','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'Users','LastName','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'Users','PasswordHash','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','Phone','longtext','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','Role','longtext','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'Users','UserId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','IsActive','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','IsDefault','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','Name','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','PatternJson','varchar(1000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','UpdatedAtUtc','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','UpdatedBy','varchar(100)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(35,'WeeklyOffPolicies','WeeklyOffPolicyId','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(19,'assessment_attempt_events','AssessmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','ClientTime','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','Count','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','Detail','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(19,'assessment_attempt_events','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(19,'assessment_attempt_events','OccurredAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','StudentAssessmentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','StudentId','int','NO',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','Suspicious','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(19,'assessment_attempt_events','Type','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'get_in_touches','AssignedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(20,'get_in_touches','AssignedBy','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'get_in_touches','AssignedEmployeeId','int','YES',NULL,'','','',NULL,NULL,NULL),
(21,'get_in_touches','ConversionCourseId','int','YES',NULL,'','','',NULL,NULL,NULL),
(21,'get_in_touches','ConversionStartedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(21,'get_in_touches','ConversionStartedBy','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(21,'get_in_touches','ConvertedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(21,'get_in_touches','CourseEnrollmentId','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'get_in_touches','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'get_in_touches','Email','varchar(254)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'get_in_touches','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'get_in_touches','Message','varchar(2000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'get_in_touches','MobileNumber','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',17,'varchar(10)','NO'),
(0,'get_in_touches','Name','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'get_in_touches','NextFollowUpAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(14,'get_in_touches','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(14,'get_in_touches','Source','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(17,'get_in_touches','Status','varchar(20)','NO','New','utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(17,'get_in_touches','StatusUpdatedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(17,'get_in_touches','StatusUpdatedBy','int','YES',NULL,'','','',NULL,NULL,NULL),
(0,'get_in_touches','Subject','varchar(200)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'registrations','CreatedDate','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(0,'registrations','Email','varchar(254)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'registrations','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(0,'registrations','MobileNumber','varchar(10)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'registrations','Name','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'registrations','Program','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(0,'registrations','Qualification','varchar(100)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'staff_sessions','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(38,'staff_sessions','DeviceIdHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'staff_sessions','EndReason','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'staff_sessions','EndedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(38,'staff_sessions','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(38,'staff_sessions','IpAddress','varchar(45)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'staff_sessions','LastActivityAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(38,'staff_sessions','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(38,'staff_sessions','SessionId','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'staff_sessions','UserAgent','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(38,'staff_sessions','UserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(18,'student_login_events','Browser','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(18,'student_login_events','Detail','varchar(40)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','DeviceIdHash','varchar(64)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','DeviceType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(18,'student_login_events','IpAddress','varchar(45)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','OperatingSystem','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(18,'student_login_events','Outcome','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','Suspicious','tinyint(1)','NO',NULL,'','','',NULL,NULL,NULL),
(18,'student_login_events','SuspiciousReason','varchar(200)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_login_events','UserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(18,'student_sessions','Browser','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(18,'student_sessions','DeviceIdHash','varchar(64)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','DeviceType','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','EndReason','varchar(30)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','EndedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(18,'student_sessions','EndedBy','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(18,'student_sessions','IpAddress','varchar(45)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','LastActivityAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(18,'student_sessions','OperatingSystem','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','OrganizationId','int','YES',NULL,'','','',NULL,NULL,NULL),
(18,'student_sessions','PasswordStamp','varchar(16)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','SessionId','varchar(32)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','UserAgent','varchar(300)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(18,'student_sessions','UserId','int','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_activities','Actor','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_activities','ActorName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_activities','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_activities','EnquiryId','int','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_activities','FromValue','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_activities','Id','bigint','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(20,'website_enquiry_activities','Note','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_activities','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_activities','ToValue','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_activities','Type','varchar(30)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','ClosedAt','datetime(6)','YES',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','ClosedBy','varchar(60)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','ClosedByName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','CreatedAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','CreatedBy','varchar(60)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','CreatedByName','varchar(150)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','DueAt','datetime(6)','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','EnquiryId','int','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','Id','int','NO',NULL,'','','auto_increment',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','Note','varchar(1000)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','OrganizationId','int','NO',NULL,'','','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','Outcome','varchar(1000)','YES',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL),
(20,'website_enquiry_follow_ups','Status','varchar(20)','NO',NULL,'utf8mb4','utf8mb4_0900_ai_ci','',NULL,NULL,NULL);
INSERT INTO kx_x_idx (mig_no, tbl, idx, is_unique, cols) VALUES
(0,'AssessmentOptions','IX_AssessmentOptions_QuestionId',0,'QuestionId'),
(0,'AssessmentOptions','PRIMARY',1,'OptionId'),
(0,'AssessmentQuestions','IX_AssessmentQuestions_AssessmentId',0,'AssessmentId'),
(0,'AssessmentQuestions','PRIMARY',1,'QuestionId'),
(0,'Assessments','IX_Assessments_BatchId',0,'BatchId'),
(0,'Assessments','IX_Assessments_CourseId',0,'CourseId'),
(0,'Assessments','PRIMARY',1,'AssessmentId'),
(27,'AssistantConversations','IX_AssistantConversations_OrganizationId_Role_UserKey_UpdatedAt',0,'OrganizationId,Role,UserKey,UpdatedAt'),
(27,'AssistantConversations','PRIMARY',1,'AssistantConversationId'),
(27,'AssistantMessages','IX_AssistantMessages_AssistantConversationId_CreatedAt',0,'AssistantConversationId,CreatedAt'),
(27,'AssistantMessages','IX_AssistantMessages_CreatedAt',0,'CreatedAt'),
(27,'AssistantMessages','PRIMARY',1,'AssistantMessageId'),
(42,'AttendanceChangeLogs','IX_AttendanceChangeLogs_CorrectionRequestId',0,'CorrectionRequestId'),
(42,'AttendanceChangeLogs','IX_AttendanceChangeLogs_EmployeeId',0,'EmployeeId'),
(42,'AttendanceChangeLogs','IX_AttendanceChangeLogs_OrganizationId_EmployeeId_Date',0,'OrganizationId,EmployeeId,Date'),
(42,'AttendanceChangeLogs','PRIMARY',1,'AttendanceChangeLogId'),
(42,'AttendanceCorrectionAttachments','IX_AttendanceCorrectionAttachments_AttendanceCorrectionRequestId',0,'AttendanceCorrectionRequestId'),
(42,'AttendanceCorrectionAttachments','PRIMARY',1,'AttendanceCorrectionAttachmentId'),
(42,'AttendanceCorrectionRequests','IX_AttendanceCorrectionRequests_EmployeeId',0,'EmployeeId'),
(42,'AttendanceCorrectionRequests','IX_AttendanceCorrectionRequests_OrganizationId_EmployeeId_Date',0,'OrganizationId,EmployeeId,Date'),
(42,'AttendanceCorrectionRequests','IX_AttendanceCorrectionRequests_OrganizationId_Status',0,'OrganizationId,Status'),
(42,'AttendanceCorrectionRequests','IX_AttendanceCorrectionRequests_PendingKey',1,'PendingKey'),
(42,'AttendanceCorrectionRequests','PRIMARY',1,'AttendanceCorrectionRequestId'),
(37,'AttendanceDaySummaries','IX_AttendanceDaySummaries_EmployeeId',0,'EmployeeId'),
(37,'AttendanceDaySummaries','IX_AttendanceDaySummaries_OrganizationId_Date',0,'OrganizationId,Date'),
(37,'AttendanceDaySummaries','IX_AttendanceDaySummaries_OrganizationId_EmployeeId_Date',1,'OrganizationId,EmployeeId,Date'),
(37,'AttendanceDaySummaries','PRIMARY',1,'AttendanceDaySummaryId'),
(41,'AttendanceMonthEvents','IX_AttendanceMonthEvents_OrganizationId_Year_Month_AtUtc',0,'OrganizationId,Year,Month,AtUtc'),
(41,'AttendanceMonthEvents','PRIMARY',1,'AttendanceMonthEventId'),
(37,'AttendanceMonthLocks','IX_AttendanceMonthLocks_OrganizationId_Year_Month',1,'OrganizationId,Year,Month'),
(37,'AttendanceMonthLocks','PRIMARY',1,'AttendanceMonthLockId'),
(41,'AttendanceMonthStatements','IX_AttendanceMonthStatements_EmployeeId',0,'EmployeeId'),
(41,'AttendanceMonthStatements','IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mon~',1,'OrganizationId,EmployeeId,Year,Month,ActiveKey'),
(41,'AttendanceMonthStatements','IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mo~1',1,'OrganizationId,EmployeeId,Year,Month,Version'),
(41,'AttendanceMonthStatements','IX_AttendanceMonthStatements_OrganizationId_Year_Month',0,'OrganizationId,Year,Month'),
(41,'AttendanceMonthStatements','PRIMARY',1,'AttendanceMonthStatementId'),
(36,'AttendancePolicies','PRIMARY',1,'OrganizationId'),
(0,'AttendanceSessions','IX_AttendanceSessions_AttendanceId',0,'AttendanceId'),
(0,'AttendanceSessions','PRIMARY',1,'AttendanceSessionId'),
(0,'Attendances','IX_Attendances_LiveClassId',0,'LiveClassId'),
(0,'Attendances','IX_Attendances_StudentId_LiveClassId',1,'StudentId,LiveClassId'),
(0,'Attendances','PRIMARY',1,'AttendanceId'),
(2,'BatchAssignmentHistory','IX_BatchAssignmentHistory_ActionBy',0,'ActionBy'),
(2,'BatchAssignmentHistory','IX_BatchAssignmentHistory_CourseEnrollmentId_CreatedAt',0,'CourseEnrollmentId,CreatedAt'),
(2,'BatchAssignmentHistory','IX_BatchAssignmentHistory_NewBatchId',0,'NewBatchId'),
(2,'BatchAssignmentHistory','IX_BatchAssignmentHistory_PreviousBatchId',0,'PreviousBatchId'),
(2,'BatchAssignmentHistory','PRIMARY',1,'Id'),
(28,'BatchModuleAssignments','IX_BatchModuleAssignments_BatchId_ModuleId',1,'BatchId,ModuleId'),
(28,'BatchModuleAssignments','IX_BatchModuleAssignments_MentorId',0,'MentorId'),
(28,'BatchModuleAssignments','IX_BatchModuleAssignments_ModuleId',0,'ModuleId'),
(28,'BatchModuleAssignments','PRIMARY',1,'BatchModuleAssignmentId'),
(0,'BatchModuleCompletions','IX_BatchModuleCompletions_BatchId_ModuleId',1,'BatchId,ModuleId'),
(0,'BatchModuleCompletions','IX_BatchModuleCompletions_CourseId',0,'CourseId'),
(0,'BatchModuleCompletions','IX_BatchModuleCompletions_ModuleId',0,'ModuleId'),
(0,'BatchModuleCompletions','PRIMARY',1,'BatchModuleCompletionId'),
(0,'Batches','IX_Batches_CourseId',0,'CourseId'),
(0,'Batches','IX_Batches_MentorId',0,'MentorId'),
(0,'Batches','IX_Batches_OrganizationId_BatchName',0,'OrganizationId,BatchName'),
(28,'Batches','IX_Batches_SyllabusVersionId',0,'SyllabusVersionId'),
(0,'Batches','PRIMARY',1,'BatchId'),
(0,'Branches','IX_Branches_OrganizationId',0,'OrganizationId'),
(0,'Branches','PRIMARY',1,'BranchId'),
(25,'CareerGoals','IX_CareerGoals_CareerProfileId_SortOrder',0,'CareerProfileId,SortOrder'),
(25,'CareerGoals','PRIMARY',1,'CareerGoalId'),
(25,'CareerProfiles','IX_CareerProfiles_OrganizationId',0,'OrganizationId'),
(25,'CareerProfiles','IX_CareerProfiles_StudentId',1,'StudentId'),
(25,'CareerProfiles','PRIMARY',1,'CareerProfileId'),
(0,'ChatAttachments','IX_ChatAttachments_ChatConversationConversationId',0,'ChatConversationConversationId'),
(0,'ChatAttachments','IX_ChatAttachments_ConversationId',0,'ConversationId'),
(0,'ChatAttachments','IX_ChatAttachments_MessageId',0,'MessageId'),
(0,'ChatAttachments','IX_ChatAttachments_UploadedBy',0,'UploadedBy'),
(0,'ChatAttachments','PRIMARY',1,'AttachmentId'),
(0,'ChatConversations','IX_ChatConversations_MentorId',0,'MentorId'),
(0,'ChatConversations','IX_ChatConversations_OrganizationId_MentorId_StudentId',1,'OrganizationId,MentorId,StudentId'),
(0,'ChatConversations','IX_ChatConversations_StudentId',0,'StudentId'),
(0,'ChatConversations','PRIMARY',1,'ConversationId'),
(0,'ChatMessages','IX_ChatMessages_AttachmentId',1,'AttachmentId'),
(0,'ChatMessages','IX_ChatMessages_ConversationId',0,'ConversationId'),
(0,'ChatMessages','IX_ChatMessages_SentAt',0,'SentAt'),
(0,'ChatMessages','PRIMARY',1,'MessageId'),
(28,'ClassCompletionReportTopics','IX_ClassCompletionReportTopics_ClassCompletionReportId_TopicId',1,'ClassCompletionReportId,TopicId'),
(28,'ClassCompletionReportTopics','IX_ClassCompletionReportTopics_TopicId',0,'TopicId'),
(28,'ClassCompletionReportTopics','PRIMARY',1,'ClassCompletionReportTopicId'),
(28,'ClassCompletionReports','IX_ClassCompletionReports_BatchId_ModuleId',0,'BatchId,ModuleId'),
(28,'ClassCompletionReports','IX_ClassCompletionReports_LiveClassId',1,'LiveClassId'),
(28,'ClassCompletionReports','IX_ClassCompletionReports_MentorId',0,'MentorId'),
(28,'ClassCompletionReports','IX_ClassCompletionReports_ModuleId',0,'ModuleId'),
(28,'ClassCompletionReports','IX_ClassCompletionReports_OrganizationId_SubmittedAtUtc',0,'OrganizationId,SubmittedAtUtc'),
(28,'ClassCompletionReports','PRIMARY',1,'ClassCompletionReportId'),
(33,'ClassSessionCorrections','IX_ClassSessionCorrections_LiveClassId',0,'LiveClassId'),
(33,'ClassSessionCorrections','IX_ClassSessionCorrections_MentorId_RequestedAtUtc',0,'MentorId,RequestedAtUtc'),
(33,'ClassSessionCorrections','IX_ClassSessionCorrections_OrganizationId_Status',0,'OrganizationId,Status'),
(33,'ClassSessionCorrections','PRIMARY',1,'ClassSessionCorrectionId'),
(32,'ClassSessions','IX_ClassSessions_ActiveMentorId',1,'ActiveMentorId'),
(32,'ClassSessions','IX_ClassSessions_LiveClassId',1,'LiveClassId'),
(32,'ClassSessions','IX_ClassSessions_MentorId',0,'MentorId'),
(32,'ClassSessions','IX_ClassSessions_OrganizationId_MentorId_StartedAtUtc',0,'OrganizationId,MentorId,StartedAtUtc'),
(32,'ClassSessions','PRIMARY',1,'ClassSessionId'),
(8,'Competencies','IX_Competencies_OrganizationId',0,'OrganizationId'),
(0,'Competencies','PRIMARY',1,'CompetencyId'),
(0,'Coupons','PRIMARY',1,'Id'),
(2,'CourseEnrollments','IX_CourseEnrollments_CourseId',0,'CourseId'),
(2,'CourseEnrollments','IX_CourseEnrollments_CurrentBatchId',0,'CurrentBatchId'),
(2,'CourseEnrollments','IX_CourseEnrollments_EnrollmentNumber',1,'EnrollmentNumber'),
(2,'CourseEnrollments','IX_CourseEnrollments_IdempotencyKeyHash',1,'IdempotencyKeyHash'),
(2,'CourseEnrollments','IX_CourseEnrollments_OrganizationId_CourseId_Email',0,'OrganizationId,CourseId,Email'),
(2,'CourseEnrollments','IX_CourseEnrollments_OrganizationId_EnrollmentStatus',0,'OrganizationId,EnrollmentStatus'),
(2,'CourseEnrollments','IX_CourseEnrollments_PaymentReference',1,'PaymentReference'),
(2,'CourseEnrollments','IX_CourseEnrollments_StudentId_EnrollmentStatus',0,'StudentId,EnrollmentStatus'),
(2,'CourseEnrollments','IX_CourseEnrollments_UserId',0,'UserId'),
(2,'CourseEnrollments','PRIMARY',1,'Id'),
(0,'CourseLessons','IX_CourseLessons_TopicId',0,'TopicId'),
(0,'CourseLessons','PRIMARY',1,'LessonId'),
(0,'CourseModules','IX_CourseModules_CourseId',0,'CourseId'),
(0,'CourseModules','PRIMARY',1,'ModuleId'),
(2,'CoursePayments','IX_CoursePayments_EnrollmentId_PaymentStatus',0,'EnrollmentId,PaymentStatus'),
(2,'CoursePayments','IX_CoursePayments_IdempotencyKeyHash',1,'IdempotencyKeyHash'),
(2,'CoursePayments','IX_CoursePayments_ScreenshotSha256',0,'ScreenshotSha256'),
(2,'CoursePayments','IX_CoursePayments_UTRNumber',1,'UTRNumber'),
(2,'CoursePayments','IX_CoursePayments_VerifiedBy',0,'VerifiedBy'),
(2,'CoursePayments','PRIMARY',1,'Id'),
(28,'CourseSyllabusVersionModules','IX_CourseSyllabusVersionModules_ModuleId',0,'ModuleId'),
(28,'CourseSyllabusVersionModules','IX_CourseSyllabusVersionModules_SyllabusVersionId_ModuleId',1,'SyllabusVersionId,ModuleId'),
(28,'CourseSyllabusVersionModules','PRIMARY',1,'SyllabusVersionModuleId'),
(28,'CourseSyllabusVersions','IX_CourseSyllabusVersions_CourseId_VersionNumber',1,'CourseId,VersionNumber'),
(28,'CourseSyllabusVersions','IX_CourseSyllabusVersions_OrganizationId_Status',0,'OrganizationId,Status'),
(28,'CourseSyllabusVersions','PRIMARY',1,'SyllabusVersionId'),
(0,'CourseTopics','IX_CourseTopics_ModuleId',0,'ModuleId'),
(0,'CourseTopics','PRIMARY',1,'TopicId'),
(0,'Courses','IX_Courses_MentorId',0,'MentorId'),
(0,'Courses','IX_Courses_OrganizationId_CourseName',0,'OrganizationId,CourseName'),
(0,'Courses','PRIMARY',1,'CourseId'),
(0,'Departments','IX_Departments_BranchId',0,'BranchId'),
(0,'Departments','IX_Departments_ManagerId',0,'ManagerId'),
(0,'Departments','IX_Departments_OrganizationId',0,'OrganizationId'),
(0,'Departments','PRIMARY',1,'DepartmentId'),
(0,'EmployeeAttendances','IX_EmployeeAttendances_EmployeeId',0,'EmployeeId'),
(0,'EmployeeAttendances','IX_EmployeeAttendances_OrganizationId_EmployeeId_AttendanceDate',1,'OrganizationId,EmployeeId,AttendanceDate'),
(34,'EmployeeAttendances','IX_EmployeeAttendances_ShiftId',0,'ShiftId'),
(0,'EmployeeAttendances','PRIMARY',1,'EmployeeAttendanceId'),
(0,'EmployeeDocuments','IX_EmployeeDocuments_EmployeeProfileId',0,'EmployeeProfileId'),
(0,'EmployeeDocuments','IX_EmployeeDocuments_OrganizationId_EmployeeProfileId_DocumentT~',0,'OrganizationId,EmployeeProfileId,DocumentType'),
(0,'EmployeeDocuments','PRIMARY',1,'EmployeeDocumentId'),
(0,'EmployeeEducations','IX_EmployeeEducations_EmployeeProfileId',0,'EmployeeProfileId'),
(0,'EmployeeEducations','IX_EmployeeEducations_OrganizationId_EmployeeProfileId',0,'OrganizationId,EmployeeProfileId'),
(0,'EmployeeEducations','PRIMARY',1,'EmployeeEducationId'),
(0,'EmployeePerformances','IX_EmployeePerformances_EmployeeId',0,'EmployeeId'),
(0,'EmployeePerformances','IX_EmployeePerformances_OrganizationId_EmployeeId_Period',0,'OrganizationId,EmployeeId,Period'),
(0,'EmployeePerformances','PRIMARY',1,'PerformanceId'),
(0,'EmployeePermissions','IX_EmployeePermissions_EmployeeId_PermissionId',1,'EmployeeId,PermissionId'),
(0,'EmployeePermissions','IX_EmployeePermissions_PermissionId',0,'PermissionId'),
(0,'EmployeePermissions','PRIMARY',1,'EmployeePermissionId'),
(0,'EmployeeProfiles','IX_EmployeeProfiles_DepartmentId',0,'DepartmentId'),
(0,'EmployeeProfiles','IX_EmployeeProfiles_EmployeeId',0,'EmployeeId'),
(0,'EmployeeProfiles','IX_EmployeeProfiles_OrganizationId_EmployeeId',1,'OrganizationId,EmployeeId'),
(0,'EmployeeProfiles','PRIMARY',1,'EmployeeProfileId'),
(0,'EmployeeSkills','PRIMARY',1,'EmployeeSkillId'),
(35,'EmployeeWeeklyOffs','IX_EmployeeWeeklyOffs_EmployeeId',0,'EmployeeId'),
(35,'EmployeeWeeklyOffs','IX_EmployeeWeeklyOffs_OrganizationId_EmployeeId_EffectiveFrom',0,'OrganizationId,EmployeeId,EffectiveFrom'),
(35,'EmployeeWeeklyOffs','IX_EmployeeWeeklyOffs_WeeklyOffPolicyId',0,'WeeklyOffPolicyId'),
(35,'EmployeeWeeklyOffs','PRIMARY',1,'EmployeeWeeklyOffId'),
(0,'EmployeeWorkExperiences','IX_EmployeeWorkExperiences_EmployeeProfileId',0,'EmployeeProfileId'),
(0,'EmployeeWorkExperiences','IX_EmployeeWorkExperiences_OrganizationId_EmployeeProfileId',0,'OrganizationId,EmployeeProfileId'),
(0,'EmployeeWorkExperiences','PRIMARY',1,'EmployeeWorkExperienceId'),
(0,'Employees','IX_Employees_DepartmentId',0,'DepartmentId'),
(0,'Employees','IX_Employees_Email',0,'Email'),
(0,'Employees','IX_Employees_GoogleSubjectId',1,'GoogleSubjectId'),
(0,'Employees','IX_Employees_OrganizationId_Email',0,'OrganizationId,Email'),
(0,'Employees','IX_Employees_UserId',1,'UserId'),
(0,'Employees','PRIMARY',1,'EmployeeId'),
(2,'EnrollmentApprovalHistory','IX_EnrollmentApprovalHistory_ActionBy',0,'ActionBy'),
(2,'EnrollmentApprovalHistory','IX_EnrollmentApprovalHistory_EnrollmentId_CreatedAt',0,'EnrollmentId,CreatedAt'),
(2,'EnrollmentApprovalHistory','PRIMARY',1,'Id'),
(10,'FeatureChangeHistory','IX_FeatureChangeHistory_CreatedAt',0,'CreatedAt'),
(10,'FeatureChangeHistory','IX_FeatureChangeHistory_OrganizationId_CreatedAt',0,'OrganizationId,CreatedAt'),
(10,'FeatureChangeHistory','IX_FeatureChangeHistory_PlanId_CreatedAt',0,'PlanId,CreatedAt'),
(10,'FeatureChangeHistory','PRIMARY',1,'Id'),
(0,'Goals','IX_Goals_OwnerId',0,'OwnerId'),
(0,'Goals','PRIMARY',1,'GoalId'),
(35,'Holidays','IX_Holidays_OrganizationId_Date_DepartmentId',1,'OrganizationId,Date,DepartmentId'),
(35,'Holidays','PRIMARY',1,'HolidayId'),
(0,'HrAnnouncements','IX_HrAnnouncements_OrganizationId_PublishDate',0,'OrganizationId,PublishDate'),
(0,'HrAnnouncements','IX_HrAnnouncements_OrganizationId_Status',0,'OrganizationId,Status'),
(0,'HrAnnouncements','PRIMARY',1,'AnnouncementId'),
(0,'HrCalendarEvents','IX_HrCalendarEvents_BatchId',0,'BatchId'),
(0,'HrCalendarEvents','IX_HrCalendarEvents_CourseId',0,'CourseId'),
(0,'HrCalendarEvents','IX_HrCalendarEvents_EmployeeId',0,'EmployeeId'),
(0,'HrCalendarEvents','IX_HrCalendarEvents_OrganizationId_EventType',0,'OrganizationId,EventType'),
(0,'HrCalendarEvents','IX_HrCalendarEvents_OrganizationId_StartDateTime',0,'OrganizationId,StartDateTime'),
(0,'HrCalendarEvents','IX_HrCalendarEvents_StudentId',0,'StudentId'),
(0,'HrCalendarEvents','PRIMARY',1,'EventId'),
(0,'HrResources','IX_HrResources_OrganizationId_Category',0,'OrganizationId,Category'),
(0,'HrResources','IX_HrResources_OrganizationId_UploadedByEmployeeId',0,'OrganizationId,UploadedByEmployeeId'),
(0,'HrResources','PRIMARY',1,'ResourceId'),
(0,'HrSettings','IX_HrSettings_EmployeeId',0,'EmployeeId'),
(0,'HrSettings','IX_HrSettings_OrganizationId_EmployeeId',1,'OrganizationId,EmployeeId'),
(0,'HrSettings','PRIMARY',1,'HrSettingsId'),
(26,'InterviewAnswers','IX_InterviewAnswers_InterviewQuestionId',1,'InterviewQuestionId'),
(26,'InterviewAnswers','PRIMARY',1,'InterviewAnswerId'),
(26,'InterviewEvaluations','IX_InterviewEvaluations_InterviewAnswerId',1,'InterviewAnswerId'),
(26,'InterviewEvaluations','PRIMARY',1,'InterviewEvaluationId'),
(26,'InterviewMentorReviews','IX_InterviewMentorReviews_InterviewSessionId_MentorId',1,'InterviewSessionId,MentorId'),
(26,'InterviewMentorReviews','IX_InterviewMentorReviews_MentorId',0,'MentorId'),
(26,'InterviewMentorReviews','PRIMARY',1,'InterviewMentorReviewId'),
(26,'InterviewQuestionBank','IX_InterviewQuestionBank_Mode_Difficulty_IsActive',0,'Mode,Difficulty,IsActive'),
(26,'InterviewQuestionBank','IX_InterviewQuestionBank_OrganizationId',0,'OrganizationId'),
(26,'InterviewQuestionBank','PRIMARY',1,'InterviewQuestionBankId'),
(26,'InterviewQuestions','IX_InterviewQuestions_BankQuestionId',0,'BankQuestionId'),
(26,'InterviewQuestions','IX_InterviewQuestions_InterviewSessionId_Sequence',1,'InterviewSessionId,Sequence'),
(26,'InterviewQuestions','IX_InterviewQuestions_ParentQuestionId',0,'ParentQuestionId'),
(26,'InterviewQuestions','PRIMARY',1,'InterviewQuestionId'),
(26,'InterviewReports','IX_InterviewReports_InterviewSessionId',1,'InterviewSessionId'),
(26,'InterviewReports','PRIMARY',1,'InterviewReportId'),
(26,'InterviewSessions','IX_InterviewSessions_OrganizationId_StudentId_StartedAt',0,'OrganizationId,StudentId,StartedAt'),
(26,'InterviewSessions','IX_InterviewSessions_StudentId_Status',0,'StudentId,Status'),
(26,'InterviewSessions','PRIMARY',1,'InterviewSessionId'),
(0,'Invoices','IX_Invoices_CourseId',0,'CourseId'),
(0,'Invoices','IX_Invoices_OrganizationId_InvoiceNumber',1,'OrganizationId,InvoiceNumber'),
(0,'Invoices','IX_Invoices_OrganizationId_IsDeleted',0,'OrganizationId,IsDeleted'),
(0,'Invoices','IX_Invoices_StudentId',0,'StudentId'),
(0,'Invoices','PRIMARY',1,'InvoiceId'),
(3,'LeaveRequestAttachments','IX_LeaveRequestAttachments_LeaveRequestId',0,'LeaveRequestId'),
(3,'LeaveRequestAttachments','IX_LeaveRequestAttachments_OrganizationId_LeaveRequestId',0,'OrganizationId,LeaveRequestId'),
(3,'LeaveRequestAttachments','PRIMARY',1,'LeaveRequestAttachmentId'),
(0,'LeaveRequests','IX_LeaveRequests_EmployeeId',0,'EmployeeId'),
(0,'LeaveRequests','IX_LeaveRequests_OrganizationId_EmployeeId_StartDate_EndDate',0,'OrganizationId,EmployeeId,StartDate,EndDate'),
(0,'LeaveRequests','PRIMARY',1,'LeaveRequestId'),
(31,'LiveClassScheduleChanges','IX_LiveClassScheduleChanges_LiveClassId',0,'LiveClassId'),
(31,'LiveClassScheduleChanges','IX_LiveClassScheduleChanges_OrganizationId_ChangedAtUtc',0,'OrganizationId,ChangedAtUtc'),
(31,'LiveClassScheduleChanges','PRIMARY',1,'LiveClassScheduleChangeId'),
(0,'LiveClasses','IX_LiveClasses_BatchId',0,'BatchId'),
(0,'LiveClasses','IX_LiveClasses_CourseId',0,'CourseId'),
(0,'LiveClasses','IX_LiveClasses_MentorId',0,'MentorId'),
(0,'LiveClasses','IX_LiveClasses_ModuleId',0,'ModuleId'),
(28,'LiveClasses','IX_LiveClasses_TopicId',0,'TopicId'),
(0,'LiveClasses','PRIMARY',1,'LiveClassId'),
(0,'MeetingEvents','IX_MeetingEvents_EventId',1,'EventId'),
(0,'MeetingEvents','IX_MeetingEvents_IsProcessed',0,'IsProcessed'),
(0,'MeetingEvents','IX_MeetingEvents_LiveClassId',0,'LiveClassId'),
(0,'MeetingEvents','IX_MeetingEvents_LiveClassId_IsProcessed',0,'LiveClassId,IsProcessed'),
(0,'MeetingEvents','IX_MeetingEvents_MeetingId',0,'MeetingId'),
(0,'MeetingEvents','PRIMARY',1,'MeetingEventId'),
(0,'MeetingPlatforms','PRIMARY',1,'MeetingPlatformId'),
(30,'MentorAvailabilityExceptions','IX_MentorAvailabilityExceptions_MentorId',0,'MentorId'),
(30,'MentorAvailabilityExceptions','IX_MentorAvailabilityExceptions_OrganizationId_MentorId_StartDa~',0,'OrganizationId,MentorId,StartDate'),
(30,'MentorAvailabilityExceptions','PRIMARY',1,'MentorAvailabilityExceptionId'),
(30,'MentorAvailabilitySlots','IX_MentorAvailabilitySlots_MentorId',0,'MentorId'),
(30,'MentorAvailabilitySlots','IX_MentorAvailabilitySlots_OrganizationId_MentorId_DayOfWeek',0,'OrganizationId,MentorId,DayOfWeek'),
(30,'MentorAvailabilitySlots','PRIMARY',1,'MentorAvailabilitySlotId'),
(33,'MentorWorkLogs','IX_MentorWorkLogs_MentorId_WorkDate',0,'MentorId,WorkDate'),
(33,'MentorWorkLogs','IX_MentorWorkLogs_OrganizationId_Status',0,'OrganizationId,Status'),
(33,'MentorWorkLogs','PRIMARY',1,'MentorWorkLogId'),
(0,'Mentors','IX_Mentors_EmployeeId',0,'EmployeeId'),
(0,'Mentors','IX_Mentors_OrganizationId_Email',0,'OrganizationId,Email'),
(0,'Mentors','PRIMARY',1,'MentorId'),
(28,'ModuleProgressAuditLogs','IX_ModuleProgressAuditLogs_EntityType_EntityId',0,'EntityType,EntityId'),
(28,'ModuleProgressAuditLogs','IX_ModuleProgressAuditLogs_OrganizationId_AtUtc',0,'OrganizationId,AtUtc'),
(28,'ModuleProgressAuditLogs','PRIMARY',1,'ModuleProgressAuditLogId'),
(0,'Notifications','IX_Notifications_CreatedByMentorId',0,'CreatedByMentorId'),
(11,'Notifications','IX_Notifications_DedupKey',1,'DedupKey'),
(0,'Notifications','IX_Notifications_EmployeeId',0,'EmployeeId'),
(0,'Notifications','IX_Notifications_MentorId',0,'MentorId'),
(0,'Notifications','IX_Notifications_OrganizationId_CreatedAt',0,'OrganizationId,CreatedAt'),
(0,'Notifications','IX_Notifications_OrganizationId_IsRead',0,'OrganizationId,IsRead'),
(0,'Notifications','IX_Notifications_StudentId',0,'StudentId'),
(11,'Notifications','IX_Notifications_SuperAdminId_IsRead',0,'SuperAdminId,IsRead'),
(0,'Notifications','PRIMARY',1,'NotificationId'),
(0,'Orders','PRIMARY',1,'Id'),
(24,'OrganizationBrandings','IX_OrganizationBrandings_OrganizationId',1,'OrganizationId'),
(24,'OrganizationBrandings','PRIMARY',1,'OrganizationBrandingId'),
(10,'OrganizationFeatureOverrides','IX_OrganizationFeatureOverrides_FeatureId',0,'FeatureId'),
(10,'OrganizationFeatureOverrides','IX_OrganizationFeatureOverrides_OrganizationId_FeatureId',1,'OrganizationId,FeatureId'),
(10,'OrganizationFeatureOverrides','PRIMARY',1,'OverrideId'),
(2,'OrganizationPaymentSettings','IX_OrganizationPaymentSettings_OrganizationId',1,'OrganizationId'),
(2,'OrganizationPaymentSettings','PRIMARY',1,'Id'),
(15,'OrganizationSlugRedirects','IX_OrganizationSlugRedirects_OldSlug',1,'OldSlug'),
(15,'OrganizationSlugRedirects','IX_OrganizationSlugRedirects_OrganizationId',0,'OrganizationId'),
(15,'OrganizationSlugRedirects','PRIMARY',1,'Id'),
(16,'OrganizationTestimonials','IX_OrganizationTestimonials_OrganizationId_IsPublished_SortOrder',0,'OrganizationId,IsPublished,SortOrder'),
(16,'OrganizationTestimonials','PRIMARY',1,'Id'),
(10,'OrganizationUsageLimits','PRIMARY',1,'OrganizationId'),
(15,'OrganizationWebsites','IX_OrganizationWebsites_OrganizationId',1,'OrganizationId'),
(15,'OrganizationWebsites','PRIMARY',1,'Id'),
(13,'OrganizationYoupiMerchants','IX_OrganizationYoupiMerchants_MerchantId',1,'MerchantId'),
(13,'OrganizationYoupiMerchants','IX_OrganizationYoupiMerchants_OrganizationId',1,'OrganizationId'),
(13,'OrganizationYoupiMerchants','IX_OrganizationYoupiMerchants_RouteKey',1,'RouteKey'),
(13,'OrganizationYoupiMerchants','PRIMARY',1,'Id'),
(7,'Organizations','IX_Organizations_ActivationTokenHash',0,'ActivationTokenHash'),
(0,'Organizations','IX_Organizations_Email',0,'Email'),
(0,'Organizations','IX_Organizations_GoogleSubjectId',1,'GoogleSubjectId'),
(8,'Organizations','IX_Organizations_OrganizationCode',1,'OrganizationCode'),
(15,'Organizations','IX_Organizations_Slug',1,'Slug'),
(7,'Organizations','IX_Organizations_Status',0,'Status'),
(0,'Organizations','PRIMARY',1,'OrganizationId'),
(0,'OtpVerifications','PRIMARY',1,'OtpVerificationId'),
(2,'PasswordSetupTokens','IX_PasswordSetupTokens_CourseEnrollmentId',0,'CourseEnrollmentId'),
(2,'PasswordSetupTokens','IX_PasswordSetupTokens_TokenHash',1,'TokenHash'),
(2,'PasswordSetupTokens','IX_PasswordSetupTokens_UserId_UsedAt',0,'UserId,UsedAt'),
(2,'PasswordSetupTokens','PRIMARY',1,'PasswordSetupTokenId'),
(0,'Payments','PRIMARY',1,'Id'),
(0,'Permissions','PRIMARY',1,'PermissionId'),
(10,'PlanFeatures','IX_PlanFeatures_FeatureId',0,'FeatureId'),
(10,'PlanFeatures','IX_PlanFeatures_PlanId_FeatureId',1,'PlanId,FeatureId'),
(10,'PlanFeatures','PRIMARY',1,'PlanFeatureId'),
(11,'PlatformAnnouncementReads','PRIMARY',1,'AnnouncementId,ReaderType,ReaderId'),
(11,'PlatformAnnouncementTargets','IX_PlatformAnnouncementTargets_TargetType_TargetId',0,'TargetType,TargetId'),
(11,'PlatformAnnouncementTargets','PRIMARY',1,'AnnouncementId,TargetType,TargetId'),
(11,'PlatformAnnouncements','IX_PlatformAnnouncements_ExpiresAt',0,'ExpiresAt'),
(11,'PlatformAnnouncements','IX_PlatformAnnouncements_Status_PublishAt',0,'Status,PublishAt'),
(11,'PlatformAnnouncements','PRIMARY',1,'AnnouncementId'),
(6,'PlatformAuditLogs','IX_PlatformAuditLogs_Action_CreatedAt',0,'Action,CreatedAt'),
(6,'PlatformAuditLogs','IX_PlatformAuditLogs_CreatedAt',0,'CreatedAt'),
(6,'PlatformAuditLogs','PRIMARY',1,'PlatformAuditLogId'),
(11,'PlatformEmailOutbox','IX_PlatformEmailOutbox_DedupKey',1,'DedupKey'),
(11,'PlatformEmailOutbox','IX_PlatformEmailOutbox_Status_NextAttemptAt',0,'Status,NextAttemptAt'),
(11,'PlatformEmailOutbox','PRIMARY',1,'Id'),
(10,'PlatformFeatures','IX_PlatformFeatures_Code',1,'Code'),
(10,'PlatformFeatures','PRIMARY',1,'FeatureId'),
(11,'PlatformNotificationPreferences','PRIMARY',1,'RecipientType,RecipientId,NotificationType'),
(9,'PlatformPaymentSettings','PRIMARY',1,'Id'),
(10,'PlatformPermissions','IX_PlatformPermissions_Code',1,'Code'),
(10,'PlatformPermissions','PRIMARY',1,'PermissionId'),
(10,'PlatformRolePermissions','IX_PlatformRolePermissions_PermissionId',0,'PermissionId'),
(10,'PlatformRolePermissions','PRIMARY',1,'RoleId,PermissionId'),
(10,'PlatformRoles','IX_PlatformRoles_Code',1,'Code'),
(10,'PlatformRoles','PRIMARY',1,'RoleId'),
(11,'PlatformSettings','PRIMARY',1,'Key'),
(11,'PlatformSupportAttachments','IX_PlatformSupportAttachments_MessageId',0,'MessageId'),
(11,'PlatformSupportAttachments','IX_PlatformSupportAttachments_TicketId',0,'TicketId'),
(11,'PlatformSupportAttachments','PRIMARY',1,'AttachmentId'),
(11,'PlatformSupportMessages','IX_PlatformSupportMessages_TicketId_CreatedAt',0,'TicketId,CreatedAt'),
(11,'PlatformSupportMessages','PRIMARY',1,'MessageId'),
(11,'PlatformSupportSlaPolicies','PRIMARY',1,'Priority'),
(11,'PlatformSupportTicketHistory','IX_PlatformSupportTicketHistory_TicketId_CreatedAt',0,'TicketId,CreatedAt'),
(11,'PlatformSupportTicketHistory','PRIMARY',1,'HistoryId'),
(11,'PlatformSupportTickets','IX_PlatformSupportTickets_AssignedToSuperAdminId_Status',0,'AssignedToSuperAdminId,Status'),
(11,'PlatformSupportTickets','IX_PlatformSupportTickets_CreatedAt',0,'CreatedAt'),
(11,'PlatformSupportTickets','IX_PlatformSupportTickets_OrganizationId_Status',0,'OrganizationId,Status'),
(11,'PlatformSupportTickets','IX_PlatformSupportTickets_Status_Priority',0,'Status,Priority'),
(11,'PlatformSupportTickets','IX_PlatformSupportTickets_TicketNumber',1,'TicketNumber'),
(11,'PlatformSupportTickets','PRIMARY',1,'TicketId'),
(10,'PlatformUserRoles','IX_PlatformUserRoles_RoleId',0,'RoleId'),
(10,'PlatformUserRoles','PRIMARY',1,'SuperAdminId,RoleId'),
(29,'PublicAssistantFaqs','IX_PublicAssistantFaqs_OrganizationId_SortOrder',0,'OrganizationId,SortOrder'),
(29,'PublicAssistantFaqs','PRIMARY',1,'Id'),
(29,'PublicAssistantMessages','IX_PublicAssistantMessages_OrganizationId_CreatedAt',0,'OrganizationId,CreatedAt'),
(29,'PublicAssistantMessages','IX_PublicAssistantMessages_SessionId_CreatedAt',0,'SessionId,CreatedAt'),
(29,'PublicAssistantMessages','PRIMARY',1,'Id'),
(29,'PublicAssistantSessions','IX_PublicAssistantSessions_EnquiryId',0,'EnquiryId'),
(29,'PublicAssistantSessions','IX_PublicAssistantSessions_OrganizationId_LastActiveAt',0,'OrganizationId,LastActiveAt'),
(29,'PublicAssistantSessions','IX_PublicAssistantSessions_TokenHash',1,'TokenHash'),
(29,'PublicAssistantSessions','PRIMARY',1,'Id'),
(29,'PublicAssistantSettings','IX_PublicAssistantSettings_OrganizationId',1,'OrganizationId'),
(29,'PublicAssistantSettings','PRIMARY',1,'Id'),
(0,'RoleCompetencies','IX_RoleCompetencies_CompetencyId',0,'CompetencyId'),
(0,'RoleCompetencies','IX_RoleCompetencies_RoleId',0,'RoleId'),
(0,'RoleCompetencies','PRIMARY',1,'RoleCompetencyId'),
(0,'RolePermissions','IX_RolePermissions_OrganizationId_Role_PermissionId',1,'OrganizationId,Role,PermissionId'),
(0,'RolePermissions','IX_RolePermissions_PermissionId',0,'PermissionId'),
(0,'RolePermissions','PRIMARY',1,'RolePermissionId'),
(8,'Roles','IX_Roles_OrganizationId',0,'OrganizationId'),
(0,'Roles','PRIMARY',1,'RoleId'),
(34,'ShiftAssignments','IX_ShiftAssignments_EmployeeId',0,'EmployeeId'),
(34,'ShiftAssignments','IX_ShiftAssignments_OrganizationId_EmployeeId_EffectiveFrom',0,'OrganizationId,EmployeeId,EffectiveFrom'),
(34,'ShiftAssignments','IX_ShiftAssignments_ShiftId',0,'ShiftId'),
(34,'ShiftAssignments','PRIMARY',1,'ShiftAssignmentId'),
(34,'Shifts','IX_Shifts_OrganizationId_IsDefault',0,'OrganizationId,IsDefault'),
(34,'Shifts','IX_Shifts_OrganizationId_Name',1,'OrganizationId,Name'),
(34,'Shifts','PRIMARY',1,'ShiftId'),
(8,'Skills','IX_Skills_OrganizationId',0,'OrganizationId'),
(0,'Skills','PRIMARY',1,'SkillId'),
(38,'StaffDevices','IX_StaffDevices_EmployeeId_DeviceIdHash',1,'EmployeeId,DeviceIdHash'),
(38,'StaffDevices','IX_StaffDevices_OrganizationId_Status',0,'OrganizationId,Status'),
(38,'StaffDevices','PRIMARY',1,'StaffDeviceId'),
(0,'StudentAssessmentAnswers','IX_StudentAssessmentAnswers_QuestionId',0,'QuestionId'),
(19,'StudentAssessmentAnswers','IX_StudentAssessmentAnswers_StudentAssessmentId_QuestionId',1,'StudentAssessmentId,QuestionId'),
(0,'StudentAssessmentAnswers','PRIMARY',1,'AnswerId'),
(0,'StudentAssessments','IX_StudentAssessments_AssessmentId',0,'AssessmentId'),
(19,'StudentAssessments','IX_StudentAssessments_Status_DeadlineAt',0,'Status,DeadlineAt'),
(19,'StudentAssessments','IX_StudentAssessments_StudentId_AssessmentId_ActiveMarker',1,'StudentId,AssessmentId,ActiveMarker'),
(0,'StudentAssessments','PRIMARY',1,'StudentAssessmentId'),
(0,'StudentEnrollments','IX_StudentEnrollments_BatchId',0,'BatchId'),
(0,'StudentEnrollments','IX_StudentEnrollments_CourseId',0,'CourseId'),
(0,'StudentEnrollments','IX_StudentEnrollments_OrganizationId_BatchId_IsActive',0,'OrganizationId,BatchId,IsActive'),
(0,'StudentEnrollments','IX_StudentEnrollments_StudentId',0,'StudentId'),
(0,'StudentEnrollments','PRIMARY',1,'EnrollmentId'),
(0,'StudentEnrollments','UX_StudentEnrollments_ActiveCourse',1,'OrganizationId,StudentId,ActiveCourseId'),
(28,'StudentModuleProgress','IX_StudentModuleProgress_BatchId',0,'BatchId'),
(28,'StudentModuleProgress','IX_StudentModuleProgress_ModuleId',0,'ModuleId'),
(28,'StudentModuleProgress','IX_StudentModuleProgress_OrganizationId_BatchId',0,'OrganizationId,BatchId'),
(28,'StudentModuleProgress','IX_StudentModuleProgress_StudentId_BatchId_ModuleId',1,'StudentId,BatchId,ModuleId'),
(28,'StudentModuleProgress','PRIMARY',1,'StudentModuleProgressId'),
(0,'Students','IX_Students_BatchId',0,'BatchId'),
(0,'Students','IX_Students_CourseId',0,'CourseId'),
(0,'Students','IX_Students_Email',0,'Email'),
(0,'Students','IX_Students_GoogleSubjectId',1,'GoogleSubjectId'),
(0,'Students','IX_Students_MentorId',0,'MentorId'),
(0,'Students','IX_Students_OrganizationId_Email',0,'OrganizationId,Email'),
(0,'Students','PRIMARY',1,'StudentId'),
(9,'SubscriptionHistory','IX_SubscriptionHistory_OrganizationId_CreatedAt',0,'OrganizationId,CreatedAt'),
(9,'SubscriptionHistory','IX_SubscriptionHistory_SubscriptionId_CreatedAt',0,'SubscriptionId,CreatedAt'),
(9,'SubscriptionHistory','PRIMARY',1,'Id'),
(9,'SubscriptionInvoices','IX_SubscriptionInvoices_InvoiceNumber',1,'InvoiceNumber'),
(9,'SubscriptionInvoices','IX_SubscriptionInvoices_IssuedAt',0,'IssuedAt'),
(9,'SubscriptionInvoices','IX_SubscriptionInvoices_OrderId',1,'OrderId'),
(9,'SubscriptionInvoices','IX_SubscriptionInvoices_OrganizationId_IssuedAt',0,'OrganizationId,IssuedAt'),
(9,'SubscriptionInvoices','IX_SubscriptionInvoices_PaymentId',0,'PaymentId'),
(9,'SubscriptionInvoices','PRIMARY',1,'InvoiceId'),
(9,'SubscriptionNotifications','IX_SubscriptionNotifications_SubscriptionId_Kind_PeriodEnd_Chan~',1,'SubscriptionId,Kind,PeriodEnd,Channel'),
(9,'SubscriptionNotifications','PRIMARY',1,'Id'),
(9,'SubscriptionOrders','IX_SubscriptionOrders_AccessKeyHash',0,'AccessKeyHash'),
(9,'SubscriptionOrders','IX_SubscriptionOrders_OrderNumber',1,'OrderNumber'),
(9,'SubscriptionOrders','IX_SubscriptionOrders_OrganizationId_IdempotencyKeyHash',1,'OrganizationId,IdempotencyKeyHash'),
(9,'SubscriptionOrders','IX_SubscriptionOrders_OrganizationId_Status',0,'OrganizationId,Status'),
(9,'SubscriptionOrders','IX_SubscriptionOrders_PlanId',0,'PlanId'),
(9,'SubscriptionOrders','IX_SubscriptionOrders_SubscriptionId',0,'SubscriptionId'),
(9,'SubscriptionOrders','PRIMARY',1,'OrderId'),
(9,'SubscriptionPayments','IX_SubscriptionPayments_ActiveUtrKey',1,'ActiveUtrKey'),
(9,'SubscriptionPayments','IX_SubscriptionPayments_OrderId',0,'OrderId'),
(9,'SubscriptionPayments','IX_SubscriptionPayments_OrganizationId',0,'OrganizationId'),
(9,'SubscriptionPayments','IX_SubscriptionPayments_Status_SubmittedAt',0,'Status,SubmittedAt'),
(9,'SubscriptionPayments','IX_SubscriptionPayments_Utr',0,'Utr'),
(9,'SubscriptionPayments','IX_SubscriptionPayments_VerifiedOrderKey',1,'VerifiedOrderKey'),
(9,'SubscriptionPayments','PRIMARY',1,'PaymentId'),
(9,'SubscriptionPlans','IX_SubscriptionPlans_Code',1,'Code'),
(9,'SubscriptionPlans','IX_SubscriptionPlans_Status',0,'Status'),
(9,'SubscriptionPlans','PRIMARY',1,'PlanId'),
(9,'Subscriptions','IX_Subscriptions_ExpiryDate',0,'ExpiryDate'),
(0,'Subscriptions','IX_Subscriptions_OrganizationId',0,'OrganizationId'),
(9,'Subscriptions','IX_Subscriptions_OrganizationId_Status',0,'OrganizationId,Status'),
(9,'Subscriptions','IX_Subscriptions_PlanId',0,'PlanId'),
(9,'Subscriptions','IX_Subscriptions_ScheduledPlanId',0,'ScheduledPlanId'),
(0,'Subscriptions','PRIMARY',1,'SubscriptionId'),
(0,'SuperAdmins','PRIMARY',1,'SuperAdminId'),
(32,'TeachingPolicies','PRIMARY',1,'OrganizationId'),
(0,'Teams','IX_Teams_DepartmentId',0,'DepartmentId'),
(0,'Teams','IX_Teams_ManagerId',0,'ManagerId'),
(0,'Teams','PRIMARY',1,'TeamId'),
(0,'UserPermissions','IX_UserPermissions_PermissionId',0,'PermissionId'),
(0,'UserPermissions','IX_UserPermissions_UserId',0,'UserId'),
(0,'UserPermissions','PRIMARY',1,'UserPermissionId'),
(0,'Users','IX_Users_OrganizationId',0,'OrganizationId'),
(0,'Users','PRIMARY',1,'UserId'),
(35,'WeeklyOffPolicies','IX_WeeklyOffPolicies_OrganizationId_IsDefault',0,'OrganizationId,IsDefault'),
(35,'WeeklyOffPolicies','PRIMARY',1,'WeeklyOffPolicyId'),
(19,'assessment_attempt_events','IX_assessment_attempt_events_OrganizationId_OccurredAt',0,'OrganizationId,OccurredAt'),
(19,'assessment_attempt_events','IX_assessment_attempt_events_StudentAssessmentId_OccurredAt',0,'StudentAssessmentId,OccurredAt'),
(19,'assessment_attempt_events','PRIMARY',1,'Id'),
(20,'get_in_touches','IX_get_in_touches_AssignedEmployeeId',0,'AssignedEmployeeId'),
(21,'get_in_touches','IX_get_in_touches_ConversionCourseId',0,'ConversionCourseId'),
(21,'get_in_touches','IX_get_in_touches_CourseEnrollmentId',1,'CourseEnrollmentId'),
(0,'get_in_touches','IX_get_in_touches_CreatedDate',0,'CreatedDate'),
(20,'get_in_touches','IX_get_in_touches_OrganizationId_AssignedEmployeeId_CreatedDate',0,'OrganizationId,AssignedEmployeeId,CreatedDate'),
(21,'get_in_touches','IX_get_in_touches_OrganizationId_ConvertedAt',0,'OrganizationId,ConvertedAt'),
(20,'get_in_touches','IX_get_in_touches_OrganizationId_NextFollowUpAt',0,'OrganizationId,NextFollowUpAt'),
(14,'get_in_touches','IX_get_in_touches_OrganizationId_Source_CreatedDate',0,'OrganizationId,Source,CreatedDate'),
(17,'get_in_touches','IX_get_in_touches_OrganizationId_Status_CreatedDate',0,'OrganizationId,Status,CreatedDate'),
(0,'get_in_touches','PRIMARY',1,'Id'),
(0,'registrations','IX_registrations_Email',1,'Email'),
(0,'registrations','PRIMARY',1,'Id'),
(38,'staff_sessions','IX_staff_sessions_SessionId',1,'SessionId'),
(38,'staff_sessions','IX_staff_sessions_UserId_EndedAt',0,'UserId,EndedAt'),
(38,'staff_sessions','PRIMARY',1,'Id'),
(18,'student_login_events','IX_student_login_events_OrganizationId_CreatedAt',0,'OrganizationId,CreatedAt'),
(18,'student_login_events','IX_student_login_events_OrganizationId_Suspicious_CreatedAt',0,'OrganizationId,Suspicious,CreatedAt'),
(18,'student_login_events','IX_student_login_events_UserId_CreatedAt',0,'UserId,CreatedAt'),
(18,'student_login_events','PRIMARY',1,'Id'),
(18,'student_sessions','IX_student_sessions_OrganizationId_EndedAt_LastActivityAt',0,'OrganizationId,EndedAt,LastActivityAt'),
(18,'student_sessions','IX_student_sessions_SessionId',1,'SessionId'),
(18,'student_sessions','IX_student_sessions_UserId_EndedAt',0,'UserId,EndedAt'),
(18,'student_sessions','PRIMARY',1,'Id'),
(20,'website_enquiry_activities','IX_website_enquiry_activities_EnquiryId_CreatedAt',0,'EnquiryId,CreatedAt'),
(20,'website_enquiry_activities','PRIMARY',1,'Id'),
(20,'website_enquiry_follow_ups','IX_website_enquiry_follow_ups_EnquiryId_Status_DueAt',0,'EnquiryId,Status,DueAt'),
(20,'website_enquiry_follow_ups','IX_website_enquiry_follow_ups_OrganizationId_Status_DueAt',0,'OrganizationId,Status,DueAt'),
(20,'website_enquiry_follow_ups','PRIMARY',1,'Id');
INSERT INTO kx_x_fk (mig_no, tbl, fk, cols, ref_tbl, ref_cols, delete_rule) VALUES
(0,'AssessmentOptions','FK_AssessmentOptions_AssessmentQuestions_QuestionId','QuestionId','AssessmentQuestions','QuestionId','CASCADE'),
(0,'AssessmentQuestions','FK_AssessmentQuestions_Assessments_AssessmentId','AssessmentId','Assessments','AssessmentId','CASCADE'),
(0,'Assessments','FK_Assessments_Batches_BatchId','BatchId','Batches','BatchId','RESTRICT'),
(0,'Assessments','FK_Assessments_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(27,'AssistantConversations','FK_AssistantConversations_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(27,'AssistantMessages','FK_AssistantMessages_AssistantConversations_AssistantConversati~','AssistantConversationId','AssistantConversations','AssistantConversationId','CASCADE'),
(42,'AttendanceChangeLogs','FK_AttendanceChangeLogs_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(42,'AttendanceCorrectionAttachments','FK_AttendanceCorrectionAttachments_AttendanceCorrectionRequests~','AttendanceCorrectionRequestId','AttendanceCorrectionRequests','AttendanceCorrectionRequestId','RESTRICT'),
(42,'AttendanceCorrectionRequests','FK_AttendanceCorrectionRequests_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(37,'AttendanceDaySummaries','FK_AttendanceDaySummaries_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(41,'AttendanceMonthStatements','FK_AttendanceMonthStatements_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'AttendanceSessions','FK_AttendanceSessions_Attendances_AttendanceId','AttendanceId','Attendances','AttendanceId','CASCADE'),
(0,'Attendances','FK_Attendances_LiveClasses_LiveClassId','LiveClassId','LiveClasses','LiveClassId','CASCADE'),
(0,'Attendances','FK_Attendances_Students_StudentId','StudentId','Students','StudentId','RESTRICT'),
(2,'BatchAssignmentHistory','FK_BatchAssignmentHistory_Batches_NewBatchId','NewBatchId','Batches','BatchId','RESTRICT'),
(2,'BatchAssignmentHistory','FK_BatchAssignmentHistory_Batches_PreviousBatchId','PreviousBatchId','Batches','BatchId','RESTRICT'),
(2,'BatchAssignmentHistory','FK_BatchAssignmentHistory_CourseEnrollments_CourseEnrollmentId','CourseEnrollmentId','CourseEnrollments','Id','RESTRICT'),
(2,'BatchAssignmentHistory','FK_BatchAssignmentHistory_Users_ActionBy','ActionBy','Users','UserId','RESTRICT'),
(28,'BatchModuleAssignments','FK_BatchModuleAssignments_Batches_BatchId','BatchId','Batches','BatchId','CASCADE'),
(28,'BatchModuleAssignments','FK_BatchModuleAssignments_CourseModules_ModuleId','ModuleId','CourseModules','ModuleId','RESTRICT'),
(28,'BatchModuleAssignments','FK_BatchModuleAssignments_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(0,'BatchModuleCompletions','FK_BatchModuleCompletions_Batches_BatchId','BatchId','Batches','BatchId','RESTRICT'),
(0,'BatchModuleCompletions','FK_BatchModuleCompletions_CourseModules_ModuleId','ModuleId','CourseModules','ModuleId','RESTRICT'),
(0,'BatchModuleCompletions','FK_BatchModuleCompletions_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(28,'Batches','FK_Batches_CourseSyllabusVersions_SyllabusVersionId','SyllabusVersionId','CourseSyllabusVersions','SyllabusVersionId','RESTRICT'),
(0,'Batches','FK_Batches_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(0,'Batches','FK_Batches_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(0,'Batches','FK_Batches_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'Branches','FK_Branches_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','CASCADE'),
(25,'CareerGoals','FK_CareerGoals_CareerProfiles_CareerProfileId','CareerProfileId','CareerProfiles','CareerProfileId','CASCADE'),
(25,'CareerProfiles','FK_CareerProfiles_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(25,'CareerProfiles','FK_CareerProfiles_Students_StudentId','StudentId','Students','StudentId','CASCADE'),
(0,'ChatAttachments','FK_ChatAttachments_ChatConversations_ChatConversationConversati~','ChatConversationConversationId','ChatConversations','ConversationId','NO ACTION'),
(0,'ChatAttachments','FK_ChatAttachments_ChatConversations_ConversationId','ConversationId','ChatConversations','ConversationId','CASCADE'),
(0,'ChatConversations','FK_ChatConversations_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(0,'ChatConversations','FK_ChatConversations_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'ChatConversations','FK_ChatConversations_Students_StudentId','StudentId','Students','StudentId','RESTRICT'),
(0,'ChatMessages','FK_ChatMessages_ChatAttachments_AttachmentId','AttachmentId','ChatAttachments','AttachmentId','SET NULL'),
(0,'ChatMessages','FK_ChatMessages_ChatConversations_ConversationId','ConversationId','ChatConversations','ConversationId','CASCADE'),
(28,'ClassCompletionReportTopics','FK_ClassCompletionReportTopics_ClassCompletionReports_ClassComp~','ClassCompletionReportId','ClassCompletionReports','ClassCompletionReportId','CASCADE'),
(28,'ClassCompletionReportTopics','FK_ClassCompletionReportTopics_CourseTopics_TopicId','TopicId','CourseTopics','TopicId','RESTRICT'),
(28,'ClassCompletionReports','FK_ClassCompletionReports_Batches_BatchId','BatchId','Batches','BatchId','RESTRICT'),
(28,'ClassCompletionReports','FK_ClassCompletionReports_CourseModules_ModuleId','ModuleId','CourseModules','ModuleId','RESTRICT'),
(28,'ClassCompletionReports','FK_ClassCompletionReports_LiveClasses_LiveClassId','LiveClassId','LiveClasses','LiveClassId','RESTRICT'),
(28,'ClassCompletionReports','FK_ClassCompletionReports_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(33,'ClassSessionCorrections','FK_ClassSessionCorrections_LiveClasses_LiveClassId','LiveClassId','LiveClasses','LiveClassId','CASCADE'),
(33,'ClassSessionCorrections','FK_ClassSessionCorrections_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(32,'ClassSessions','FK_ClassSessions_LiveClasses_LiveClassId','LiveClassId','LiveClasses','LiveClassId','CASCADE'),
(32,'ClassSessions','FK_ClassSessions_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(8,'Competencies','FK_Competencies_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(2,'CourseEnrollments','FK_CourseEnrollments_Batches_CurrentBatchId','CurrentBatchId','Batches','BatchId','RESTRICT'),
(2,'CourseEnrollments','FK_CourseEnrollments_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(2,'CourseEnrollments','FK_CourseEnrollments_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(2,'CourseEnrollments','FK_CourseEnrollments_Students_StudentId','StudentId','Students','StudentId','RESTRICT'),
(2,'CourseEnrollments','FK_CourseEnrollments_Users_UserId','UserId','Users','UserId','SET NULL'),
(0,'CourseLessons','FK_CourseLessons_CourseTopics_TopicId','TopicId','CourseTopics','TopicId','CASCADE'),
(0,'CourseModules','FK_CourseModules_Courses_CourseId','CourseId','Courses','CourseId','CASCADE'),
(2,'CoursePayments','FK_CoursePayments_CourseEnrollments_EnrollmentId','EnrollmentId','CourseEnrollments','Id','RESTRICT'),
(2,'CoursePayments','FK_CoursePayments_Users_VerifiedBy','VerifiedBy','Users','UserId','RESTRICT'),
(28,'CourseSyllabusVersionModules','FK_CourseSyllabusVersionModules_CourseModules_ModuleId','ModuleId','CourseModules','ModuleId','RESTRICT'),
(28,'CourseSyllabusVersionModules','FK_CourseSyllabusVersionModules_CourseSyllabusVersions_Syllabus~','SyllabusVersionId','CourseSyllabusVersions','SyllabusVersionId','CASCADE'),
(28,'CourseSyllabusVersions','FK_CourseSyllabusVersions_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(28,'CourseSyllabusVersions','FK_CourseSyllabusVersions_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'CourseTopics','FK_CourseTopics_CourseModules_ModuleId','ModuleId','CourseModules','ModuleId','CASCADE'),
(0,'Courses','FK_Courses_Mentors_MentorId','MentorId','Mentors','MentorId','NO ACTION'),
(0,'Courses','FK_Courses_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'Departments','FK_Departments_Branches_BranchId','BranchId','Branches','BranchId','NO ACTION'),
(0,'Departments','FK_Departments_Employees_ManagerId','ManagerId','Employees','EmployeeId','NO ACTION'),
(0,'Departments','FK_Departments_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','CASCADE'),
(0,'EmployeeAttendances','FK_EmployeeAttendances_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'EmployeeAttendances','FK_EmployeeAttendances_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(34,'EmployeeAttendances','FK_EmployeeAttendances_Shifts_ShiftId','ShiftId','Shifts','ShiftId','RESTRICT'),
(0,'EmployeeDocuments','FK_EmployeeDocuments_EmployeeProfiles_EmployeeProfileId','EmployeeProfileId','EmployeeProfiles','EmployeeProfileId','CASCADE'),
(0,'EmployeeEducations','FK_EmployeeEducations_EmployeeProfiles_EmployeeProfileId','EmployeeProfileId','EmployeeProfiles','EmployeeProfileId','CASCADE'),
(0,'EmployeePerformances','FK_EmployeePerformances_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'EmployeePerformances','FK_EmployeePerformances_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'EmployeePermissions','FK_EmployeePermissions_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','CASCADE'),
(0,'EmployeePermissions','FK_EmployeePermissions_Permissions_PermissionId','PermissionId','Permissions','PermissionId','CASCADE'),
(0,'EmployeeProfiles','FK_EmployeeProfiles_Departments_DepartmentId','DepartmentId','Departments','DepartmentId','SET NULL'),
(0,'EmployeeProfiles','FK_EmployeeProfiles_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','CASCADE'),
(0,'EmployeeProfiles','FK_EmployeeProfiles_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(35,'EmployeeWeeklyOffs','FK_EmployeeWeeklyOffs_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(35,'EmployeeWeeklyOffs','FK_EmployeeWeeklyOffs_WeeklyOffPolicies_WeeklyOffPolicyId','WeeklyOffPolicyId','WeeklyOffPolicies','WeeklyOffPolicyId','RESTRICT'),
(0,'EmployeeWorkExperiences','FK_EmployeeWorkExperiences_EmployeeProfiles_EmployeeProfileId','EmployeeProfileId','EmployeeProfiles','EmployeeProfileId','CASCADE'),
(0,'Employees','FK_Employees_Departments_DepartmentId','DepartmentId','Departments','DepartmentId','NO ACTION'),
(0,'Employees','FK_Employees_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'Employees','FK_Employees_Users_UserId','UserId','Users','UserId','SET NULL'),
(2,'EnrollmentApprovalHistory','FK_EnrollmentApprovalHistory_CourseEnrollments_EnrollmentId','EnrollmentId','CourseEnrollments','Id','RESTRICT'),
(2,'EnrollmentApprovalHistory','FK_EnrollmentApprovalHistory_Users_ActionBy','ActionBy','Users','UserId','RESTRICT'),
(0,'Goals','FK_Goals_Employees_OwnerId','OwnerId','Employees','EmployeeId','CASCADE'),
(35,'Holidays','FK_Holidays_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'HrAnnouncements','FK_HrAnnouncements_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'HrCalendarEvents','FK_HrCalendarEvents_Batches_BatchId','BatchId','Batches','BatchId','RESTRICT'),
(0,'HrCalendarEvents','FK_HrCalendarEvents_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(0,'HrCalendarEvents','FK_HrCalendarEvents_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'HrCalendarEvents','FK_HrCalendarEvents_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'HrCalendarEvents','FK_HrCalendarEvents_Students_StudentId','StudentId','Students','StudentId','RESTRICT'),
(0,'HrResources','FK_HrResources_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'HrSettings','FK_HrSettings_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'HrSettings','FK_HrSettings_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(26,'InterviewAnswers','FK_InterviewAnswers_InterviewQuestions_InterviewQuestionId','InterviewQuestionId','InterviewQuestions','InterviewQuestionId','CASCADE'),
(26,'InterviewEvaluations','FK_InterviewEvaluations_InterviewAnswers_InterviewAnswerId','InterviewAnswerId','InterviewAnswers','InterviewAnswerId','CASCADE'),
(26,'InterviewMentorReviews','FK_InterviewMentorReviews_InterviewSessions_InterviewSessionId','InterviewSessionId','InterviewSessions','InterviewSessionId','CASCADE'),
(26,'InterviewMentorReviews','FK_InterviewMentorReviews_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(26,'InterviewQuestionBank','FK_InterviewQuestionBank_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(26,'InterviewQuestions','FK_InterviewQuestions_InterviewQuestionBank_BankQuestionId','BankQuestionId','InterviewQuestionBank','InterviewQuestionBankId','SET NULL'),
(26,'InterviewQuestions','FK_InterviewQuestions_InterviewQuestions_ParentQuestionId','ParentQuestionId','InterviewQuestions','InterviewQuestionId','RESTRICT'),
(26,'InterviewQuestions','FK_InterviewQuestions_InterviewSessions_InterviewSessionId','InterviewSessionId','InterviewSessions','InterviewSessionId','CASCADE'),
(26,'InterviewReports','FK_InterviewReports_InterviewSessions_InterviewSessionId','InterviewSessionId','InterviewSessions','InterviewSessionId','CASCADE'),
(26,'InterviewSessions','FK_InterviewSessions_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(26,'InterviewSessions','FK_InterviewSessions_Students_StudentId','StudentId','Students','StudentId','CASCADE'),
(0,'Invoices','FK_Invoices_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(0,'Invoices','FK_Invoices_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'Invoices','FK_Invoices_Students_StudentId','StudentId','Students','StudentId','RESTRICT'),
(3,'LeaveRequestAttachments','FK_LeaveRequestAttachments_LeaveRequests_LeaveRequestId','LeaveRequestId','LeaveRequests','LeaveRequestId','RESTRICT'),
(0,'LeaveRequests','FK_LeaveRequests_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'LeaveRequests','FK_LeaveRequests_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(31,'LiveClassScheduleChanges','FK_LiveClassScheduleChanges_LiveClasses_LiveClassId','LiveClassId','LiveClasses','LiveClassId','CASCADE'),
(0,'LiveClasses','FK_LiveClasses_Batches_BatchId','BatchId','Batches','BatchId','CASCADE'),
(0,'LiveClasses','FK_LiveClasses_CourseModules_ModuleId','ModuleId','CourseModules','ModuleId','RESTRICT'),
(28,'LiveClasses','FK_LiveClasses_CourseTopics_TopicId','TopicId','CourseTopics','TopicId','RESTRICT'),
(0,'LiveClasses','FK_LiveClasses_Courses_CourseId','CourseId','Courses','CourseId','CASCADE'),
(0,'LiveClasses','FK_LiveClasses_Mentors_MentorId','MentorId','Mentors','MentorId','CASCADE'),
(0,'MeetingEvents','FK_MeetingEvents_LiveClasses_LiveClassId','LiveClassId','LiveClasses','LiveClassId','CASCADE'),
(30,'MentorAvailabilityExceptions','FK_MentorAvailabilityExceptions_Mentors_MentorId','MentorId','Mentors','MentorId','CASCADE'),
(30,'MentorAvailabilitySlots','FK_MentorAvailabilitySlots_Mentors_MentorId','MentorId','Mentors','MentorId','CASCADE'),
(33,'MentorWorkLogs','FK_MentorWorkLogs_Mentors_MentorId','MentorId','Mentors','MentorId','RESTRICT'),
(0,'Mentors','FK_Mentors_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'Mentors','FK_Mentors_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'Notifications','FK_Notifications_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','NO ACTION'),
(0,'Notifications','FK_Notifications_Mentors_CreatedByMentorId','CreatedByMentorId','Mentors','MentorId','NO ACTION'),
(0,'Notifications','FK_Notifications_Mentors_MentorId','MentorId','Mentors','MentorId','NO ACTION'),
(0,'Notifications','FK_Notifications_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','CASCADE'),
(0,'Notifications','FK_Notifications_Students_StudentId','StudentId','Students','StudentId','CASCADE'),
(11,'Notifications','FK_Notifications_SuperAdmins_SuperAdminId','SuperAdminId','SuperAdmins','SuperAdminId','CASCADE'),
(24,'OrganizationBrandings','FK_OrganizationBrandings_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','CASCADE'),
(10,'OrganizationFeatureOverrides','FK_OrganizationFeatureOverrides_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(10,'OrganizationFeatureOverrides','FK_OrganizationFeatureOverrides_PlatformFeatures_FeatureId','FeatureId','PlatformFeatures','FeatureId','RESTRICT'),
(2,'OrganizationPaymentSettings','FK_OrganizationPaymentSettings_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(15,'OrganizationSlugRedirects','FK_OrganizationSlugRedirects_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(16,'OrganizationTestimonials','FK_OrganizationTestimonials_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(10,'OrganizationUsageLimits','FK_OrganizationUsageLimits_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(15,'OrganizationWebsites','FK_OrganizationWebsites_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(13,'OrganizationYoupiMerchants','FK_OrganizationYoupiMerchants_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(2,'PasswordSetupTokens','FK_PasswordSetupTokens_CourseEnrollments_CourseEnrollmentId','CourseEnrollmentId','CourseEnrollments','Id','SET NULL'),
(2,'PasswordSetupTokens','FK_PasswordSetupTokens_Users_UserId','UserId','Users','UserId','CASCADE'),
(10,'PlanFeatures','FK_PlanFeatures_PlatformFeatures_FeatureId','FeatureId','PlatformFeatures','FeatureId','RESTRICT'),
(10,'PlanFeatures','FK_PlanFeatures_SubscriptionPlans_PlanId','PlanId','SubscriptionPlans','PlanId','CASCADE'),
(11,'PlatformAnnouncementReads','FK_PlatformAnnouncementReads_PlatformAnnouncements_Announcement~','AnnouncementId','PlatformAnnouncements','AnnouncementId','CASCADE'),
(11,'PlatformAnnouncementTargets','FK_PlatformAnnouncementTargets_PlatformAnnouncements_Announceme~','AnnouncementId','PlatformAnnouncements','AnnouncementId','CASCADE'),
(10,'PlatformRolePermissions','FK_PlatformRolePermissions_PlatformPermissions_PermissionId','PermissionId','PlatformPermissions','PermissionId','CASCADE'),
(10,'PlatformRolePermissions','FK_PlatformRolePermissions_PlatformRoles_RoleId','RoleId','PlatformRoles','RoleId','CASCADE'),
(11,'PlatformSupportAttachments','FK_PlatformSupportAttachments_PlatformSupportMessages_MessageId','MessageId','PlatformSupportMessages','MessageId','RESTRICT'),
(11,'PlatformSupportAttachments','FK_PlatformSupportAttachments_PlatformSupportTickets_TicketId','TicketId','PlatformSupportTickets','TicketId','RESTRICT'),
(11,'PlatformSupportMessages','FK_PlatformSupportMessages_PlatformSupportTickets_TicketId','TicketId','PlatformSupportTickets','TicketId','RESTRICT'),
(11,'PlatformSupportTicketHistory','FK_PlatformSupportTicketHistory_PlatformSupportTickets_TicketId','TicketId','PlatformSupportTickets','TicketId','RESTRICT'),
(11,'PlatformSupportTickets','FK_PlatformSupportTickets_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(11,'PlatformSupportTickets','FK_PlatformSupportTickets_SuperAdmins_AssignedToSuperAdminId','AssignedToSuperAdminId','SuperAdmins','SuperAdminId','RESTRICT'),
(10,'PlatformUserRoles','FK_PlatformUserRoles_PlatformRoles_RoleId','RoleId','PlatformRoles','RoleId','RESTRICT'),
(10,'PlatformUserRoles','FK_PlatformUserRoles_SuperAdmins_SuperAdminId','SuperAdminId','SuperAdmins','SuperAdminId','CASCADE'),
(29,'PublicAssistantFaqs','FK_PublicAssistantFaqs_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','CASCADE'),
(29,'PublicAssistantMessages','FK_PublicAssistantMessages_PublicAssistantSessions_SessionId','SessionId','PublicAssistantSessions','Id','CASCADE'),
(29,'PublicAssistantSessions','FK_PublicAssistantSessions_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(29,'PublicAssistantSessions','FK_PublicAssistantSessions_get_in_touches_EnquiryId','EnquiryId','get_in_touches','Id','SET NULL'),
(29,'PublicAssistantSettings','FK_PublicAssistantSettings_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','CASCADE'),
(0,'RoleCompetencies','FK_RoleCompetencies_Competencies_CompetencyId','CompetencyId','Competencies','CompetencyId','CASCADE'),
(0,'RoleCompetencies','FK_RoleCompetencies_Roles_RoleId','RoleId','Roles','RoleId','CASCADE'),
(0,'RolePermissions','FK_RolePermissions_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','CASCADE'),
(0,'RolePermissions','FK_RolePermissions_Permissions_PermissionId','PermissionId','Permissions','PermissionId','CASCADE'),
(8,'Roles','FK_Roles_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(34,'ShiftAssignments','FK_ShiftAssignments_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(34,'ShiftAssignments','FK_ShiftAssignments_Shifts_ShiftId','ShiftId','Shifts','ShiftId','RESTRICT'),
(34,'Shifts','FK_Shifts_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(8,'Skills','FK_Skills_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(38,'StaffDevices','FK_StaffDevices_Employees_EmployeeId','EmployeeId','Employees','EmployeeId','RESTRICT'),
(0,'StudentAssessmentAnswers','FK_StudentAssessmentAnswers_AssessmentQuestions_QuestionId','QuestionId','AssessmentQuestions','QuestionId','CASCADE'),
(0,'StudentAssessmentAnswers','FK_StudentAssessmentAnswers_StudentAssessments_StudentAssessmen~','StudentAssessmentId','StudentAssessments','StudentAssessmentId','NO ACTION'),
(0,'StudentAssessments','FK_StudentAssessments_Assessments_AssessmentId','AssessmentId','Assessments','AssessmentId','CASCADE'),
(0,'StudentAssessments','FK_StudentAssessments_Students_StudentId','StudentId','Students','StudentId','CASCADE'),
(0,'StudentEnrollments','FK_StudentEnrollments_Batches_BatchId','BatchId','Batches','BatchId','RESTRICT'),
(0,'StudentEnrollments','FK_StudentEnrollments_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(0,'StudentEnrollments','FK_StudentEnrollments_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(0,'StudentEnrollments','FK_StudentEnrollments_Students_StudentId','StudentId','Students','StudentId','RESTRICT'),
(28,'StudentModuleProgress','FK_StudentModuleProgress_Batches_BatchId','BatchId','Batches','BatchId','RESTRICT'),
(28,'StudentModuleProgress','FK_StudentModuleProgress_CourseModules_ModuleId','ModuleId','CourseModules','ModuleId','RESTRICT'),
(28,'StudentModuleProgress','FK_StudentModuleProgress_Students_StudentId','StudentId','Students','StudentId','CASCADE'),
(0,'Students','FK_Students_Batches_BatchId','BatchId','Batches','BatchId','RESTRICT'),
(0,'Students','FK_Students_Courses_CourseId','CourseId','Courses','CourseId','RESTRICT'),
(0,'Students','FK_Students_Mentors_MentorId','MentorId','Mentors','MentorId','NO ACTION'),
(0,'Students','FK_Students_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(9,'SubscriptionHistory','FK_SubscriptionHistory_Subscriptions_SubscriptionId','SubscriptionId','Subscriptions','SubscriptionId','RESTRICT'),
(9,'SubscriptionInvoices','FK_SubscriptionInvoices_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(9,'SubscriptionInvoices','FK_SubscriptionInvoices_SubscriptionOrders_OrderId','OrderId','SubscriptionOrders','OrderId','RESTRICT'),
(9,'SubscriptionInvoices','FK_SubscriptionInvoices_SubscriptionPayments_PaymentId','PaymentId','SubscriptionPayments','PaymentId','RESTRICT'),
(9,'SubscriptionNotifications','FK_SubscriptionNotifications_Subscriptions_SubscriptionId','SubscriptionId','Subscriptions','SubscriptionId','RESTRICT'),
(9,'SubscriptionOrders','FK_SubscriptionOrders_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(9,'SubscriptionOrders','FK_SubscriptionOrders_SubscriptionPlans_PlanId','PlanId','SubscriptionPlans','PlanId','RESTRICT'),
(9,'SubscriptionOrders','FK_SubscriptionOrders_Subscriptions_SubscriptionId','SubscriptionId','Subscriptions','SubscriptionId','RESTRICT'),
(9,'SubscriptionPayments','FK_SubscriptionPayments_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(9,'SubscriptionPayments','FK_SubscriptionPayments_SubscriptionOrders_OrderId','OrderId','SubscriptionOrders','OrderId','RESTRICT'),
(0,'Subscriptions','FK_Subscriptions_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(9,'Subscriptions','FK_Subscriptions_SubscriptionPlans_PlanId','PlanId','SubscriptionPlans','PlanId','RESTRICT'),
(9,'Subscriptions','FK_Subscriptions_SubscriptionPlans_ScheduledPlanId','ScheduledPlanId','SubscriptionPlans','PlanId','RESTRICT'),
(0,'Teams','FK_Teams_Departments_DepartmentId','DepartmentId','Departments','DepartmentId','CASCADE'),
(0,'Teams','FK_Teams_Employees_ManagerId','ManagerId','Employees','EmployeeId','NO ACTION'),
(0,'UserPermissions','FK_UserPermissions_Permissions_PermissionId','PermissionId','Permissions','PermissionId','CASCADE'),
(0,'UserPermissions','FK_UserPermissions_Users_UserId','UserId','Users','UserId','CASCADE'),
(0,'Users','FK_Users_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(35,'WeeklyOffPolicies','FK_WeeklyOffPolicies_Organizations_OrganizationId','OrganizationId','Organizations','OrganizationId','RESTRICT'),
(19,'assessment_attempt_events','FK_assessment_attempt_events_StudentAssessments_StudentAssessme~','StudentAssessmentId','StudentAssessments','StudentAssessmentId','CASCADE'),
(21,'get_in_touches','FK_get_in_touches_CourseEnrollments_CourseEnrollmentId','CourseEnrollmentId','CourseEnrollments','Id','SET NULL'),
(21,'get_in_touches','FK_get_in_touches_Courses_ConversionCourseId','ConversionCourseId','Courses','CourseId','SET NULL'),
(20,'get_in_touches','FK_get_in_touches_Employees_AssignedEmployeeId','AssignedEmployeeId','Employees','EmployeeId','SET NULL'),
(38,'staff_sessions','FK_staff_sessions_Users_UserId','UserId','Users','UserId','RESTRICT'),
(18,'student_login_events','FK_student_login_events_Users_UserId','UserId','Users','UserId','RESTRICT'),
(18,'student_sessions','FK_student_sessions_Users_UserId','UserId','Users','UserId','RESTRICT'),
(20,'website_enquiry_activities','FK_website_enquiry_activities_get_in_touches_EnquiryId','EnquiryId','get_in_touches','Id','CASCADE'),
(20,'website_enquiry_follow_ups','FK_website_enquiry_follow_ups_get_in_touches_EnquiryId','EnquiryId','get_in_touches','Id','CASCADE');
INSERT INTO kx_x_dropidx (mig_no, tbl, idx) VALUES
(19,'StudentAssessmentAnswers','IX_StudentAssessmentAnswers_StudentAssessmentId'),
(19,'StudentAssessments','IX_StudentAssessments_StudentId');

UPDATE kx_x_tbl SET tkey = IF(@kx_lctn = 0, tbl, LOWER(tbl));
UPDATE kx_x_col SET tkey = IF(@kx_lctn = 0, tbl, LOWER(tbl)), col_l = LOWER(col);
UPDATE kx_x_idx SET tkey = IF(@kx_lctn = 0, tbl, LOWER(tbl)), idx_l = LOWER(idx), cols_l = LOWER(cols);
UPDATE kx_x_fk SET tkey = IF(@kx_lctn = 0, tbl, LOWER(tbl)), ref_tkey = IF(@kx_lctn = 0, ref_tbl, LOWER(ref_tbl)),
                   fk_l = LOWER(fk), cols_l = LOWER(cols), ref_cols_l = LOWER(ref_cols);

-- ------------------------------------------------------------------------------------------------- 1. pre-checks
CALL kx_preflight();

SELECT DATABASE() AS target_database, VERSION() AS mysql_version, @@lower_case_table_names AS lower_case_table_names,
       IF(@kx_check_only = 1, 'CHECK ONLY (no changes)', 'APPLY') AS mode,
       (SELECT COUNT(*) FROM kx_mig WHERE recorded = 1) AS migrations_recorded_of_43,
       (SELECT COUNT(*) FROM kx_cur_tbl) AS tables_now,
       IF(@kx_preflight_ok = 1, 'PASSED', 'FAILED - see issues') AS pre_checks;
SELECT migration_id AS pending_migration FROM kx_mig WHERE recorded = 0 ORDER BY mig_no;
SELECT severity, phase, detail AS pre_check_issue FROM kx_issue ORDER BY severity DESC, id;

-- When a pre-check failed, every step below does nothing; the script cleans up and ends with an error.

-- ---------------------------------------------------------------------------------------------- 2. migrations

-- ---------------------------------------------------------------------------
-- [03/43] 20261118090000_AdoptCourseEnrollmentUpiWorkflow
-- ---------------------------------------------------------------------------
CALL kx_create_table(2, 'BatchAssignmentHistory', 'CREATE TABLE `BatchAssignmentHistory` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `CourseEnrollmentId` int NOT NULL,
  `PreviousBatchId` int DEFAULT NULL,
  `NewBatchId` int NOT NULL,
  `ActionBy` int DEFAULT NULL,
  `Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_BatchAssignmentHistory_ActionBy` (`ActionBy`),
  KEY `IX_BatchAssignmentHistory_CourseEnrollmentId_CreatedAt` (`CourseEnrollmentId`,`CreatedAt`),
  KEY `IX_BatchAssignmentHistory_NewBatchId` (`NewBatchId`),
  KEY `IX_BatchAssignmentHistory_PreviousBatchId` (`PreviousBatchId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(2, 'CourseEnrollments', 'CREATE TABLE `CourseEnrollments` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnrollmentNumber` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StudentId` int DEFAULT NULL,
  `CourseId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `CourseFee` decimal(18,2) NOT NULL,
  `FullName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MobileNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Qualification` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CollegeName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Address` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `EnrollmentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CurrentBatchId` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) DEFAULT NULL,
  `PaymentReference` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '''',
  `EnrollmentAccessKeyExpiresAt` datetime(6) DEFAULT NULL,
  `EnrollmentAccessKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PaymentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''NotSubmitted'',
  `AccountStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''NotCreated'',
  `UserId` int DEFAULT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedAt` datetime(6) DEFAULT NULL,
  `RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TermsAcceptedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_CourseEnrollments_EnrollmentNumber` (`EnrollmentNumber`),
  UNIQUE KEY `IX_CourseEnrollments_PaymentReference` (`PaymentReference`),
  UNIQUE KEY `IX_CourseEnrollments_IdempotencyKeyHash` (`IdempotencyKeyHash`),
  KEY `IX_CourseEnrollments_CourseId` (`CourseId`),
  KEY `IX_CourseEnrollments_CurrentBatchId` (`CurrentBatchId`),
  KEY `IX_CourseEnrollments_OrganizationId_EnrollmentStatus` (`OrganizationId`,`EnrollmentStatus`),
  KEY `IX_CourseEnrollments_StudentId_EnrollmentStatus` (`StudentId`,`EnrollmentStatus`),
  KEY `IX_CourseEnrollments_UserId` (`UserId`),
  KEY `IX_CourseEnrollments_OrganizationId_CourseId_Email` (`OrganizationId`,`CourseId`,`Email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(2, 'CoursePayments', 'CREATE TABLE `CoursePayments` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnrollmentId` int NOT NULL,
  `UTRNumber` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Amount` decimal(18,2) NOT NULL,
  `PaymentDate` datetime(6) NOT NULL,
  `ScreenshotPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PaymentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `VerifiedBy` int DEFAULT NULL,
  `VerifiedAt` datetime(6) DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `PaymentMethod` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '''',
  `ScreenshotContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ScreenshotSizeBytes` bigint DEFAULT NULL,
  `ScreenshotSha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_CoursePayments_UTRNumber` (`UTRNumber`),
  UNIQUE KEY `IX_CoursePayments_IdempotencyKeyHash` (`IdempotencyKeyHash`),
  KEY `IX_CoursePayments_EnrollmentId_PaymentStatus` (`EnrollmentId`,`PaymentStatus`),
  KEY `IX_CoursePayments_VerifiedBy` (`VerifiedBy`),
  KEY `IX_CoursePayments_ScreenshotSha256` (`ScreenshotSha256`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(2, 'EnrollmentApprovalHistory', 'CREATE TABLE `EnrollmentApprovalHistory` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnrollmentId` int NOT NULL,
  `Action` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActionBy` int DEFAULT NULL,
  `Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `FromStatus` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToStatus` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_EnrollmentApprovalHistory_ActionBy` (`ActionBy`),
  KEY `IX_EnrollmentApprovalHistory_EnrollmentId_CreatedAt` (`EnrollmentId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(2, 'OrganizationPaymentSettings', 'CREATE TABLE `OrganizationPaymentSettings` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `UpiId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PayeeName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `QrCodePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationPaymentSettings_OrganizationId` (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(2, 'PasswordSetupTokens', 'CREATE TABLE `PasswordSetupTokens` (
  `PasswordSetupTokenId` int NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `CourseEnrollmentId` int DEFAULT NULL,
  `TokenHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Purpose` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpiresAt` datetime(6) NOT NULL,
  `UsedAt` datetime(6) DEFAULT NULL,
  `RevokedAt` datetime(6) DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`PasswordSetupTokenId`),
  UNIQUE KEY `IX_PasswordSetupTokens_TokenHash` (`TokenHash`),
  KEY `IX_PasswordSetupTokens_CourseEnrollmentId` (`CourseEnrollmentId`),
  KEY `IX_PasswordSetupTokens_UserId_UsedAt` (`UserId`,`UsedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'CourseEnrollmentId', '`CourseEnrollmentId` int NOT NULL');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'PreviousBatchId', '`PreviousBatchId` int DEFAULT NULL');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'NewBatchId', '`NewBatchId` int NOT NULL');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'ActionBy', '`ActionBy` int DEFAULT NULL');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'Remarks', '`Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(2, 'BatchAssignmentHistory', 'Actor', '`Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(2, 'CourseEnrollments', 'EnrollmentNumber', '`EnrollmentNumber` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'StudentId', '`StudentId` int DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'CourseId', '`CourseId` int NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'CourseFee', '`CourseFee` decimal(18,2) NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'FullName', '`FullName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'Email', '`Email` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'MobileNumber', '`MobileNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'Qualification', '`Qualification` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'CollegeName', '`CollegeName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'Address', '`Address` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'EnrollmentStatus', '`EnrollmentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'CurrentBatchId', '`CurrentBatchId` int DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'UpdatedAt', '`UpdatedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'PaymentReference', '`PaymentReference` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''''');
CALL kx_add_column(2, 'CourseEnrollments', 'EnrollmentAccessKeyExpiresAt', '`EnrollmentAccessKeyExpiresAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'EnrollmentAccessKeyHash', '`EnrollmentAccessKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'PaymentStatus', '`PaymentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''NotSubmitted''');
CALL kx_add_column(2, 'CourseEnrollments', 'AccountStatus', '`AccountStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''NotCreated''');
CALL kx_add_column(2, 'CourseEnrollments', 'UserId', '`UserId` int DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'ReviewedBy', '`ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'ReviewedAt', '`ReviewedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'RejectionReason', '`RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'IdempotencyKeyHash', '`IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CourseEnrollments', 'TermsAcceptedAt', '`TermsAcceptedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(2, 'CoursePayments', 'EnrollmentId', '`EnrollmentId` int NOT NULL');
CALL kx_add_column(2, 'CoursePayments', 'UTRNumber', '`UTRNumber` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CoursePayments', 'Amount', '`Amount` decimal(18,2) NOT NULL');
CALL kx_add_column(2, 'CoursePayments', 'PaymentDate', '`PaymentDate` datetime(6) NOT NULL');
CALL kx_add_column(2, 'CoursePayments', 'ScreenshotPath', '`ScreenshotPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CoursePayments', 'PaymentStatus', '`PaymentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'CoursePayments', 'RejectionReason', '`RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'VerifiedBy', '`VerifiedBy` int DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'VerifiedAt', '`VerifiedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(2, 'CoursePayments', 'PaymentMethod', '`PaymentMethod` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''''');
CALL kx_add_column(2, 'CoursePayments', 'ScreenshotContentType', '`ScreenshotContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'ScreenshotSizeBytes', '`ScreenshotSizeBytes` bigint DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'ScreenshotSha256', '`ScreenshotSha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'Remarks', '`Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'ReviewedBy', '`ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'CoursePayments', 'IdempotencyKeyHash', '`IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'EnrollmentId', '`EnrollmentId` int NOT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'Action', '`Action` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'ActionBy', '`ActionBy` int DEFAULT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'Remarks', '`Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'Actor', '`Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'FromStatus', '`FromStatus` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'EnrollmentApprovalHistory', 'ToStatus', '`ToStatus` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'UpiId', '`UpiId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'PayeeName', '`PayeeName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'QrCodePath', '`QrCodePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(2, 'OrganizationPaymentSettings', 'UpdatedAt', '`UpdatedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'PasswordSetupTokenId', '`PasswordSetupTokenId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(2, 'PasswordSetupTokens', 'UserId', '`UserId` int NOT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'CourseEnrollmentId', '`CourseEnrollmentId` int DEFAULT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'TokenHash', '`TokenHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'Purpose', '`Purpose` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'ExpiresAt', '`ExpiresAt` datetime(6) NOT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'UsedAt', '`UsedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'RevokedAt', '`RevokedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(2, 'PasswordSetupTokens', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_index(2, 'BatchAssignmentHistory', 'IX_BatchAssignmentHistory_ActionBy', 0, 'ActionBy', 'KEY `IX_BatchAssignmentHistory_ActionBy` (`ActionBy`)');
CALL kx_add_index(2, 'BatchAssignmentHistory', 'IX_BatchAssignmentHistory_CourseEnrollmentId_CreatedAt', 0, 'CourseEnrollmentId,CreatedAt', 'KEY `IX_BatchAssignmentHistory_CourseEnrollmentId_CreatedAt` (`CourseEnrollmentId`,`CreatedAt`)');
CALL kx_add_index(2, 'BatchAssignmentHistory', 'IX_BatchAssignmentHistory_NewBatchId', 0, 'NewBatchId', 'KEY `IX_BatchAssignmentHistory_NewBatchId` (`NewBatchId`)');
CALL kx_add_index(2, 'BatchAssignmentHistory', 'IX_BatchAssignmentHistory_PreviousBatchId', 0, 'PreviousBatchId', 'KEY `IX_BatchAssignmentHistory_PreviousBatchId` (`PreviousBatchId`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_EnrollmentNumber', 1, 'EnrollmentNumber', 'UNIQUE KEY `IX_CourseEnrollments_EnrollmentNumber` (`EnrollmentNumber`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_PaymentReference', 1, 'PaymentReference', 'UNIQUE KEY `IX_CourseEnrollments_PaymentReference` (`PaymentReference`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_IdempotencyKeyHash', 1, 'IdempotencyKeyHash', 'UNIQUE KEY `IX_CourseEnrollments_IdempotencyKeyHash` (`IdempotencyKeyHash`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_CourseId', 0, 'CourseId', 'KEY `IX_CourseEnrollments_CourseId` (`CourseId`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_CurrentBatchId', 0, 'CurrentBatchId', 'KEY `IX_CourseEnrollments_CurrentBatchId` (`CurrentBatchId`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_OrganizationId_EnrollmentStatus', 0, 'OrganizationId,EnrollmentStatus', 'KEY `IX_CourseEnrollments_OrganizationId_EnrollmentStatus` (`OrganizationId`,`EnrollmentStatus`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_StudentId_EnrollmentStatus', 0, 'StudentId,EnrollmentStatus', 'KEY `IX_CourseEnrollments_StudentId_EnrollmentStatus` (`StudentId`,`EnrollmentStatus`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_UserId', 0, 'UserId', 'KEY `IX_CourseEnrollments_UserId` (`UserId`)');
CALL kx_add_index(2, 'CourseEnrollments', 'IX_CourseEnrollments_OrganizationId_CourseId_Email', 0, 'OrganizationId,CourseId,Email', 'KEY `IX_CourseEnrollments_OrganizationId_CourseId_Email` (`OrganizationId`,`CourseId`,`Email`)');
CALL kx_add_index(2, 'CoursePayments', 'IX_CoursePayments_UTRNumber', 1, 'UTRNumber', 'UNIQUE KEY `IX_CoursePayments_UTRNumber` (`UTRNumber`)');
CALL kx_add_index(2, 'CoursePayments', 'IX_CoursePayments_IdempotencyKeyHash', 1, 'IdempotencyKeyHash', 'UNIQUE KEY `IX_CoursePayments_IdempotencyKeyHash` (`IdempotencyKeyHash`)');
CALL kx_add_index(2, 'CoursePayments', 'IX_CoursePayments_EnrollmentId_PaymentStatus', 0, 'EnrollmentId,PaymentStatus', 'KEY `IX_CoursePayments_EnrollmentId_PaymentStatus` (`EnrollmentId`,`PaymentStatus`)');
CALL kx_add_index(2, 'CoursePayments', 'IX_CoursePayments_VerifiedBy', 0, 'VerifiedBy', 'KEY `IX_CoursePayments_VerifiedBy` (`VerifiedBy`)');
CALL kx_add_index(2, 'CoursePayments', 'IX_CoursePayments_ScreenshotSha256', 0, 'ScreenshotSha256', 'KEY `IX_CoursePayments_ScreenshotSha256` (`ScreenshotSha256`)');
CALL kx_add_index(2, 'EnrollmentApprovalHistory', 'IX_EnrollmentApprovalHistory_ActionBy', 0, 'ActionBy', 'KEY `IX_EnrollmentApprovalHistory_ActionBy` (`ActionBy`)');
CALL kx_add_index(2, 'EnrollmentApprovalHistory', 'IX_EnrollmentApprovalHistory_EnrollmentId_CreatedAt', 0, 'EnrollmentId,CreatedAt', 'KEY `IX_EnrollmentApprovalHistory_EnrollmentId_CreatedAt` (`EnrollmentId`,`CreatedAt`)');
CALL kx_add_index(2, 'OrganizationPaymentSettings', 'IX_OrganizationPaymentSettings_OrganizationId', 1, 'OrganizationId', 'UNIQUE KEY `IX_OrganizationPaymentSettings_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(2, 'PasswordSetupTokens', 'IX_PasswordSetupTokens_TokenHash', 1, 'TokenHash', 'UNIQUE KEY `IX_PasswordSetupTokens_TokenHash` (`TokenHash`)');
CALL kx_add_index(2, 'PasswordSetupTokens', 'IX_PasswordSetupTokens_CourseEnrollmentId', 0, 'CourseEnrollmentId', 'KEY `IX_PasswordSetupTokens_CourseEnrollmentId` (`CourseEnrollmentId`)');
CALL kx_add_index(2, 'PasswordSetupTokens', 'IX_PasswordSetupTokens_UserId_UsedAt', 0, 'UserId,UsedAt', 'KEY `IX_PasswordSetupTokens_UserId_UsedAt` (`UserId`,`UsedAt`)');
CALL kx_add_fk(2, 'BatchAssignmentHistory', 'FK_BatchAssignmentHistory_Batches_NewBatchId', 'NewBatchId', 'Batches', 'BatchId', 'CONSTRAINT `FK_BatchAssignmentHistory_Batches_NewBatchId` FOREIGN KEY (`NewBatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'BatchAssignmentHistory', 'FK_BatchAssignmentHistory_Batches_PreviousBatchId', 'PreviousBatchId', 'Batches', 'BatchId', 'CONSTRAINT `FK_BatchAssignmentHistory_Batches_PreviousBatchId` FOREIGN KEY (`PreviousBatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'BatchAssignmentHistory', 'FK_BatchAssignmentHistory_CourseEnrollments_CourseEnrollmentId', 'CourseEnrollmentId', 'CourseEnrollments', 'Id', 'CONSTRAINT `FK_BatchAssignmentHistory_CourseEnrollments_CourseEnrollmentId` FOREIGN KEY (`CourseEnrollmentId`) REFERENCES `CourseEnrollments` (`Id`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'BatchAssignmentHistory', 'FK_BatchAssignmentHistory_Users_ActionBy', 'ActionBy', 'Users', 'UserId', 'CONSTRAINT `FK_BatchAssignmentHistory_Users_ActionBy` FOREIGN KEY (`ActionBy`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'CourseEnrollments', 'FK_CourseEnrollments_Batches_CurrentBatchId', 'CurrentBatchId', 'Batches', 'BatchId', 'CONSTRAINT `FK_CourseEnrollments_Batches_CurrentBatchId` FOREIGN KEY (`CurrentBatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'CourseEnrollments', 'FK_CourseEnrollments_Courses_CourseId', 'CourseId', 'Courses', 'CourseId', 'CONSTRAINT `FK_CourseEnrollments_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'CourseEnrollments', 'FK_CourseEnrollments_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_CourseEnrollments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'CourseEnrollments', 'FK_CourseEnrollments_Students_StudentId', 'StudentId', 'Students', 'StudentId', 'CONSTRAINT `FK_CourseEnrollments_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'CourseEnrollments', 'FK_CourseEnrollments_Users_UserId', 'UserId', 'Users', 'UserId', 'CONSTRAINT `FK_CourseEnrollments_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE SET NULL');
CALL kx_add_fk(2, 'CoursePayments', 'FK_CoursePayments_CourseEnrollments_EnrollmentId', 'EnrollmentId', 'CourseEnrollments', 'Id', 'CONSTRAINT `FK_CoursePayments_CourseEnrollments_EnrollmentId` FOREIGN KEY (`EnrollmentId`) REFERENCES `CourseEnrollments` (`Id`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'CoursePayments', 'FK_CoursePayments_Users_VerifiedBy', 'VerifiedBy', 'Users', 'UserId', 'CONSTRAINT `FK_CoursePayments_Users_VerifiedBy` FOREIGN KEY (`VerifiedBy`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'EnrollmentApprovalHistory', 'FK_EnrollmentApprovalHistory_CourseEnrollments_EnrollmentId', 'EnrollmentId', 'CourseEnrollments', 'Id', 'CONSTRAINT `FK_EnrollmentApprovalHistory_CourseEnrollments_EnrollmentId` FOREIGN KEY (`EnrollmentId`) REFERENCES `CourseEnrollments` (`Id`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'EnrollmentApprovalHistory', 'FK_EnrollmentApprovalHistory_Users_ActionBy', 'ActionBy', 'Users', 'UserId', 'CONSTRAINT `FK_EnrollmentApprovalHistory_Users_ActionBy` FOREIGN KEY (`ActionBy`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'OrganizationPaymentSettings', 'FK_OrganizationPaymentSettings_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationPaymentSettings_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(2, 'PasswordSetupTokens', 'FK_PasswordSetupTokens_CourseEnrollments_CourseEnrollmentId', 'CourseEnrollmentId', 'CourseEnrollments', 'Id', 'CONSTRAINT `FK_PasswordSetupTokens_CourseEnrollments_CourseEnrollmentId` FOREIGN KEY (`CourseEnrollmentId`) REFERENCES `CourseEnrollments` (`Id`) ON DELETE SET NULL');
CALL kx_add_fk(2, 'PasswordSetupTokens', 'FK_PasswordSetupTokens_Users_UserId', 'UserId', 'Users', 'UserId', 'CONSTRAINT `FK_PasswordSetupTokens_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE CASCADE');
CALL kx_begin(2, '20261118090000_AdoptCourseEnrollmentUpiWorkflow');
CALL kx_data(2, 'INSERT INTO `Permissions` (`Module`, `IsActive`) SELECT ''Payment Verification'', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `Permissions` WHERE `Module` = ''Payment Verification'')');
CALL kx_data(2, 'INSERT INTO `Permissions` (`Module`, `IsActive`) SELECT ''Enrollment Approval'', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `Permissions` WHERE `Module` = ''Enrollment Approval'')');
CALL kx_data(2, 'INSERT INTO `RolePermissions` (`Role`, `OrganizationId`, `PermissionId`, `CanView`, `CanAdd`, `CanEdit`, `CanDelete`, `CanAccess`) SELECT r.`Role`, NULL, p.`PermissionId`, 1, 0, 1, 0, 1 FROM `Permissions` p CROSS JOIN (SELECT ''Organization'' AS `Role` UNION ALL SELECT ''SuperAdmin'') r WHERE p.`Module` IN (''Payment Verification'', ''Enrollment Approval'') AND NOT EXISTS (SELECT 1 FROM `RolePermissions` rp WHERE rp.`Role` = r.`Role` AND rp.`OrganizationId` IS NULL AND rp.`PermissionId` = p.`PermissionId`)');
CALL kx_record(2, '20261118090000_AdoptCourseEnrollmentUpiWorkflow');

-- ---------------------------------------------------------------------------
-- [04/43] 20261118100000_AddLeaveRequestAttachments
-- ---------------------------------------------------------------------------
CALL kx_create_table(3, 'LeaveRequestAttachments', 'CREATE TABLE `LeaveRequestAttachments` (
  `LeaveRequestAttachmentId` int NOT NULL AUTO_INCREMENT,
  `LeaveRequestId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `UploadedByUserId` int NOT NULL,
  `OriginalFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SizeBytes` bigint NOT NULL,
  `Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoragePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`LeaveRequestAttachmentId`),
  KEY `IX_LeaveRequestAttachments_LeaveRequestId` (`LeaveRequestId`),
  KEY `IX_LeaveRequestAttachments_OrganizationId_LeaveRequestId` (`OrganizationId`,`LeaveRequestId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'LeaveRequestAttachmentId', '`LeaveRequestAttachmentId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'LeaveRequestId', '`LeaveRequestId` int NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'UploadedByUserId', '`UploadedByUserId` int NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'OriginalFileName', '`OriginalFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'ContentType', '`ContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'SizeBytes', '`SizeBytes` bigint NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'Sha256', '`Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'StoragePath', '`StoragePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(3, 'LeaveRequestAttachments', 'UploadedAt', '`UploadedAt` datetime(6) NOT NULL');
CALL kx_add_index(3, 'LeaveRequestAttachments', 'IX_LeaveRequestAttachments_LeaveRequestId', 0, 'LeaveRequestId', 'KEY `IX_LeaveRequestAttachments_LeaveRequestId` (`LeaveRequestId`)');
CALL kx_add_index(3, 'LeaveRequestAttachments', 'IX_LeaveRequestAttachments_OrganizationId_LeaveRequestId', 0, 'OrganizationId,LeaveRequestId', 'KEY `IX_LeaveRequestAttachments_OrganizationId_LeaveRequestId` (`OrganizationId`,`LeaveRequestId`)');
CALL kx_add_fk(3, 'LeaveRequestAttachments', 'FK_LeaveRequestAttachments_LeaveRequests_LeaveRequestId', 'LeaveRequestId', 'LeaveRequests', 'LeaveRequestId', 'CONSTRAINT `FK_LeaveRequestAttachments_LeaveRequests_LeaveRequestId` FOREIGN KEY (`LeaveRequestId`) REFERENCES `LeaveRequests` (`LeaveRequestId`) ON DELETE RESTRICT');
CALL kx_begin(3, '20261118100000_AddLeaveRequestAttachments');
CALL kx_record(3, '20261118100000_AddLeaveRequestAttachments');

-- ---------------------------------------------------------------------------
-- [05/43] 20261118110000_AddCoursePosterUrl
-- ---------------------------------------------------------------------------
CALL kx_add_column(4, 'Courses', 'PosterUrl', '`PosterUrl` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_begin(4, '20261118110000_AddCoursePosterUrl');
CALL kx_record(4, '20261118110000_AddCoursePosterUrl');

-- ---------------------------------------------------------------------------
-- [06/43] 20261118120000_AddOrganizationLogoUrl
-- ---------------------------------------------------------------------------
CALL kx_add_column(5, 'Organizations', 'LogoUrl', '`LogoUrl` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_begin(5, '20261118120000_AddOrganizationLogoUrl');
CALL kx_record(5, '20261118120000_AddOrganizationLogoUrl');

-- ---------------------------------------------------------------------------
-- [07/43] 20261124163754_AddSuperAdminMfaAndPlatformAuditLog
-- ---------------------------------------------------------------------------
CALL kx_create_table(6, 'PlatformAuditLogs', 'CREATE TABLE `PlatformAuditLogs` (
  `PlatformAuditLogId` bigint NOT NULL AUTO_INCREMENT,
  `ActorType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorId` int DEFAULT NULL,
  `ActorEmail` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Action` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TargetType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TargetId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Details` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IpAddress` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`PlatformAuditLogId`),
  KEY `IX_PlatformAuditLogs_Action_CreatedAt` (`Action`,`CreatedAt`),
  KEY `IX_PlatformAuditLogs_CreatedAt` (`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(6, 'PlatformAuditLogs', 'PlatformAuditLogId', '`PlatformAuditLogId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(6, 'PlatformAuditLogs', 'ActorType', '`ActorType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'ActorId', '`ActorId` int DEFAULT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'ActorEmail', '`ActorEmail` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'Action', '`Action` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'TargetType', '`TargetType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'TargetId', '`TargetId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'Details', '`Details` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'IpAddress', '`IpAddress` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(6, 'PlatformAuditLogs', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(6, 'SuperAdmins', 'FailedLoginCount', '`FailedLoginCount` int NOT NULL DEFAULT ''0''');
CALL kx_add_column(6, 'SuperAdmins', 'LastLoginAt', '`LastLoginAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(6, 'SuperAdmins', 'LockoutUntil', '`LockoutUntil` datetime(6) DEFAULT NULL');
CALL kx_add_column(6, 'SuperAdmins', 'MfaEnabled', '`MfaEnabled` tinyint(1) NOT NULL DEFAULT ''0''');
CALL kx_add_column(6, 'SuperAdmins', 'MfaEnabledAt', '`MfaEnabledAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(6, 'SuperAdmins', 'MfaLastUsedStep', '`MfaLastUsedStep` bigint DEFAULT NULL');
CALL kx_add_column(6, 'SuperAdmins', 'MfaSecretEncrypted', '`MfaSecretEncrypted` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(6, 'PlatformAuditLogs', 'IX_PlatformAuditLogs_Action_CreatedAt', 0, 'Action,CreatedAt', 'KEY `IX_PlatformAuditLogs_Action_CreatedAt` (`Action`,`CreatedAt`)');
CALL kx_add_index(6, 'PlatformAuditLogs', 'IX_PlatformAuditLogs_CreatedAt', 0, 'CreatedAt', 'KEY `IX_PlatformAuditLogs_CreatedAt` (`CreatedAt`)');
CALL kx_begin(6, '20261124163754_AddSuperAdminMfaAndPlatformAuditLog');
CALL kx_record(6, '20261124163754_AddSuperAdminMfaAndPlatformAuditLog');

-- ---------------------------------------------------------------------------
-- [08/43] 20261124172441_AddOrganizationLifecycle
-- ---------------------------------------------------------------------------
CALL kx_add_column(7, 'Organizations', 'ActivationTokenExpiresAt', '`ActivationTokenExpiresAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'ActivationTokenHash', '`ActivationTokenHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'Address', '`Address` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'ApprovedAt', '`ApprovedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'City', '`City` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'GstNumber', '`GstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'OwnerName', '`OwnerName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'State', '`State` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'Status', '`Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Active''');
CALL kx_add_column(7, 'Organizations', 'StatusChangedAt', '`StatusChangedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(7, 'Organizations', 'StatusReason', '`StatusReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(7, 'Organizations', 'IX_Organizations_ActivationTokenHash', 0, 'ActivationTokenHash', 'KEY `IX_Organizations_ActivationTokenHash` (`ActivationTokenHash`)');
CALL kx_add_index(7, 'Organizations', 'IX_Organizations_Status', 0, 'Status', 'KEY `IX_Organizations_Status` (`Status`)');
CALL kx_begin(7, '20261124172441_AddOrganizationLifecycle');
CALL kx_record(7, '20261124172441_AddOrganizationLifecycle');

-- ---------------------------------------------------------------------------
-- [09/43] 20261125005743_AddOrganizationProfileAndTenantCatalogs
-- ---------------------------------------------------------------------------
CALL kx_add_column(8, 'Competencies', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(8, 'Organizations', 'AlternatePhone', '`AlternatePhone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(8, 'Organizations', 'ArchivedAt', '`ArchivedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(8, 'Organizations', 'Currency', '`Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''INR''');
CALL kx_add_column(8, 'Organizations', 'Description', '`Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(8, 'Organizations', 'OrganizationCode', '`OrganizationCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(8, 'Organizations', 'OrganizationType', '`OrganizationType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(8, 'Organizations', 'PinCode', '`PinCode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(8, 'Organizations', 'TimeZone', '`TimeZone` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Asia/Kolkata''');
CALL kx_add_column(8, 'Roles', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(8, 'Skills', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_index(8, 'Competencies', 'IX_Competencies_OrganizationId', 0, 'OrganizationId', 'KEY `IX_Competencies_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(8, 'Organizations', 'IX_Organizations_OrganizationCode', 1, 'OrganizationCode', 'UNIQUE KEY `IX_Organizations_OrganizationCode` (`OrganizationCode`)');
CALL kx_add_index(8, 'Roles', 'IX_Roles_OrganizationId', 0, 'OrganizationId', 'KEY `IX_Roles_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(8, 'Skills', 'IX_Skills_OrganizationId', 0, 'OrganizationId', 'KEY `IX_Skills_OrganizationId` (`OrganizationId`)');
CALL kx_add_fk(8, 'Competencies', 'FK_Competencies_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_Competencies_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(8, 'Roles', 'FK_Roles_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_Roles_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(8, 'Skills', 'FK_Skills_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_Skills_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_begin(8, '20261125005743_AddOrganizationProfileAndTenantCatalogs');
CALL kx_data(8, 'UPDATE `Organizations` SET `OrganizationCode` = CONCAT(''ORG-'', LPAD(`OrganizationId`, 4, ''0'')) WHERE `OrganizationCode` IS NULL');
CALL kx_record(8, '20261125005743_AddOrganizationProfileAndTenantCatalogs');

-- ---------------------------------------------------------------------------
-- [10/43] 20261125015207_AddPlatformSubscriptionBilling
-- ---------------------------------------------------------------------------
CALL kx_create_table(9, 'PlatformPaymentSettings', 'CREATE TABLE `PlatformPaymentSettings` (
  `Id` int NOT NULL,
  `OwnerName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BusinessName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BusinessAddress` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `GstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpiId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `QrCodePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BankName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AccountHolderName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AccountNumberProtected` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AccountNumberLast4` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Ifsc` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ShowBankDetails` tinyint(1) NOT NULL,
  `Instructions` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `InvoicePrefix` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `NextInvoiceSequence` int NOT NULL,
  `TaxEnabled` tinyint(1) NOT NULL,
  `TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TaxPercent` decimal(5,2) NOT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(9, 'SubscriptionHistory', 'CREATE TABLE `SubscriptionHistory` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `SubscriptionId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Action` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `FromPlanId` int DEFAULT NULL,
  `ToPlanId` int DEFAULT NULL,
  `PeriodStart` datetime(6) DEFAULT NULL,
  `PeriodEnd` datetime(6) DEFAULT NULL,
  `OrderId` int DEFAULT NULL,
  `ActorType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorId` int DEFAULT NULL,
  `Notes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_SubscriptionHistory_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_SubscriptionHistory_SubscriptionId_CreatedAt` (`SubscriptionId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(9, 'SubscriptionInvoices', 'CREATE TABLE `SubscriptionInvoices` (
  `InvoiceId` int NOT NULL AUTO_INCREMENT,
  `InvoiceNumber` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int NOT NULL,
  `OrderId` int NOT NULL,
  `PaymentId` int DEFAULT NULL,
  `SellerName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SellerAddress` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SellerGstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BuyerCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerAddress` varchar(700) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerGstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerEmail` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PlanName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PeriodStart` datetime(6) NOT NULL,
  `PeriodEnd` datetime(6) NOT NULL,
  `BaseAmount` decimal(18,2) NOT NULL,
  `DiscountAmount` decimal(18,2) NOT NULL,
  `TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TaxPercent` decimal(5,2) NOT NULL,
  `TaxAmount` decimal(18,2) NOT NULL,
  `TotalAmount` decimal(18,2) NOT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PaymentReference` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IssuedAt` datetime(6) NOT NULL,
  `EmailedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`InvoiceId`),
  UNIQUE KEY `IX_SubscriptionInvoices_InvoiceNumber` (`InvoiceNumber`),
  UNIQUE KEY `IX_SubscriptionInvoices_OrderId` (`OrderId`),
  KEY `IX_SubscriptionInvoices_IssuedAt` (`IssuedAt`),
  KEY `IX_SubscriptionInvoices_OrganizationId_IssuedAt` (`OrganizationId`,`IssuedAt`),
  KEY `IX_SubscriptionInvoices_PaymentId` (`PaymentId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(9, 'SubscriptionNotifications', 'CREATE TABLE `SubscriptionNotifications` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `SubscriptionId` int NOT NULL,
  `Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PeriodEnd` datetime(6) NOT NULL,
  `Channel` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SentAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_SubscriptionNotifications_SubscriptionId_Kind_PeriodEnd_Chan~` (`SubscriptionId`,`Kind`,`PeriodEnd`,`Channel`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(9, 'SubscriptionOrders', 'CREATE TABLE `SubscriptionOrders` (
  `OrderId` int NOT NULL AUTO_INCREMENT,
  `OrderNumber` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int NOT NULL,
  `SubscriptionId` int DEFAULT NULL,
  `PlanId` int NOT NULL,
  `Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PeriodMonths` int NOT NULL,
  `PlanCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PlanName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BaseAmount` decimal(18,2) NOT NULL,
  `DiscountAmount` decimal(18,2) NOT NULL,
  `TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TaxPercent` decimal(5,2) NOT NULL,
  `TaxAmount` decimal(18,2) NOT NULL,
  `TotalAmount` decimal(18,2) NOT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreditDays` int NOT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpiresAt` datetime(6) NOT NULL,
  `AccessKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedBySuperAdminId` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`OrderId`),
  UNIQUE KEY `IX_SubscriptionOrders_OrderNumber` (`OrderNumber`),
  UNIQUE KEY `IX_SubscriptionOrders_OrganizationId_IdempotencyKeyHash` (`OrganizationId`,`IdempotencyKeyHash`),
  KEY `IX_SubscriptionOrders_AccessKeyHash` (`AccessKeyHash`),
  KEY `IX_SubscriptionOrders_OrganizationId_Status` (`OrganizationId`,`Status`),
  KEY `IX_SubscriptionOrders_PlanId` (`PlanId`),
  KEY `IX_SubscriptionOrders_SubscriptionId` (`SubscriptionId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(9, 'SubscriptionPayments', 'CREATE TABLE `SubscriptionPayments` (
  `PaymentId` int NOT NULL AUTO_INCREMENT,
  `OrderId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Utr` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Amount` decimal(18,2) NOT NULL,
  `PaidOn` datetime(6) NOT NULL,
  `ProofPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProofContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProofSizeBytes` bigint NOT NULL,
  `ProofSha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `VerifiedBy` int DEFAULT NULL,
  `VerifiedAt` datetime(6) DEFAULT NULL,
  `SubmittedAt` datetime(6) NOT NULL,
  `ActiveUtrKey` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `VerifiedOrderKey` int DEFAULT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`PaymentId`),
  UNIQUE KEY `IX_SubscriptionPayments_ActiveUtrKey` (`ActiveUtrKey`),
  UNIQUE KEY `IX_SubscriptionPayments_VerifiedOrderKey` (`VerifiedOrderKey`),
  KEY `IX_SubscriptionPayments_OrderId` (`OrderId`),
  KEY `IX_SubscriptionPayments_OrganizationId` (`OrganizationId`),
  KEY `IX_SubscriptionPayments_Status_SubmittedAt` (`Status`,`SubmittedAt`),
  KEY `IX_SubscriptionPayments_Utr` (`Utr`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(9, 'SubscriptionPlans', 'CREATE TABLE `SubscriptionPlans` (
  `PlanId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MonthlyPrice` decimal(18,2) NOT NULL,
  `AnnualPrice` decimal(18,2) NOT NULL,
  `DiscountPercent` decimal(5,2) NOT NULL,
  `TrialDays` int NOT NULL,
  `GraceDays` int NOT NULL,
  `MaxStudents` int DEFAULT NULL,
  `MaxMentors` int DEFAULT NULL,
  `MaxEmployees` int DEFAULT NULL,
  `MaxBranches` int DEFAULT NULL,
  `MaxCourses` int DEFAULT NULL,
  `MaxBatches` int DEFAULT NULL,
  `MaxStorageMb` int DEFAULT NULL,
  `FeaturesJson` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`PlanId`),
  UNIQUE KEY `IX_SubscriptionPlans_Code` (`Code`),
  KEY `IX_SubscriptionPlans_Status` (`Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(9, 'Organizations', 'SubscriptionPolicy', '`SubscriptionPolicy` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Enforced''');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'Id', '`Id` int NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'OwnerName', '`OwnerName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'BusinessName', '`BusinessName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'BusinessAddress', '`BusinessAddress` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'GstNumber', '`GstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'UpiId', '`UpiId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'QrCodePath', '`QrCodePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'BankName', '`BankName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'AccountHolderName', '`AccountHolderName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'AccountNumberProtected', '`AccountNumberProtected` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'AccountNumberLast4', '`AccountNumberLast4` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'Ifsc', '`Ifsc` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'ShowBankDetails', '`ShowBankDetails` tinyint(1) NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'Instructions', '`Instructions` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'Currency', '`Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'InvoicePrefix', '`InvoicePrefix` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'NextInvoiceSequence', '`NextInvoiceSequence` int NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'TaxEnabled', '`TaxEnabled` tinyint(1) NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'TaxLabel', '`TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'TaxPercent', '`TaxPercent` decimal(5,2) NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'UpdatedBy', '`UpdatedBy` int DEFAULT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'PlatformPaymentSettings', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(9, 'SubscriptionHistory', 'SubscriptionId', '`SubscriptionId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'Action', '`Action` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'FromStatus', '`FromStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'ToStatus', '`ToStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'FromPlanId', '`FromPlanId` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'ToPlanId', '`ToPlanId` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'PeriodStart', '`PeriodStart` datetime(6) DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'PeriodEnd', '`PeriodEnd` datetime(6) DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'OrderId', '`OrderId` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'ActorType', '`ActorType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'ActorId', '`ActorId` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'Notes', '`Notes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionHistory', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'InvoiceId', '`InvoiceId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(9, 'SubscriptionInvoices', 'InvoiceNumber', '`InvoiceNumber` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'OrderId', '`OrderId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'PaymentId', '`PaymentId` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'SellerName', '`SellerName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'SellerAddress', '`SellerAddress` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'SellerGstNumber', '`SellerGstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'BuyerName', '`BuyerName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'BuyerCode', '`BuyerCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'BuyerAddress', '`BuyerAddress` varchar(700) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'BuyerGstNumber', '`BuyerGstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'BuyerEmail', '`BuyerEmail` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'PlanName', '`PlanName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'BillingCycle', '`BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'PeriodStart', '`PeriodStart` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'PeriodEnd', '`PeriodEnd` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'BaseAmount', '`BaseAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'DiscountAmount', '`DiscountAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'TaxLabel', '`TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'TaxPercent', '`TaxPercent` decimal(5,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'TaxAmount', '`TaxAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'TotalAmount', '`TotalAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'Currency', '`Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'PaymentReference', '`PaymentReference` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'IssuedAt', '`IssuedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionInvoices', 'EmailedAt', '`EmailedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionNotifications', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(9, 'SubscriptionNotifications', 'SubscriptionId', '`SubscriptionId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionNotifications', 'Kind', '`Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionNotifications', 'PeriodEnd', '`PeriodEnd` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionNotifications', 'Channel', '`Channel` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionNotifications', 'SentAt', '`SentAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'OrderId', '`OrderId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(9, 'SubscriptionOrders', 'OrderNumber', '`OrderNumber` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'SubscriptionId', '`SubscriptionId` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'PlanId', '`PlanId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'Kind', '`Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'BillingCycle', '`BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'PeriodMonths', '`PeriodMonths` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'PlanCode', '`PlanCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'PlanName', '`PlanName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'BaseAmount', '`BaseAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'DiscountAmount', '`DiscountAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'TaxLabel', '`TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'TaxPercent', '`TaxPercent` decimal(5,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'TaxAmount', '`TaxAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'TotalAmount', '`TotalAmount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'Currency', '`Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'CreditDays', '`CreditDays` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'Status', '`Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'ExpiresAt', '`ExpiresAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'AccessKeyHash', '`AccessKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'IdempotencyKeyHash', '`IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'CreatedBySuperAdminId', '`CreatedBySuperAdminId` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionOrders', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'PaymentId', '`PaymentId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(9, 'SubscriptionPayments', 'OrderId', '`OrderId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'Utr', '`Utr` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'Amount', '`Amount` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'PaidOn', '`PaidOn` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'ProofPath', '`ProofPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'ProofContentType', '`ProofContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'ProofSizeBytes', '`ProofSizeBytes` bigint NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'ProofSha256', '`ProofSha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'Status', '`Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'RejectionReason', '`RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'VerifiedBy', '`VerifiedBy` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'VerifiedAt', '`VerifiedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'SubmittedAt', '`SubmittedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'ActiveUtrKey', '`ActiveUtrKey` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'VerifiedOrderKey', '`VerifiedOrderKey` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPayments', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'PlanId', '`PlanId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(9, 'SubscriptionPlans', 'Code', '`Code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'Name', '`Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'Description', '`Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'Currency', '`Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MonthlyPrice', '`MonthlyPrice` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'AnnualPrice', '`AnnualPrice` decimal(18,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'DiscountPercent', '`DiscountPercent` decimal(5,2) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'TrialDays', '`TrialDays` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'GraceDays', '`GraceDays` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MaxStudents', '`MaxStudents` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MaxMentors', '`MaxMentors` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MaxEmployees', '`MaxEmployees` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MaxBranches', '`MaxBranches` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MaxCourses', '`MaxCourses` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MaxBatches', '`MaxBatches` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'MaxStorageMb', '`MaxStorageMb` int DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'FeaturesJson', '`FeaturesJson` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'SortOrder', '`SortOrder` int NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(9, 'SubscriptionPlans', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(9, 'Subscriptions', 'BillingCycle', '`BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Monthly''');
CALL kx_add_column(9, 'Subscriptions', 'CancelReason', '`CancelReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(9, 'Subscriptions', 'CancelledAt', '`CancelledAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(9, 'Subscriptions', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''''');
CALL kx_add_column(9, 'Subscriptions', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL DEFAULT ''0001-01-01 00:00:00.000000''');
CALL kx_add_column(9, 'Subscriptions', 'Currency', '`Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''INR''');
CALL kx_add_column(9, 'Subscriptions', 'GraceEndsAt', '`GraceEndsAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(9, 'Subscriptions', 'PlanId', '`PlanId` int DEFAULT NULL');
CALL kx_add_column(9, 'Subscriptions', 'ScheduledChangeAt', '`ScheduledChangeAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(9, 'Subscriptions', 'ScheduledPlanId', '`ScheduledPlanId` int DEFAULT NULL');
CALL kx_add_column(9, 'Subscriptions', 'Status', '`Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Active''');
CALL kx_add_column(9, 'Subscriptions', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL DEFAULT ''0001-01-01 00:00:00.000000''');
CALL kx_add_index(9, 'SubscriptionHistory', 'IX_SubscriptionHistory_OrganizationId_CreatedAt', 0, 'OrganizationId,CreatedAt', 'KEY `IX_SubscriptionHistory_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`)');
CALL kx_add_index(9, 'SubscriptionHistory', 'IX_SubscriptionHistory_SubscriptionId_CreatedAt', 0, 'SubscriptionId,CreatedAt', 'KEY `IX_SubscriptionHistory_SubscriptionId_CreatedAt` (`SubscriptionId`,`CreatedAt`)');
CALL kx_add_index(9, 'SubscriptionInvoices', 'IX_SubscriptionInvoices_InvoiceNumber', 1, 'InvoiceNumber', 'UNIQUE KEY `IX_SubscriptionInvoices_InvoiceNumber` (`InvoiceNumber`)');
CALL kx_add_index(9, 'SubscriptionInvoices', 'IX_SubscriptionInvoices_OrderId', 1, 'OrderId', 'UNIQUE KEY `IX_SubscriptionInvoices_OrderId` (`OrderId`)');
CALL kx_add_index(9, 'SubscriptionInvoices', 'IX_SubscriptionInvoices_IssuedAt', 0, 'IssuedAt', 'KEY `IX_SubscriptionInvoices_IssuedAt` (`IssuedAt`)');
CALL kx_add_index(9, 'SubscriptionInvoices', 'IX_SubscriptionInvoices_OrganizationId_IssuedAt', 0, 'OrganizationId,IssuedAt', 'KEY `IX_SubscriptionInvoices_OrganizationId_IssuedAt` (`OrganizationId`,`IssuedAt`)');
CALL kx_add_index(9, 'SubscriptionInvoices', 'IX_SubscriptionInvoices_PaymentId', 0, 'PaymentId', 'KEY `IX_SubscriptionInvoices_PaymentId` (`PaymentId`)');
CALL kx_add_index(9, 'SubscriptionNotifications', 'IX_SubscriptionNotifications_SubscriptionId_Kind_PeriodEnd_Chan~', 1, 'SubscriptionId,Kind,PeriodEnd,Channel', 'UNIQUE KEY `IX_SubscriptionNotifications_SubscriptionId_Kind_PeriodEnd_Chan~` (`SubscriptionId`,`Kind`,`PeriodEnd`,`Channel`)');
CALL kx_add_index(9, 'SubscriptionOrders', 'IX_SubscriptionOrders_OrderNumber', 1, 'OrderNumber', 'UNIQUE KEY `IX_SubscriptionOrders_OrderNumber` (`OrderNumber`)');
CALL kx_add_index(9, 'SubscriptionOrders', 'IX_SubscriptionOrders_OrganizationId_IdempotencyKeyHash', 1, 'OrganizationId,IdempotencyKeyHash', 'UNIQUE KEY `IX_SubscriptionOrders_OrganizationId_IdempotencyKeyHash` (`OrganizationId`,`IdempotencyKeyHash`)');
CALL kx_add_index(9, 'SubscriptionOrders', 'IX_SubscriptionOrders_AccessKeyHash', 0, 'AccessKeyHash', 'KEY `IX_SubscriptionOrders_AccessKeyHash` (`AccessKeyHash`)');
CALL kx_add_index(9, 'SubscriptionOrders', 'IX_SubscriptionOrders_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_SubscriptionOrders_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_index(9, 'SubscriptionOrders', 'IX_SubscriptionOrders_PlanId', 0, 'PlanId', 'KEY `IX_SubscriptionOrders_PlanId` (`PlanId`)');
CALL kx_add_index(9, 'SubscriptionOrders', 'IX_SubscriptionOrders_SubscriptionId', 0, 'SubscriptionId', 'KEY `IX_SubscriptionOrders_SubscriptionId` (`SubscriptionId`)');
CALL kx_add_index(9, 'SubscriptionPayments', 'IX_SubscriptionPayments_ActiveUtrKey', 1, 'ActiveUtrKey', 'UNIQUE KEY `IX_SubscriptionPayments_ActiveUtrKey` (`ActiveUtrKey`)');
CALL kx_add_index(9, 'SubscriptionPayments', 'IX_SubscriptionPayments_VerifiedOrderKey', 1, 'VerifiedOrderKey', 'UNIQUE KEY `IX_SubscriptionPayments_VerifiedOrderKey` (`VerifiedOrderKey`)');
CALL kx_add_index(9, 'SubscriptionPayments', 'IX_SubscriptionPayments_OrderId', 0, 'OrderId', 'KEY `IX_SubscriptionPayments_OrderId` (`OrderId`)');
CALL kx_add_index(9, 'SubscriptionPayments', 'IX_SubscriptionPayments_OrganizationId', 0, 'OrganizationId', 'KEY `IX_SubscriptionPayments_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(9, 'SubscriptionPayments', 'IX_SubscriptionPayments_Status_SubmittedAt', 0, 'Status,SubmittedAt', 'KEY `IX_SubscriptionPayments_Status_SubmittedAt` (`Status`,`SubmittedAt`)');
CALL kx_add_index(9, 'SubscriptionPayments', 'IX_SubscriptionPayments_Utr', 0, 'Utr', 'KEY `IX_SubscriptionPayments_Utr` (`Utr`)');
CALL kx_add_index(9, 'SubscriptionPlans', 'IX_SubscriptionPlans_Code', 1, 'Code', 'UNIQUE KEY `IX_SubscriptionPlans_Code` (`Code`)');
CALL kx_add_index(9, 'SubscriptionPlans', 'IX_SubscriptionPlans_Status', 0, 'Status', 'KEY `IX_SubscriptionPlans_Status` (`Status`)');
CALL kx_add_index(9, 'Subscriptions', 'IX_Subscriptions_ExpiryDate', 0, 'ExpiryDate', 'KEY `IX_Subscriptions_ExpiryDate` (`ExpiryDate`)');
CALL kx_add_index(9, 'Subscriptions', 'IX_Subscriptions_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_Subscriptions_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_index(9, 'Subscriptions', 'IX_Subscriptions_PlanId', 0, 'PlanId', 'KEY `IX_Subscriptions_PlanId` (`PlanId`)');
CALL kx_add_index(9, 'Subscriptions', 'IX_Subscriptions_ScheduledPlanId', 0, 'ScheduledPlanId', 'KEY `IX_Subscriptions_ScheduledPlanId` (`ScheduledPlanId`)');
CALL kx_add_fk(9, 'SubscriptionHistory', 'FK_SubscriptionHistory_Subscriptions_SubscriptionId', 'SubscriptionId', 'Subscriptions', 'SubscriptionId', 'CONSTRAINT `FK_SubscriptionHistory_Subscriptions_SubscriptionId` FOREIGN KEY (`SubscriptionId`) REFERENCES `Subscriptions` (`SubscriptionId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionInvoices', 'FK_SubscriptionInvoices_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_SubscriptionInvoices_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionInvoices', 'FK_SubscriptionInvoices_SubscriptionOrders_OrderId', 'OrderId', 'SubscriptionOrders', 'OrderId', 'CONSTRAINT `FK_SubscriptionInvoices_SubscriptionOrders_OrderId` FOREIGN KEY (`OrderId`) REFERENCES `SubscriptionOrders` (`OrderId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionInvoices', 'FK_SubscriptionInvoices_SubscriptionPayments_PaymentId', 'PaymentId', 'SubscriptionPayments', 'PaymentId', 'CONSTRAINT `FK_SubscriptionInvoices_SubscriptionPayments_PaymentId` FOREIGN KEY (`PaymentId`) REFERENCES `SubscriptionPayments` (`PaymentId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionNotifications', 'FK_SubscriptionNotifications_Subscriptions_SubscriptionId', 'SubscriptionId', 'Subscriptions', 'SubscriptionId', 'CONSTRAINT `FK_SubscriptionNotifications_Subscriptions_SubscriptionId` FOREIGN KEY (`SubscriptionId`) REFERENCES `Subscriptions` (`SubscriptionId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionOrders', 'FK_SubscriptionOrders_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_SubscriptionOrders_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionOrders', 'FK_SubscriptionOrders_SubscriptionPlans_PlanId', 'PlanId', 'SubscriptionPlans', 'PlanId', 'CONSTRAINT `FK_SubscriptionOrders_SubscriptionPlans_PlanId` FOREIGN KEY (`PlanId`) REFERENCES `SubscriptionPlans` (`PlanId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionOrders', 'FK_SubscriptionOrders_Subscriptions_SubscriptionId', 'SubscriptionId', 'Subscriptions', 'SubscriptionId', 'CONSTRAINT `FK_SubscriptionOrders_Subscriptions_SubscriptionId` FOREIGN KEY (`SubscriptionId`) REFERENCES `Subscriptions` (`SubscriptionId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionPayments', 'FK_SubscriptionPayments_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_SubscriptionPayments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'SubscriptionPayments', 'FK_SubscriptionPayments_SubscriptionOrders_OrderId', 'OrderId', 'SubscriptionOrders', 'OrderId', 'CONSTRAINT `FK_SubscriptionPayments_SubscriptionOrders_OrderId` FOREIGN KEY (`OrderId`) REFERENCES `SubscriptionOrders` (`OrderId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'Subscriptions', 'FK_Subscriptions_SubscriptionPlans_PlanId', 'PlanId', 'SubscriptionPlans', 'PlanId', 'CONSTRAINT `FK_Subscriptions_SubscriptionPlans_PlanId` FOREIGN KEY (`PlanId`) REFERENCES `SubscriptionPlans` (`PlanId`) ON DELETE RESTRICT');
CALL kx_add_fk(9, 'Subscriptions', 'FK_Subscriptions_SubscriptionPlans_ScheduledPlanId', 'ScheduledPlanId', 'SubscriptionPlans', 'PlanId', 'CONSTRAINT `FK_Subscriptions_SubscriptionPlans_ScheduledPlanId` FOREIGN KEY (`ScheduledPlanId`) REFERENCES `SubscriptionPlans` (`PlanId`) ON DELETE RESTRICT');
CALL kx_begin(9, '20261125015207_AddPlatformSubscriptionBilling');
CALL kx_data(9, 'UPDATE `Organizations` SET `SubscriptionPolicy` = ''Legacy''');
CALL kx_record(9, '20261125015207_AddPlatformSubscriptionBilling');

-- ---------------------------------------------------------------------------
-- [11/43] 20261125181714_AddFeatureAccessAndPlatformRoles
-- ---------------------------------------------------------------------------
CALL kx_create_table(10, 'FeatureChangeHistory', 'CREATE TABLE `FeatureChangeHistory` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `ChangeType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FeatureId` int DEFAULT NULL,
  `FeatureCode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PlanId` int DEFAULT NULL,
  `OrganizationId` int DEFAULT NULL,
  `PreviousValue` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `NewValue` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ChangedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_FeatureChangeHistory_CreatedAt` (`CreatedAt`),
  KEY `IX_FeatureChangeHistory_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_FeatureChangeHistory_PlanId_CreatedAt` (`PlanId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'OrganizationFeatureOverrides', 'CREATE TABLE `OrganizationFeatureOverrides` (
  `OverrideId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `FeatureId` int NOT NULL,
  `Mode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpiresAt` datetime(6) DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`OverrideId`),
  UNIQUE KEY `IX_OrganizationFeatureOverrides_OrganizationId_FeatureId` (`OrganizationId`,`FeatureId`),
  KEY `IX_OrganizationFeatureOverrides_FeatureId` (`FeatureId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'OrganizationUsageLimits', 'CREATE TABLE `OrganizationUsageLimits` (
  `OrganizationId` int NOT NULL,
  `MaxStudents` int DEFAULT NULL,
  `MaxMentors` int DEFAULT NULL,
  `MaxEmployees` int DEFAULT NULL,
  `MaxBranches` int DEFAULT NULL,
  `MaxCourses` int DEFAULT NULL,
  `MaxBatches` int DEFAULT NULL,
  `MaxStorageMb` int DEFAULT NULL,
  `MaxConcurrentClasses` int DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'PlanFeatures', 'CREATE TABLE `PlanFeatures` (
  `PlanFeatureId` int NOT NULL AUTO_INCREMENT,
  `PlanId` int NOT NULL,
  `FeatureId` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`PlanFeatureId`),
  UNIQUE KEY `IX_PlanFeatures_PlanId_FeatureId` (`PlanId`,`FeatureId`),
  KEY `IX_PlanFeatures_FeatureId` (`FeatureId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'PlatformFeatures', 'CREATE TABLE `PlatformFeatures` (
  `FeatureId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsCore` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`FeatureId`),
  UNIQUE KEY `IX_PlatformFeatures_Code` (`Code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'PlatformPermissions', 'CREATE TABLE `PlatformPermissions` (
  `PermissionId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Module` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Action` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`PermissionId`),
  UNIQUE KEY `IX_PlatformPermissions_Code` (`Code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'PlatformRolePermissions', 'CREATE TABLE `PlatformRolePermissions` (
  `RoleId` int NOT NULL,
  `PermissionId` int NOT NULL,
  PRIMARY KEY (`RoleId`,`PermissionId`),
  KEY `IX_PlatformRolePermissions_PermissionId` (`PermissionId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'PlatformRoles', 'CREATE TABLE `PlatformRoles` (
  `RoleId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsSystem` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`RoleId`),
  UNIQUE KEY `IX_PlatformRoles_Code` (`Code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(10, 'PlatformUserRoles', 'CREATE TABLE `PlatformUserRoles` (
  `SuperAdminId` int NOT NULL,
  `RoleId` int NOT NULL,
  `AssignedAt` datetime(6) NOT NULL,
  `AssignedBy` int DEFAULT NULL,
  PRIMARY KEY (`SuperAdminId`,`RoleId`),
  KEY `IX_PlatformUserRoles_RoleId` (`RoleId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(10, 'FeatureChangeHistory', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(10, 'FeatureChangeHistory', 'ChangeType', '`ChangeType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'FeatureId', '`FeatureId` int DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'FeatureCode', '`FeatureCode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'PlanId', '`PlanId` int DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'PreviousValue', '`PreviousValue` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'NewValue', '`NewValue` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'ChangedBy', '`ChangedBy` int DEFAULT NULL');
CALL kx_add_column(10, 'FeatureChangeHistory', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'OverrideId', '`OverrideId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'FeatureId', '`FeatureId` int NOT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'Mode', '`Mode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'ExpiresAt', '`ExpiresAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'CreatedBy', '`CreatedBy` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'OrganizationFeatureOverrides', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxStudents', '`MaxStudents` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxMentors', '`MaxMentors` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxEmployees', '`MaxEmployees` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxBranches', '`MaxBranches` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxCourses', '`MaxCourses` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxBatches', '`MaxBatches` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxStorageMb', '`MaxStorageMb` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'MaxConcurrentClasses', '`MaxConcurrentClasses` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'UpdatedBy', '`UpdatedBy` int DEFAULT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'OrganizationUsageLimits', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlanFeatures', 'PlanFeatureId', '`PlanFeatureId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(10, 'PlanFeatures', 'PlanId', '`PlanId` int NOT NULL');
CALL kx_add_column(10, 'PlanFeatures', 'FeatureId', '`FeatureId` int NOT NULL');
CALL kx_add_column(10, 'PlanFeatures', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'FeatureId', '`FeatureId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(10, 'PlatformFeatures', 'Code', '`Code` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'Name', '`Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'Category', '`Category` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'Description', '`Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'IsCore', '`IsCore` tinyint(1) NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'SortOrder', '`SortOrder` int NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'PlatformFeatures', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'PlatformPermissions', 'PermissionId', '`PermissionId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(10, 'PlatformPermissions', 'Code', '`Code` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformPermissions', 'Module', '`Module` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformPermissions', 'Action', '`Action` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformPermissions', 'Description', '`Description` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'PlatformRolePermissions', 'RoleId', '`RoleId` int NOT NULL');
CALL kx_add_column(10, 'PlatformRolePermissions', 'PermissionId', '`PermissionId` int NOT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'RoleId', '`RoleId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(10, 'PlatformRoles', 'Code', '`Code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'Name', '`Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'Description', '`Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'IsSystem', '`IsSystem` tinyint(1) NOT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'PlatformRoles', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(10, 'PlatformUserRoles', 'SuperAdminId', '`SuperAdminId` int NOT NULL');
CALL kx_add_column(10, 'PlatformUserRoles', 'RoleId', '`RoleId` int NOT NULL');
CALL kx_add_column(10, 'PlatformUserRoles', 'AssignedAt', '`AssignedAt` datetime(6) NOT NULL');
CALL kx_add_column(10, 'PlatformUserRoles', 'AssignedBy', '`AssignedBy` int DEFAULT NULL');
CALL kx_add_column(10, 'Subscriptions', 'EntitledFeaturesJson', '`EntitledFeaturesJson` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(10, 'SuperAdmins', 'CreatedAt', '`CreatedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(10, 'SuperAdmins', 'FullName', '`FullName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(10, 'FeatureChangeHistory', 'IX_FeatureChangeHistory_CreatedAt', 0, 'CreatedAt', 'KEY `IX_FeatureChangeHistory_CreatedAt` (`CreatedAt`)');
CALL kx_add_index(10, 'FeatureChangeHistory', 'IX_FeatureChangeHistory_OrganizationId_CreatedAt', 0, 'OrganizationId,CreatedAt', 'KEY `IX_FeatureChangeHistory_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`)');
CALL kx_add_index(10, 'FeatureChangeHistory', 'IX_FeatureChangeHistory_PlanId_CreatedAt', 0, 'PlanId,CreatedAt', 'KEY `IX_FeatureChangeHistory_PlanId_CreatedAt` (`PlanId`,`CreatedAt`)');
CALL kx_add_index(10, 'OrganizationFeatureOverrides', 'IX_OrganizationFeatureOverrides_OrganizationId_FeatureId', 1, 'OrganizationId,FeatureId', 'UNIQUE KEY `IX_OrganizationFeatureOverrides_OrganizationId_FeatureId` (`OrganizationId`,`FeatureId`)');
CALL kx_add_index(10, 'OrganizationFeatureOverrides', 'IX_OrganizationFeatureOverrides_FeatureId', 0, 'FeatureId', 'KEY `IX_OrganizationFeatureOverrides_FeatureId` (`FeatureId`)');
CALL kx_add_index(10, 'PlanFeatures', 'IX_PlanFeatures_PlanId_FeatureId', 1, 'PlanId,FeatureId', 'UNIQUE KEY `IX_PlanFeatures_PlanId_FeatureId` (`PlanId`,`FeatureId`)');
CALL kx_add_index(10, 'PlanFeatures', 'IX_PlanFeatures_FeatureId', 0, 'FeatureId', 'KEY `IX_PlanFeatures_FeatureId` (`FeatureId`)');
CALL kx_add_index(10, 'PlatformFeatures', 'IX_PlatformFeatures_Code', 1, 'Code', 'UNIQUE KEY `IX_PlatformFeatures_Code` (`Code`)');
CALL kx_add_index(10, 'PlatformPermissions', 'IX_PlatformPermissions_Code', 1, 'Code', 'UNIQUE KEY `IX_PlatformPermissions_Code` (`Code`)');
CALL kx_add_index(10, 'PlatformRolePermissions', 'IX_PlatformRolePermissions_PermissionId', 0, 'PermissionId', 'KEY `IX_PlatformRolePermissions_PermissionId` (`PermissionId`)');
CALL kx_add_index(10, 'PlatformRoles', 'IX_PlatformRoles_Code', 1, 'Code', 'UNIQUE KEY `IX_PlatformRoles_Code` (`Code`)');
CALL kx_add_index(10, 'PlatformUserRoles', 'IX_PlatformUserRoles_RoleId', 0, 'RoleId', 'KEY `IX_PlatformUserRoles_RoleId` (`RoleId`)');
CALL kx_add_fk(10, 'OrganizationFeatureOverrides', 'FK_OrganizationFeatureOverrides_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationFeatureOverrides_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(10, 'OrganizationFeatureOverrides', 'FK_OrganizationFeatureOverrides_PlatformFeatures_FeatureId', 'FeatureId', 'PlatformFeatures', 'FeatureId', 'CONSTRAINT `FK_OrganizationFeatureOverrides_PlatformFeatures_FeatureId` FOREIGN KEY (`FeatureId`) REFERENCES `PlatformFeatures` (`FeatureId`) ON DELETE RESTRICT');
CALL kx_add_fk(10, 'OrganizationUsageLimits', 'FK_OrganizationUsageLimits_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationUsageLimits_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(10, 'PlanFeatures', 'FK_PlanFeatures_PlatformFeatures_FeatureId', 'FeatureId', 'PlatformFeatures', 'FeatureId', 'CONSTRAINT `FK_PlanFeatures_PlatformFeatures_FeatureId` FOREIGN KEY (`FeatureId`) REFERENCES `PlatformFeatures` (`FeatureId`) ON DELETE RESTRICT');
CALL kx_add_fk(10, 'PlanFeatures', 'FK_PlanFeatures_SubscriptionPlans_PlanId', 'PlanId', 'SubscriptionPlans', 'PlanId', 'CONSTRAINT `FK_PlanFeatures_SubscriptionPlans_PlanId` FOREIGN KEY (`PlanId`) REFERENCES `SubscriptionPlans` (`PlanId`) ON DELETE CASCADE');
CALL kx_add_fk(10, 'PlatformRolePermissions', 'FK_PlatformRolePermissions_PlatformPermissions_PermissionId', 'PermissionId', 'PlatformPermissions', 'PermissionId', 'CONSTRAINT `FK_PlatformRolePermissions_PlatformPermissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `PlatformPermissions` (`PermissionId`) ON DELETE CASCADE');
CALL kx_add_fk(10, 'PlatformRolePermissions', 'FK_PlatformRolePermissions_PlatformRoles_RoleId', 'RoleId', 'PlatformRoles', 'RoleId', 'CONSTRAINT `FK_PlatformRolePermissions_PlatformRoles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `PlatformRoles` (`RoleId`) ON DELETE CASCADE');
CALL kx_add_fk(10, 'PlatformUserRoles', 'FK_PlatformUserRoles_PlatformRoles_RoleId', 'RoleId', 'PlatformRoles', 'RoleId', 'CONSTRAINT `FK_PlatformUserRoles_PlatformRoles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `PlatformRoles` (`RoleId`) ON DELETE RESTRICT');
CALL kx_add_fk(10, 'PlatformUserRoles', 'FK_PlatformUserRoles_SuperAdmins_SuperAdminId', 'SuperAdminId', 'SuperAdmins', 'SuperAdminId', 'CONSTRAINT `FK_PlatformUserRoles_SuperAdmins_SuperAdminId` FOREIGN KEY (`SuperAdminId`) REFERENCES `SuperAdmins` (`SuperAdminId`) ON DELETE CASCADE');
CALL kx_begin(10, '20261125181714_AddFeatureAccessAndPlatformRoles');
CALL kx_data(10, 'INSERT INTO `PlatformFeatures` (`Code`, `Name`, `Category`, `Description`, `IsCore`, `IsActive`, `SortOrder`, `CreatedAt`, `UpdatedAt`) VALUES
(''academic.student-portal'', ''Student Portal'', ''Academic'', NULL, 1, 1, 1, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.mentor-portal'', ''Mentor Portal'', ''Academic'', NULL, 0, 1, 2, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.courses'', ''Course Management'', ''Academic'', NULL, 0, 1, 3, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.batches'', ''Batch Management'', ''Academic'', NULL, 0, 1, 4, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.class-scheduling'', ''Class Scheduling'', ''Academic'', NULL, 0, 1, 5, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.live-classes'', ''Live Classes'', ''Academic'', NULL, 0, 1, 6, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.recordings'', ''Class Recordings'', ''Academic'', NULL, 0, 1, 7, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.course-materials'', ''Course Materials'', ''Academic'', NULL, 0, 1, 8, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.syllabus'', ''Syllabus Management'', ''Academic'', NULL, 0, 1, 9, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.student-attendance'', ''Student Attendance'', ''Academic'', NULL, 0, 1, 10, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.assessments'', ''Assessments'', ''Academic'', NULL, 0, 1, 11, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.quizzes'', ''Quizzes'', ''Academic'', NULL, 0, 1, 12, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.certificates'', ''Certificates'', ''Academic'', NULL, 0, 1, 13, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.student-progress'', ''Student Progress'', ''Academic'', NULL, 0, 1, 14, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''academic.mentor-chat'', ''Mentor Chat'', ''Academic'', NULL, 0, 1, 15, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.dashboard'', ''Organization Dashboard'', ''Administration'', NULL, 1, 1, 16, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.admissions'', ''Admissions'', ''Administration'', NULL, 0, 1, 17, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.enrollment-approvals'', ''Enrollment Approvals'', ''Administration'', NULL, 0, 1, 18, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.payment-verification'', ''Payment Verification'', ''Administration'', NULL, 0, 1, 19, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.fees-payments'', ''Fees and Payments'', ''Administration'', NULL, 0, 1, 20, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.invoices'', ''Invoices'', ''Administration'', NULL, 0, 1, 21, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.revenue-reports'', ''Revenue Reports'', ''Administration'', NULL, 0, 1, 22, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.branches'', ''Branch Management'', ''Administration'', NULL, 0, 1, 23, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.employees'', ''Employee Management'', ''Administration'', NULL, 0, 1, 24, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''admin.operations-portal'', ''Operations Portal'', ''Administration'', NULL, 0, 1, 25, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.dashboard'', ''HR Dashboard'', ''HR'', NULL, 0, 1, 26, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.onboarding'', ''Employee Onboarding'', ''HR'', NULL, 0, 1, 27, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.attendance'', ''Employee Attendance'', ''HR'', NULL, 0, 1, 28, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.leave'', ''Leave Management'', ''HR'', NULL, 0, 1, 29, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.holidays'', ''Holidays'', ''HR'', NULL, 0, 1, 30, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.payroll'', ''Payroll'', ''HR'', NULL, 0, 1, 31, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.payslips'', ''Payslips'', ''HR'', NULL, 0, 1, 32, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.recruitment'', ''Recruitment'', ''HR'', NULL, 0, 1, 33, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.appraisals'', ''Appraisals'', ''HR'', NULL, 0, 1, 34, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.assets'', ''Asset Management'', ''HR'', NULL, 0, 1, 35, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.exit'', ''Exit Management'', ''HR'', NULL, 0, 1, 36, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.tickets'', ''HR Tickets'', ''HR'', NULL, 0, 1, 37, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''hr.reports'', ''HR Reports'', ''HR'', NULL, 0, 1, 38, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''adv.ai-career-coach'', ''AI Career Coach'', ''Advanced'', NULL, 0, 1, 39, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''adv.chatbot'', ''Kini Assistant Chatbot'', ''Advanced'', NULL, 0, 1, 40, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''adv.analytics'', ''Advanced Analytics'', ''Advanced'', NULL, 0, 1, 41, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''adv.upi-gateway'', ''Online UPI Gateway'', ''Advanced'', NULL, 0, 1, 42, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''adv.advanced-reports'', ''Advanced Reports'', ''Advanced'', NULL, 0, 1, 43, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''adv.custom-branding'', ''Custom Branding'', ''Advanced'', NULL, 0, 1, 44, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''adv.data-export'', ''Data Export'', ''Advanced'', NULL, 0, 1, 45, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6))');
CALL kx_data(10, 'INSERT INTO `PlatformPermissions` (`Code`, `Module`, `Action`, `Description`) VALUES
(''organizations.view'', ''organizations'', ''view'', NULL),
(''organizations.create'', ''organizations'', ''create'', NULL),
(''organizations.edit'', ''organizations'', ''edit'', NULL),
(''organizations.approve'', ''organizations'', ''approve'', NULL),
(''organizations.reject'', ''organizations'', ''reject'', NULL),
(''organizations.suspend'', ''organizations'', ''suspend'', NULL),
(''organizations.activate'', ''organizations'', ''activate'', NULL),
(''organizations.archive'', ''organizations'', ''archive'', NULL),
(''organizations.export'', ''organizations'', ''export'', NULL),
(''subscriptions.view'', ''subscriptions'', ''view'', NULL),
(''subscriptions.manage'', ''subscriptions'', ''manage'', NULL),
(''plans.view'', ''plans'', ''view'', NULL),
(''plans.manage'', ''plans'', ''manage'', NULL),
(''payments.view'', ''payments'', ''view'', NULL),
(''payments.verify'', ''payments'', ''verify'', NULL),
(''payments.reject'', ''payments'', ''reject'', NULL),
(''invoices.view'', ''invoices'', ''view'', NULL),
(''invoices.export'', ''invoices'', ''export'', NULL),
(''invoices.email'', ''invoices'', ''email'', NULL),
(''revenue.view'', ''revenue'', ''view'', NULL),
(''revenue.export'', ''revenue'', ''export'', NULL),
(''features.view'', ''features'', ''view'', NULL),
(''features.manage'', ''features'', ''manage'', NULL),
(''roles.view'', ''roles'', ''view'', NULL),
(''roles.manage'', ''roles'', ''manage'', NULL),
(''platform-users.view'', ''platform-users'', ''view'', NULL),
(''platform-users.manage'', ''platform-users'', ''manage'', NULL),
(''audit.view'', ''audit'', ''view'', NULL),
(''audit.export'', ''audit'', ''export'', NULL),
(''settings.view'', ''settings'', ''view'', NULL),
(''settings.manage'', ''settings'', ''manage'', NULL),
(''dashboard.view'', ''dashboard'', ''view'', NULL)');
CALL kx_data(10, 'INSERT INTO `PlatformRoles` (`Code`, `Name`, `Description`, `IsSystem`, `IsActive`, `CreatedAt`, `UpdatedAt`, `ConcurrencyStamp`) VALUES
(''SUPER_ADMIN'', ''Super Admin'', ''Complete platform administration.'', 1, 1, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''PLATFORM_ADMIN'', ''Platform Admin'', ''Manages organizations, applications and subscriptions.'', 1, 1, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''PLATFORM_FINANCE'', ''Platform Finance'', ''Verifies subscription payments; invoices and revenue.'', 1, 1, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''PLATFORM_SUPPORT'', ''Platform Support'', ''Read-only organization and subscription summaries for support.'', 1, 1, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''PLATFORM_AUDITOR'', ''Platform Auditor'', ''Reads audit logs and financial records; changes nothing.'', 1, 1, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', ''''))');
CALL kx_data(10, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''organizations.view'', ''organizations.create'', ''organizations.edit'', ''organizations.approve'', ''organizations.reject'', ''organizations.suspend'', ''organizations.activate'', ''organizations.archive'', ''organizations.export'', ''subscriptions.view'', ''subscriptions.manage'', ''plans.view'', ''plans.manage'', ''payments.view'', ''payments.verify'', ''payments.reject'', ''invoices.view'', ''invoices.export'', ''invoices.email'', ''revenue.view'', ''revenue.export'', ''features.view'', ''features.manage'', ''roles.view'', ''roles.manage'', ''platform-users.view'', ''platform-users.manage'', ''audit.view'', ''audit.export'', ''settings.view'', ''settings.manage'', ''dashboard.view'') WHERE r.`Code` = ''SUPER_ADMIN''');
CALL kx_data(10, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''organizations.view'', ''organizations.create'', ''organizations.edit'', ''organizations.approve'', ''organizations.reject'', ''organizations.suspend'', ''organizations.activate'', ''organizations.export'', ''subscriptions.view'', ''subscriptions.manage'', ''plans.view'', ''dashboard.view'') WHERE r.`Code` = ''PLATFORM_ADMIN''');
CALL kx_data(10, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''payments.view'', ''payments.verify'', ''payments.reject'', ''invoices.view'', ''invoices.export'', ''invoices.email'', ''revenue.view'', ''revenue.export'', ''subscriptions.view'', ''dashboard.view'') WHERE r.`Code` = ''PLATFORM_FINANCE''');
CALL kx_data(10, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''organizations.view'', ''subscriptions.view'', ''dashboard.view'') WHERE r.`Code` = ''PLATFORM_SUPPORT''');
CALL kx_data(10, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''audit.view'', ''audit.export'', ''organizations.view'', ''subscriptions.view'', ''payments.view'', ''invoices.view'', ''revenue.view'', ''dashboard.view'') WHERE r.`Code` = ''PLATFORM_AUDITOR''');
CALL kx_data(10, 'INSERT INTO `PlatformUserRoles` (`SuperAdminId`, `RoleId`, `AssignedAt`, `AssignedBy`) SELECT s.`SuperAdminId`, r.`RoleId`, UTC_TIMESTAMP(6), NULL FROM `SuperAdmins` s JOIN `PlatformRoles` r ON r.`Code` = ''SUPER_ADMIN''');
CALL kx_data(10, 'INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN (''academic.student-portal'', ''academic.mentor-portal'', ''academic.courses'', ''academic.batches'', ''academic.class-scheduling'', ''academic.live-classes'', ''academic.recordings'', ''academic.course-materials'', ''academic.syllabus'', ''academic.student-attendance'', ''academic.assessments'', ''academic.quizzes'', ''academic.certificates'', ''academic.student-progress'', ''academic.mentor-chat'', ''admin.dashboard'', ''admin.admissions'', ''admin.enrollment-approvals'', ''admin.payment-verification'', ''admin.fees-payments'', ''admin.invoices'') WHERE pl.`Code` = ''BASIC''');
CALL kx_data(10, 'INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN (''academic.student-portal'', ''academic.mentor-portal'', ''academic.courses'', ''academic.batches'', ''academic.class-scheduling'', ''academic.live-classes'', ''academic.recordings'', ''academic.course-materials'', ''academic.syllabus'', ''academic.student-attendance'', ''academic.assessments'', ''academic.quizzes'', ''academic.certificates'', ''academic.student-progress'', ''academic.mentor-chat'', ''admin.dashboard'', ''admin.admissions'', ''admin.enrollment-approvals'', ''admin.payment-verification'', ''admin.fees-payments'', ''admin.invoices'', ''admin.revenue-reports'', ''admin.branches'', ''admin.employees'', ''admin.operations-portal'', ''hr.dashboard'', ''hr.onboarding'', ''hr.attendance'', ''hr.leave'', ''hr.holidays'', ''hr.payroll'', ''hr.payslips'', ''hr.recruitment'', ''hr.appraisals'', ''hr.assets'', ''hr.exit'', ''hr.tickets'', ''hr.reports'', ''adv.advanced-reports'', ''adv.data-export'', ''adv.upi-gateway'') WHERE pl.`Code` = ''PROFESSIONAL''');
CALL kx_data(10, 'INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN (''academic.student-portal'', ''academic.mentor-portal'', ''academic.courses'', ''academic.batches'', ''academic.class-scheduling'', ''academic.live-classes'', ''academic.recordings'', ''academic.course-materials'', ''academic.syllabus'', ''academic.student-attendance'', ''academic.assessments'', ''academic.quizzes'', ''academic.certificates'', ''academic.student-progress'', ''academic.mentor-chat'', ''admin.dashboard'', ''admin.admissions'', ''admin.enrollment-approvals'', ''admin.payment-verification'', ''admin.fees-payments'', ''admin.invoices'', ''admin.revenue-reports'', ''admin.branches'', ''admin.employees'', ''admin.operations-portal'', ''hr.dashboard'', ''hr.onboarding'', ''hr.attendance'', ''hr.leave'', ''hr.holidays'', ''hr.payroll'', ''hr.payslips'', ''hr.recruitment'', ''hr.appraisals'', ''hr.assets'', ''hr.exit'', ''hr.tickets'', ''hr.reports'', ''adv.ai-career-coach'', ''adv.chatbot'', ''adv.analytics'', ''adv.upi-gateway'', ''adv.advanced-reports'', ''adv.custom-branding'', ''adv.data-export'') WHERE pl.`Code` = ''ENTERPRISE''');
CALL kx_record(10, '20261125181714_AddFeatureAccessAndPlatformRoles');

-- ---------------------------------------------------------------------------
-- [12/43] 20261126013534_AddPlatformOperations
-- ---------------------------------------------------------------------------
CALL kx_create_table(11, 'PlatformAnnouncementReads', 'CREATE TABLE `PlatformAnnouncementReads` (
  `AnnouncementId` int NOT NULL,
  `ReaderType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ReaderId` int NOT NULL,
  `ReadAt` datetime(6) NOT NULL,
  PRIMARY KEY (`AnnouncementId`,`ReaderType`,`ReaderId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformAnnouncementTargets', 'CREATE TABLE `PlatformAnnouncementTargets` (
  `AnnouncementId` int NOT NULL,
  `TargetType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TargetId` int NOT NULL,
  PRIMARY KEY (`AnnouncementId`,`TargetType`,`TargetId`),
  KEY `IX_PlatformAnnouncementTargets_TargetType_TargetId` (`TargetType`,`TargetId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformAnnouncements', 'CREATE TABLE `PlatformAnnouncements` (
  `AnnouncementId` int NOT NULL AUTO_INCREMENT,
  `Title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Body` varchar(5000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Type` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Priority` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TargetScope` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AudienceJson` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PublishAt` datetime(6) DEFAULT NULL,
  `ExpiresAt` datetime(6) DEFAULT NULL,
  `PublishedAt` datetime(6) DEFAULT NULL,
  `NotifiedAt` datetime(6) DEFAULT NULL,
  `AttachmentPath` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AttachmentName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AttachmentType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedBy` int DEFAULT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`AnnouncementId`),
  KEY `IX_PlatformAnnouncements_ExpiresAt` (`ExpiresAt`),
  KEY `IX_PlatformAnnouncements_Status_PublishAt` (`Status`,`PublishAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformEmailOutbox', 'CREATE TABLE `PlatformEmailOutbox` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `ToEmail` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Subject` varchar(250) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `HtmlBody` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DedupKey` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Attempts` int NOT NULL,
  `NextAttemptAt` datetime(6) NOT NULL,
  `LastError` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `SentAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_PlatformEmailOutbox_DedupKey` (`DedupKey`),
  KEY `IX_PlatformEmailOutbox_Status_NextAttemptAt` (`Status`,`NextAttemptAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformNotificationPreferences', 'CREATE TABLE `PlatformNotificationPreferences` (
  `RecipientType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RecipientId` int NOT NULL,
  `NotificationType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `InApp` tinyint(1) NOT NULL,
  `Email` tinyint(1) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`RecipientType`,`RecipientId`,`NotificationType`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformSettings', 'CREATE TABLE `PlatformSettings` (
  `Key` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ValueJson` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformSupportAttachments', 'CREATE TABLE `PlatformSupportAttachments` (
  `AttachmentId` bigint NOT NULL AUTO_INCREMENT,
  `TicketId` int NOT NULL,
  `MessageId` bigint DEFAULT NULL,
  `IsInternal` tinyint(1) NOT NULL,
  `StoragePath` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OriginalFileName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ContentType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SizeBytes` bigint NOT NULL,
  `Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedByType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedById` int DEFAULT NULL,
  `ScanStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`AttachmentId`),
  KEY `IX_PlatformSupportAttachments_MessageId` (`MessageId`),
  KEY `IX_PlatformSupportAttachments_TicketId` (`TicketId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformSupportMessages', 'CREATE TABLE `PlatformSupportMessages` (
  `MessageId` bigint NOT NULL AUTO_INCREMENT,
  `TicketId` int NOT NULL,
  `AuthorType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AuthorId` int DEFAULT NULL,
  `AuthorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Body` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsInternal` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`MessageId`),
  KEY `IX_PlatformSupportMessages_TicketId_CreatedAt` (`TicketId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformSupportSlaPolicies', 'CREATE TABLE `PlatformSupportSlaPolicies` (
  `Priority` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FirstResponseMinutes` int NOT NULL,
  `ResolutionMinutes` int NOT NULL,
  `RoundTheClock` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `UpdatedBy` int DEFAULT NULL,
  PRIMARY KEY (`Priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformSupportTicketHistory', 'CREATE TABLE `PlatformSupportTicketHistory` (
  `HistoryId` bigint NOT NULL AUTO_INCREMENT,
  `TicketId` int NOT NULL,
  `Action` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromValue` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToValue` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ActorType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorId` int DEFAULT NULL,
  `ActorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Note` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`HistoryId`),
  KEY `IX_PlatformSupportTicketHistory_TicketId_CreatedAt` (`TicketId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(11, 'PlatformSupportTickets', 'CREATE TABLE `PlatformSupportTickets` (
  `TicketId` int NOT NULL AUTO_INCREMENT,
  `TicketNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OrganizationId` int NOT NULL,
  `CreatedByType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedById` int DEFAULT NULL,
  `CreatedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ContactEmail` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Subject` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RelatedModule` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Priority` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AssignedToSuperAdminId` int DEFAULT NULL,
  `FirstResponseDueAt` datetime(6) DEFAULT NULL,
  `FirstResponseAt` datetime(6) DEFAULT NULL,
  `ResolutionDueAt` datetime(6) DEFAULT NULL,
  `ResolvedAt` datetime(6) DEFAULT NULL,
  `ClosedAt` datetime(6) DEFAULT NULL,
  `SlaPausedAt` datetime(6) DEFAULT NULL,
  `SlaPausedSeconds` bigint NOT NULL,
  `ReopenCount` int NOT NULL,
  `LastActivityAt` datetime(6) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`TicketId`),
  UNIQUE KEY `IX_PlatformSupportTickets_TicketNumber` (`TicketNumber`),
  KEY `IX_PlatformSupportTickets_AssignedToSuperAdminId_Status` (`AssignedToSuperAdminId`,`Status`),
  KEY `IX_PlatformSupportTickets_CreatedAt` (`CreatedAt`),
  KEY `IX_PlatformSupportTickets_OrganizationId_Status` (`OrganizationId`,`Status`),
  KEY `IX_PlatformSupportTickets_Status_Priority` (`Status`,`Priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(11, 'Notifications', 'DedupKey', '`DedupKey` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'Notifications', 'Link', '`Link` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'Notifications', 'SuperAdminId', '`SuperAdminId` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncementReads', 'AnnouncementId', '`AnnouncementId` int NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncementReads', 'ReaderType', '`ReaderType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncementReads', 'ReaderId', '`ReaderId` int NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncementReads', 'ReadAt', '`ReadAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncementTargets', 'AnnouncementId', '`AnnouncementId` int NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncementTargets', 'TargetType', '`TargetType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncementTargets', 'TargetId', '`TargetId` int NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'AnnouncementId', '`AnnouncementId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(11, 'PlatformAnnouncements', 'Title', '`Title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'Body', '`Body` varchar(5000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'Type', '`Type` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'Priority', '`Priority` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'TargetScope', '`TargetScope` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'AudienceJson', '`AudienceJson` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'PublishAt', '`PublishAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'ExpiresAt', '`ExpiresAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'PublishedAt', '`PublishedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'NotifiedAt', '`NotifiedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'AttachmentPath', '`AttachmentPath` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'AttachmentName', '`AttachmentName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'AttachmentType', '`AttachmentType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'CreatedBy', '`CreatedBy` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'UpdatedBy', '`UpdatedBy` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformAnnouncements', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'ToEmail', '`ToEmail` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'Subject', '`Subject` varchar(250) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'HtmlBody', '`HtmlBody` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'DedupKey', '`DedupKey` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'Status', '`Status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'Attempts', '`Attempts` int NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'NextAttemptAt', '`NextAttemptAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'LastError', '`LastError` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformEmailOutbox', 'SentAt', '`SentAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformNotificationPreferences', 'RecipientType', '`RecipientType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformNotificationPreferences', 'RecipientId', '`RecipientId` int NOT NULL');
CALL kx_add_column(11, 'PlatformNotificationPreferences', 'NotificationType', '`NotificationType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformNotificationPreferences', 'InApp', '`InApp` tinyint(1) NOT NULL');
CALL kx_add_column(11, 'PlatformNotificationPreferences', 'Email', '`Email` tinyint(1) NOT NULL');
CALL kx_add_column(11, 'PlatformNotificationPreferences', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSettings', 'Key', '`Key` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSettings', 'ValueJson', '`ValueJson` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSettings', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSettings', 'UpdatedBy', '`UpdatedBy` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSettings', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'AttachmentId', '`AttachmentId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'TicketId', '`TicketId` int NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'MessageId', '`MessageId` bigint DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'IsInternal', '`IsInternal` tinyint(1) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'StoragePath', '`StoragePath` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'OriginalFileName', '`OriginalFileName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'ContentType', '`ContentType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'SizeBytes', '`SizeBytes` bigint NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'Sha256', '`Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'UploadedByType', '`UploadedByType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'UploadedById', '`UploadedById` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'ScanStatus', '`ScanStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportAttachments', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportMessages', 'MessageId', '`MessageId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(11, 'PlatformSupportMessages', 'TicketId', '`TicketId` int NOT NULL');
CALL kx_add_column(11, 'PlatformSupportMessages', 'AuthorType', '`AuthorType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportMessages', 'AuthorId', '`AuthorId` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportMessages', 'AuthorName', '`AuthorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportMessages', 'Body', '`Body` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportMessages', 'IsInternal', '`IsInternal` tinyint(1) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportMessages', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportSlaPolicies', 'Priority', '`Priority` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportSlaPolicies', 'FirstResponseMinutes', '`FirstResponseMinutes` int NOT NULL');
CALL kx_add_column(11, 'PlatformSupportSlaPolicies', 'ResolutionMinutes', '`ResolutionMinutes` int NOT NULL');
CALL kx_add_column(11, 'PlatformSupportSlaPolicies', 'RoundTheClock', '`RoundTheClock` tinyint(1) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportSlaPolicies', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportSlaPolicies', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportSlaPolicies', 'UpdatedBy', '`UpdatedBy` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'HistoryId', '`HistoryId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'TicketId', '`TicketId` int NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'Action', '`Action` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'FromValue', '`FromValue` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'ToValue', '`ToValue` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'ActorType', '`ActorType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'ActorId', '`ActorId` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'ActorName', '`ActorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'Note', '`Note` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTicketHistory', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'TicketId', '`TicketId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(11, 'PlatformSupportTickets', 'TicketNumber', '`TicketNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'CreatedByType', '`CreatedByType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'CreatedById', '`CreatedById` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'CreatedByName', '`CreatedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'ContactEmail', '`ContactEmail` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'Subject', '`Subject` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'Description', '`Description` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'Category', '`Category` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'RelatedModule', '`RelatedModule` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'Priority', '`Priority` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'Status', '`Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'AssignedToSuperAdminId', '`AssignedToSuperAdminId` int DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'FirstResponseDueAt', '`FirstResponseDueAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'FirstResponseAt', '`FirstResponseAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'ResolutionDueAt', '`ResolutionDueAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'ResolvedAt', '`ResolvedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'ClosedAt', '`ClosedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'SlaPausedAt', '`SlaPausedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'SlaPausedSeconds', '`SlaPausedSeconds` bigint NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'ReopenCount', '`ReopenCount` int NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'LastActivityAt', '`LastActivityAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(11, 'PlatformSupportTickets', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_index(11, 'Notifications', 'IX_Notifications_DedupKey', 1, 'DedupKey', 'UNIQUE KEY `IX_Notifications_DedupKey` (`DedupKey`)');
CALL kx_add_index(11, 'Notifications', 'IX_Notifications_SuperAdminId_IsRead', 0, 'SuperAdminId,IsRead', 'KEY `IX_Notifications_SuperAdminId_IsRead` (`SuperAdminId`,`IsRead`)');
CALL kx_add_index(11, 'PlatformAnnouncementTargets', 'IX_PlatformAnnouncementTargets_TargetType_TargetId', 0, 'TargetType,TargetId', 'KEY `IX_PlatformAnnouncementTargets_TargetType_TargetId` (`TargetType`,`TargetId`)');
CALL kx_add_index(11, 'PlatformAnnouncements', 'IX_PlatformAnnouncements_ExpiresAt', 0, 'ExpiresAt', 'KEY `IX_PlatformAnnouncements_ExpiresAt` (`ExpiresAt`)');
CALL kx_add_index(11, 'PlatformAnnouncements', 'IX_PlatformAnnouncements_Status_PublishAt', 0, 'Status,PublishAt', 'KEY `IX_PlatformAnnouncements_Status_PublishAt` (`Status`,`PublishAt`)');
CALL kx_add_index(11, 'PlatformEmailOutbox', 'IX_PlatformEmailOutbox_DedupKey', 1, 'DedupKey', 'UNIQUE KEY `IX_PlatformEmailOutbox_DedupKey` (`DedupKey`)');
CALL kx_add_index(11, 'PlatformEmailOutbox', 'IX_PlatformEmailOutbox_Status_NextAttemptAt', 0, 'Status,NextAttemptAt', 'KEY `IX_PlatformEmailOutbox_Status_NextAttemptAt` (`Status`,`NextAttemptAt`)');
CALL kx_add_index(11, 'PlatformSupportAttachments', 'IX_PlatformSupportAttachments_MessageId', 0, 'MessageId', 'KEY `IX_PlatformSupportAttachments_MessageId` (`MessageId`)');
CALL kx_add_index(11, 'PlatformSupportAttachments', 'IX_PlatformSupportAttachments_TicketId', 0, 'TicketId', 'KEY `IX_PlatformSupportAttachments_TicketId` (`TicketId`)');
CALL kx_add_index(11, 'PlatformSupportMessages', 'IX_PlatformSupportMessages_TicketId_CreatedAt', 0, 'TicketId,CreatedAt', 'KEY `IX_PlatformSupportMessages_TicketId_CreatedAt` (`TicketId`,`CreatedAt`)');
CALL kx_add_index(11, 'PlatformSupportTicketHistory', 'IX_PlatformSupportTicketHistory_TicketId_CreatedAt', 0, 'TicketId,CreatedAt', 'KEY `IX_PlatformSupportTicketHistory_TicketId_CreatedAt` (`TicketId`,`CreatedAt`)');
CALL kx_add_index(11, 'PlatformSupportTickets', 'IX_PlatformSupportTickets_TicketNumber', 1, 'TicketNumber', 'UNIQUE KEY `IX_PlatformSupportTickets_TicketNumber` (`TicketNumber`)');
CALL kx_add_index(11, 'PlatformSupportTickets', 'IX_PlatformSupportTickets_AssignedToSuperAdminId_Status', 0, 'AssignedToSuperAdminId,Status', 'KEY `IX_PlatformSupportTickets_AssignedToSuperAdminId_Status` (`AssignedToSuperAdminId`,`Status`)');
CALL kx_add_index(11, 'PlatformSupportTickets', 'IX_PlatformSupportTickets_CreatedAt', 0, 'CreatedAt', 'KEY `IX_PlatformSupportTickets_CreatedAt` (`CreatedAt`)');
CALL kx_add_index(11, 'PlatformSupportTickets', 'IX_PlatformSupportTickets_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_PlatformSupportTickets_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_index(11, 'PlatformSupportTickets', 'IX_PlatformSupportTickets_Status_Priority', 0, 'Status,Priority', 'KEY `IX_PlatformSupportTickets_Status_Priority` (`Status`,`Priority`)');
CALL kx_add_fk(11, 'Notifications', 'FK_Notifications_SuperAdmins_SuperAdminId', 'SuperAdminId', 'SuperAdmins', 'SuperAdminId', 'CONSTRAINT `FK_Notifications_SuperAdmins_SuperAdminId` FOREIGN KEY (`SuperAdminId`) REFERENCES `SuperAdmins` (`SuperAdminId`) ON DELETE CASCADE');
CALL kx_add_fk(11, 'PlatformAnnouncementReads', 'FK_PlatformAnnouncementReads_PlatformAnnouncements_Announcement~', 'AnnouncementId', 'PlatformAnnouncements', 'AnnouncementId', 'CONSTRAINT `FK_PlatformAnnouncementReads_PlatformAnnouncements_Announcement~` FOREIGN KEY (`AnnouncementId`) REFERENCES `PlatformAnnouncements` (`AnnouncementId`) ON DELETE CASCADE');
CALL kx_add_fk(11, 'PlatformAnnouncementTargets', 'FK_PlatformAnnouncementTargets_PlatformAnnouncements_Announceme~', 'AnnouncementId', 'PlatformAnnouncements', 'AnnouncementId', 'CONSTRAINT `FK_PlatformAnnouncementTargets_PlatformAnnouncements_Announceme~` FOREIGN KEY (`AnnouncementId`) REFERENCES `PlatformAnnouncements` (`AnnouncementId`) ON DELETE CASCADE');
CALL kx_add_fk(11, 'PlatformSupportAttachments', 'FK_PlatformSupportAttachments_PlatformSupportMessages_MessageId', 'MessageId', 'PlatformSupportMessages', 'MessageId', 'CONSTRAINT `FK_PlatformSupportAttachments_PlatformSupportMessages_MessageId` FOREIGN KEY (`MessageId`) REFERENCES `PlatformSupportMessages` (`MessageId`) ON DELETE RESTRICT');
CALL kx_add_fk(11, 'PlatformSupportAttachments', 'FK_PlatformSupportAttachments_PlatformSupportTickets_TicketId', 'TicketId', 'PlatformSupportTickets', 'TicketId', 'CONSTRAINT `FK_PlatformSupportAttachments_PlatformSupportTickets_TicketId` FOREIGN KEY (`TicketId`) REFERENCES `PlatformSupportTickets` (`TicketId`) ON DELETE RESTRICT');
CALL kx_add_fk(11, 'PlatformSupportMessages', 'FK_PlatformSupportMessages_PlatformSupportTickets_TicketId', 'TicketId', 'PlatformSupportTickets', 'TicketId', 'CONSTRAINT `FK_PlatformSupportMessages_PlatformSupportTickets_TicketId` FOREIGN KEY (`TicketId`) REFERENCES `PlatformSupportTickets` (`TicketId`) ON DELETE RESTRICT');
CALL kx_add_fk(11, 'PlatformSupportTicketHistory', 'FK_PlatformSupportTicketHistory_PlatformSupportTickets_TicketId', 'TicketId', 'PlatformSupportTickets', 'TicketId', 'CONSTRAINT `FK_PlatformSupportTicketHistory_PlatformSupportTickets_TicketId` FOREIGN KEY (`TicketId`) REFERENCES `PlatformSupportTickets` (`TicketId`) ON DELETE RESTRICT');
CALL kx_add_fk(11, 'PlatformSupportTickets', 'FK_PlatformSupportTickets_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_PlatformSupportTickets_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(11, 'PlatformSupportTickets', 'FK_PlatformSupportTickets_SuperAdmins_AssignedToSuperAdminId', 'AssignedToSuperAdminId', 'SuperAdmins', 'SuperAdminId', 'CONSTRAINT `FK_PlatformSupportTickets_SuperAdmins_AssignedToSuperAdminId` FOREIGN KEY (`AssignedToSuperAdminId`) REFERENCES `SuperAdmins` (`SuperAdminId`) ON DELETE RESTRICT');
CALL kx_begin(11, '20261126013534_AddPlatformOperations');
CALL kx_data(11, 'INSERT INTO `PlatformPermissions` (`Code`, `Module`, `Action`, `Description`) VALUES
(''support.view'', ''support'', ''view'', ''Read platform support tickets, including internal notes''),
(''support.reply'', ''support'', ''reply'', ''Reply and add internal notes on own or unassigned tickets''),
(''support.assign'', ''support'', ''assign'', ''Assign unassigned tickets (to self or others)''),
(''support.resolve'', ''support'', ''resolve'', ''Change status, resolve, close and reopen own or unassigned tickets''),
(''support.manage'', ''support'', ''manage'', ''Act on any ticket, reassign, change SLA policies''),
(''support.export'', ''support'', ''export'', ''Export support ticket reports''),
(''announcements.view'', ''announcements'', ''view'', ''View platform announcements''),
(''announcements.create'', ''announcements'', ''create'', ''Create announcement drafts''),
(''announcements.edit'', ''announcements'', ''edit'', ''Edit announcements''),
(''announcements.publish'', ''announcements'', ''publish'', ''Publish, schedule and unpublish announcements''),
(''announcements.archive'', ''announcements'', ''archive'', ''Archive announcements''),
(''reports.view'', ''reports'', ''view'', ''View platform reports and analytics''),
(''reports.export'', ''reports'', ''export'', ''Export platform reports''),
(''notifications.view'', ''notifications'', ''view'', ''Receive and read platform notifications''),
(''organizations.monitor'', ''organizations'', ''monitor'', ''View organization activity monitoring'')');
CALL kx_data(11, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''support.view'', ''support.reply'', ''support.assign'', ''support.resolve'', ''support.manage'', ''support.export'', ''announcements.view'', ''announcements.create'', ''announcements.edit'', ''announcements.publish'', ''announcements.archive'', ''reports.view'', ''reports.export'', ''notifications.view'', ''organizations.monitor'') WHERE r.`Code` = ''SUPER_ADMIN''');
CALL kx_data(11, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''support.view'', ''support.reply'', ''support.assign'', ''support.resolve'', ''support.manage'', ''support.export'', ''announcements.view'', ''announcements.create'', ''announcements.edit'', ''announcements.publish'', ''announcements.archive'', ''reports.view'', ''reports.export'', ''notifications.view'', ''organizations.monitor'') WHERE r.`Code` = ''PLATFORM_ADMIN''');
CALL kx_data(11, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''support.view'', ''support.reply'', ''support.assign'', ''support.resolve'', ''announcements.view'', ''reports.view'', ''notifications.view'') WHERE r.`Code` = ''PLATFORM_SUPPORT''');
CALL kx_data(11, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''reports.view'', ''reports.export'', ''notifications.view'') WHERE r.`Code` = ''PLATFORM_FINANCE''');
CALL kx_data(11, 'INSERT INTO `PlatformRolePermissions` (`RoleId`, `PermissionId`) SELECT r.`RoleId`, p.`PermissionId` FROM `PlatformRoles` r JOIN `PlatformPermissions` p ON p.`Code` IN (''support.view'', ''announcements.view'', ''reports.view'', ''notifications.view'', ''organizations.monitor'') WHERE r.`Code` = ''PLATFORM_AUDITOR''');
CALL kx_data(11, 'INSERT INTO `PlatformSupportSlaPolicies` (`Priority`, `FirstResponseMinutes`, `ResolutionMinutes`, `RoundTheClock`, `IsActive`, `UpdatedAt`) VALUES
(''Critical'', 60, 480, 1, 1, UTC_TIMESTAMP(6)),
(''High'', 240, 1440, 0, 1, UTC_TIMESTAMP(6)),
(''Medium'', 720, 4320, 0, 1, UTC_TIMESTAMP(6)),
(''Low'', 1440, 7200, 0, 1, UTC_TIMESTAMP(6))');
CALL kx_data(11, 'INSERT INTO `PlatformSettings` (`Key`, `ValueJson`, `UpdatedAt`, `ConcurrencyStamp`) VALUES
(''general'', ''{"platformName":"Kini EduHub","supportEmail":"","supportPhone":"","businessAddress":"","defaultCurrency":"INR","defaultTimeZone":"Asia/Kolkata","logoPath":null}'', UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''support'', ''{"categories":["Login and Authentication","Student Management","Mentor Management","Course Management","Batch Management","Live Classes","Attendance","Assessments","Student Payments","Subscription Payments","Invoice Issues","HR Management","Feature Access","Technical Issues","Bug Report","Feature Request","Other"],"defaultPriority":"Medium","maxAttachmentMb":5,"businessHours":{"timeZone":"Asia/Kolkata","days":[1,2,3,4,5,6],"start":"09:00","end":"18:00"},"escalation":{"warnBeforeDueMinutes":30,"notifyRoleOnOverdue":"PLATFORM_ADMIN"},"organizationReopenDays":14}'', UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''notifications'', ''{"inAppEnabled":true,"emailEnabled":true,"renewalReminderDays":[30,15,7,3,1],"supportEmailToAssignee":true,"supportEmailToOrganization":true}'', UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''branding'', ''{"logoPath":null,"primaryColor":"#0B2A5B","secondaryColor":"#F97316","footerText":""}'', UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', '''')),
(''maintenance'', ''{"noticeEnabled":false,"message":"","startsAt":null,"endsAt":null}'', UTC_TIMESTAMP(6), REPLACE(UUID(), ''-'', ''''))');
CALL kx_record(11, '20261126013534_AddPlatformOperations');

-- ---------------------------------------------------------------------------
-- [13/43] 20261126142703_AddSubscriptionPaymentSource
-- ---------------------------------------------------------------------------
CALL kx_add_column(12, 'SubscriptionPayments', 'GatewayPaymentId', '`GatewayPaymentId` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(12, 'SubscriptionPayments', 'Source', '`Source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Manual''');
CALL kx_begin(12, '20261126142703_AddSubscriptionPaymentSource');
CALL kx_record(12, '20261126142703_AddSubscriptionPaymentSource');

-- ---------------------------------------------------------------------------
-- [14/43] 20261126154534_AddOrganizationYoupiMerchants
-- ---------------------------------------------------------------------------
CALL kx_create_table(13, 'OrganizationYoupiMerchants', 'CREATE TABLE `OrganizationYoupiMerchants` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `MerchantId` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MerchantKeyProtected` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `WebhookSecretProtected` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RouteKey` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `VerifiedUpiId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsEnabled` tinyint(1) NOT NULL,
  `LinkedBy` int DEFAULT NULL,
  `LinkedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationYoupiMerchants_MerchantId` (`MerchantId`),
  UNIQUE KEY `IX_OrganizationYoupiMerchants_OrganizationId` (`OrganizationId`),
  UNIQUE KEY `IX_OrganizationYoupiMerchants_RouteKey` (`RouteKey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'MerchantId', '`MerchantId` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'MerchantKeyProtected', '`MerchantKeyProtected` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'WebhookSecretProtected', '`WebhookSecretProtected` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'RouteKey', '`RouteKey` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'VerifiedUpiId', '`VerifiedUpiId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'IsEnabled', '`IsEnabled` tinyint(1) NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'LinkedBy', '`LinkedBy` int DEFAULT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'LinkedAt', '`LinkedAt` datetime(6) NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(13, 'OrganizationYoupiMerchants', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_index(13, 'OrganizationYoupiMerchants', 'IX_OrganizationYoupiMerchants_MerchantId', 1, 'MerchantId', 'UNIQUE KEY `IX_OrganizationYoupiMerchants_MerchantId` (`MerchantId`)');
CALL kx_add_index(13, 'OrganizationYoupiMerchants', 'IX_OrganizationYoupiMerchants_OrganizationId', 1, 'OrganizationId', 'UNIQUE KEY `IX_OrganizationYoupiMerchants_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(13, 'OrganizationYoupiMerchants', 'IX_OrganizationYoupiMerchants_RouteKey', 1, 'RouteKey', 'UNIQUE KEY `IX_OrganizationYoupiMerchants_RouteKey` (`RouteKey`)');
CALL kx_add_fk(13, 'OrganizationYoupiMerchants', 'FK_OrganizationYoupiMerchants_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationYoupiMerchants_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_begin(13, '20261126154534_AddOrganizationYoupiMerchants');
CALL kx_record(13, '20261126154534_AddOrganizationYoupiMerchants');

-- ---------------------------------------------------------------------------
-- [15/43] 20261127082216_AddEnquirySourceAndOrganization
-- ---------------------------------------------------------------------------
CALL kx_add_column(14, 'get_in_touches', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(14, 'get_in_touches', 'Source', '`Source` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(14, 'get_in_touches', 'IX_get_in_touches_OrganizationId_Source_CreatedDate', 0, 'OrganizationId,Source,CreatedDate', 'KEY `IX_get_in_touches_OrganizationId_Source_CreatedDate` (`OrganizationId`,`Source`,`CreatedDate`)');
CALL kx_begin(14, '20261127082216_AddEnquirySourceAndOrganization');
CALL kx_record(14, '20261127082216_AddEnquirySourceAndOrganization');

-- ---------------------------------------------------------------------------
-- [16/43] 20261127101846_AddInstituteWebsites
-- ---------------------------------------------------------------------------
CALL kx_create_table(15, 'OrganizationSlugRedirects', 'CREATE TABLE `OrganizationSlugRedirects` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OldSlug` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationSlugRedirects_OldSlug` (`OldSlug`),
  KEY `IX_OrganizationSlugRedirects_OrganizationId` (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(15, 'OrganizationWebsites', 'CREATE TABLE `OrganizationWebsites` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `TemplateCode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DraftJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PublishedJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PublishedAt` datetime(6) DEFAULT NULL,
  `PublishedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationWebsites_OrganizationId` (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(15, 'OrganizationSlugRedirects', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(15, 'OrganizationSlugRedirects', 'OldSlug', '`OldSlug` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(15, 'OrganizationSlugRedirects', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(15, 'OrganizationSlugRedirects', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(15, 'OrganizationWebsites', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'TemplateCode', '`TemplateCode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'DraftJson', '`DraftJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(15, 'OrganizationWebsites', 'PublishedJson', '`PublishedJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(15, 'OrganizationWebsites', 'PublishedAt', '`PublishedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'PublishedBy', '`PublishedBy` int DEFAULT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(15, 'OrganizationWebsites', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(15, 'Organizations', 'Slug', '`Slug` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(15, 'OrganizationSlugRedirects', 'IX_OrganizationSlugRedirects_OldSlug', 1, 'OldSlug', 'UNIQUE KEY `IX_OrganizationSlugRedirects_OldSlug` (`OldSlug`)');
CALL kx_add_index(15, 'OrganizationSlugRedirects', 'IX_OrganizationSlugRedirects_OrganizationId', 0, 'OrganizationId', 'KEY `IX_OrganizationSlugRedirects_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(15, 'OrganizationWebsites', 'IX_OrganizationWebsites_OrganizationId', 1, 'OrganizationId', 'UNIQUE KEY `IX_OrganizationWebsites_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(15, 'Organizations', 'IX_Organizations_Slug', 1, 'Slug', 'UNIQUE KEY `IX_Organizations_Slug` (`Slug`)');
CALL kx_add_fk(15, 'OrganizationSlugRedirects', 'FK_OrganizationSlugRedirects_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationSlugRedirects_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(15, 'OrganizationWebsites', 'FK_OrganizationWebsites_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationWebsites_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_begin(15, '20261127101846_AddInstituteWebsites');
CALL kx_data(15, 'INSERT INTO `PlatformFeatures` (`Code`, `Name`, `Category`, `Description`, `IsCore`, `IsActive`, `SortOrder`, `CreatedAt`, `UpdatedAt`) VALUES
(''website.template.modern-academy'', ''Website template: Modern Academy'', ''Website'', ''The default public website design.'', 0, 1, 46, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''website.template.professional-institute'', ''Website template: Professional Institute'', ''Website'', NULL, 0, 1, 47, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''website.template.tech-academy'', ''Website template: Tech Academy'', ''Website'', NULL, 0, 1, 48, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''website.template.premium-education'', ''Website template: Premium Education'', ''Website'', NULL, 0, 1, 49, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''website.customization.advanced'', ''Website: advanced customization'', ''Website'', ''Colours, banners and section order.'', 0, 1, 50, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
(''website.customization.full'', ''Website: full customization'', ''Website'', ''Everything in advanced, plus custom sections and SEO fields.'', 0, 1, 51, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6))');
CALL kx_data(15, 'INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN (''website.template.modern-academy'') WHERE pl.`Code` = ''BASIC''');
CALL kx_data(15, 'INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN (''website.template.modern-academy'', ''website.template.professional-institute'', ''website.template.tech-academy'', ''website.customization.advanced'') WHERE pl.`Code` = ''PROFESSIONAL''');
CALL kx_data(15, 'INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN (''website.template.modern-academy'', ''website.template.professional-institute'', ''website.template.tech-academy'', ''website.template.premium-education'', ''website.customization.advanced'', ''website.customization.full'') WHERE pl.`Code` = ''ENTERPRISE''');
CALL kx_record(15, '20261127101846_AddInstituteWebsites');

-- ---------------------------------------------------------------------------
-- [17/43] 20261128155243_AddWebsiteTestimonialsAndMentorProfiles
-- ---------------------------------------------------------------------------
CALL kx_create_table(16, 'OrganizationTestimonials', 'CREATE TABLE `OrganizationTestimonials` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `AuthorName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AuthorDetail` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Quote` varchar(600) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsPublished` tinyint(1) NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_OrganizationTestimonials_OrganizationId_IsPublished_SortOrder` (`OrganizationId`,`IsPublished`,`SortOrder`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(16, 'Mentors', 'PublicBio', '`PublicBio` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(16, 'Mentors', 'PublicTitle', '`PublicTitle` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(16, 'Mentors', 'ShowOnWebsite', '`ShowOnWebsite` tinyint(1) NOT NULL DEFAULT ''0''');
CALL kx_add_column(16, 'OrganizationTestimonials', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(16, 'OrganizationTestimonials', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'AuthorName', '`AuthorName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'AuthorDetail', '`AuthorDetail` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'Quote', '`Quote` varchar(600) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'IsPublished', '`IsPublished` tinyint(1) NOT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'SortOrder', '`SortOrder` int NOT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'CreatedBy', '`CreatedBy` int DEFAULT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(16, 'OrganizationTestimonials', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_index(16, 'OrganizationTestimonials', 'IX_OrganizationTestimonials_OrganizationId_IsPublished_SortOrder', 0, 'OrganizationId,IsPublished,SortOrder', 'KEY `IX_OrganizationTestimonials_OrganizationId_IsPublished_SortOrder` (`OrganizationId`,`IsPublished`,`SortOrder`)');
CALL kx_add_fk(16, 'OrganizationTestimonials', 'FK_OrganizationTestimonials_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationTestimonials_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_begin(16, '20261128155243_AddWebsiteTestimonialsAndMentorProfiles');
CALL kx_record(16, '20261128155243_AddWebsiteTestimonialsAndMentorProfiles');

-- ---------------------------------------------------------------------------
-- [18/43] 20261130101622_AddWebsiteEnquiryStatus
-- ---------------------------------------------------------------------------
CALL kx_add_column(17, 'get_in_touches', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''New''');
CALL kx_add_column(17, 'get_in_touches', 'StatusUpdatedAt', '`StatusUpdatedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(17, 'get_in_touches', 'StatusUpdatedBy', '`StatusUpdatedBy` int DEFAULT NULL');
CALL kx_modify_column(17, 'get_in_touches', 'MobileNumber', '`MobileNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL', 'varchar(20)', 'NO');
CALL kx_add_index(17, 'get_in_touches', 'IX_get_in_touches_OrganizationId_Status_CreatedDate', 0, 'OrganizationId,Status,CreatedDate', 'KEY `IX_get_in_touches_OrganizationId_Status_CreatedDate` (`OrganizationId`,`Status`,`CreatedDate`)');
CALL kx_begin(17, '20261130101622_AddWebsiteEnquiryStatus');
CALL kx_record(17, '20261130101622_AddWebsiteEnquiryStatus');

-- ---------------------------------------------------------------------------
-- [19/43] 20261130103237_AddStudentSingleSession
-- ---------------------------------------------------------------------------
CALL kx_create_table(18, 'student_login_events', 'CREATE TABLE `student_login_events` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `Outcome` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Detail` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Suspicious` tinyint(1) NOT NULL,
  `SuspiciousReason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `DeviceType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Browser` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OperatingSystem` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_student_login_events_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_student_login_events_OrganizationId_Suspicious_CreatedAt` (`OrganizationId`,`Suspicious`,`CreatedAt`),
  KEY `IX_student_login_events_UserId_CreatedAt` (`UserId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(18, 'student_sessions', 'CREATE TABLE `student_sessions` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `SessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UserId` int NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DeviceType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Browser` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OperatingSystem` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UserAgent` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PasswordStamp` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `LastActivityAt` datetime(6) NOT NULL,
  `EndedAt` datetime(6) DEFAULT NULL,
  `EndReason` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `EndedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_student_sessions_SessionId` (`SessionId`),
  KEY `IX_student_sessions_OrganizationId_EndedAt_LastActivityAt` (`OrganizationId`,`EndedAt`,`LastActivityAt`),
  KEY `IX_student_sessions_UserId_EndedAt` (`UserId`,`EndedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(18, 'Users', 'ActiveStudentSessionId', '`ActiveStudentSessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(18, 'student_login_events', 'UserId', '`UserId` int NOT NULL');
CALL kx_add_column(18, 'student_login_events', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'Outcome', '`Outcome` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(18, 'student_login_events', 'Detail', '`Detail` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'Suspicious', '`Suspicious` tinyint(1) NOT NULL');
CALL kx_add_column(18, 'student_login_events', 'SuspiciousReason', '`SuspiciousReason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'DeviceIdHash', '`DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'DeviceType', '`DeviceType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(18, 'student_login_events', 'Browser', '`Browser` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'OperatingSystem', '`OperatingSystem` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'IpAddress', '`IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_login_events', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(18, 'student_sessions', 'SessionId', '`SessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'UserId', '`UserId` int NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(18, 'student_sessions', 'DeviceIdHash', '`DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'DeviceType', '`DeviceType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'Browser', '`Browser` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_sessions', 'OperatingSystem', '`OperatingSystem` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_sessions', 'UserAgent', '`UserAgent` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_sessions', 'IpAddress', '`IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_sessions', 'PasswordStamp', '`PasswordStamp` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'LastActivityAt', '`LastActivityAt` datetime(6) NOT NULL');
CALL kx_add_column(18, 'student_sessions', 'EndedAt', '`EndedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(18, 'student_sessions', 'EndReason', '`EndReason` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(18, 'student_sessions', 'EndedBy', '`EndedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(18, 'student_login_events', 'IX_student_login_events_OrganizationId_CreatedAt', 0, 'OrganizationId,CreatedAt', 'KEY `IX_student_login_events_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`)');
CALL kx_add_index(18, 'student_login_events', 'IX_student_login_events_OrganizationId_Suspicious_CreatedAt', 0, 'OrganizationId,Suspicious,CreatedAt', 'KEY `IX_student_login_events_OrganizationId_Suspicious_CreatedAt` (`OrganizationId`,`Suspicious`,`CreatedAt`)');
CALL kx_add_index(18, 'student_login_events', 'IX_student_login_events_UserId_CreatedAt', 0, 'UserId,CreatedAt', 'KEY `IX_student_login_events_UserId_CreatedAt` (`UserId`,`CreatedAt`)');
CALL kx_add_index(18, 'student_sessions', 'IX_student_sessions_SessionId', 1, 'SessionId', 'UNIQUE KEY `IX_student_sessions_SessionId` (`SessionId`)');
CALL kx_add_index(18, 'student_sessions', 'IX_student_sessions_OrganizationId_EndedAt_LastActivityAt', 0, 'OrganizationId,EndedAt,LastActivityAt', 'KEY `IX_student_sessions_OrganizationId_EndedAt_LastActivityAt` (`OrganizationId`,`EndedAt`,`LastActivityAt`)');
CALL kx_add_index(18, 'student_sessions', 'IX_student_sessions_UserId_EndedAt', 0, 'UserId,EndedAt', 'KEY `IX_student_sessions_UserId_EndedAt` (`UserId`,`EndedAt`)');
CALL kx_add_fk(18, 'student_login_events', 'FK_student_login_events_Users_UserId', 'UserId', 'Users', 'UserId', 'CONSTRAINT `FK_student_login_events_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT');
CALL kx_add_fk(18, 'student_sessions', 'FK_student_sessions_Users_UserId', 'UserId', 'Users', 'UserId', 'CONSTRAINT `FK_student_sessions_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT');
CALL kx_begin(18, '20261130103237_AddStudentSingleSession');
CALL kx_record(18, '20261130103237_AddStudentSingleSession');

-- ---------------------------------------------------------------------------
-- [20/43] 20261130110317_AddExamSecurity
-- ---------------------------------------------------------------------------
CALL kx_create_table(19, 'assessment_attempt_events', 'CREATE TABLE `assessment_attempt_events` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `StudentAssessmentId` int NOT NULL,
  `AssessmentId` int NOT NULL,
  `StudentId` int NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `Type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Count` int NOT NULL,
  `Suspicious` tinyint(1) NOT NULL,
  `Detail` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ClientTime` datetime(6) DEFAULT NULL,
  `OccurredAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_assessment_attempt_events_OrganizationId_OccurredAt` (`OrganizationId`,`OccurredAt`),
  KEY `IX_assessment_attempt_events_StudentAssessmentId_OccurredAt` (`StudentAssessmentId`,`OccurredAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(19, 'Assessments', 'AutoSubmitAfterViolations', '`AutoSubmitAfterViolations` int DEFAULT NULL');
CALL kx_add_column(19, 'Assessments', 'MaxAttempts', '`MaxAttempts` int DEFAULT NULL');
CALL kx_add_column(19, 'Assessments', 'ShuffleOptions', '`ShuffleOptions` tinyint(1) NOT NULL DEFAULT ''0''');
CALL kx_add_column(19, 'Assessments', 'ShuffleQuestions', '`ShuffleQuestions` tinyint(1) NOT NULL DEFAULT ''0''');
CALL kx_add_column(19, 'Assessments', 'SuspiciousThreshold', '`SuspiciousThreshold` int NOT NULL DEFAULT ''5''');
CALL kx_add_column(19, 'StudentAssessmentAnswers', 'SavedAt', '`SavedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'ActiveMarker', '`ActiveMarker` tinyint unsigned DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'AttemptNo', '`AttemptNo` int NOT NULL DEFAULT ''1''');
CALL kx_add_column(19, 'StudentAssessments', 'DeadlineAt', '`DeadlineAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'ReviewNote', '`ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'ReviewStatus', '`ReviewStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''None''');
CALL kx_add_column(19, 'StudentAssessments', 'ReviewedAt', '`ReviewedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'ReviewedBy', '`ReviewedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'SessionId', '`SessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'ShuffleSeed', '`ShuffleSeed` int NOT NULL DEFAULT ''0''');
CALL kx_add_column(19, 'StudentAssessments', 'SubmittedBy', '`SubmittedBy` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(19, 'StudentAssessments', 'SuspiciousEvents', '`SuspiciousEvents` int NOT NULL DEFAULT ''0''');
CALL kx_add_column(19, 'StudentAssessments', 'TotalEvents', '`TotalEvents` int NOT NULL DEFAULT ''0''');
CALL kx_add_column(19, 'assessment_attempt_events', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(19, 'assessment_attempt_events', 'StudentAssessmentId', '`StudentAssessmentId` int NOT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'AssessmentId', '`AssessmentId` int NOT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'StudentId', '`StudentId` int NOT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'Type', '`Type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'Count', '`Count` int NOT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'Suspicious', '`Suspicious` tinyint(1) NOT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'Detail', '`Detail` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'ClientTime', '`ClientTime` datetime(6) DEFAULT NULL');
CALL kx_add_column(19, 'assessment_attempt_events', 'OccurredAt', '`OccurredAt` datetime(6) NOT NULL');
CALL kx_modify_column(19, 'StudentAssessments', 'Status', '`Status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL', 'varchar(255)', 'NO');
CALL kx_add_index(19, 'StudentAssessmentAnswers', 'IX_StudentAssessmentAnswers_StudentAssessmentId_QuestionId', 1, 'StudentAssessmentId,QuestionId', 'UNIQUE KEY `IX_StudentAssessmentAnswers_StudentAssessmentId_QuestionId` (`StudentAssessmentId`,`QuestionId`)');
CALL kx_add_index(19, 'StudentAssessments', 'IX_StudentAssessments_StudentId_AssessmentId_ActiveMarker', 1, 'StudentId,AssessmentId,ActiveMarker', 'UNIQUE KEY `IX_StudentAssessments_StudentId_AssessmentId_ActiveMarker` (`StudentId`,`AssessmentId`,`ActiveMarker`)');
CALL kx_add_index(19, 'StudentAssessments', 'IX_StudentAssessments_Status_DeadlineAt', 0, 'Status,DeadlineAt', 'KEY `IX_StudentAssessments_Status_DeadlineAt` (`Status`,`DeadlineAt`)');
CALL kx_add_index(19, 'assessment_attempt_events', 'IX_assessment_attempt_events_OrganizationId_OccurredAt', 0, 'OrganizationId,OccurredAt', 'KEY `IX_assessment_attempt_events_OrganizationId_OccurredAt` (`OrganizationId`,`OccurredAt`)');
CALL kx_add_index(19, 'assessment_attempt_events', 'IX_assessment_attempt_events_StudentAssessmentId_OccurredAt', 0, 'StudentAssessmentId,OccurredAt', 'KEY `IX_assessment_attempt_events_StudentAssessmentId_OccurredAt` (`StudentAssessmentId`,`OccurredAt`)');
CALL kx_add_fk(19, 'assessment_attempt_events', 'FK_assessment_attempt_events_StudentAssessments_StudentAssessme~', 'StudentAssessmentId', 'StudentAssessments', 'StudentAssessmentId', 'CONSTRAINT `FK_assessment_attempt_events_StudentAssessments_StudentAssessme~` FOREIGN KEY (`StudentAssessmentId`) REFERENCES `StudentAssessments` (`StudentAssessmentId`) ON DELETE CASCADE');
CALL kx_drop_index(19, 'StudentAssessmentAnswers', 'IX_StudentAssessmentAnswers_StudentAssessmentId');
CALL kx_drop_index(19, 'StudentAssessments', 'IX_StudentAssessments_StudentId');
CALL kx_begin(19, '20261130110317_AddExamSecurity');
CALL kx_record(19, '20261130110317_AddExamSecurity');

-- ---------------------------------------------------------------------------
-- [21/43] 20261130115443_AddWebsiteEnquiryWork
-- ---------------------------------------------------------------------------
CALL kx_create_table(20, 'website_enquiry_activities', 'CREATE TABLE `website_enquiry_activities` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `EnquiryId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromValue` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToValue` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Note` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Actor` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_website_enquiry_activities_EnquiryId_CreatedAt` (`EnquiryId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(20, 'website_enquiry_follow_ups', 'CREATE TABLE `website_enquiry_follow_ups` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnquiryId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `DueAt` datetime(6) NOT NULL,
  `Note` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Outcome` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CreatedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ClosedAt` datetime(6) DEFAULT NULL,
  `ClosedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ClosedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_website_enquiry_follow_ups_EnquiryId_Status_DueAt` (`EnquiryId`,`Status`,`DueAt`),
  KEY `IX_website_enquiry_follow_ups_OrganizationId_Status_DueAt` (`OrganizationId`,`Status`,`DueAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(20, 'get_in_touches', 'AssignedAt', '`AssignedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(20, 'get_in_touches', 'AssignedBy', '`AssignedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'get_in_touches', 'AssignedEmployeeId', '`AssignedEmployeeId` int DEFAULT NULL');
CALL kx_add_column(20, 'get_in_touches', 'NextFollowUpAt', '`NextFollowUpAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(20, 'website_enquiry_activities', 'EnquiryId', '`EnquiryId` int NOT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'Type', '`Type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'FromValue', '`FromValue` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'ToValue', '`ToValue` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'Note', '`Note` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'Actor', '`Actor` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'ActorName', '`ActorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_activities', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'EnquiryId', '`EnquiryId` int NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'DueAt', '`DueAt` datetime(6) NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'Note', '`Note` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'Outcome', '`Outcome` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'CreatedBy', '`CreatedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'CreatedByName', '`CreatedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'ClosedAt', '`ClosedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'ClosedBy', '`ClosedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(20, 'website_enquiry_follow_ups', 'ClosedByName', '`ClosedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(20, 'get_in_touches', 'IX_get_in_touches_AssignedEmployeeId', 0, 'AssignedEmployeeId', 'KEY `IX_get_in_touches_AssignedEmployeeId` (`AssignedEmployeeId`)');
CALL kx_add_index(20, 'get_in_touches', 'IX_get_in_touches_OrganizationId_AssignedEmployeeId_CreatedDate', 0, 'OrganizationId,AssignedEmployeeId,CreatedDate', 'KEY `IX_get_in_touches_OrganizationId_AssignedEmployeeId_CreatedDate` (`OrganizationId`,`AssignedEmployeeId`,`CreatedDate`)');
CALL kx_add_index(20, 'get_in_touches', 'IX_get_in_touches_OrganizationId_NextFollowUpAt', 0, 'OrganizationId,NextFollowUpAt', 'KEY `IX_get_in_touches_OrganizationId_NextFollowUpAt` (`OrganizationId`,`NextFollowUpAt`)');
CALL kx_add_index(20, 'website_enquiry_activities', 'IX_website_enquiry_activities_EnquiryId_CreatedAt', 0, 'EnquiryId,CreatedAt', 'KEY `IX_website_enquiry_activities_EnquiryId_CreatedAt` (`EnquiryId`,`CreatedAt`)');
CALL kx_add_index(20, 'website_enquiry_follow_ups', 'IX_website_enquiry_follow_ups_EnquiryId_Status_DueAt', 0, 'EnquiryId,Status,DueAt', 'KEY `IX_website_enquiry_follow_ups_EnquiryId_Status_DueAt` (`EnquiryId`,`Status`,`DueAt`)');
CALL kx_add_index(20, 'website_enquiry_follow_ups', 'IX_website_enquiry_follow_ups_OrganizationId_Status_DueAt', 0, 'OrganizationId,Status,DueAt', 'KEY `IX_website_enquiry_follow_ups_OrganizationId_Status_DueAt` (`OrganizationId`,`Status`,`DueAt`)');
CALL kx_add_fk(20, 'get_in_touches', 'FK_get_in_touches_Employees_AssignedEmployeeId', 'AssignedEmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_get_in_touches_Employees_AssignedEmployeeId` FOREIGN KEY (`AssignedEmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE SET NULL');
CALL kx_add_fk(20, 'website_enquiry_activities', 'FK_website_enquiry_activities_get_in_touches_EnquiryId', 'EnquiryId', 'get_in_touches', 'Id', 'CONSTRAINT `FK_website_enquiry_activities_get_in_touches_EnquiryId` FOREIGN KEY (`EnquiryId`) REFERENCES `get_in_touches` (`Id`) ON DELETE CASCADE');
CALL kx_add_fk(20, 'website_enquiry_follow_ups', 'FK_website_enquiry_follow_ups_get_in_touches_EnquiryId', 'EnquiryId', 'get_in_touches', 'Id', 'CONSTRAINT `FK_website_enquiry_follow_ups_get_in_touches_EnquiryId` FOREIGN KEY (`EnquiryId`) REFERENCES `get_in_touches` (`Id`) ON DELETE CASCADE');
CALL kx_begin(20, '20261130115443_AddWebsiteEnquiryWork');
CALL kx_data(20, 'INSERT INTO `Permissions` (`Module`, `IsActive`) SELECT ''Website Enquiries'', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `Permissions` WHERE `Module` = ''Website Enquiries'')');
CALL kx_data(20, 'INSERT INTO `RolePermissions` (`Role`, `OrganizationId`, `PermissionId`, `CanView`, `CanAdd`, `CanEdit`, `CanDelete`, `CanAccess`) SELECT ''Organization'', NULL, p.`PermissionId`, 1, 0, 1, 0, 1 FROM `Permissions` p WHERE p.`Module` = ''Website Enquiries'' AND NOT EXISTS (SELECT 1 FROM `RolePermissions` rp WHERE rp.`Role` = ''Organization'' AND rp.`OrganizationId` IS NULL AND rp.`PermissionId` = p.`PermissionId`)');
CALL kx_record(20, '20261130115443_AddWebsiteEnquiryWork');

-- ---------------------------------------------------------------------------
-- [22/43] 20261130121626_AddEnquiryConversion
-- ---------------------------------------------------------------------------
CALL kx_add_column(21, 'get_in_touches', 'ConversionCourseId', '`ConversionCourseId` int DEFAULT NULL');
CALL kx_add_column(21, 'get_in_touches', 'ConversionStartedAt', '`ConversionStartedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(21, 'get_in_touches', 'ConversionStartedBy', '`ConversionStartedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(21, 'get_in_touches', 'ConvertedAt', '`ConvertedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(21, 'get_in_touches', 'CourseEnrollmentId', '`CourseEnrollmentId` int DEFAULT NULL');
CALL kx_add_index(21, 'get_in_touches', 'IX_get_in_touches_CourseEnrollmentId', 1, 'CourseEnrollmentId', 'UNIQUE KEY `IX_get_in_touches_CourseEnrollmentId` (`CourseEnrollmentId`)');
CALL kx_add_index(21, 'get_in_touches', 'IX_get_in_touches_ConversionCourseId', 0, 'ConversionCourseId', 'KEY `IX_get_in_touches_ConversionCourseId` (`ConversionCourseId`)');
CALL kx_add_index(21, 'get_in_touches', 'IX_get_in_touches_OrganizationId_ConvertedAt', 0, 'OrganizationId,ConvertedAt', 'KEY `IX_get_in_touches_OrganizationId_ConvertedAt` (`OrganizationId`,`ConvertedAt`)');
CALL kx_add_fk(21, 'get_in_touches', 'FK_get_in_touches_CourseEnrollments_CourseEnrollmentId', 'CourseEnrollmentId', 'CourseEnrollments', 'Id', 'CONSTRAINT `FK_get_in_touches_CourseEnrollments_CourseEnrollmentId` FOREIGN KEY (`CourseEnrollmentId`) REFERENCES `CourseEnrollments` (`Id`) ON DELETE SET NULL');
CALL kx_add_fk(21, 'get_in_touches', 'FK_get_in_touches_Courses_ConversionCourseId', 'ConversionCourseId', 'Courses', 'CourseId', 'CONSTRAINT `FK_get_in_touches_Courses_ConversionCourseId` FOREIGN KEY (`ConversionCourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE SET NULL');
CALL kx_begin(21, '20261130121626_AddEnquiryConversion');
CALL kx_record(21, '20261130121626_AddEnquiryConversion');

-- ---------------------------------------------------------------------------
-- [23/43] 20261205050149_AddWebsiteTheme
-- ---------------------------------------------------------------------------
CALL kx_add_column(22, 'OrganizationWebsites', 'ThemeDraftJson', '`ThemeDraftJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(22, 'OrganizationWebsites', 'ThemePublishedAt', '`ThemePublishedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(22, 'OrganizationWebsites', 'ThemePublishedBy', '`ThemePublishedBy` int DEFAULT NULL');
CALL kx_add_column(22, 'OrganizationWebsites', 'ThemePublishedJson', '`ThemePublishedJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(22, 'OrganizationWebsites', 'ThemeUpdatedAt', '`ThemeUpdatedAt` datetime(6) DEFAULT NULL');
CALL kx_begin(22, '20261205050149_AddWebsiteTheme');
CALL kx_record(22, '20261205050149_AddWebsiteTheme');

-- ---------------------------------------------------------------------------
-- [24/43] 20261205062615_AddCertificateSignatory
-- ---------------------------------------------------------------------------
CALL kx_add_column(23, 'Organizations', 'CertificateSignatoryName', '`CertificateSignatoryName` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(23, 'Organizations', 'CertificateSignatoryTitle', '`CertificateSignatoryTitle` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(23, 'Organizations', 'CertificateSignaturePath', '`CertificateSignaturePath` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_begin(23, '20261205062615_AddCertificateSignatory');
CALL kx_record(23, '20261205062615_AddCertificateSignatory');

-- ---------------------------------------------------------------------------
-- [25/43] 20261205130745_AddOrganizationBranding
-- ---------------------------------------------------------------------------
CALL kx_create_table(24, 'OrganizationBrandings', 'CREATE TABLE `OrganizationBrandings` (
  `OrganizationBrandingId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `PrimaryColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SecondaryColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AccentColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BackgroundColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Tagline` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ApplyToPortals` tinyint(1) NOT NULL DEFAULT ''1'',
  `UpdatedAt` datetime(6) NOT NULL,
  `UpdatedBy` int DEFAULT NULL,
  PRIMARY KEY (`OrganizationBrandingId`),
  UNIQUE KEY `IX_OrganizationBrandings_OrganizationId` (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(24, 'OrganizationBrandings', 'OrganizationBrandingId', '`OrganizationBrandingId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(24, 'OrganizationBrandings', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(24, 'OrganizationBrandings', 'PrimaryColor', '`PrimaryColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(24, 'OrganizationBrandings', 'SecondaryColor', '`SecondaryColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(24, 'OrganizationBrandings', 'AccentColor', '`AccentColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(24, 'OrganizationBrandings', 'BackgroundColor', '`BackgroundColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(24, 'OrganizationBrandings', 'Tagline', '`Tagline` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(24, 'OrganizationBrandings', 'ApplyToPortals', '`ApplyToPortals` tinyint(1) NOT NULL DEFAULT ''1''');
CALL kx_add_column(24, 'OrganizationBrandings', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(24, 'OrganizationBrandings', 'UpdatedBy', '`UpdatedBy` int DEFAULT NULL');
CALL kx_add_index(24, 'OrganizationBrandings', 'IX_OrganizationBrandings_OrganizationId', 1, 'OrganizationId', 'UNIQUE KEY `IX_OrganizationBrandings_OrganizationId` (`OrganizationId`)');
CALL kx_add_fk(24, 'OrganizationBrandings', 'FK_OrganizationBrandings_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_OrganizationBrandings_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE');
CALL kx_begin(24, '20261205130745_AddOrganizationBranding');
CALL kx_record(24, '20261205130745_AddOrganizationBranding');

-- ---------------------------------------------------------------------------
-- [26/43] 20261205154909_AddCareerProfiles
-- ---------------------------------------------------------------------------
CALL kx_create_table(25, 'CareerGoals', 'CREATE TABLE `CareerGoals` (
  `CareerGoalId` int NOT NULL AUTO_INCREMENT,
  `CareerProfileId` int NOT NULL,
  `TargetRole` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Timeframe` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Notes` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsPrimary` tinyint(1) NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`CareerGoalId`),
  KEY `IX_CareerGoals_CareerProfileId_SortOrder` (`CareerProfileId`,`SortOrder`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(25, 'CareerProfiles', 'CREATE TABLE `CareerProfiles` (
  `CareerProfileId` int NOT NULL AUTO_INCREMENT,
  `StudentId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Education` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Qualification` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `College` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `GraduationYear` int DEFAULT NULL,
  `ExperienceYears` decimal(4,1) DEFAULT NULL,
  `CurrentRole` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TechnicalSkillsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProgrammingLanguagesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FrameworksJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ToolsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProjectsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CertificationsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PreferredTechnologiesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PreferredLocationsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `WorkMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ExpectedSalaryMin` decimal(12,2) DEFAULT NULL,
  `ExpectedSalaryMax` decimal(12,2) DEFAULT NULL,
  `SalaryCurrency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''INR'',
  `CareerInterestsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`CareerProfileId`),
  UNIQUE KEY `IX_CareerProfiles_StudentId` (`StudentId`),
  KEY `IX_CareerProfiles_OrganizationId` (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(25, 'CareerGoals', 'CareerGoalId', '`CareerGoalId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(25, 'CareerGoals', 'CareerProfileId', '`CareerProfileId` int NOT NULL');
CALL kx_add_column(25, 'CareerGoals', 'TargetRole', '`TargetRole` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerGoals', 'Timeframe', '`Timeframe` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(25, 'CareerGoals', 'Notes', '`Notes` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(25, 'CareerGoals', 'IsPrimary', '`IsPrimary` tinyint(1) NOT NULL');
CALL kx_add_column(25, 'CareerGoals', 'SortOrder', '`SortOrder` int NOT NULL');
CALL kx_add_column(25, 'CareerGoals', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(25, 'CareerGoals', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'CareerProfileId', '`CareerProfileId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(25, 'CareerProfiles', 'StudentId', '`StudentId` int NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'Education', '`Education` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'Qualification', '`Qualification` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'College', '`College` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'GraduationYear', '`GraduationYear` int DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'ExperienceYears', '`ExperienceYears` decimal(4,1) DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'CurrentRole', '`CurrentRole` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'TechnicalSkillsJson', '`TechnicalSkillsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'ProgrammingLanguagesJson', '`ProgrammingLanguagesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'FrameworksJson', '`FrameworksJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'ToolsJson', '`ToolsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'ProjectsJson', '`ProjectsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'CertificationsJson', '`CertificationsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'PreferredTechnologiesJson', '`PreferredTechnologiesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'PreferredLocationsJson', '`PreferredLocationsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'WorkMode', '`WorkMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'ExpectedSalaryMin', '`ExpectedSalaryMin` decimal(12,2) DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'ExpectedSalaryMax', '`ExpectedSalaryMax` decimal(12,2) DEFAULT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'SalaryCurrency', '`SalaryCurrency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''INR''');
CALL kx_add_column(25, 'CareerProfiles', 'CareerInterestsJson', '`CareerInterestsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(25, 'CareerProfiles', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_index(25, 'CareerGoals', 'IX_CareerGoals_CareerProfileId_SortOrder', 0, 'CareerProfileId,SortOrder', 'KEY `IX_CareerGoals_CareerProfileId_SortOrder` (`CareerProfileId`,`SortOrder`)');
CALL kx_add_index(25, 'CareerProfiles', 'IX_CareerProfiles_StudentId', 1, 'StudentId', 'UNIQUE KEY `IX_CareerProfiles_StudentId` (`StudentId`)');
CALL kx_add_index(25, 'CareerProfiles', 'IX_CareerProfiles_OrganizationId', 0, 'OrganizationId', 'KEY `IX_CareerProfiles_OrganizationId` (`OrganizationId`)');
CALL kx_add_fk(25, 'CareerGoals', 'FK_CareerGoals_CareerProfiles_CareerProfileId', 'CareerProfileId', 'CareerProfiles', 'CareerProfileId', 'CONSTRAINT `FK_CareerGoals_CareerProfiles_CareerProfileId` FOREIGN KEY (`CareerProfileId`) REFERENCES `CareerProfiles` (`CareerProfileId`) ON DELETE CASCADE');
CALL kx_add_fk(25, 'CareerProfiles', 'FK_CareerProfiles_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_CareerProfiles_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(25, 'CareerProfiles', 'FK_CareerProfiles_Students_StudentId', 'StudentId', 'Students', 'StudentId', 'CONSTRAINT `FK_CareerProfiles_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE CASCADE');
CALL kx_begin(25, '20261205154909_AddCareerProfiles');
CALL kx_record(25, '20261205154909_AddCareerProfiles');

-- ---------------------------------------------------------------------------
-- [27/43] 20261205165005_AddInterviewCoachFoundation
-- ---------------------------------------------------------------------------
CALL kx_create_table(26, 'InterviewAnswers', 'CREATE TABLE `InterviewAnswers` (
  `InterviewAnswerId` int NOT NULL AUTO_INCREMENT,
  `InterviewQuestionId` int NOT NULL,
  `AnswerText` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsSkipped` tinyint(1) NOT NULL,
  `TimeTakenSeconds` int DEFAULT NULL,
  `SubmittedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`InterviewAnswerId`),
  UNIQUE KEY `IX_InterviewAnswers_InterviewQuestionId` (`InterviewQuestionId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(26, 'InterviewEvaluations', 'CREATE TABLE `InterviewEvaluations` (
  `InterviewEvaluationId` int NOT NULL AUTO_INCREMENT,
  `InterviewAnswerId` int NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RubricScore` decimal(5,2) NOT NULL,
  `AiScore` decimal(5,2) DEFAULT NULL,
  `FinalScore` decimal(5,2) NOT NULL,
  `CriteriaJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MatchedConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MissingConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Feedback` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ScoringVersion` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AiProvider` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AiModel` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AiPromptVersion` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`InterviewEvaluationId`),
  UNIQUE KEY `IX_InterviewEvaluations_InterviewAnswerId` (`InterviewAnswerId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(26, 'InterviewMentorReviews', 'CREATE TABLE `InterviewMentorReviews` (
  `InterviewMentorReviewId` int NOT NULL AUTO_INCREMENT,
  `InterviewSessionId` int NOT NULL,
  `MentorId` int NOT NULL,
  `Comment` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsReviewed` tinyint(1) NOT NULL,
  `RecommendedMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `RecommendedDifficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `RecommendedTopic` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`InterviewMentorReviewId`),
  UNIQUE KEY `IX_InterviewMentorReviews_InterviewSessionId_MentorId` (`InterviewSessionId`,`MentorId`),
  KEY `IX_InterviewMentorReviews_MentorId` (`MentorId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(26, 'InterviewQuestionBank', 'CREATE TABLE `InterviewQuestionBank` (
  `InterviewQuestionBankId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int DEFAULT NULL,
  `Mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `JobRolesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Technology` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `QuestionText` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpectedConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RubricJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ReferenceExplanation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `FollowUpGuidance` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Version` int NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`InterviewQuestionBankId`),
  KEY `IX_InterviewQuestionBank_Mode_Difficulty_IsActive` (`Mode`,`Difficulty`,`IsActive`),
  KEY `IX_InterviewQuestionBank_OrganizationId` (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(26, 'InterviewQuestions', 'CREATE TABLE `InterviewQuestions` (
  `InterviewQuestionId` int NOT NULL AUTO_INCREMENT,
  `InterviewSessionId` int NOT NULL,
  `BankQuestionId` int DEFAULT NULL,
  `ParentQuestionId` int DEFAULT NULL,
  `Sequence` int NOT NULL,
  `IsFollowUp` tinyint(1) NOT NULL,
  `QuestionText` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Technology` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpectedConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RubricJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ReferenceExplanation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `AskedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`InterviewQuestionId`),
  UNIQUE KEY `IX_InterviewQuestions_InterviewSessionId_Sequence` (`InterviewSessionId`,`Sequence`),
  KEY `IX_InterviewQuestions_BankQuestionId` (`BankQuestionId`),
  KEY `IX_InterviewQuestions_ParentQuestionId` (`ParentQuestionId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(26, 'InterviewReports', 'CREATE TABLE `InterviewReports` (
  `InterviewReportId` int NOT NULL AUTO_INCREMENT,
  `InterviewSessionId` int NOT NULL,
  `OverallScore` decimal(5,2) NOT NULL,
  `RubricAverage` decimal(5,2) NOT NULL,
  `AiAverage` decimal(5,2) DEFAULT NULL,
  `QuestionsAsked` int NOT NULL,
  `QuestionsAnswered` int NOT NULL,
  `QuestionsSkipped` int NOT NULL,
  `CompletionStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AreaScoresJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StrongAreasJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `WeakAreasJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MissingConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RecommendedTopicsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ScoringVersion` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `GeneratedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`InterviewReportId`),
  UNIQUE KEY `IX_InterviewReports_InterviewSessionId` (`InterviewSessionId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(26, 'InterviewSessions', 'CREATE TABLE `InterviewSessions` (
  `InterviewSessionId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `StudentId` int NOT NULL,
  `Mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `JobRole` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TechnologiesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PlannedQuestionIdsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PlannedQuestionCount` int NOT NULL,
  `FollowUpLimit` int NOT NULL,
  `FollowUpsAsked` int NOT NULL,
  `StartedAt` datetime(6) NOT NULL,
  `LastActivityAt` datetime(6) NOT NULL,
  `CompletedAt` datetime(6) DEFAULT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`InterviewSessionId`),
  KEY `IX_InterviewSessions_OrganizationId_StudentId_StartedAt` (`OrganizationId`,`StudentId`,`StartedAt`),
  KEY `IX_InterviewSessions_StudentId_Status` (`StudentId`,`Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(26, 'InterviewAnswers', 'InterviewAnswerId', '`InterviewAnswerId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(26, 'InterviewAnswers', 'InterviewQuestionId', '`InterviewQuestionId` int NOT NULL');
CALL kx_add_column(26, 'InterviewAnswers', 'AnswerText', '`AnswerText` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(26, 'InterviewAnswers', 'IsSkipped', '`IsSkipped` tinyint(1) NOT NULL');
CALL kx_add_column(26, 'InterviewAnswers', 'TimeTakenSeconds', '`TimeTakenSeconds` int DEFAULT NULL');
CALL kx_add_column(26, 'InterviewAnswers', 'SubmittedAt', '`SubmittedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'InterviewEvaluationId', '`InterviewEvaluationId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(26, 'InterviewEvaluations', 'InterviewAnswerId', '`InterviewAnswerId` int NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'RubricScore', '`RubricScore` decimal(5,2) NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'AiScore', '`AiScore` decimal(5,2) DEFAULT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'FinalScore', '`FinalScore` decimal(5,2) NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'CriteriaJson', '`CriteriaJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'MatchedConceptsJson', '`MatchedConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'MissingConceptsJson', '`MissingConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'Feedback', '`Feedback` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(26, 'InterviewEvaluations', 'ScoringVersion', '`ScoringVersion` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'AiProvider', '`AiProvider` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'AiModel', '`AiModel` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'AiPromptVersion', '`AiPromptVersion` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewEvaluations', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'InterviewMentorReviewId', '`InterviewMentorReviewId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(26, 'InterviewMentorReviews', 'InterviewSessionId', '`InterviewSessionId` int NOT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'Comment', '`Comment` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'IsReviewed', '`IsReviewed` tinyint(1) NOT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'RecommendedMode', '`RecommendedMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'RecommendedDifficulty', '`RecommendedDifficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'RecommendedTopic', '`RecommendedTopic` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewMentorReviews', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'InterviewQuestionBankId', '`InterviewQuestionBankId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(26, 'InterviewQuestionBank', 'OrganizationId', '`OrganizationId` int DEFAULT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'Mode', '`Mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'JobRolesJson', '`JobRolesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'Technology', '`Technology` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'Category', '`Category` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'Difficulty', '`Difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'QuestionText', '`QuestionText` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'ExpectedConceptsJson', '`ExpectedConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'RubricJson', '`RubricJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'ReferenceExplanation', '`ReferenceExplanation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(26, 'InterviewQuestionBank', 'FollowUpGuidance', '`FollowUpGuidance` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'Version', '`Version` int NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewQuestionBank', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'InterviewQuestionId', '`InterviewQuestionId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(26, 'InterviewQuestions', 'InterviewSessionId', '`InterviewSessionId` int NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'BankQuestionId', '`BankQuestionId` int DEFAULT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'ParentQuestionId', '`ParentQuestionId` int DEFAULT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'Sequence', '`Sequence` int NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'IsFollowUp', '`IsFollowUp` tinyint(1) NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'QuestionText', '`QuestionText` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'Category', '`Category` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'Technology', '`Technology` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'Difficulty', '`Difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'ExpectedConceptsJson', '`ExpectedConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'RubricJson', '`RubricJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewQuestions', 'ReferenceExplanation', '`ReferenceExplanation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(26, 'InterviewQuestions', 'AskedAt', '`AskedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'InterviewReportId', '`InterviewReportId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(26, 'InterviewReports', 'InterviewSessionId', '`InterviewSessionId` int NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'OverallScore', '`OverallScore` decimal(5,2) NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'RubricAverage', '`RubricAverage` decimal(5,2) NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'AiAverage', '`AiAverage` decimal(5,2) DEFAULT NULL');
CALL kx_add_column(26, 'InterviewReports', 'QuestionsAsked', '`QuestionsAsked` int NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'QuestionsAnswered', '`QuestionsAnswered` int NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'QuestionsSkipped', '`QuestionsSkipped` int NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'CompletionStatus', '`CompletionStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'AreaScoresJson', '`AreaScoresJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'StrongAreasJson', '`StrongAreasJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'WeakAreasJson', '`WeakAreasJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'MissingConceptsJson', '`MissingConceptsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'RecommendedTopicsJson', '`RecommendedTopicsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'ScoringVersion', '`ScoringVersion` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewReports', 'GeneratedAt', '`GeneratedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'InterviewSessionId', '`InterviewSessionId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(26, 'InterviewSessions', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'StudentId', '`StudentId` int NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'Mode', '`Mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'JobRole', '`JobRole` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'Difficulty', '`Difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'TechnologiesJson', '`TechnologiesJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'PlannedQuestionIdsJson', '`PlannedQuestionIdsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'PlannedQuestionCount', '`PlannedQuestionCount` int NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'FollowUpLimit', '`FollowUpLimit` int NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'FollowUpsAsked', '`FollowUpsAsked` int NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'StartedAt', '`StartedAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'LastActivityAt', '`LastActivityAt` datetime(6) NOT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'CompletedAt', '`CompletedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(26, 'InterviewSessions', 'ConcurrencyStamp', '`ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_index(26, 'InterviewAnswers', 'IX_InterviewAnswers_InterviewQuestionId', 1, 'InterviewQuestionId', 'UNIQUE KEY `IX_InterviewAnswers_InterviewQuestionId` (`InterviewQuestionId`)');
CALL kx_add_index(26, 'InterviewEvaluations', 'IX_InterviewEvaluations_InterviewAnswerId', 1, 'InterviewAnswerId', 'UNIQUE KEY `IX_InterviewEvaluations_InterviewAnswerId` (`InterviewAnswerId`)');
CALL kx_add_index(26, 'InterviewMentorReviews', 'IX_InterviewMentorReviews_InterviewSessionId_MentorId', 1, 'InterviewSessionId,MentorId', 'UNIQUE KEY `IX_InterviewMentorReviews_InterviewSessionId_MentorId` (`InterviewSessionId`,`MentorId`)');
CALL kx_add_index(26, 'InterviewMentorReviews', 'IX_InterviewMentorReviews_MentorId', 0, 'MentorId', 'KEY `IX_InterviewMentorReviews_MentorId` (`MentorId`)');
CALL kx_add_index(26, 'InterviewQuestionBank', 'IX_InterviewQuestionBank_Mode_Difficulty_IsActive', 0, 'Mode,Difficulty,IsActive', 'KEY `IX_InterviewQuestionBank_Mode_Difficulty_IsActive` (`Mode`,`Difficulty`,`IsActive`)');
CALL kx_add_index(26, 'InterviewQuestionBank', 'IX_InterviewQuestionBank_OrganizationId', 0, 'OrganizationId', 'KEY `IX_InterviewQuestionBank_OrganizationId` (`OrganizationId`)');
CALL kx_add_index(26, 'InterviewQuestions', 'IX_InterviewQuestions_InterviewSessionId_Sequence', 1, 'InterviewSessionId,Sequence', 'UNIQUE KEY `IX_InterviewQuestions_InterviewSessionId_Sequence` (`InterviewSessionId`,`Sequence`)');
CALL kx_add_index(26, 'InterviewQuestions', 'IX_InterviewQuestions_BankQuestionId', 0, 'BankQuestionId', 'KEY `IX_InterviewQuestions_BankQuestionId` (`BankQuestionId`)');
CALL kx_add_index(26, 'InterviewQuestions', 'IX_InterviewQuestions_ParentQuestionId', 0, 'ParentQuestionId', 'KEY `IX_InterviewQuestions_ParentQuestionId` (`ParentQuestionId`)');
CALL kx_add_index(26, 'InterviewReports', 'IX_InterviewReports_InterviewSessionId', 1, 'InterviewSessionId', 'UNIQUE KEY `IX_InterviewReports_InterviewSessionId` (`InterviewSessionId`)');
CALL kx_add_index(26, 'InterviewSessions', 'IX_InterviewSessions_OrganizationId_StudentId_StartedAt', 0, 'OrganizationId,StudentId,StartedAt', 'KEY `IX_InterviewSessions_OrganizationId_StudentId_StartedAt` (`OrganizationId`,`StudentId`,`StartedAt`)');
CALL kx_add_index(26, 'InterviewSessions', 'IX_InterviewSessions_StudentId_Status', 0, 'StudentId,Status', 'KEY `IX_InterviewSessions_StudentId_Status` (`StudentId`,`Status`)');
CALL kx_add_fk(26, 'InterviewAnswers', 'FK_InterviewAnswers_InterviewQuestions_InterviewQuestionId', 'InterviewQuestionId', 'InterviewQuestions', 'InterviewQuestionId', 'CONSTRAINT `FK_InterviewAnswers_InterviewQuestions_InterviewQuestionId` FOREIGN KEY (`InterviewQuestionId`) REFERENCES `InterviewQuestions` (`InterviewQuestionId`) ON DELETE CASCADE');
CALL kx_add_fk(26, 'InterviewEvaluations', 'FK_InterviewEvaluations_InterviewAnswers_InterviewAnswerId', 'InterviewAnswerId', 'InterviewAnswers', 'InterviewAnswerId', 'CONSTRAINT `FK_InterviewEvaluations_InterviewAnswers_InterviewAnswerId` FOREIGN KEY (`InterviewAnswerId`) REFERENCES `InterviewAnswers` (`InterviewAnswerId`) ON DELETE CASCADE');
CALL kx_add_fk(26, 'InterviewMentorReviews', 'FK_InterviewMentorReviews_InterviewSessions_InterviewSessionId', 'InterviewSessionId', 'InterviewSessions', 'InterviewSessionId', 'CONSTRAINT `FK_InterviewMentorReviews_InterviewSessions_InterviewSessionId` FOREIGN KEY (`InterviewSessionId`) REFERENCES `InterviewSessions` (`InterviewSessionId`) ON DELETE CASCADE');
CALL kx_add_fk(26, 'InterviewMentorReviews', 'FK_InterviewMentorReviews_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_InterviewMentorReviews_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT');
CALL kx_add_fk(26, 'InterviewQuestionBank', 'FK_InterviewQuestionBank_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_InterviewQuestionBank_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(26, 'InterviewQuestions', 'FK_InterviewQuestions_InterviewQuestionBank_BankQuestionId', 'BankQuestionId', 'InterviewQuestionBank', 'InterviewQuestionBankId', 'CONSTRAINT `FK_InterviewQuestions_InterviewQuestionBank_BankQuestionId` FOREIGN KEY (`BankQuestionId`) REFERENCES `InterviewQuestionBank` (`InterviewQuestionBankId`) ON DELETE SET NULL');
CALL kx_add_fk(26, 'InterviewQuestions', 'FK_InterviewQuestions_InterviewQuestions_ParentQuestionId', 'ParentQuestionId', 'InterviewQuestions', 'InterviewQuestionId', 'CONSTRAINT `FK_InterviewQuestions_InterviewQuestions_ParentQuestionId` FOREIGN KEY (`ParentQuestionId`) REFERENCES `InterviewQuestions` (`InterviewQuestionId`) ON DELETE RESTRICT');
CALL kx_add_fk(26, 'InterviewQuestions', 'FK_InterviewQuestions_InterviewSessions_InterviewSessionId', 'InterviewSessionId', 'InterviewSessions', 'InterviewSessionId', 'CONSTRAINT `FK_InterviewQuestions_InterviewSessions_InterviewSessionId` FOREIGN KEY (`InterviewSessionId`) REFERENCES `InterviewSessions` (`InterviewSessionId`) ON DELETE CASCADE');
CALL kx_add_fk(26, 'InterviewReports', 'FK_InterviewReports_InterviewSessions_InterviewSessionId', 'InterviewSessionId', 'InterviewSessions', 'InterviewSessionId', 'CONSTRAINT `FK_InterviewReports_InterviewSessions_InterviewSessionId` FOREIGN KEY (`InterviewSessionId`) REFERENCES `InterviewSessions` (`InterviewSessionId`) ON DELETE CASCADE');
CALL kx_add_fk(26, 'InterviewSessions', 'FK_InterviewSessions_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_InterviewSessions_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(26, 'InterviewSessions', 'FK_InterviewSessions_Students_StudentId', 'StudentId', 'Students', 'StudentId', 'CONSTRAINT `FK_InterviewSessions_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE CASCADE');
CALL kx_begin(26, '20261205165005_AddInterviewCoachFoundation');
CALL kx_record(26, '20261205165005_AddInterviewCoachFoundation');

-- ---------------------------------------------------------------------------
-- [28/43] 20261206050637_AddKiniCopilotConversations
-- ---------------------------------------------------------------------------
CALL kx_create_table(27, 'AssistantConversations', 'CREATE TABLE `AssistantConversations` (
  `AssistantConversationId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Role` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UserKey` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UserId` int DEFAULT NULL,
  `Title` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`AssistantConversationId`),
  KEY `IX_AssistantConversations_OrganizationId_Role_UserKey_UpdatedAt` (`OrganizationId`,`Role`,`UserKey`,`UpdatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(27, 'AssistantMessages', 'CREATE TABLE `AssistantMessages` (
  `AssistantMessageId` int NOT NULL AUTO_INCREMENT,
  `AssistantConversationId` int NOT NULL,
  `Sender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BlocksJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ToolCallsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PageType` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Model` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PromptTokens` int DEFAULT NULL,
  `CompletionTokens` int DEFAULT NULL,
  `CostUsd` decimal(12,6) DEFAULT NULL,
  `Feedback` int NOT NULL,
  `FailureCode` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SupersededAt` datetime(6) DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`AssistantMessageId`),
  KEY `IX_AssistantMessages_AssistantConversationId_CreatedAt` (`AssistantConversationId`,`CreatedAt`),
  KEY `IX_AssistantMessages_CreatedAt` (`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(27, 'AssistantConversations', 'AssistantConversationId', '`AssistantConversationId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(27, 'AssistantConversations', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'Role', '`Role` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'UserKey', '`UserKey` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'UserId', '`UserId` int DEFAULT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'Title', '`Title` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'IsDeleted', '`IsDeleted` tinyint(1) NOT NULL');
CALL kx_add_column(27, 'AssistantConversations', 'DeletedAt', '`DeletedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'AssistantMessageId', '`AssistantMessageId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(27, 'AssistantMessages', 'AssistantConversationId', '`AssistantConversationId` int NOT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'Sender', '`Sender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'Content', '`Content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'BlocksJson', '`BlocksJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(27, 'AssistantMessages', 'ToolCallsJson', '`ToolCallsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(27, 'AssistantMessages', 'PageType', '`PageType` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'Model', '`Model` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'PromptTokens', '`PromptTokens` int DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'CompletionTokens', '`CompletionTokens` int DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'CostUsd', '`CostUsd` decimal(12,6) DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'Feedback', '`Feedback` int NOT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'FailureCode', '`FailureCode` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'SupersededAt', '`SupersededAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(27, 'AssistantMessages', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_index(27, 'AssistantConversations', 'IX_AssistantConversations_OrganizationId_Role_UserKey_UpdatedAt', 0, 'OrganizationId,Role,UserKey,UpdatedAt', 'KEY `IX_AssistantConversations_OrganizationId_Role_UserKey_UpdatedAt` (`OrganizationId`,`Role`,`UserKey`,`UpdatedAt`)');
CALL kx_add_index(27, 'AssistantMessages', 'IX_AssistantMessages_AssistantConversationId_CreatedAt', 0, 'AssistantConversationId,CreatedAt', 'KEY `IX_AssistantMessages_AssistantConversationId_CreatedAt` (`AssistantConversationId`,`CreatedAt`)');
CALL kx_add_index(27, 'AssistantMessages', 'IX_AssistantMessages_CreatedAt', 0, 'CreatedAt', 'KEY `IX_AssistantMessages_CreatedAt` (`CreatedAt`)');
CALL kx_add_fk(27, 'AssistantConversations', 'FK_AssistantConversations_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_AssistantConversations_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(27, 'AssistantMessages', 'FK_AssistantMessages_AssistantConversations_AssistantConversati~', 'AssistantConversationId', 'AssistantConversations', 'AssistantConversationId', 'CONSTRAINT `FK_AssistantMessages_AssistantConversations_AssistantConversati~` FOREIGN KEY (`AssistantConversationId`) REFERENCES `AssistantConversations` (`AssistantConversationId`) ON DELETE CASCADE');
CALL kx_begin(27, '20261206050637_AddKiniCopilotConversations');
CALL kx_record(27, '20261206050637_AddKiniCopilotConversations');

-- ---------------------------------------------------------------------------
-- [29/43] 20261206080547_AddModuleProgressTracking
-- ---------------------------------------------------------------------------
CALL kx_create_table(28, 'BatchModuleAssignments', 'CREATE TABLE `BatchModuleAssignments` (
  `BatchModuleAssignmentId` int NOT NULL AUTO_INCREMENT,
  `BatchId` int NOT NULL,
  `ModuleId` int NOT NULL,
  `MentorId` int NOT NULL,
  `AssignedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AssignedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`BatchModuleAssignmentId`),
  UNIQUE KEY `IX_BatchModuleAssignments_BatchId_ModuleId` (`BatchId`,`ModuleId`),
  KEY `IX_BatchModuleAssignments_MentorId` (`MentorId`),
  KEY `IX_BatchModuleAssignments_ModuleId` (`ModuleId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(28, 'ClassCompletionReportTopics', 'CREATE TABLE `ClassCompletionReportTopics` (
  `ClassCompletionReportTopicId` int NOT NULL AUTO_INCREMENT,
  `ClassCompletionReportId` int NOT NULL,
  `TopicId` int NOT NULL,
  PRIMARY KEY (`ClassCompletionReportTopicId`),
  UNIQUE KEY `IX_ClassCompletionReportTopics_ClassCompletionReportId_TopicId` (`ClassCompletionReportId`,`TopicId`),
  KEY `IX_ClassCompletionReportTopics_TopicId` (`TopicId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(28, 'ClassCompletionReports', 'CREATE TABLE `ClassCompletionReports` (
  `ClassCompletionReportId` int NOT NULL AUTO_INCREMENT,
  `LiveClassId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `BatchId` int NOT NULL,
  `ModuleId` int NOT NULL,
  `MentorId` int NOT NULL,
  `ClassType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Remarks` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ModuleStatusAfter` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SubmittedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SubmittedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`ClassCompletionReportId`),
  UNIQUE KEY `IX_ClassCompletionReports_LiveClassId` (`LiveClassId`),
  KEY `IX_ClassCompletionReports_BatchId_ModuleId` (`BatchId`,`ModuleId`),
  KEY `IX_ClassCompletionReports_MentorId` (`MentorId`),
  KEY `IX_ClassCompletionReports_ModuleId` (`ModuleId`),
  KEY `IX_ClassCompletionReports_OrganizationId_SubmittedAtUtc` (`OrganizationId`,`SubmittedAtUtc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(28, 'CourseSyllabusVersionModules', 'CREATE TABLE `CourseSyllabusVersionModules` (
  `SyllabusVersionModuleId` int NOT NULL AUTO_INCREMENT,
  `SyllabusVersionId` int NOT NULL,
  `ModuleId` int NOT NULL,
  `SequenceNumber` int NOT NULL,
  PRIMARY KEY (`SyllabusVersionModuleId`),
  UNIQUE KEY `IX_CourseSyllabusVersionModules_SyllabusVersionId_ModuleId` (`SyllabusVersionId`,`ModuleId`),
  KEY `IX_CourseSyllabusVersionModules_ModuleId` (`ModuleId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(28, 'CourseSyllabusVersions', 'CREATE TABLE `CourseSyllabusVersions` (
  `SyllabusVersionId` int NOT NULL AUTO_INCREMENT,
  `CourseId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `VersionNumber` int NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Notes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL,
  `SubmittedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SubmittedAtUtc` datetime(6) DEFAULT NULL,
  `ApprovedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ApprovedAtUtc` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`SyllabusVersionId`),
  UNIQUE KEY `IX_CourseSyllabusVersions_CourseId_VersionNumber` (`CourseId`,`VersionNumber`),
  KEY `IX_CourseSyllabusVersions_OrganizationId_Status` (`OrganizationId`,`Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(28, 'ModuleProgressAuditLogs', 'CREATE TABLE `ModuleProgressAuditLogs` (
  `ModuleProgressAuditLogId` bigint NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EntityType` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EntityId` int NOT NULL,
  `Action` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Details` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`ModuleProgressAuditLogId`),
  KEY `IX_ModuleProgressAuditLogs_EntityType_EntityId` (`EntityType`,`EntityId`),
  KEY `IX_ModuleProgressAuditLogs_OrganizationId_AtUtc` (`OrganizationId`,`AtUtc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(28, 'StudentModuleProgress', 'CREATE TABLE `StudentModuleProgress` (
  `StudentModuleProgressId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `StudentId` int NOT NULL,
  `BatchId` int NOT NULL,
  `ModuleId` int NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CoveredMandatoryTopics` int NOT NULL,
  `RequiredMandatoryTopics` int NOT NULL,
  `CompletedAtUtc` datetime(6) DEFAULT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`StudentModuleProgressId`),
  UNIQUE KEY `IX_StudentModuleProgress_StudentId_BatchId_ModuleId` (`StudentId`,`BatchId`,`ModuleId`),
  KEY `IX_StudentModuleProgress_BatchId` (`BatchId`),
  KEY `IX_StudentModuleProgress_ModuleId` (`ModuleId`),
  KEY `IX_StudentModuleProgress_OrganizationId_BatchId` (`OrganizationId`,`BatchId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(28, 'BatchModuleAssignments', 'BatchModuleAssignmentId', '`BatchModuleAssignmentId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(28, 'BatchModuleAssignments', 'BatchId', '`BatchId` int NOT NULL');
CALL kx_add_column(28, 'BatchModuleAssignments', 'ModuleId', '`ModuleId` int NOT NULL');
CALL kx_add_column(28, 'BatchModuleAssignments', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(28, 'BatchModuleAssignments', 'AssignedBy', '`AssignedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'BatchModuleAssignments', 'AssignedAtUtc', '`AssignedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(28, 'BatchModuleCompletions', 'ConcurrencyVersion', '`ConcurrencyVersion` int NOT NULL DEFAULT ''0''');
CALL kx_add_column(28, 'BatchModuleCompletions', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Pending''');
CALL kx_add_column(28, 'BatchModuleCompletions', 'SyllabusVersionId', '`SyllabusVersionId` int DEFAULT NULL');
CALL kx_add_column(28, 'Batches', 'SyllabusVersionId', '`SyllabusVersionId` int DEFAULT NULL');
CALL kx_add_column(28, 'ClassCompletionReportTopics', 'ClassCompletionReportTopicId', '`ClassCompletionReportTopicId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(28, 'ClassCompletionReportTopics', 'ClassCompletionReportId', '`ClassCompletionReportId` int NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReportTopics', 'TopicId', '`TopicId` int NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'ClassCompletionReportId', '`ClassCompletionReportId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(28, 'ClassCompletionReports', 'LiveClassId', '`LiveClassId` int NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'BatchId', '`BatchId` int NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'ModuleId', '`ModuleId` int NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'ClassType', '`ClassType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'Status', '`Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'Remarks', '`Remarks` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'ModuleStatusAfter', '`ModuleStatusAfter` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'SubmittedBy', '`SubmittedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'ClassCompletionReports', 'SubmittedAtUtc', '`SubmittedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(28, 'CourseModules', 'EstimatedDurationMinutes', '`EstimatedDurationMinutes` int DEFAULT NULL');
CALL kx_add_column(28, 'CourseModules', 'IsArchived', '`IsArchived` tinyint(1) NOT NULL DEFAULT ''0''');
CALL kx_add_column(28, 'CourseSyllabusVersionModules', 'SyllabusVersionModuleId', '`SyllabusVersionModuleId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(28, 'CourseSyllabusVersionModules', 'SyllabusVersionId', '`SyllabusVersionId` int NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersionModules', 'ModuleId', '`ModuleId` int NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersionModules', 'SequenceNumber', '`SequenceNumber` int NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'SyllabusVersionId', '`SyllabusVersionId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'CourseId', '`CourseId` int NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'VersionNumber', '`VersionNumber` int NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'Notes', '`Notes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'CreatedBy', '`CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'CreatedAtUtc', '`CreatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'SubmittedBy', '`SubmittedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'SubmittedAtUtc', '`SubmittedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'ApprovedBy', '`ApprovedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(28, 'CourseSyllabusVersions', 'ApprovedAtUtc', '`ApprovedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(28, 'CourseTopics', 'IsArchived', '`IsArchived` tinyint(1) NOT NULL DEFAULT ''0''');
CALL kx_add_column(28, 'CourseTopics', 'IsMandatory', '`IsMandatory` tinyint(1) NOT NULL DEFAULT ''1''');
CALL kx_add_column(28, 'LiveClasses', 'ClassType', '`ClassType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Regular''');
CALL kx_add_column(28, 'LiveClasses', 'TopicId', '`TopicId` int DEFAULT NULL');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'ModuleProgressAuditLogId', '`ModuleProgressAuditLogId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'EntityType', '`EntityType` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'EntityId', '`EntityId` int NOT NULL');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'Action', '`Action` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'Details', '`Details` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'Actor', '`Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'ModuleProgressAuditLogs', 'AtUtc', '`AtUtc` datetime(6) NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'StudentModuleProgressId', '`StudentModuleProgressId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(28, 'StudentModuleProgress', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'StudentId', '`StudentId` int NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'BatchId', '`BatchId` int NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'ModuleId', '`ModuleId` int NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'CoveredMandatoryTopics', '`CoveredMandatoryTopics` int NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'RequiredMandatoryTopics', '`RequiredMandatoryTopics` int NOT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'CompletedAtUtc', '`CompletedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(28, 'StudentModuleProgress', 'UpdatedAtUtc', '`UpdatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_index(28, 'BatchModuleAssignments', 'IX_BatchModuleAssignments_BatchId_ModuleId', 1, 'BatchId,ModuleId', 'UNIQUE KEY `IX_BatchModuleAssignments_BatchId_ModuleId` (`BatchId`,`ModuleId`)');
CALL kx_add_index(28, 'BatchModuleAssignments', 'IX_BatchModuleAssignments_MentorId', 0, 'MentorId', 'KEY `IX_BatchModuleAssignments_MentorId` (`MentorId`)');
CALL kx_add_index(28, 'BatchModuleAssignments', 'IX_BatchModuleAssignments_ModuleId', 0, 'ModuleId', 'KEY `IX_BatchModuleAssignments_ModuleId` (`ModuleId`)');
CALL kx_add_index(28, 'Batches', 'IX_Batches_SyllabusVersionId', 0, 'SyllabusVersionId', 'KEY `IX_Batches_SyllabusVersionId` (`SyllabusVersionId`)');
CALL kx_add_index(28, 'ClassCompletionReportTopics', 'IX_ClassCompletionReportTopics_ClassCompletionReportId_TopicId', 1, 'ClassCompletionReportId,TopicId', 'UNIQUE KEY `IX_ClassCompletionReportTopics_ClassCompletionReportId_TopicId` (`ClassCompletionReportId`,`TopicId`)');
CALL kx_add_index(28, 'ClassCompletionReportTopics', 'IX_ClassCompletionReportTopics_TopicId', 0, 'TopicId', 'KEY `IX_ClassCompletionReportTopics_TopicId` (`TopicId`)');
CALL kx_add_index(28, 'ClassCompletionReports', 'IX_ClassCompletionReports_LiveClassId', 1, 'LiveClassId', 'UNIQUE KEY `IX_ClassCompletionReports_LiveClassId` (`LiveClassId`)');
CALL kx_add_index(28, 'ClassCompletionReports', 'IX_ClassCompletionReports_BatchId_ModuleId', 0, 'BatchId,ModuleId', 'KEY `IX_ClassCompletionReports_BatchId_ModuleId` (`BatchId`,`ModuleId`)');
CALL kx_add_index(28, 'ClassCompletionReports', 'IX_ClassCompletionReports_MentorId', 0, 'MentorId', 'KEY `IX_ClassCompletionReports_MentorId` (`MentorId`)');
CALL kx_add_index(28, 'ClassCompletionReports', 'IX_ClassCompletionReports_ModuleId', 0, 'ModuleId', 'KEY `IX_ClassCompletionReports_ModuleId` (`ModuleId`)');
CALL kx_add_index(28, 'ClassCompletionReports', 'IX_ClassCompletionReports_OrganizationId_SubmittedAtUtc', 0, 'OrganizationId,SubmittedAtUtc', 'KEY `IX_ClassCompletionReports_OrganizationId_SubmittedAtUtc` (`OrganizationId`,`SubmittedAtUtc`)');
CALL kx_add_index(28, 'CourseSyllabusVersionModules', 'IX_CourseSyllabusVersionModules_SyllabusVersionId_ModuleId', 1, 'SyllabusVersionId,ModuleId', 'UNIQUE KEY `IX_CourseSyllabusVersionModules_SyllabusVersionId_ModuleId` (`SyllabusVersionId`,`ModuleId`)');
CALL kx_add_index(28, 'CourseSyllabusVersionModules', 'IX_CourseSyllabusVersionModules_ModuleId', 0, 'ModuleId', 'KEY `IX_CourseSyllabusVersionModules_ModuleId` (`ModuleId`)');
CALL kx_add_index(28, 'CourseSyllabusVersions', 'IX_CourseSyllabusVersions_CourseId_VersionNumber', 1, 'CourseId,VersionNumber', 'UNIQUE KEY `IX_CourseSyllabusVersions_CourseId_VersionNumber` (`CourseId`,`VersionNumber`)');
CALL kx_add_index(28, 'CourseSyllabusVersions', 'IX_CourseSyllabusVersions_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_CourseSyllabusVersions_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_index(28, 'LiveClasses', 'IX_LiveClasses_TopicId', 0, 'TopicId', 'KEY `IX_LiveClasses_TopicId` (`TopicId`)');
CALL kx_add_index(28, 'ModuleProgressAuditLogs', 'IX_ModuleProgressAuditLogs_EntityType_EntityId', 0, 'EntityType,EntityId', 'KEY `IX_ModuleProgressAuditLogs_EntityType_EntityId` (`EntityType`,`EntityId`)');
CALL kx_add_index(28, 'ModuleProgressAuditLogs', 'IX_ModuleProgressAuditLogs_OrganizationId_AtUtc', 0, 'OrganizationId,AtUtc', 'KEY `IX_ModuleProgressAuditLogs_OrganizationId_AtUtc` (`OrganizationId`,`AtUtc`)');
CALL kx_add_index(28, 'StudentModuleProgress', 'IX_StudentModuleProgress_StudentId_BatchId_ModuleId', 1, 'StudentId,BatchId,ModuleId', 'UNIQUE KEY `IX_StudentModuleProgress_StudentId_BatchId_ModuleId` (`StudentId`,`BatchId`,`ModuleId`)');
CALL kx_add_index(28, 'StudentModuleProgress', 'IX_StudentModuleProgress_BatchId', 0, 'BatchId', 'KEY `IX_StudentModuleProgress_BatchId` (`BatchId`)');
CALL kx_add_index(28, 'StudentModuleProgress', 'IX_StudentModuleProgress_ModuleId', 0, 'ModuleId', 'KEY `IX_StudentModuleProgress_ModuleId` (`ModuleId`)');
CALL kx_add_index(28, 'StudentModuleProgress', 'IX_StudentModuleProgress_OrganizationId_BatchId', 0, 'OrganizationId,BatchId', 'KEY `IX_StudentModuleProgress_OrganizationId_BatchId` (`OrganizationId`,`BatchId`)');
CALL kx_add_fk(28, 'BatchModuleAssignments', 'FK_BatchModuleAssignments_Batches_BatchId', 'BatchId', 'Batches', 'BatchId', 'CONSTRAINT `FK_BatchModuleAssignments_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE CASCADE');
CALL kx_add_fk(28, 'BatchModuleAssignments', 'FK_BatchModuleAssignments_CourseModules_ModuleId', 'ModuleId', 'CourseModules', 'ModuleId', 'CONSTRAINT `FK_BatchModuleAssignments_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `CourseModules` (`ModuleId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'BatchModuleAssignments', 'FK_BatchModuleAssignments_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_BatchModuleAssignments_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'Batches', 'FK_Batches_CourseSyllabusVersions_SyllabusVersionId', 'SyllabusVersionId', 'CourseSyllabusVersions', 'SyllabusVersionId', 'CONSTRAINT `FK_Batches_CourseSyllabusVersions_SyllabusVersionId` FOREIGN KEY (`SyllabusVersionId`) REFERENCES `CourseSyllabusVersions` (`SyllabusVersionId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'ClassCompletionReportTopics', 'FK_ClassCompletionReportTopics_ClassCompletionReports_ClassComp~', 'ClassCompletionReportId', 'ClassCompletionReports', 'ClassCompletionReportId', 'CONSTRAINT `FK_ClassCompletionReportTopics_ClassCompletionReports_ClassComp~` FOREIGN KEY (`ClassCompletionReportId`) REFERENCES `ClassCompletionReports` (`ClassCompletionReportId`) ON DELETE CASCADE');
CALL kx_add_fk(28, 'ClassCompletionReportTopics', 'FK_ClassCompletionReportTopics_CourseTopics_TopicId', 'TopicId', 'CourseTopics', 'TopicId', 'CONSTRAINT `FK_ClassCompletionReportTopics_CourseTopics_TopicId` FOREIGN KEY (`TopicId`) REFERENCES `CourseTopics` (`TopicId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'ClassCompletionReports', 'FK_ClassCompletionReports_Batches_BatchId', 'BatchId', 'Batches', 'BatchId', 'CONSTRAINT `FK_ClassCompletionReports_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'ClassCompletionReports', 'FK_ClassCompletionReports_CourseModules_ModuleId', 'ModuleId', 'CourseModules', 'ModuleId', 'CONSTRAINT `FK_ClassCompletionReports_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `CourseModules` (`ModuleId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'ClassCompletionReports', 'FK_ClassCompletionReports_LiveClasses_LiveClassId', 'LiveClassId', 'LiveClasses', 'LiveClassId', 'CONSTRAINT `FK_ClassCompletionReports_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `LiveClasses` (`LiveClassId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'ClassCompletionReports', 'FK_ClassCompletionReports_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_ClassCompletionReports_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'CourseSyllabusVersionModules', 'FK_CourseSyllabusVersionModules_CourseModules_ModuleId', 'ModuleId', 'CourseModules', 'ModuleId', 'CONSTRAINT `FK_CourseSyllabusVersionModules_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `CourseModules` (`ModuleId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'CourseSyllabusVersionModules', 'FK_CourseSyllabusVersionModules_CourseSyllabusVersions_Syllabus~', 'SyllabusVersionId', 'CourseSyllabusVersions', 'SyllabusVersionId', 'CONSTRAINT `FK_CourseSyllabusVersionModules_CourseSyllabusVersions_Syllabus~` FOREIGN KEY (`SyllabusVersionId`) REFERENCES `CourseSyllabusVersions` (`SyllabusVersionId`) ON DELETE CASCADE');
CALL kx_add_fk(28, 'CourseSyllabusVersions', 'FK_CourseSyllabusVersions_Courses_CourseId', 'CourseId', 'Courses', 'CourseId', 'CONSTRAINT `FK_CourseSyllabusVersions_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'CourseSyllabusVersions', 'FK_CourseSyllabusVersions_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_CourseSyllabusVersions_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'LiveClasses', 'FK_LiveClasses_CourseTopics_TopicId', 'TopicId', 'CourseTopics', 'TopicId', 'CONSTRAINT `FK_LiveClasses_CourseTopics_TopicId` FOREIGN KEY (`TopicId`) REFERENCES `CourseTopics` (`TopicId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'StudentModuleProgress', 'FK_StudentModuleProgress_Batches_BatchId', 'BatchId', 'Batches', 'BatchId', 'CONSTRAINT `FK_StudentModuleProgress_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'StudentModuleProgress', 'FK_StudentModuleProgress_CourseModules_ModuleId', 'ModuleId', 'CourseModules', 'ModuleId', 'CONSTRAINT `FK_StudentModuleProgress_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `CourseModules` (`ModuleId`) ON DELETE RESTRICT');
CALL kx_add_fk(28, 'StudentModuleProgress', 'FK_StudentModuleProgress_Students_StudentId', 'StudentId', 'Students', 'StudentId', 'CONSTRAINT `FK_StudentModuleProgress_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE CASCADE');
CALL kx_begin(28, '20261206080547_AddModuleProgressTracking');
CALL kx_data(28, 'INSERT INTO CourseSyllabusVersions (CourseId, OrganizationId, VersionNumber, Status, Notes, CreatedBy, CreatedAtUtc, ApprovedBy, ApprovedAtUtc)
SELECT c.CourseId, c.OrganizationId, 1, ''Published'',
       ''Created from the existing syllabus when module progress tracking was introduced.'',
       ''system:migration'', UTC_TIMESTAMP(6), ''system:migration'', UTC_TIMESTAMP(6)
FROM Courses c
WHERE EXISTS (SELECT 1 FROM CourseModules m WHERE m.CourseId = c.CourseId)
  AND NOT EXISTS (SELECT 1 FROM CourseSyllabusVersions v WHERE v.CourseId = c.CourseId)');
CALL kx_data(28, 'INSERT INTO CourseSyllabusVersionModules (SyllabusVersionId, ModuleId, SequenceNumber)
SELECT v.SyllabusVersionId, m.ModuleId,
       ROW_NUMBER() OVER (PARTITION BY m.CourseId ORDER BY m.ModuleNumber, m.ModuleId)
FROM CourseModules m
JOIN CourseSyllabusVersions v ON v.CourseId = m.CourseId AND v.VersionNumber = 1');
CALL kx_data(28, 'UPDATE Batches b
JOIN CourseSyllabusVersions v ON v.CourseId = b.CourseId AND v.VersionNumber = 1
SET b.SyllabusVersionId = v.SyllabusVersionId
WHERE b.SyllabusVersionId IS NULL');
CALL kx_data(28, 'UPDATE BatchModuleCompletions
SET Status = CASE WHEN IsCompleted = 1 THEN ''Completed'' ELSE ''Pending'' END');
CALL kx_record(28, '20261206080547_AddModuleProgressTracking');

-- ---------------------------------------------------------------------------
-- [30/43] 20261207055654_AddPublicAssistant
-- ---------------------------------------------------------------------------
CALL kx_create_table(29, 'PublicAssistantFaqs', 'CREATE TABLE `PublicAssistantFaqs` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Question` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Answer` varchar(1500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsPublished` tinyint(1) NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_PublicAssistantFaqs_OrganizationId_SortOrder` (`OrganizationId`,`SortOrder`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(29, 'PublicAssistantMessages', 'CREATE TABLE `PublicAssistantMessages` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `SessionId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Sender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CardsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Intent` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Model` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PromptTokens` int DEFAULT NULL,
  `CompletionTokens` int DEFAULT NULL,
  `CostUsd` decimal(12,6) DEFAULT NULL,
  `FailureCode` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Feedback` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_PublicAssistantMessages_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_PublicAssistantMessages_SessionId_CreatedAt` (`SessionId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(29, 'PublicAssistantSessions', 'CREATE TABLE `PublicAssistantSessions` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `TokenHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `VisitorHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `LastActiveAt` datetime(6) NOT NULL,
  `MessageCount` int NOT NULL,
  `LeadCount` int NOT NULL,
  `EnquiryId` int DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_PublicAssistantSessions_TokenHash` (`TokenHash`),
  KEY `IX_PublicAssistantSessions_EnquiryId` (`EnquiryId`),
  KEY `IX_PublicAssistantSessions_OrganizationId_LastActiveAt` (`OrganizationId`,`LastActiveAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(29, 'PublicAssistantSettings', 'CREATE TABLE `PublicAssistantSettings` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `IsEnabled` tinyint(1) NOT NULL,
  `AssistantName` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Subtitle` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `WelcomeMessage` varchar(400) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Placeholder` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PrimaryColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AccentColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SuggestedQuestionsJson` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AdmissionInfo` varchar(3000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `LeadCaptureEnabled` tinyint(1) NOT NULL,
  `ShowSyllabus` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `UpdatedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_PublicAssistantSettings_OrganizationId` (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'Question', '`Question` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'Answer', '`Answer` varchar(1500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'IsPublished', '`IsPublished` tinyint(1) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'SortOrder', '`SortOrder` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantFaqs', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(29, 'PublicAssistantMessages', 'SessionId', '`SessionId` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'Sender', '`Sender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'Content', '`Content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'CardsJson', '`CardsJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(29, 'PublicAssistantMessages', 'Intent', '`Intent` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'Model', '`Model` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'PromptTokens', '`PromptTokens` int DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'CompletionTokens', '`CompletionTokens` int DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'CostUsd', '`CostUsd` decimal(12,6) DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'FailureCode', '`FailureCode` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'Feedback', '`Feedback` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantMessages', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(29, 'PublicAssistantSessions', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'TokenHash', '`TokenHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'VisitorHash', '`VisitorHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'LastActiveAt', '`LastActiveAt` datetime(6) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'MessageCount', '`MessageCount` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'LeadCount', '`LeadCount` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSessions', 'EnquiryId', '`EnquiryId` int DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'Id', '`Id` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(29, 'PublicAssistantSettings', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'IsEnabled', '`IsEnabled` tinyint(1) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'AssistantName', '`AssistantName` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'Subtitle', '`Subtitle` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'WelcomeMessage', '`WelcomeMessage` varchar(400) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'Placeholder', '`Placeholder` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'PrimaryColor', '`PrimaryColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'AccentColor', '`AccentColor` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'SuggestedQuestionsJson', '`SuggestedQuestionsJson` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'AdmissionInfo', '`AdmissionInfo` varchar(3000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'LeadCaptureEnabled', '`LeadCaptureEnabled` tinyint(1) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'ShowSyllabus', '`ShowSyllabus` tinyint(1) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'UpdatedAt', '`UpdatedAt` datetime(6) NOT NULL');
CALL kx_add_column(29, 'PublicAssistantSettings', 'UpdatedBy', '`UpdatedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(29, 'PublicAssistantFaqs', 'IX_PublicAssistantFaqs_OrganizationId_SortOrder', 0, 'OrganizationId,SortOrder', 'KEY `IX_PublicAssistantFaqs_OrganizationId_SortOrder` (`OrganizationId`,`SortOrder`)');
CALL kx_add_index(29, 'PublicAssistantMessages', 'IX_PublicAssistantMessages_OrganizationId_CreatedAt', 0, 'OrganizationId,CreatedAt', 'KEY `IX_PublicAssistantMessages_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`)');
CALL kx_add_index(29, 'PublicAssistantMessages', 'IX_PublicAssistantMessages_SessionId_CreatedAt', 0, 'SessionId,CreatedAt', 'KEY `IX_PublicAssistantMessages_SessionId_CreatedAt` (`SessionId`,`CreatedAt`)');
CALL kx_add_index(29, 'PublicAssistantSessions', 'IX_PublicAssistantSessions_TokenHash', 1, 'TokenHash', 'UNIQUE KEY `IX_PublicAssistantSessions_TokenHash` (`TokenHash`)');
CALL kx_add_index(29, 'PublicAssistantSessions', 'IX_PublicAssistantSessions_EnquiryId', 0, 'EnquiryId', 'KEY `IX_PublicAssistantSessions_EnquiryId` (`EnquiryId`)');
CALL kx_add_index(29, 'PublicAssistantSessions', 'IX_PublicAssistantSessions_OrganizationId_LastActiveAt', 0, 'OrganizationId,LastActiveAt', 'KEY `IX_PublicAssistantSessions_OrganizationId_LastActiveAt` (`OrganizationId`,`LastActiveAt`)');
CALL kx_add_index(29, 'PublicAssistantSettings', 'IX_PublicAssistantSettings_OrganizationId', 1, 'OrganizationId', 'UNIQUE KEY `IX_PublicAssistantSettings_OrganizationId` (`OrganizationId`)');
CALL kx_add_fk(29, 'PublicAssistantFaqs', 'FK_PublicAssistantFaqs_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_PublicAssistantFaqs_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE');
CALL kx_add_fk(29, 'PublicAssistantMessages', 'FK_PublicAssistantMessages_PublicAssistantSessions_SessionId', 'SessionId', 'PublicAssistantSessions', 'Id', 'CONSTRAINT `FK_PublicAssistantMessages_PublicAssistantSessions_SessionId` FOREIGN KEY (`SessionId`) REFERENCES `PublicAssistantSessions` (`Id`) ON DELETE CASCADE');
CALL kx_add_fk(29, 'PublicAssistantSessions', 'FK_PublicAssistantSessions_get_in_touches_EnquiryId', 'EnquiryId', 'get_in_touches', 'Id', 'CONSTRAINT `FK_PublicAssistantSessions_get_in_touches_EnquiryId` FOREIGN KEY (`EnquiryId`) REFERENCES `get_in_touches` (`Id`) ON DELETE SET NULL');
CALL kx_add_fk(29, 'PublicAssistantSessions', 'FK_PublicAssistantSessions_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_PublicAssistantSessions_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(29, 'PublicAssistantSettings', 'FK_PublicAssistantSettings_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_PublicAssistantSettings_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE');
CALL kx_begin(29, '20261207055654_AddPublicAssistant');
CALL kx_record(29, '20261207055654_AddPublicAssistant');

-- ---------------------------------------------------------------------------
-- [31/43] 20261210165742_AddCoursePlanningAvailability
-- ---------------------------------------------------------------------------
CALL kx_create_table(30, 'MentorAvailabilityExceptions', 'CREATE TABLE `MentorAvailabilityExceptions` (
  `MentorAvailabilityExceptionId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `MentorId` int NOT NULL,
  `Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StartDate` datetime(6) NOT NULL,
  `EndDate` datetime(6) NOT NULL,
  `StartTime` time(6) DEFAULT NULL,
  `EndTime` time(6) DEFAULT NULL,
  `Reason` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL,
  `CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MentorAvailabilityExceptionId`),
  KEY `IX_MentorAvailabilityExceptions_MentorId` (`MentorId`),
  KEY `IX_MentorAvailabilityExceptions_OrganizationId_MentorId_StartDa~` (`OrganizationId`,`MentorId`,`StartDate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(30, 'MentorAvailabilitySlots', 'CREATE TABLE `MentorAvailabilitySlots` (
  `MentorAvailabilitySlotId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `MentorId` int NOT NULL,
  `DayOfWeek` int NOT NULL,
  `StartTime` time(6) NOT NULL,
  `EndTime` time(6) NOT NULL,
  `Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MentorAvailabilitySlotId`),
  KEY `IX_MentorAvailabilitySlots_MentorId` (`MentorId`),
  KEY `IX_MentorAvailabilitySlots_OrganizationId_MentorId_DayOfWeek` (`OrganizationId`,`MentorId`,`DayOfWeek`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(30, 'CourseModules', 'PlannedClassCount', '`PlannedClassCount` int DEFAULT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'MentorAvailabilityExceptionId', '`MentorAvailabilityExceptionId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'Kind', '`Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'StartDate', '`StartDate` datetime(6) NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'EndDate', '`EndDate` datetime(6) NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'StartTime', '`StartTime` time(6) DEFAULT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'EndTime', '`EndTime` time(6) DEFAULT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'Reason', '`Reason` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'CreatedAtUtc', '`CreatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilityExceptions', 'CreatedBy', '`CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'MentorAvailabilitySlotId', '`MentorAvailabilitySlotId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'DayOfWeek', '`DayOfWeek` int NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'StartTime', '`StartTime` time(6) NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'EndTime', '`EndTime` time(6) NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'Kind', '`Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'UpdatedAtUtc', '`UpdatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(30, 'MentorAvailabilitySlots', 'UpdatedBy', '`UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_index(30, 'MentorAvailabilityExceptions', 'IX_MentorAvailabilityExceptions_MentorId', 0, 'MentorId', 'KEY `IX_MentorAvailabilityExceptions_MentorId` (`MentorId`)');
CALL kx_add_index(30, 'MentorAvailabilityExceptions', 'IX_MentorAvailabilityExceptions_OrganizationId_MentorId_StartDa~', 0, 'OrganizationId,MentorId,StartDate', 'KEY `IX_MentorAvailabilityExceptions_OrganizationId_MentorId_StartDa~` (`OrganizationId`,`MentorId`,`StartDate`)');
CALL kx_add_index(30, 'MentorAvailabilitySlots', 'IX_MentorAvailabilitySlots_MentorId', 0, 'MentorId', 'KEY `IX_MentorAvailabilitySlots_MentorId` (`MentorId`)');
CALL kx_add_index(30, 'MentorAvailabilitySlots', 'IX_MentorAvailabilitySlots_OrganizationId_MentorId_DayOfWeek', 0, 'OrganizationId,MentorId,DayOfWeek', 'KEY `IX_MentorAvailabilitySlots_OrganizationId_MentorId_DayOfWeek` (`OrganizationId`,`MentorId`,`DayOfWeek`)');
CALL kx_add_fk(30, 'MentorAvailabilityExceptions', 'FK_MentorAvailabilityExceptions_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_MentorAvailabilityExceptions_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE CASCADE');
CALL kx_add_fk(30, 'MentorAvailabilitySlots', 'FK_MentorAvailabilitySlots_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_MentorAvailabilitySlots_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE CASCADE');
CALL kx_begin(30, '20261210165742_AddCoursePlanningAvailability');
CALL kx_record(30, '20261210165742_AddCoursePlanningAvailability');

-- ---------------------------------------------------------------------------
-- [32/43] 20261210172359_AddClassScheduling
-- ---------------------------------------------------------------------------
CALL kx_create_table(31, 'LiveClassScheduleChanges', 'CREATE TABLE `LiveClassScheduleChanges` (
  `LiveClassScheduleChangeId` int NOT NULL AUTO_INCREMENT,
  `LiveClassId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `ChangeType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromDate` datetime(6) DEFAULT NULL,
  `FromStartTime` time(6) DEFAULT NULL,
  `FromEndTime` time(6) DEFAULT NULL,
  `ToDate` datetime(6) DEFAULT NULL,
  `ToStartTime` time(6) DEFAULT NULL,
  `ToEndTime` time(6) DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ChangedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ChangedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`LiveClassScheduleChangeId`),
  KEY `IX_LiveClassScheduleChanges_LiveClassId` (`LiveClassId`),
  KEY `IX_LiveClassScheduleChanges_OrganizationId_ChangedAtUtc` (`OrganizationId`,`ChangedAtUtc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'LiveClassScheduleChangeId', '`LiveClassScheduleChangeId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'LiveClassId', '`LiveClassId` int NOT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'ChangeType', '`ChangeType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'FromDate', '`FromDate` datetime(6) DEFAULT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'FromStartTime', '`FromStartTime` time(6) DEFAULT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'FromEndTime', '`FromEndTime` time(6) DEFAULT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'ToDate', '`ToDate` datetime(6) DEFAULT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'ToStartTime', '`ToStartTime` time(6) DEFAULT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'ToEndTime', '`ToEndTime` time(6) DEFAULT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'ChangedBy', '`ChangedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(31, 'LiveClassScheduleChanges', 'ChangedAtUtc', '`ChangedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(31, 'LiveClasses', 'Classroom', '`Classroom` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(31, 'LiveClasses', 'DeliveryMode', '`DeliveryMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Online''');
CALL kx_add_column(31, 'LiveClasses', 'ScheduleVersion', '`ScheduleVersion` int NOT NULL DEFAULT ''0''');
CALL kx_add_column(31, 'LiveClasses', 'SeriesId', '`SeriesId` varchar(36) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(31, 'LiveClassScheduleChanges', 'IX_LiveClassScheduleChanges_LiveClassId', 0, 'LiveClassId', 'KEY `IX_LiveClassScheduleChanges_LiveClassId` (`LiveClassId`)');
CALL kx_add_index(31, 'LiveClassScheduleChanges', 'IX_LiveClassScheduleChanges_OrganizationId_ChangedAtUtc', 0, 'OrganizationId,ChangedAtUtc', 'KEY `IX_LiveClassScheduleChanges_OrganizationId_ChangedAtUtc` (`OrganizationId`,`ChangedAtUtc`)');
CALL kx_add_fk(31, 'LiveClassScheduleChanges', 'FK_LiveClassScheduleChanges_LiveClasses_LiveClassId', 'LiveClassId', 'LiveClasses', 'LiveClassId', 'CONSTRAINT `FK_LiveClassScheduleChanges_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `LiveClasses` (`LiveClassId`) ON DELETE CASCADE');
CALL kx_begin(31, '20261210172359_AddClassScheduling');
CALL kx_record(31, '20261210172359_AddClassScheduling');

-- ---------------------------------------------------------------------------
-- [33/43] 20261210174515_AddClassSessions
-- ---------------------------------------------------------------------------
CALL kx_create_table(32, 'ClassSessions', 'CREATE TABLE `ClassSessions` (
  `ClassSessionId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `LiveClassId` int NOT NULL,
  `MentorId` int NOT NULL,
  `ActiveMentorId` int DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Verification` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Flags` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `StartedAtUtc` datetime(6) NOT NULL,
  `EndedAtUtc` datetime(6) DEFAULT NULL,
  `ScheduledMinutes` int NOT NULL,
  `ActualMinutes` int DEFAULT NULL,
  `CreditedMinutes` int NOT NULL,
  `Notes` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Homework` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `FollowUpRequired` tinyint(1) NOT NULL,
  `StartIp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `StartDevice` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `EndIp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `EndDevice` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `StartedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EndedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedAtUtc` datetime(6) DEFAULT NULL,
  `ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`ClassSessionId`),
  UNIQUE KEY `IX_ClassSessions_LiveClassId` (`LiveClassId`),
  UNIQUE KEY `IX_ClassSessions_ActiveMentorId` (`ActiveMentorId`),
  KEY `IX_ClassSessions_MentorId` (`MentorId`),
  KEY `IX_ClassSessions_OrganizationId_MentorId_StartedAtUtc` (`OrganizationId`,`MentorId`,`StartedAtUtc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(32, 'TeachingPolicies', 'CREATE TABLE `TeachingPolicies` (
  `OrganizationId` int NOT NULL,
  `EarlyStartMinutes` int NOT NULL,
  `LateStartGraceMinutes` int NOT NULL,
  `MinDurationPercent` int NOT NULL,
  `MinDurationMinutes` int NOT NULL,
  `MissedCheckoutGraceMinutes` int NOT NULL,
  `OvertimeAllowanceMinutes` int NOT NULL,
  `SingleDevice` tinyint(1) NOT NULL,
  `RequireAttendance` tinyint(1) NOT NULL,
  `AutoVerifyCleanSessions` tinyint(1) NOT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(32, 'ClassSessions', 'ClassSessionId', '`ClassSessionId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(32, 'ClassSessions', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'LiveClassId', '`LiveClassId` int NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'ActiveMentorId', '`ActiveMentorId` int DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'Verification', '`Verification` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'Flags', '`Flags` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'StartedAtUtc', '`StartedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'EndedAtUtc', '`EndedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'ScheduledMinutes', '`ScheduledMinutes` int NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'ActualMinutes', '`ActualMinutes` int DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'CreditedMinutes', '`CreditedMinutes` int NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'Notes', '`Notes` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'Homework', '`Homework` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'FollowUpRequired', '`FollowUpRequired` tinyint(1) NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'StartIp', '`StartIp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'StartDevice', '`StartDevice` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'EndIp', '`EndIp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'EndDevice', '`EndDevice` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'StartedBy', '`StartedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(32, 'ClassSessions', 'EndedBy', '`EndedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'ReviewedBy', '`ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'ReviewedAtUtc', '`ReviewedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'ReviewNote', '`ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(32, 'ClassSessions', 'UpdatedAtUtc', '`UpdatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'EarlyStartMinutes', '`EarlyStartMinutes` int NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'LateStartGraceMinutes', '`LateStartGraceMinutes` int NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'MinDurationPercent', '`MinDurationPercent` int NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'MinDurationMinutes', '`MinDurationMinutes` int NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'MissedCheckoutGraceMinutes', '`MissedCheckoutGraceMinutes` int NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'OvertimeAllowanceMinutes', '`OvertimeAllowanceMinutes` int NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'SingleDevice', '`SingleDevice` tinyint(1) NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'RequireAttendance', '`RequireAttendance` tinyint(1) NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'AutoVerifyCleanSessions', '`AutoVerifyCleanSessions` tinyint(1) NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'UpdatedAtUtc', '`UpdatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(32, 'TeachingPolicies', 'UpdatedBy', '`UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(32, 'ClassSessions', 'IX_ClassSessions_LiveClassId', 1, 'LiveClassId', 'UNIQUE KEY `IX_ClassSessions_LiveClassId` (`LiveClassId`)');
CALL kx_add_index(32, 'ClassSessions', 'IX_ClassSessions_ActiveMentorId', 1, 'ActiveMentorId', 'UNIQUE KEY `IX_ClassSessions_ActiveMentorId` (`ActiveMentorId`)');
CALL kx_add_index(32, 'ClassSessions', 'IX_ClassSessions_MentorId', 0, 'MentorId', 'KEY `IX_ClassSessions_MentorId` (`MentorId`)');
CALL kx_add_index(32, 'ClassSessions', 'IX_ClassSessions_OrganizationId_MentorId_StartedAtUtc', 0, 'OrganizationId,MentorId,StartedAtUtc', 'KEY `IX_ClassSessions_OrganizationId_MentorId_StartedAtUtc` (`OrganizationId`,`MentorId`,`StartedAtUtc`)');
CALL kx_add_fk(32, 'ClassSessions', 'FK_ClassSessions_LiveClasses_LiveClassId', 'LiveClassId', 'LiveClasses', 'LiveClassId', 'CONSTRAINT `FK_ClassSessions_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `LiveClasses` (`LiveClassId`) ON DELETE CASCADE');
CALL kx_add_fk(32, 'ClassSessions', 'FK_ClassSessions_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_ClassSessions_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT');
CALL kx_begin(32, '20261210174515_AddClassSessions');
CALL kx_record(32, '20261210174515_AddClassSessions');

-- ---------------------------------------------------------------------------
-- [34/43] 20261211055550_AddTeachingReviews
-- ---------------------------------------------------------------------------
CALL kx_create_table(33, 'ClassSessionCorrections', 'CREATE TABLE `ClassSessionCorrections` (
  `ClassSessionCorrectionId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `LiveClassId` int NOT NULL,
  `MentorId` int NOT NULL,
  `RequestedStartUtc` datetime(6) NOT NULL,
  `RequestedEndUtc` datetime(6) NOT NULL,
  `OriginalStartUtc` datetime(6) DEFAULT NULL,
  `OriginalEndUtc` datetime(6) DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RequestedAtUtc` datetime(6) NOT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedAtUtc` datetime(6) DEFAULT NULL,
  `ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`ClassSessionCorrectionId`),
  KEY `IX_ClassSessionCorrections_LiveClassId` (`LiveClassId`),
  KEY `IX_ClassSessionCorrections_MentorId_RequestedAtUtc` (`MentorId`,`RequestedAtUtc`),
  KEY `IX_ClassSessionCorrections_OrganizationId_Status` (`OrganizationId`,`Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(33, 'MentorWorkLogs', 'CREATE TABLE `MentorWorkLogs` (
  `MentorWorkLogId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `MentorId` int NOT NULL,
  `Activity` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `WorkDate` datetime(6) NOT NULL,
  `Minutes` int NOT NULL,
  `Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedAtUtc` datetime(6) DEFAULT NULL,
  `ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`MentorWorkLogId`),
  KEY `IX_MentorWorkLogs_MentorId_WorkDate` (`MentorId`,`WorkDate`),
  KEY `IX_MentorWorkLogs_OrganizationId_Status` (`OrganizationId`,`Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(33, 'ClassSessionCorrections', 'ClassSessionCorrectionId', '`ClassSessionCorrectionId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(33, 'ClassSessionCorrections', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'LiveClassId', '`LiveClassId` int NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'RequestedStartUtc', '`RequestedStartUtc` datetime(6) NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'RequestedEndUtc', '`RequestedEndUtc` datetime(6) NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'OriginalStartUtc', '`OriginalStartUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'OriginalEndUtc', '`OriginalEndUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'RequestedAtUtc', '`RequestedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'ReviewedBy', '`ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'ReviewedAtUtc', '`ReviewedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(33, 'ClassSessionCorrections', 'ReviewNote', '`ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'MentorWorkLogId', '`MentorWorkLogId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(33, 'MentorWorkLogs', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'MentorId', '`MentorId` int NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'Activity', '`Activity` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'WorkDate', '`WorkDate` datetime(6) NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'Minutes', '`Minutes` int NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'Description', '`Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'CreatedAtUtc', '`CreatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'ReviewedBy', '`ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'ReviewedAtUtc', '`ReviewedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(33, 'MentorWorkLogs', 'ReviewNote', '`ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(33, 'ClassSessionCorrections', 'IX_ClassSessionCorrections_LiveClassId', 0, 'LiveClassId', 'KEY `IX_ClassSessionCorrections_LiveClassId` (`LiveClassId`)');
CALL kx_add_index(33, 'ClassSessionCorrections', 'IX_ClassSessionCorrections_MentorId_RequestedAtUtc', 0, 'MentorId,RequestedAtUtc', 'KEY `IX_ClassSessionCorrections_MentorId_RequestedAtUtc` (`MentorId`,`RequestedAtUtc`)');
CALL kx_add_index(33, 'ClassSessionCorrections', 'IX_ClassSessionCorrections_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_ClassSessionCorrections_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_index(33, 'MentorWorkLogs', 'IX_MentorWorkLogs_MentorId_WorkDate', 0, 'MentorId,WorkDate', 'KEY `IX_MentorWorkLogs_MentorId_WorkDate` (`MentorId`,`WorkDate`)');
CALL kx_add_index(33, 'MentorWorkLogs', 'IX_MentorWorkLogs_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_MentorWorkLogs_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_fk(33, 'ClassSessionCorrections', 'FK_ClassSessionCorrections_LiveClasses_LiveClassId', 'LiveClassId', 'LiveClasses', 'LiveClassId', 'CONSTRAINT `FK_ClassSessionCorrections_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `LiveClasses` (`LiveClassId`) ON DELETE CASCADE');
CALL kx_add_fk(33, 'ClassSessionCorrections', 'FK_ClassSessionCorrections_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_ClassSessionCorrections_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT');
CALL kx_add_fk(33, 'MentorWorkLogs', 'FK_MentorWorkLogs_Mentors_MentorId', 'MentorId', 'Mentors', 'MentorId', 'CONSTRAINT `FK_MentorWorkLogs_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT');
CALL kx_begin(33, '20261211055550_AddTeachingReviews');
CALL kx_record(33, '20261211055550_AddTeachingReviews');

-- ---------------------------------------------------------------------------
-- [35/43] 20261212211118_AddHrmsShifts
-- ---------------------------------------------------------------------------
CALL kx_create_table(34, 'ShiftAssignments', 'CREATE TABLE `ShiftAssignments` (
  `ShiftAssignmentId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `ShiftId` int NOT NULL,
  `EffectiveFrom` date NOT NULL,
  `EffectiveTo` date DEFAULT NULL,
  `AssignedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AssignedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`ShiftAssignmentId`),
  KEY `IX_ShiftAssignments_EmployeeId` (`EmployeeId`),
  KEY `IX_ShiftAssignments_OrganizationId_EmployeeId_EffectiveFrom` (`OrganizationId`,`EmployeeId`,`EffectiveFrom`),
  KEY `IX_ShiftAssignments_ShiftId` (`ShiftId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(34, 'Shifts', 'CREATE TABLE `Shifts` (
  `ShiftId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StartTime` time(6) NOT NULL,
  `EndTime` time(6) NOT NULL,
  `BreakMinutes` int NOT NULL,
  `GraceMinutes` int NOT NULL,
  `EarlyLeaveMinutes` int NOT NULL,
  `HalfDayMinMinutes` int NOT NULL,
  `FullDayMinMinutes` int NOT NULL,
  `CrossesMidnight` tinyint(1) NOT NULL,
  `IsDefault` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL,
  `CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`ShiftId`),
  UNIQUE KEY `IX_Shifts_OrganizationId_Name` (`OrganizationId`,`Name`),
  KEY `IX_Shifts_OrganizationId_IsDefault` (`OrganizationId`,`IsDefault`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(34, 'EmployeeAttendances', 'ShiftId', '`ShiftId` int DEFAULT NULL');
CALL kx_add_column(34, 'ShiftAssignments', 'ShiftAssignmentId', '`ShiftAssignmentId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(34, 'ShiftAssignments', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(34, 'ShiftAssignments', 'EmployeeId', '`EmployeeId` int NOT NULL');
CALL kx_add_column(34, 'ShiftAssignments', 'ShiftId', '`ShiftId` int NOT NULL');
CALL kx_add_column(34, 'ShiftAssignments', 'EffectiveFrom', '`EffectiveFrom` date NOT NULL');
CALL kx_add_column(34, 'ShiftAssignments', 'EffectiveTo', '`EffectiveTo` date DEFAULT NULL');
CALL kx_add_column(34, 'ShiftAssignments', 'AssignedBy', '`AssignedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(34, 'ShiftAssignments', 'AssignedAtUtc', '`AssignedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'ShiftId', '`ShiftId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(34, 'Shifts', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(34, 'Shifts', 'Name', '`Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(34, 'Shifts', 'StartTime', '`StartTime` time(6) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'EndTime', '`EndTime` time(6) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'BreakMinutes', '`BreakMinutes` int NOT NULL');
CALL kx_add_column(34, 'Shifts', 'GraceMinutes', '`GraceMinutes` int NOT NULL');
CALL kx_add_column(34, 'Shifts', 'EarlyLeaveMinutes', '`EarlyLeaveMinutes` int NOT NULL');
CALL kx_add_column(34, 'Shifts', 'HalfDayMinMinutes', '`HalfDayMinMinutes` int NOT NULL');
CALL kx_add_column(34, 'Shifts', 'FullDayMinMinutes', '`FullDayMinMinutes` int NOT NULL');
CALL kx_add_column(34, 'Shifts', 'CrossesMidnight', '`CrossesMidnight` tinyint(1) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'IsDefault', '`IsDefault` tinyint(1) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'CreatedAtUtc', '`CreatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'CreatedBy', '`CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(34, 'Shifts', 'UpdatedAtUtc', '`UpdatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(34, 'Shifts', 'UpdatedBy', '`UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(34, 'EmployeeAttendances', 'IX_EmployeeAttendances_ShiftId', 0, 'ShiftId', 'KEY `IX_EmployeeAttendances_ShiftId` (`ShiftId`)');
CALL kx_add_index(34, 'ShiftAssignments', 'IX_ShiftAssignments_EmployeeId', 0, 'EmployeeId', 'KEY `IX_ShiftAssignments_EmployeeId` (`EmployeeId`)');
CALL kx_add_index(34, 'ShiftAssignments', 'IX_ShiftAssignments_OrganizationId_EmployeeId_EffectiveFrom', 0, 'OrganizationId,EmployeeId,EffectiveFrom', 'KEY `IX_ShiftAssignments_OrganizationId_EmployeeId_EffectiveFrom` (`OrganizationId`,`EmployeeId`,`EffectiveFrom`)');
CALL kx_add_index(34, 'ShiftAssignments', 'IX_ShiftAssignments_ShiftId', 0, 'ShiftId', 'KEY `IX_ShiftAssignments_ShiftId` (`ShiftId`)');
CALL kx_add_index(34, 'Shifts', 'IX_Shifts_OrganizationId_Name', 1, 'OrganizationId,Name', 'UNIQUE KEY `IX_Shifts_OrganizationId_Name` (`OrganizationId`,`Name`)');
CALL kx_add_index(34, 'Shifts', 'IX_Shifts_OrganizationId_IsDefault', 0, 'OrganizationId,IsDefault', 'KEY `IX_Shifts_OrganizationId_IsDefault` (`OrganizationId`,`IsDefault`)');
CALL kx_add_fk(34, 'EmployeeAttendances', 'FK_EmployeeAttendances_Shifts_ShiftId', 'ShiftId', 'Shifts', 'ShiftId', 'CONSTRAINT `FK_EmployeeAttendances_Shifts_ShiftId` FOREIGN KEY (`ShiftId`) REFERENCES `Shifts` (`ShiftId`) ON DELETE RESTRICT');
CALL kx_add_fk(34, 'ShiftAssignments', 'FK_ShiftAssignments_Employees_EmployeeId', 'EmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_ShiftAssignments_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT');
CALL kx_add_fk(34, 'ShiftAssignments', 'FK_ShiftAssignments_Shifts_ShiftId', 'ShiftId', 'Shifts', 'ShiftId', 'CONSTRAINT `FK_ShiftAssignments_Shifts_ShiftId` FOREIGN KEY (`ShiftId`) REFERENCES `Shifts` (`ShiftId`) ON DELETE RESTRICT');
CALL kx_add_fk(34, 'Shifts', 'FK_Shifts_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_Shifts_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_begin(34, '20261212211118_AddHrmsShifts');
CALL kx_data(34, 'INSERT INTO `Permissions` (`Module`, `IsActive`) SELECT ''Shifts'', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `Permissions` WHERE `Module` = ''Shifts'')');
CALL kx_data(34, 'INSERT INTO `RolePermissions` (`Role`, `OrganizationId`, `PermissionId`, `CanView`, `CanAdd`, `CanEdit`, `CanDelete`, `CanAccess`) SELECT ''Organization'', NULL, p.`PermissionId`, 1, 1, 1, 1, 1 FROM `Permissions` p WHERE p.`Module` = ''Shifts'' AND NOT EXISTS (SELECT 1 FROM `RolePermissions` rp WHERE rp.`Role` = ''Organization'' AND rp.`OrganizationId` IS NULL AND rp.`PermissionId` = p.`PermissionId`)');
CALL kx_record(34, '20261212211118_AddHrmsShifts');

-- ---------------------------------------------------------------------------
-- [36/43] 20261212211151_AddHrmsWorkCalendar
-- ---------------------------------------------------------------------------
CALL kx_create_table(35, 'EmployeeWeeklyOffs', 'CREATE TABLE `EmployeeWeeklyOffs` (
  `EmployeeWeeklyOffId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `WeeklyOffPolicyId` int NOT NULL,
  `EffectiveFrom` date NOT NULL,
  `EffectiveTo` date DEFAULT NULL,
  PRIMARY KEY (`EmployeeWeeklyOffId`),
  KEY `IX_EmployeeWeeklyOffs_EmployeeId` (`EmployeeId`),
  KEY `IX_EmployeeWeeklyOffs_OrganizationId_EmployeeId_EffectiveFrom` (`OrganizationId`,`EmployeeId`,`EffectiveFrom`),
  KEY `IX_EmployeeWeeklyOffs_WeeklyOffPolicyId` (`WeeklyOffPolicyId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(35, 'Holidays', 'CREATE TABLE `Holidays` (
  `HolidayId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Date` date NOT NULL,
  `Name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DepartmentId` int DEFAULT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `CreatedAtUtc` datetime(6) NOT NULL,
  `CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`HolidayId`),
  UNIQUE KEY `IX_Holidays_OrganizationId_Date_DepartmentId` (`OrganizationId`,`Date`,`DepartmentId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(35, 'WeeklyOffPolicies', 'CREATE TABLE `WeeklyOffPolicies` (
  `WeeklyOffPolicyId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PatternJson` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsDefault` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`WeeklyOffPolicyId`),
  KEY `IX_WeeklyOffPolicies_OrganizationId_IsDefault` (`OrganizationId`,`IsDefault`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(35, 'EmployeeWeeklyOffs', 'EmployeeWeeklyOffId', '`EmployeeWeeklyOffId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(35, 'EmployeeWeeklyOffs', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(35, 'EmployeeWeeklyOffs', 'EmployeeId', '`EmployeeId` int NOT NULL');
CALL kx_add_column(35, 'EmployeeWeeklyOffs', 'WeeklyOffPolicyId', '`WeeklyOffPolicyId` int NOT NULL');
CALL kx_add_column(35, 'EmployeeWeeklyOffs', 'EffectiveFrom', '`EffectiveFrom` date NOT NULL');
CALL kx_add_column(35, 'EmployeeWeeklyOffs', 'EffectiveTo', '`EffectiveTo` date DEFAULT NULL');
CALL kx_add_column(35, 'Holidays', 'HolidayId', '`HolidayId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(35, 'Holidays', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(35, 'Holidays', 'Date', '`Date` date NOT NULL');
CALL kx_add_column(35, 'Holidays', 'Name', '`Name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(35, 'Holidays', 'Type', '`Type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(35, 'Holidays', 'DepartmentId', '`DepartmentId` int DEFAULT NULL');
CALL kx_add_column(35, 'Holidays', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(35, 'Holidays', 'CreatedAtUtc', '`CreatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(35, 'Holidays', 'CreatedBy', '`CreatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'WeeklyOffPolicyId', '`WeeklyOffPolicyId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'Name', '`Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'PatternJson', '`PatternJson` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'IsDefault', '`IsDefault` tinyint(1) NOT NULL');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'IsActive', '`IsActive` tinyint(1) NOT NULL');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'UpdatedAtUtc', '`UpdatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(35, 'WeeklyOffPolicies', 'UpdatedBy', '`UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(35, 'EmployeeWeeklyOffs', 'IX_EmployeeWeeklyOffs_EmployeeId', 0, 'EmployeeId', 'KEY `IX_EmployeeWeeklyOffs_EmployeeId` (`EmployeeId`)');
CALL kx_add_index(35, 'EmployeeWeeklyOffs', 'IX_EmployeeWeeklyOffs_OrganizationId_EmployeeId_EffectiveFrom', 0, 'OrganizationId,EmployeeId,EffectiveFrom', 'KEY `IX_EmployeeWeeklyOffs_OrganizationId_EmployeeId_EffectiveFrom` (`OrganizationId`,`EmployeeId`,`EffectiveFrom`)');
CALL kx_add_index(35, 'EmployeeWeeklyOffs', 'IX_EmployeeWeeklyOffs_WeeklyOffPolicyId', 0, 'WeeklyOffPolicyId', 'KEY `IX_EmployeeWeeklyOffs_WeeklyOffPolicyId` (`WeeklyOffPolicyId`)');
CALL kx_add_index(35, 'Holidays', 'IX_Holidays_OrganizationId_Date_DepartmentId', 1, 'OrganizationId,Date,DepartmentId', 'UNIQUE KEY `IX_Holidays_OrganizationId_Date_DepartmentId` (`OrganizationId`,`Date`,`DepartmentId`)');
CALL kx_add_index(35, 'WeeklyOffPolicies', 'IX_WeeklyOffPolicies_OrganizationId_IsDefault', 0, 'OrganizationId,IsDefault', 'KEY `IX_WeeklyOffPolicies_OrganizationId_IsDefault` (`OrganizationId`,`IsDefault`)');
CALL kx_add_fk(35, 'EmployeeWeeklyOffs', 'FK_EmployeeWeeklyOffs_Employees_EmployeeId', 'EmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_EmployeeWeeklyOffs_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT');
CALL kx_add_fk(35, 'EmployeeWeeklyOffs', 'FK_EmployeeWeeklyOffs_WeeklyOffPolicies_WeeklyOffPolicyId', 'WeeklyOffPolicyId', 'WeeklyOffPolicies', 'WeeklyOffPolicyId', 'CONSTRAINT `FK_EmployeeWeeklyOffs_WeeklyOffPolicies_WeeklyOffPolicyId` FOREIGN KEY (`WeeklyOffPolicyId`) REFERENCES `WeeklyOffPolicies` (`WeeklyOffPolicyId`) ON DELETE RESTRICT');
CALL kx_add_fk(35, 'Holidays', 'FK_Holidays_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_Holidays_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_add_fk(35, 'WeeklyOffPolicies', 'FK_WeeklyOffPolicies_Organizations_OrganizationId', 'OrganizationId', 'Organizations', 'OrganizationId', 'CONSTRAINT `FK_WeeklyOffPolicies_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT');
CALL kx_begin(35, '20261212211151_AddHrmsWorkCalendar');
CALL kx_record(35, '20261212211151_AddHrmsWorkCalendar');

-- ---------------------------------------------------------------------------
-- [37/43] 20261212211225_AddHrmsAttendancePolicy
-- ---------------------------------------------------------------------------
CALL kx_create_table(36, 'AttendancePolicies', 'CREATE TABLE `AttendancePolicies` (
  `OrganizationId` int NOT NULL,
  `MissedCheckoutGraceMinutes` int NOT NULL,
  `LatesPerHalfDay` int DEFAULT NULL,
  `IncompleteIsPayable` tinyint(1) NOT NULL,
  `HolidayPaid` tinyint(1) NOT NULL,
  `WeeklyOffPaid` tinyint(1) NOT NULL,
  `SandwichRule` tinyint(1) NOT NULL,
  `RequireApprovedDevice` tinyint(1) NOT NULL,
  `SingleStaffSession` tinyint(1) NOT NULL,
  `CheckInIpAllowListJson` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`OrganizationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(36, 'AttendancePolicies', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'MissedCheckoutGraceMinutes', '`MissedCheckoutGraceMinutes` int NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'LatesPerHalfDay', '`LatesPerHalfDay` int DEFAULT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'IncompleteIsPayable', '`IncompleteIsPayable` tinyint(1) NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'HolidayPaid', '`HolidayPaid` tinyint(1) NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'WeeklyOffPaid', '`WeeklyOffPaid` tinyint(1) NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'SandwichRule', '`SandwichRule` tinyint(1) NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'RequireApprovedDevice', '`RequireApprovedDevice` tinyint(1) NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'SingleStaffSession', '`SingleStaffSession` tinyint(1) NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'CheckInIpAllowListJson', '`CheckInIpAllowListJson` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'UpdatedAtUtc', '`UpdatedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(36, 'AttendancePolicies', 'UpdatedBy', '`UpdatedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_begin(36, '20261212211225_AddHrmsAttendancePolicy');
CALL kx_record(36, '20261212211225_AddHrmsAttendancePolicy');

-- ---------------------------------------------------------------------------
-- [38/43] 20261212211305_AddHrmsAttendanceDaySummary
-- ---------------------------------------------------------------------------
CALL kx_create_table(37, 'AttendanceDaySummaries', 'CREATE TABLE `AttendanceDaySummaries` (
  `AttendanceDaySummaryId` bigint NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `Date` date NOT NULL,
  `ShiftId` int DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ScheduledMinutes` int NOT NULL,
  `WorkedMinutes` int NOT NULL,
  `TeachingMinutes` int NOT NULL,
  `IsLate` tinyint(1) NOT NULL,
  `LateMinutes` int NOT NULL,
  `IsEarlyLeave` tinyint(1) NOT NULL,
  `EarlyMinutes` int NOT NULL,
  `WorkedOnOffDay` tinyint(1) NOT NULL,
  `PayableFraction` decimal(3,2) NOT NULL,
  `Source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OverrideBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OverrideReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsFinal` tinyint(1) NOT NULL,
  `RuleVersion` int NOT NULL,
  `ComputedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`AttendanceDaySummaryId`),
  UNIQUE KEY `IX_AttendanceDaySummaries_OrganizationId_EmployeeId_Date` (`OrganizationId`,`EmployeeId`,`Date`),
  KEY `IX_AttendanceDaySummaries_EmployeeId` (`EmployeeId`),
  KEY `IX_AttendanceDaySummaries_OrganizationId_Date` (`OrganizationId`,`Date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(37, 'AttendanceMonthLocks', 'CREATE TABLE `AttendanceMonthLocks` (
  `AttendanceMonthLockId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Year` int NOT NULL,
  `Month` int NOT NULL,
  `LockedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LockedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`AttendanceMonthLockId`),
  UNIQUE KEY `IX_AttendanceMonthLocks_OrganizationId_Year_Month` (`OrganizationId`,`Year`,`Month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'AttendanceDaySummaryId', '`AttendanceDaySummaryId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'EmployeeId', '`EmployeeId` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'Date', '`Date` date NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'ShiftId', '`ShiftId` int DEFAULT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'ScheduledMinutes', '`ScheduledMinutes` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'WorkedMinutes', '`WorkedMinutes` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'TeachingMinutes', '`TeachingMinutes` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'IsLate', '`IsLate` tinyint(1) NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'LateMinutes', '`LateMinutes` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'IsEarlyLeave', '`IsEarlyLeave` tinyint(1) NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'EarlyMinutes', '`EarlyMinutes` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'WorkedOnOffDay', '`WorkedOnOffDay` tinyint(1) NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'PayableFraction', '`PayableFraction` decimal(3,2) NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'Source', '`Source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'OverrideBy', '`OverrideBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'OverrideReason', '`OverrideReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'IsFinal', '`IsFinal` tinyint(1) NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'RuleVersion', '`RuleVersion` int NOT NULL');
CALL kx_add_column(37, 'AttendanceDaySummaries', 'ComputedAtUtc', '`ComputedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(37, 'AttendanceMonthLocks', 'AttendanceMonthLockId', '`AttendanceMonthLockId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(37, 'AttendanceMonthLocks', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(37, 'AttendanceMonthLocks', 'Year', '`Year` int NOT NULL');
CALL kx_add_column(37, 'AttendanceMonthLocks', 'Month', '`Month` int NOT NULL');
CALL kx_add_column(37, 'AttendanceMonthLocks', 'LockedBy', '`LockedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(37, 'AttendanceMonthLocks', 'LockedAtUtc', '`LockedAtUtc` datetime(6) NOT NULL');
CALL kx_add_index(37, 'AttendanceDaySummaries', 'IX_AttendanceDaySummaries_OrganizationId_EmployeeId_Date', 1, 'OrganizationId,EmployeeId,Date', 'UNIQUE KEY `IX_AttendanceDaySummaries_OrganizationId_EmployeeId_Date` (`OrganizationId`,`EmployeeId`,`Date`)');
CALL kx_add_index(37, 'AttendanceDaySummaries', 'IX_AttendanceDaySummaries_EmployeeId', 0, 'EmployeeId', 'KEY `IX_AttendanceDaySummaries_EmployeeId` (`EmployeeId`)');
CALL kx_add_index(37, 'AttendanceDaySummaries', 'IX_AttendanceDaySummaries_OrganizationId_Date', 0, 'OrganizationId,Date', 'KEY `IX_AttendanceDaySummaries_OrganizationId_Date` (`OrganizationId`,`Date`)');
CALL kx_add_index(37, 'AttendanceMonthLocks', 'IX_AttendanceMonthLocks_OrganizationId_Year_Month', 1, 'OrganizationId,Year,Month', 'UNIQUE KEY `IX_AttendanceMonthLocks_OrganizationId_Year_Month` (`OrganizationId`,`Year`,`Month`)');
CALL kx_add_fk(37, 'AttendanceDaySummaries', 'FK_AttendanceDaySummaries_Employees_EmployeeId', 'EmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_AttendanceDaySummaries_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT');
CALL kx_begin(37, '20261212211305_AddHrmsAttendanceDaySummary');
CALL kx_record(37, '20261212211305_AddHrmsAttendanceDaySummary');

-- ---------------------------------------------------------------------------
-- [39/43] 20261212211404_AddHrmsStaffSecurity
-- ---------------------------------------------------------------------------
CALL kx_create_table(38, 'StaffDevices', 'CREATE TABLE `StaffDevices` (
  `StaffDeviceId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Label` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UserAgent` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RegisteredAtUtc` datetime(6) NOT NULL,
  `DecidedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `DecidedAtUtc` datetime(6) DEFAULT NULL,
  `LastSeenAtUtc` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`StaffDeviceId`),
  UNIQUE KEY `IX_StaffDevices_EmployeeId_DeviceIdHash` (`EmployeeId`,`DeviceIdHash`),
  KEY `IX_StaffDevices_OrganizationId_Status` (`OrganizationId`,`Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(38, 'staff_sessions', 'CREATE TABLE `staff_sessions` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `SessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UserId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UserAgent` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `LastActivityAt` datetime(6) NOT NULL,
  `EndedAt` datetime(6) DEFAULT NULL,
  `EndReason` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_staff_sessions_SessionId` (`SessionId`),
  KEY `IX_staff_sessions_UserId_EndedAt` (`UserId`,`EndedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(38, 'EmployeeAttendances', 'CheckInDeviceId', '`CheckInDeviceId` int DEFAULT NULL');
CALL kx_add_column(38, 'EmployeeAttendances', 'CheckInIp', '`CheckInIp` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'EmployeeAttendances', 'CheckOutDeviceId', '`CheckOutDeviceId` int DEFAULT NULL');
CALL kx_add_column(38, 'EmployeeAttendances', 'CheckOutIp', '`CheckOutIp` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'StaffDevices', 'StaffDeviceId', '`StaffDeviceId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(38, 'StaffDevices', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(38, 'StaffDevices', 'EmployeeId', '`EmployeeId` int NOT NULL');
CALL kx_add_column(38, 'StaffDevices', 'DeviceIdHash', '`DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(38, 'StaffDevices', 'Label', '`Label` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'StaffDevices', 'UserAgent', '`UserAgent` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'StaffDevices', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(38, 'StaffDevices', 'RegisteredAtUtc', '`RegisteredAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(38, 'StaffDevices', 'DecidedBy', '`DecidedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'StaffDevices', 'DecidedAtUtc', '`DecidedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(38, 'StaffDevices', 'LastSeenAtUtc', '`LastSeenAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(38, 'Users', 'ActiveStaffSessionId', '`ActiveStaffSessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'staff_sessions', 'Id', '`Id` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(38, 'staff_sessions', 'SessionId', '`SessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(38, 'staff_sessions', 'UserId', '`UserId` int NOT NULL');
CALL kx_add_column(38, 'staff_sessions', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(38, 'staff_sessions', 'DeviceIdHash', '`DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'staff_sessions', 'UserAgent', '`UserAgent` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'staff_sessions', 'IpAddress', '`IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(38, 'staff_sessions', 'CreatedAt', '`CreatedAt` datetime(6) NOT NULL');
CALL kx_add_column(38, 'staff_sessions', 'LastActivityAt', '`LastActivityAt` datetime(6) NOT NULL');
CALL kx_add_column(38, 'staff_sessions', 'EndedAt', '`EndedAt` datetime(6) DEFAULT NULL');
CALL kx_add_column(38, 'staff_sessions', 'EndReason', '`EndReason` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(38, 'StaffDevices', 'IX_StaffDevices_EmployeeId_DeviceIdHash', 1, 'EmployeeId,DeviceIdHash', 'UNIQUE KEY `IX_StaffDevices_EmployeeId_DeviceIdHash` (`EmployeeId`,`DeviceIdHash`)');
CALL kx_add_index(38, 'StaffDevices', 'IX_StaffDevices_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_StaffDevices_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_index(38, 'staff_sessions', 'IX_staff_sessions_SessionId', 1, 'SessionId', 'UNIQUE KEY `IX_staff_sessions_SessionId` (`SessionId`)');
CALL kx_add_index(38, 'staff_sessions', 'IX_staff_sessions_UserId_EndedAt', 0, 'UserId,EndedAt', 'KEY `IX_staff_sessions_UserId_EndedAt` (`UserId`,`EndedAt`)');
CALL kx_add_fk(38, 'StaffDevices', 'FK_StaffDevices_Employees_EmployeeId', 'EmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_StaffDevices_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT');
CALL kx_add_fk(38, 'staff_sessions', 'FK_staff_sessions_Users_UserId', 'UserId', 'Users', 'UserId', 'CONSTRAINT `FK_staff_sessions_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT');
CALL kx_begin(38, '20261212211404_AddHrmsStaffSecurity');
CALL kx_record(38, '20261212211404_AddHrmsStaffSecurity');

-- ---------------------------------------------------------------------------
-- [40/43] 20261212211449_AddHrmsEmploymentDates
-- ---------------------------------------------------------------------------
CALL kx_add_column(39, 'Employees', 'AttendanceMode', '`AttendanceMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Office''');
CALL kx_add_column(39, 'Employees', 'ExitDate', '`ExitDate` date DEFAULT NULL');
CALL kx_begin(39, '20261212211449_AddHrmsEmploymentDates');
CALL kx_record(39, '20261212211449_AddHrmsEmploymentDates');

-- ---------------------------------------------------------------------------
-- [41/43] 20261213073805_AddHrmsDailyProcessing
-- ---------------------------------------------------------------------------
CALL kx_add_column(40, 'AttendanceDaySummaries', 'OverrideAtUtc', '`OverrideAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(40, 'AttendancePolicies', 'DailyProcessingFrom', '`DailyProcessingFrom` date DEFAULT NULL');
CALL kx_begin(40, '20261213073805_AddHrmsDailyProcessing');
CALL kx_record(40, '20261213073805_AddHrmsDailyProcessing');

-- ---------------------------------------------------------------------------
-- [42/43] 20261213111228_AddHrmsMonthStatements
-- ---------------------------------------------------------------------------
CALL kx_create_table(41, 'AttendanceMonthEvents', 'CREATE TABLE `AttendanceMonthEvents` (
  `AttendanceMonthEventId` bigint NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Year` int NOT NULL,
  `Month` int NOT NULL,
  `Event` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorUserId` int DEFAULT NULL,
  `ActorRole` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AtUtc` datetime(6) NOT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `DetailsJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `SnapshotVersion` int DEFAULT NULL,
  PRIMARY KEY (`AttendanceMonthEventId`),
  KEY `IX_AttendanceMonthEvents_OrganizationId_Year_Month_AtUtc` (`OrganizationId`,`Year`,`Month`,`AtUtc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(41, 'AttendanceMonthStatements', 'CREATE TABLE `AttendanceMonthStatements` (
  `AttendanceMonthStatementId` bigint NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `Year` int NOT NULL,
  `Month` int NOT NULL,
  `Version` int NOT NULL,
  `ActiveKey` tinyint(1) DEFAULT NULL,
  `AttendanceMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ScheduledDays` int NOT NULL,
  `PresentDays` int NOT NULL,
  `LateDays` int NOT NULL,
  `HalfDays` int NOT NULL,
  `AbsentDays` int NOT NULL,
  `IncompleteDays` int NOT NULL,
  `PaidLeaveDays` int NOT NULL,
  `UnpaidLeaveDays` int NOT NULL,
  `HolidayDays` int NOT NULL,
  `WeeklyOffDays` int NOT NULL,
  `NotEmployedDays` int NOT NULL,
  `NoClassDays` int NOT NULL,
  `WorkedOnOffDays` int NOT NULL,
  `EarlyLeaveDays` int NOT NULL,
  `OverrideDays` int NOT NULL,
  `ScheduledMinutes` int NOT NULL,
  `WorkedMinutes` int NOT NULL,
  `LateMinutes` int NOT NULL,
  `EarlyMinutes` int NOT NULL,
  `ScheduledClasses` int NOT NULL,
  `HeldClasses` int NOT NULL,
  `MissedClasses` int NOT NULL,
  `VerifiedClasses` int NOT NULL,
  `ScheduledTeachingMinutes` int NOT NULL,
  `CreditedTeachingMinutes` int NOT NULL,
  `BasePayableDays` decimal(6,2) NOT NULL,
  `LateDeductionDays` decimal(6,2) NOT NULL,
  `SandwichDeductionDays` decimal(6,2) NOT NULL,
  `PayableDays` decimal(6,2) NOT NULL,
  `RuleVersion` int NOT NULL,
  `PolicyJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StatementJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DayHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LockedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LockedAtUtc` datetime(6) NOT NULL,
  `SupersededAtUtc` datetime(6) DEFAULT NULL,
  `SupersededBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`AttendanceMonthStatementId`),
  UNIQUE KEY `IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mo~1` (`OrganizationId`,`EmployeeId`,`Year`,`Month`,`Version`),
  UNIQUE KEY `IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mon~` (`OrganizationId`,`EmployeeId`,`Year`,`Month`,`ActiveKey`),
  KEY `IX_AttendanceMonthStatements_EmployeeId` (`EmployeeId`),
  KEY `IX_AttendanceMonthStatements_OrganizationId_Year_Month` (`OrganizationId`,`Year`,`Month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'AttendanceMonthEventId', '`AttendanceMonthEventId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'Year', '`Year` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'Month', '`Month` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'Event', '`Event` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'ActorUserId', '`ActorUserId` int DEFAULT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'ActorRole', '`ActorRole` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'ActorName', '`ActorName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'AtUtc', '`AtUtc` datetime(6) NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'DetailsJson', '`DetailsJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci');
CALL kx_add_column(41, 'AttendanceMonthEvents', 'SnapshotVersion', '`SnapshotVersion` int DEFAULT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'AttendanceMonthStatementId', '`AttendanceMonthStatementId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'EmployeeId', '`EmployeeId` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'Year', '`Year` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'Month', '`Month` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'Version', '`Version` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'ActiveKey', '`ActiveKey` tinyint(1) DEFAULT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'AttendanceMode', '`AttendanceMode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'ScheduledDays', '`ScheduledDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'PresentDays', '`PresentDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'LateDays', '`LateDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'HalfDays', '`HalfDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'AbsentDays', '`AbsentDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'IncompleteDays', '`IncompleteDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'PaidLeaveDays', '`PaidLeaveDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'UnpaidLeaveDays', '`UnpaidLeaveDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'HolidayDays', '`HolidayDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'WeeklyOffDays', '`WeeklyOffDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'NotEmployedDays', '`NotEmployedDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'NoClassDays', '`NoClassDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'WorkedOnOffDays', '`WorkedOnOffDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'EarlyLeaveDays', '`EarlyLeaveDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'OverrideDays', '`OverrideDays` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'ScheduledMinutes', '`ScheduledMinutes` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'WorkedMinutes', '`WorkedMinutes` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'LateMinutes', '`LateMinutes` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'EarlyMinutes', '`EarlyMinutes` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'ScheduledClasses', '`ScheduledClasses` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'HeldClasses', '`HeldClasses` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'MissedClasses', '`MissedClasses` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'VerifiedClasses', '`VerifiedClasses` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'ScheduledTeachingMinutes', '`ScheduledTeachingMinutes` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'CreditedTeachingMinutes', '`CreditedTeachingMinutes` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'BasePayableDays', '`BasePayableDays` decimal(6,2) NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'LateDeductionDays', '`LateDeductionDays` decimal(6,2) NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'SandwichDeductionDays', '`SandwichDeductionDays` decimal(6,2) NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'PayableDays', '`PayableDays` decimal(6,2) NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'RuleVersion', '`RuleVersion` int NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'PolicyJson', '`PolicyJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'StatementJson', '`StatementJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'DayHash', '`DayHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'LockedBy', '`LockedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'LockedAtUtc', '`LockedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'SupersededAtUtc', '`SupersededAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(41, 'AttendanceMonthStatements', 'SupersededBy', '`SupersededBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_index(41, 'AttendanceMonthEvents', 'IX_AttendanceMonthEvents_OrganizationId_Year_Month_AtUtc', 0, 'OrganizationId,Year,Month,AtUtc', 'KEY `IX_AttendanceMonthEvents_OrganizationId_Year_Month_AtUtc` (`OrganizationId`,`Year`,`Month`,`AtUtc`)');
CALL kx_add_index(41, 'AttendanceMonthStatements', 'IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mo~1', 1, 'OrganizationId,EmployeeId,Year,Month,Version', 'UNIQUE KEY `IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mo~1` (`OrganizationId`,`EmployeeId`,`Year`,`Month`,`Version`)');
CALL kx_add_index(41, 'AttendanceMonthStatements', 'IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mon~', 1, 'OrganizationId,EmployeeId,Year,Month,ActiveKey', 'UNIQUE KEY `IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mon~` (`OrganizationId`,`EmployeeId`,`Year`,`Month`,`ActiveKey`)');
CALL kx_add_index(41, 'AttendanceMonthStatements', 'IX_AttendanceMonthStatements_EmployeeId', 0, 'EmployeeId', 'KEY `IX_AttendanceMonthStatements_EmployeeId` (`EmployeeId`)');
CALL kx_add_index(41, 'AttendanceMonthStatements', 'IX_AttendanceMonthStatements_OrganizationId_Year_Month', 0, 'OrganizationId,Year,Month', 'KEY `IX_AttendanceMonthStatements_OrganizationId_Year_Month` (`OrganizationId`,`Year`,`Month`)');
CALL kx_add_fk(41, 'AttendanceMonthStatements', 'FK_AttendanceMonthStatements_Employees_EmployeeId', 'EmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_AttendanceMonthStatements_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT');
CALL kx_begin(41, '20261213111228_AddHrmsMonthStatements');
CALL kx_record(41, '20261213111228_AddHrmsMonthStatements');

-- ---------------------------------------------------------------------------
-- [43/43] 20261213160311_AddHrmsAttendanceCorrections
-- ---------------------------------------------------------------------------
CALL kx_create_table(42, 'AttendanceChangeLogs', 'CREATE TABLE `AttendanceChangeLogs` (
  `AttendanceChangeLogId` bigint NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `Date` date NOT NULL,
  `Source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CorrectionRequestId` int DEFAULT NULL,
  `BeforeJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AfterJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorUserId` int DEFAULT NULL,
  `Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`AttendanceChangeLogId`),
  KEY `IX_AttendanceChangeLogs_CorrectionRequestId` (`CorrectionRequestId`),
  KEY `IX_AttendanceChangeLogs_EmployeeId` (`EmployeeId`),
  KEY `IX_AttendanceChangeLogs_OrganizationId_EmployeeId_Date` (`OrganizationId`,`EmployeeId`,`Date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(42, 'AttendanceCorrectionAttachments', 'CREATE TABLE `AttendanceCorrectionAttachments` (
  `AttendanceCorrectionAttachmentId` int NOT NULL AUTO_INCREMENT,
  `AttendanceCorrectionRequestId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `UploadedByUserId` int NOT NULL,
  `OriginalFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SizeBytes` bigint NOT NULL,
  `Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoragePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`AttendanceCorrectionAttachmentId`),
  KEY `IX_AttendanceCorrectionAttachments_AttendanceCorrectionRequestId` (`AttendanceCorrectionRequestId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_create_table(42, 'AttendanceCorrectionRequests', 'CREATE TABLE `AttendanceCorrectionRequests` (
  `AttendanceCorrectionRequestId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `Date` date NOT NULL,
  `Type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EmployeeAttendanceId` int DEFAULT NULL,
  `OriginalCheckIn` datetime(6) DEFAULT NULL,
  `OriginalCheckOut` datetime(6) DEFAULT NULL,
  `OriginalStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OriginalDayStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `RequestedCheckIn` datetime(6) DEFAULT NULL,
  `RequestedCheckOut` datetime(6) DEFAULT NULL,
  `RequestedDayStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ReviewerLevel` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PendingKey` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `RequestedByUserId` int NOT NULL,
  `RequestedAtUtc` datetime(6) NOT NULL,
  `ReviewedByUserId` int DEFAULT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedAtUtc` datetime(6) DEFAULT NULL,
  `DecisionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AppliedAtUtc` datetime(6) DEFAULT NULL,
  `ReplacedOverride` tinyint(1) NOT NULL,
  PRIMARY KEY (`AttendanceCorrectionRequestId`),
  UNIQUE KEY `IX_AttendanceCorrectionRequests_PendingKey` (`PendingKey`),
  KEY `IX_AttendanceCorrectionRequests_EmployeeId` (`EmployeeId`),
  KEY `IX_AttendanceCorrectionRequests_OrganizationId_EmployeeId_Date` (`OrganizationId`,`EmployeeId`,`Date`),
  KEY `IX_AttendanceCorrectionRequests_OrganizationId_Status` (`OrganizationId`,`Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'AttendanceChangeLogId', '`AttendanceChangeLogId` bigint NOT NULL AUTO_INCREMENT');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'EmployeeId', '`EmployeeId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'Date', '`Date` date NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'Source', '`Source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'CorrectionRequestId', '`CorrectionRequestId` int DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'BeforeJson', '`BeforeJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'AfterJson', '`AfterJson` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'ActorUserId', '`ActorUserId` int DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'Actor', '`Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceChangeLogs', 'AtUtc', '`AtUtc` datetime(6) NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'AttendanceCorrectionAttachmentId', '`AttendanceCorrectionAttachmentId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'AttendanceCorrectionRequestId', '`AttendanceCorrectionRequestId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'UploadedByUserId', '`UploadedByUserId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'OriginalFileName', '`OriginalFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'ContentType', '`ContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'SizeBytes', '`SizeBytes` bigint NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'Sha256', '`Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'StoragePath', '`StoragePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionAttachments', 'UploadedAtUtc', '`UploadedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'AttendanceCorrectionRequestId', '`AttendanceCorrectionRequestId` int NOT NULL AUTO_INCREMENT');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'OrganizationId', '`OrganizationId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'EmployeeId', '`EmployeeId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'Date', '`Date` date NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'Type', '`Type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'EmployeeAttendanceId', '`EmployeeAttendanceId` int DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'OriginalCheckIn', '`OriginalCheckIn` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'OriginalCheckOut', '`OriginalCheckOut` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'OriginalStatus', '`OriginalStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'OriginalDayStatus', '`OriginalDayStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'RequestedCheckIn', '`RequestedCheckIn` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'RequestedCheckOut', '`RequestedCheckOut` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'RequestedDayStatus', '`RequestedDayStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'Reason', '`Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'Status', '`Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'ReviewerLevel', '`ReviewerLevel` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'PendingKey', '`PendingKey` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'RequestedByUserId', '`RequestedByUserId` int NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'RequestedAtUtc', '`RequestedAtUtc` datetime(6) NOT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'ReviewedByUserId', '`ReviewedByUserId` int DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'ReviewedBy', '`ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'ReviewedAtUtc', '`ReviewedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'DecisionReason', '`DecisionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'AppliedAtUtc', '`AppliedAtUtc` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'AttendanceCorrectionRequests', 'ReplacedOverride', '`ReplacedOverride` tinyint(1) NOT NULL');
CALL kx_add_column(42, 'EmployeeAttendances', 'OriginalCheckIn', '`OriginalCheckIn` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'EmployeeAttendances', 'OriginalCheckOut', '`OriginalCheckOut` datetime(6) DEFAULT NULL');
CALL kx_add_column(42, 'EmployeeAttendances', 'Source', '`Source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''Punch''');
CALL kx_add_index(42, 'AttendanceChangeLogs', 'IX_AttendanceChangeLogs_CorrectionRequestId', 0, 'CorrectionRequestId', 'KEY `IX_AttendanceChangeLogs_CorrectionRequestId` (`CorrectionRequestId`)');
CALL kx_add_index(42, 'AttendanceChangeLogs', 'IX_AttendanceChangeLogs_EmployeeId', 0, 'EmployeeId', 'KEY `IX_AttendanceChangeLogs_EmployeeId` (`EmployeeId`)');
CALL kx_add_index(42, 'AttendanceChangeLogs', 'IX_AttendanceChangeLogs_OrganizationId_EmployeeId_Date', 0, 'OrganizationId,EmployeeId,Date', 'KEY `IX_AttendanceChangeLogs_OrganizationId_EmployeeId_Date` (`OrganizationId`,`EmployeeId`,`Date`)');
CALL kx_add_index(42, 'AttendanceCorrectionAttachments', 'IX_AttendanceCorrectionAttachments_AttendanceCorrectionRequestId', 0, 'AttendanceCorrectionRequestId', 'KEY `IX_AttendanceCorrectionAttachments_AttendanceCorrectionRequestId` (`AttendanceCorrectionRequestId`)');
CALL kx_add_index(42, 'AttendanceCorrectionRequests', 'IX_AttendanceCorrectionRequests_PendingKey', 1, 'PendingKey', 'UNIQUE KEY `IX_AttendanceCorrectionRequests_PendingKey` (`PendingKey`)');
CALL kx_add_index(42, 'AttendanceCorrectionRequests', 'IX_AttendanceCorrectionRequests_EmployeeId', 0, 'EmployeeId', 'KEY `IX_AttendanceCorrectionRequests_EmployeeId` (`EmployeeId`)');
CALL kx_add_index(42, 'AttendanceCorrectionRequests', 'IX_AttendanceCorrectionRequests_OrganizationId_EmployeeId_Date', 0, 'OrganizationId,EmployeeId,Date', 'KEY `IX_AttendanceCorrectionRequests_OrganizationId_EmployeeId_Date` (`OrganizationId`,`EmployeeId`,`Date`)');
CALL kx_add_index(42, 'AttendanceCorrectionRequests', 'IX_AttendanceCorrectionRequests_OrganizationId_Status', 0, 'OrganizationId,Status', 'KEY `IX_AttendanceCorrectionRequests_OrganizationId_Status` (`OrganizationId`,`Status`)');
CALL kx_add_fk(42, 'AttendanceChangeLogs', 'FK_AttendanceChangeLogs_Employees_EmployeeId', 'EmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_AttendanceChangeLogs_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT');
CALL kx_add_fk(42, 'AttendanceCorrectionAttachments', 'FK_AttendanceCorrectionAttachments_AttendanceCorrectionRequests~', 'AttendanceCorrectionRequestId', 'AttendanceCorrectionRequests', 'AttendanceCorrectionRequestId', 'CONSTRAINT `FK_AttendanceCorrectionAttachments_AttendanceCorrectionRequests~` FOREIGN KEY (`AttendanceCorrectionRequestId`) REFERENCES `AttendanceCorrectionRequests` (`AttendanceCorrectionRequestId`) ON DELETE RESTRICT');
CALL kx_add_fk(42, 'AttendanceCorrectionRequests', 'FK_AttendanceCorrectionRequests_Employees_EmployeeId', 'EmployeeId', 'Employees', 'EmployeeId', 'CONSTRAINT `FK_AttendanceCorrectionRequests_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT');
CALL kx_begin(42, '20261213160311_AddHrmsAttendanceCorrections');
CALL kx_record(42, '20261213160311_AddHrmsAttendanceCorrections');

-- ------------------------------------------------------------------------------------------------ 3. final check
CALL kx_final();

SELECT COUNT(*) INTO @kx_stops FROM kx_issue WHERE severity = 'STOP';
SELECT COUNT(*) INTO @kx_recorded FROM kx_mig WHERE recorded = 1;
SELECT CAST(SUM(action NOT LIKE 'PLANNED%' AND action NOT IN ('data', 'recorded migration')) AS UNSIGNED), CAST(SUM(action = 'recorded migration') AS UNSIGNED),
       CAST(SUM(action LIKE 'PLANNED%') AS UNSIGNED) INTO @kx_changes, @kx_rec_now, @kx_planned FROM kx_log;
SELECT IF(@kx_preflight_ok <> 1, 'STOPPED - pre-checks failed, nothing was changed',
          IF(@kx_check_only = 1, 'CHECK ONLY - nothing was changed', IF(@kx_stops = 0, 'SUCCESS', 'FAILED - see issues'))) AS RESULT,
       @kx_recorded AS migrations_recorded_of_43, IFNULL(@kx_changes, 0) AS schema_changes_made,
       IFNULL(@kx_rec_now, 0) AS migrations_recorded_now, IFNULL(@kx_planned, 0) AS changes_planned;
SELECT action, COUNT(*) AS times FROM kx_log GROUP BY action ORDER BY action;
SELECT severity, phase, detail AS issue FROM kx_issue WHERE phase NOT LIKE 'pre-check%' ORDER BY severity DESC, id;
SELECT b.tbl AS table_name, b.n AS rows_before, a.n AS rows_after, a.n - b.n AS added
FROM kx_cnt_b b JOIN kx_cnt_a a ON a.tbl = b.tbl WHERE a.n <> b.n ORDER BY b.tbl;
SELECT m.migration_id, l.action, l.detail FROM kx_log l LEFT JOIN kx_mig m ON m.mig_no = l.mig_no ORDER BY l.id;

DROP PROCEDURE IF EXISTS kx_stop_if_failed;
DROP PROCEDURE IF EXISTS kx_exec;
DROP PROCEDURE IF EXISTS kx_log_plan;
DROP PROCEDURE IF EXISTS kx_refresh_recorded;
DROP PROCEDURE IF EXISTS kx_snapshot;
DROP PROCEDURE IF EXISTS kx_check_objects;
DROP PROCEDURE IF EXISTS kx_check_data_blockers;
DROP PROCEDURE IF EXISTS kx_count_rows;
DROP PROCEDURE IF EXISTS kx_preflight;
DROP PROCEDURE IF EXISTS kx_create_table;
DROP PROCEDURE IF EXISTS kx_add_column;
DROP PROCEDURE IF EXISTS kx_modify_column;
DROP PROCEDURE IF EXISTS kx_add_index;
DROP PROCEDURE IF EXISTS kx_add_fk;
DROP PROCEDURE IF EXISTS kx_drop_index;
DROP PROCEDURE IF EXISTS kx_begin;
DROP PROCEDURE IF EXISTS kx_data;
DROP PROCEDURE IF EXISTS kx_record;
DROP PROCEDURE IF EXISTS kx_final;
DO RELEASE_LOCK('kini_schema_update');

SET @kx_s = IF(@kx_stops = 0, 'DO 0', IF(@kx_preflight_ok <> 1, 'SELECT * FROM `STOP_pre_checks_failed_nothing_changed_see_issues`',
               'SELECT * FROM `STOP_final_check_failed_see_issues_above`'));
PREPARE kx_stmt FROM @kx_s; EXECUTE kx_stmt; DEALLOCATE PREPARE kx_stmt;
-- end of script
