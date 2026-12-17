-- Phase 7C: Website Enquiries status (New / In Progress / Resolved) and full phone numbers.
-- APPLIED to the local database talentspheredb9 on 2026-11-30 as EF migration 20261130101622_AddWebsiteEnquiryStatus
-- (backup: database/backups/talentspheredb9_get_in_touches_before_7c_20261130_154345.json). Not applied anywhere else.
-- Other environments: back up first, then `dotnet ef database update AddWebsiteEnquiryStatus`.
--
-- Table affected: get_in_touches (contact / enquiry form submissions). Nothing else changes.
--   + Status varchar(20) NOT NULL DEFAULT 'New'    New | InProgress | Resolved
--   + StatusUpdatedAt datetime(6) NULL             when the status last changed
--   + StatusUpdatedBy int NULL                     the institute user who changed it
--   ~ MobileNumber varchar(10) -> varchar(20)      so numbers with a country code fit
--     (today international numbers are kept at the top of the message instead)
--   + index (OrganizationId, Status, CreatedDate) for the institute's Website Enquiries list
--
-- Backfill: every existing row gets Status = 'New' from the column default. Nothing else is touched.
--   Existing rows' owner (OrganizationId / Source) is unchanged; rows with NULL OrganizationId stay
--   visible to Super Admin only, exactly as now.
-- Data loss: none. New columns are additions; MobileNumber only gets wider.
--
-- Backup first:
--   mysqldump --single-transaction talentspheredb9 get_in_touches __EFMigrationsHistory > database/backups/<date>_before_7C.sql
--
-- Rollback (removes only what this adds):
--   DROP INDEX `IX_get_in_touches_OrganizationId_Status_CreatedDate` ON `get_in_touches`;
--   ALTER TABLE `get_in_touches` DROP COLUMN `Status`, DROP COLUMN `StatusUpdatedAt`, DROP COLUMN `StatusUpdatedBy`;
--   ALTER TABLE `get_in_touches` MODIFY `MobileNumber` varchar(10) CHARACTER SET utf8mb4 NOT NULL;
--     (narrowing fails if a stored number is longer than 10 characters; trim those first or keep varchar(20))
--   DELETE FROM `__EFMigrationsHistory` WHERE `MigrationId` LIKE '%_AddWebsiteEnquiryStatus';

START TRANSACTION;

ALTER TABLE `get_in_touches` ADD `Status` varchar(20) CHARACTER SET utf8mb4 NOT NULL DEFAULT 'New';

ALTER TABLE `get_in_touches` ADD `StatusUpdatedAt` datetime(6) NULL;

ALTER TABLE `get_in_touches` ADD `StatusUpdatedBy` int NULL;

ALTER TABLE `get_in_touches` MODIFY `MobileNumber` varchar(20) CHARACTER SET utf8mb4 NOT NULL;

CREATE INDEX `IX_get_in_touches_OrganizationId_Status_CreatedDate` ON `get_in_touches` (`OrganizationId`, `Status`, `CreatedDate`);

-- The EF migration adds its own __EFMigrationsHistory row when applied with `dotnet ef database update`.

COMMIT;
