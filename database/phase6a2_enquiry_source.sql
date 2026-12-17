-- Phase 6A.2, migration M1: 20261127082216_AddEnquirySourceAndOrganization
-- REVIEW ONLY. Not applied. Apply only after approval, after a backup of get_in_touches.
--
-- Table affected: get_in_touches (contact / enquiry form submissions). Nothing else changes.
--   + OrganizationId int NULL      whose enquiry: an institute's site, or NULL = Kini EduHub (/platform)
--   + Source varchar(30) NULL      platform-demo | platform-contact | institute-site
--   + index (OrganizationId, Source, CreatedDate) for the Super Admin Leads list
-- Backfill: none. Existing rows keep NULL in both columns, because their owner can't be verified.
--   NULL Source rows are listed nowhere (not as Kini EduHub leads, not as any institute's).
-- Data loss: none. Both columns are nullable additions; no existing column is changed.
--
-- Backup first:
--   mysqldump --single-transaction talentspheredb9 get_in_touches __EFMigrationsHistory > database/backups/<date>_before_M1.sql
--
-- Rollback (removes only what this migration added):
--   dotnet ef database update 20261126154534_AddOrganizationYoupiMerchants --project backend --configuration Release
--   or by hand:
--   DROP INDEX `IX_get_in_touches_OrganizationId_Source_CreatedDate` ON `get_in_touches`;
--   ALTER TABLE `get_in_touches` DROP COLUMN `OrganizationId`, DROP COLUMN `Source`;
--   DELETE FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261127082216_AddEnquirySourceAndOrganization';
--   (Rolling back after leads were collected drops their Source/OrganizationId labels; back up first.)

START TRANSACTION;

ALTER TABLE `get_in_touches` ADD `OrganizationId` int NULL;

ALTER TABLE `get_in_touches` ADD `Source` varchar(30) CHARACTER SET utf8mb4 NULL;

CREATE INDEX `IX_get_in_touches_OrganizationId_Source_CreatedDate` ON `get_in_touches` (`OrganizationId`, `Source`, `CreatedDate`);

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261127082216_AddEnquirySourceAndOrganization', '8.0.18');

COMMIT;


