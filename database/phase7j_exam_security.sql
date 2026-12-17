-- Phase 7J: online exam security (attempt protection, autosave, activity monitoring, review).
-- APPLIED to the local database talentspheredb9 on 2026-11-30 as EF migration AddExamSecurity
-- (backup: database/backups/talentspheredb9_{assessments,assessmentquestions,assessmentoptions,studentassessments,
--  studentassessmentanswers,__efmigrationshistory}_before_7j_20261130_162853.json). Not applied anywhere else.
--
-- Affected: Assessments (+5 settings, defaults keep previous behaviour), StudentAssessments (+13 columns,
--   Status longtext -> varchar(255) so it can be indexed), StudentAssessmentAnswers (+SavedAt), new table
--   assessment_attempt_events. New unique indexes: one in-progress attempt per (StudentId, AssessmentId) via
--   ActiveMarker; one answer row per (attempt, question).
-- Hand edits: the two old single-column indexes are dropped AFTER the composite indexes that cover their foreign
--   keys are created (and recreated FIRST on rollback); MySQL refuses to drop an index a foreign key needs.
-- Backfill: none needed locally (0 attempts). Elsewhere, before applying: existing rows get the column defaults;
--   any student with two InProgress attempts for one exam would break the unique index only if ActiveMarker were
--   set, and it starts NULL for every existing row, so existing data cannot conflict. Duplicate answer rows per
--   (attempt, question) WOULD block the answer index: check with
--   SELECT StudentAssessmentId, QuestionId, COUNT(*) FROM StudentAssessmentAnswers GROUP BY 1,2 HAVING COUNT(*) > 1;
-- Data loss: none (Status values are short words).
--
-- ===== FORWARD =====
START TRANSACTION;

ALTER TABLE `StudentAssessments` MODIFY COLUMN `Status` varchar(255) CHARACTER SET utf8mb4 NOT NULL;

ALTER TABLE `StudentAssessments` ADD `ActiveMarker` tinyint unsigned NULL;

ALTER TABLE `StudentAssessments` ADD `AttemptNo` int NOT NULL DEFAULT 1;

ALTER TABLE `StudentAssessments` ADD `DeadlineAt` datetime(6) NULL;

ALTER TABLE `StudentAssessments` ADD `ReviewNote` varchar(500) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `StudentAssessments` ADD `ReviewStatus` varchar(20) CHARACTER SET utf8mb4 NOT NULL DEFAULT 'None';

ALTER TABLE `StudentAssessments` ADD `ReviewedAt` datetime(6) NULL;

ALTER TABLE `StudentAssessments` ADD `ReviewedBy` varchar(60) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `StudentAssessments` ADD `SessionId` varchar(32) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `StudentAssessments` ADD `ShuffleSeed` int NOT NULL DEFAULT 0;

ALTER TABLE `StudentAssessments` ADD `SubmittedBy` varchar(20) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `StudentAssessments` ADD `SuspiciousEvents` int NOT NULL DEFAULT 0;

ALTER TABLE `StudentAssessments` ADD `TotalEvents` int NOT NULL DEFAULT 0;

ALTER TABLE `StudentAssessmentAnswers` ADD `SavedAt` datetime(6) NULL;

ALTER TABLE `Assessments` ADD `AutoSubmitAfterViolations` int NULL;

ALTER TABLE `Assessments` ADD `MaxAttempts` int NULL;

ALTER TABLE `Assessments` ADD `ShuffleOptions` tinyint(1) NOT NULL DEFAULT FALSE;

ALTER TABLE `Assessments` ADD `ShuffleQuestions` tinyint(1) NOT NULL DEFAULT FALSE;

ALTER TABLE `Assessments` ADD `SuspiciousThreshold` int NOT NULL DEFAULT 5;

