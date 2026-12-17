-- Phase 7I: single active student session + device and sign-in history.
-- APPLIED to the local database talentspheredb9 on 2026-11-30 as EF migration AddStudentSingleSession
-- (backup: database/backups/talentspheredb9_users_before_7i_20261130_155921.json). Not applied anywhere else.
-- Other environments: back up `Users` and `__EFMigrationsHistory` first, then `dotnet ef database update AddStudentSingleSession`.
--
-- Affected: Users (+ ActiveStudentSessionId varchar(32) NULL); new tables student_sessions and student_login_events.
-- Backfill: none. ActiveStudentSessionId starts NULL for everyone; student tokens issued before this release carry no
--   session id and are refused, so every student signs in once more (agreed rollout). Other roles are unaffected.
-- Data loss: none. Additive only.
-- Rollback:
--   DROP TABLE `student_login_events`; DROP TABLE `student_sessions`;
--   ALTER TABLE `Users` DROP COLUMN `ActiveStudentSessionId`;
--   DELETE FROM `__EFMigrationsHistory` WHERE `MigrationId` LIKE '%_AddStudentSingleSession';
--   (and deploy the previous backend, which issues student tokens without a session id)

START TRANSACTION;

ALTER TABLE `Users` ADD `ActiveStudentSessionId` varchar(32) CHARACTER SET utf8mb4 NULL;

CREATE TABLE `student_login_events` (
    `Id` bigint NOT NULL AUTO_INCREMENT,
    `UserId` int NOT NULL,
    `OrganizationId` int NULL,
    `Outcome` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
    `Detail` varchar(40) CHARACTER SET utf8mb4 NULL,
    `Suspicious` tinyint(1) NOT NULL,
    `SuspiciousReason` varchar(200) CHARACTER SET utf8mb4 NULL,
    `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 NULL,
    `DeviceType` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
    `Browser` varchar(60) CHARACTER SET utf8mb4 NULL,
    `OperatingSystem` varchar(60) CHARACTER SET utf8mb4 NULL,
    `IpAddress` varchar(45) CHARACTER SET utf8mb4 NULL,
    `CreatedAt` datetime(6) NOT NULL,
    CONSTRAINT `PK_student_login_events` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_student_login_events_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT
) CHARACTER SET=utf8mb4;

CREATE TABLE `student_sessions` (
    `Id` bigint NOT NULL AUTO_INCREMENT,
    `SessionId` varchar(32) CHARACTER SET utf8mb4 NOT NULL,
    `UserId` int NOT NULL,
    `OrganizationId` int NULL,
    `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
    `DeviceType` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
    `Browser` varchar(60) CHARACTER SET utf8mb4 NULL,
    `OperatingSystem` varchar(60) CHARACTER SET utf8mb4 NULL,
    `UserAgent` varchar(300) CHARACTER SET utf8mb4 NULL,
    `IpAddress` varchar(45) CHARACTER SET utf8mb4 NULL,
    `PasswordStamp` varchar(16) CHARACTER SET utf8mb4 NOT NULL,
    `CreatedAt` datetime(6) NOT NULL,
    `LastActivityAt` datetime(6) NOT NULL,
    `EndedAt` datetime(6) NULL,
    `EndReason` varchar(30) CHARACTER SET utf8mb4 NULL,
    `EndedBy` varchar(60) CHARACTER SET utf8mb4 NULL,
    CONSTRAINT `PK_student_sessions` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_student_sessions_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT
) CHARACTER SET=utf8mb4;

CREATE INDEX `IX_student_login_events_OrganizationId_CreatedAt` ON `student_login_events` (`OrganizationId`, `CreatedAt`);

CREATE INDEX `IX_student_login_events_OrganizationId_Suspicious_CreatedAt` ON `student_login_events` (`OrganizationId`, `Suspicious`, `CreatedAt`);

CREATE INDEX `IX_student_login_events_UserId_CreatedAt` ON `student_login_events` (`UserId`, `CreatedAt`);

CREATE INDEX `IX_student_sessions_OrganizationId_EndedAt_LastActivityAt` ON `student_sessions` (`OrganizationId`, `EndedAt`, `LastActivityAt`);

CREATE UNIQUE INDEX `IX_student_sessions_SessionId` ON `student_sessions` (`SessionId`);

CREATE INDEX `IX_student_sessions_UserId_EndedAt` ON `student_sessions` (`UserId`, `EndedAt`);

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261130103237_AddStudentSingleSession', '8.0.18');

COMMIT;


