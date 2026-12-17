-- Phase 7G: website enquiry -> admission conversion (links an enquiry to the enquirer's application; no new admission logic).
-- APPLIED to the local database talentspheredb9 on 2026-11-30 as EF migration AddEnquiryConversion
-- (backup: database/backups/talentspheredb9_{get_in_touches,__efmigrationshistory}_before_7g_20261130_174530.json). Not applied anywhere else.
-- Affected: get_in_touches only (+5 nullable columns, FKs to Courses and CourseEnrollments ON DELETE SET NULL,
--   unique index: one enquiry per application). Backfill: none (enquiries are linked when first checked). Data loss: none.
-- ===== FORWARD =====
START TRANSACTION;

ALTER TABLE `get_in_touches` ADD `ConversionCourseId` int NULL;

ALTER TABLE `get_in_touches` ADD `ConversionStartedAt` datetime(6) NULL;

ALTER TABLE `get_in_touches` ADD `ConversionStartedBy` varchar(60) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `get_in_touches` ADD `ConvertedAt` datetime(6) NULL;

ALTER TABLE `get_in_touches` ADD `CourseEnrollmentId` int NULL;

CREATE INDEX `IX_get_in_touches_ConversionCourseId` ON `get_in_touches` (`ConversionCourseId`);

CREATE UNIQUE INDEX `IX_get_in_touches_CourseEnrollmentId` ON `get_in_touches` (`CourseEnrollmentId`);

CREATE INDEX `IX_get_in_touches_OrganizationId_ConvertedAt` ON `get_in_touches` (`OrganizationId`, `ConvertedAt`);

ALTER TABLE `get_in_touches` ADD CONSTRAINT `FK_get_in_touches_CourseEnrollments_CourseEnrollmentId` FOREIGN KEY (`CourseEnrollmentId`) REFERENCES `CourseEnrollments` (`Id`) ON DELETE SET NULL;

ALTER TABLE `get_in_touches` ADD CONSTRAINT `FK_get_in_touches_Courses_ConversionCourseId` FOREIGN KEY (`ConversionCourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE SET NULL;

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261130121626_AddEnquiryConversion', '8.0.18');

COMMIT;


-- ===== ROLLBACK =====
-- START TRANSACTION;
-- 
-- ALTER TABLE `get_in_touches` DROP FOREIGN KEY `FK_get_in_touches_CourseEnrollments_CourseEnrollmentId`;
-- 
-- ALTER TABLE `get_in_touches` DROP FOREIGN KEY `FK_get_in_touches_Courses_ConversionCourseId`;
-- 
-- ALTER TABLE `get_in_touches` DROP INDEX `IX_get_in_touches_ConversionCourseId`;
-- 
-- ALTER TABLE `get_in_touches` DROP INDEX `IX_get_in_touches_CourseEnrollmentId`;
-- 
-- ALTER TABLE `get_in_touches` DROP INDEX `IX_get_in_touches_OrganizationId_ConvertedAt`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `ConversionCourseId`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `ConversionStartedAt`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `ConversionStartedBy`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `ConvertedAt`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `CourseEnrollmentId`;
-- 
-- DELETE FROM `__EFMigrationsHistory`
-- WHERE `MigrationId` = '20261130121626_AddEnquiryConversion';
-- 
-- COMMIT;
-- 
-- 