CREATE TABLE `assessment_attempt_events` (
    `Id` bigint NOT NULL AUTO_INCREMENT,
    `StudentAssessmentId` int NOT NULL,
    `AssessmentId` int NOT NULL,
    `StudentId` int NOT NULL,
    `OrganizationId` int NULL,
    `Type` varchar(30) CHARACTER SET utf8mb4 NOT NULL,
    `Count` int NOT NULL,
    `Suspicious` tinyint(1) NOT NULL,
    `Detail` varchar(200) CHARACTER SET utf8mb4 NULL,
    `ClientTime` datetime(6) NULL,
    `OccurredAt` datetime(6) NOT NULL,
    CONSTRAINT `PK_assessment_attempt_events` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_assessment_attempt_events_StudentAssessments_StudentAssessme~` FOREIGN KEY (`StudentAssessmentId`) REFERENCES `StudentAssessments` (`StudentAssessmentId`) ON DELETE CASCADE
) CHARACTER SET=utf8mb4;

CREATE INDEX `IX_StudentAssessments_Status_DeadlineAt` ON `StudentAssessments` (`Status`, `DeadlineAt`);

CREATE UNIQUE INDEX `IX_StudentAssessments_StudentId_AssessmentId_ActiveMarker` ON `StudentAssessments` (`StudentId`, `AssessmentId`, `ActiveMarker`);

CREATE UNIQUE INDEX `IX_StudentAssessmentAnswers_StudentAssessmentId_QuestionId` ON `StudentAssessmentAnswers` (`StudentAssessmentId`, `QuestionId`);

CREATE INDEX `IX_assessment_attempt_events_OrganizationId_OccurredAt` ON `assessment_attempt_events` (`OrganizationId`, `OccurredAt`);

CREATE INDEX `IX_assessment_attempt_events_StudentAssessmentId_OccurredAt` ON `assessment_attempt_events` (`StudentAssessmentId`, `OccurredAt`);

ALTER TABLE `StudentAssessments` DROP INDEX `IX_StudentAssessments_StudentId`;

ALTER TABLE `StudentAssessmentAnswers` DROP INDEX `IX_StudentAssessmentAnswers_StudentAssessmentId`;

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261130110317_AddExamSecurity', '8.0.18');

COMMIT;


-- ===== ROLLBACK =====
-- START TRANSACTION;
-- 
-- CREATE INDEX `IX_StudentAssessments_StudentId` ON `StudentAssessments` (`StudentId`);
-- 
-- CREATE INDEX `IX_StudentAssessmentAnswers_StudentAssessmentId` ON `StudentAssessmentAnswers` (`StudentAssessmentId`);
-- 
-- DROP TABLE `assessment_attempt_events`;
-- 
-- ALTER TABLE `StudentAssessments` DROP INDEX `IX_StudentAssessments_Status_DeadlineAt`;
-- 
-- ALTER TABLE `StudentAssessments` DROP INDEX `IX_StudentAssessments_StudentId_AssessmentId_ActiveMarker`;
-- 
-- ALTER TABLE `StudentAssessmentAnswers` DROP INDEX `IX_StudentAssessmentAnswers_StudentAssessmentId_QuestionId`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `ActiveMarker`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `AttemptNo`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `DeadlineAt`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `ReviewNote`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `ReviewStatus`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `ReviewedAt`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `ReviewedBy`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `SessionId`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `ShuffleSeed`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `SubmittedBy`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `SuspiciousEvents`;
-- 
-- ALTER TABLE `StudentAssessments` DROP COLUMN `TotalEvents`;
-- 
-- ALTER TABLE `StudentAssessmentAnswers` DROP COLUMN `SavedAt`;
-- 
-- ALTER TABLE `Assessments` DROP COLUMN `AutoSubmitAfterViolations`;
-- 
-- ALTER TABLE `Assessments` DROP COLUMN `MaxAttempts`;
-- 
-- ALTER TABLE `Assessments` DROP COLUMN `ShuffleOptions`;
-- 
-- ALTER TABLE `Assessments` DROP COLUMN `ShuffleQuestions`;
-- 
-- ALTER TABLE `Assessments` DROP COLUMN `SuspiciousThreshold`;
-- 
-- ALTER TABLE `StudentAssessments` MODIFY COLUMN `Status` longtext CHARACTER SET utf8mb4 NOT NULL;
-- 
-- DELETE FROM `__EFMigrationsHistory`
-- WHERE `MigrationId` = '20261130110317_AddExamSecurity';
-- 
-- COMMIT;
-- 
-- 
