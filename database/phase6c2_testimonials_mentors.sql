-- Phase 6C.2, migration M3: 20261128155243_AddWebsiteTestimonialsAndMentorProfiles
-- REVIEW ONLY. Not applied. Apply only after approval, after a backup of Mentors.
--
-- What changes:
--   Mentors                   + ShowOnWebsite tinyint(1) NOT NULL DEFAULT 0  (every existing mentor stays hidden)
--                             + PublicTitle varchar(100) NULL, PublicBio varchar(500) NULL
--   OrganizationTestimonials  NEW: Id, OrganizationId (FK, RESTRICT), AuthorName, AuthorDetail, Quote, IsPublished,
--                             SortOrder, CreatedBy, CreatedAt, UpdatedAt, ConcurrencyStamp; index (OrganizationId, IsPublished, SortOrder)
-- Backfill: none (ShowOnWebsite = 0 for all existing mentors). Data loss: none. Only additions.
--
-- Backup first:
--   mysqldump --single-transaction talentspheredb9 Mentors __EFMigrationsHistory > database/backups/<date>_before_M3.sql
--
-- Rollback (removes only what M3 added):
--   dotnet ef database update 20261127101846_AddInstituteWebsites --project backend --configuration Release
--   (Rolling back after use deletes the testimonials and the mentors' public title/bio; back up first.)
--
-- NOTE: the new backend build reads these columns whenever it loads mentors, so it must not run before M3 is applied.

START TRANSACTION;

ALTER TABLE `Mentors` ADD `PublicBio` varchar(500) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `Mentors` ADD `PublicTitle` varchar(100) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `Mentors` ADD `ShowOnWebsite` tinyint(1) NOT NULL DEFAULT FALSE;

CREATE TABLE `OrganizationTestimonials` (
    `Id` int NOT NULL AUTO_INCREMENT,
    `OrganizationId` int NOT NULL,
    `AuthorName` varchar(100) CHARACTER SET utf8mb4 NOT NULL,
    `AuthorDetail` varchar(100) CHARACTER SET utf8mb4 NULL,
    `Quote` varchar(600) CHARACTER SET utf8mb4 NOT NULL,
    `IsPublished` tinyint(1) NOT NULL,
    `SortOrder` int NOT NULL,
    `CreatedBy` int NULL,
    `CreatedAt` datetime(6) NOT NULL,
    `UpdatedAt` datetime(6) NOT NULL,
    `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
    CONSTRAINT `PK_OrganizationTestimonials` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_OrganizationTestimonials_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) CHARACTER SET=utf8mb4;

CREATE INDEX `IX_OrganizationTestimonials_OrganizationId_IsPublished_SortOrder` ON `OrganizationTestimonials` (`OrganizationId`, `IsPublished`, `SortOrder`);

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261128155243_AddWebsiteTestimonialsAndMentorProfiles', '8.0.18');

COMMIT;


