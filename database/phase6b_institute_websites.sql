-- Phase 6B, migration M2: 20261127101846_AddInstituteWebsites
-- REVIEW ONLY. Not applied. Apply only after approval, after a backup.
-- M2 comes after M1 (20261127082216_AddEnquirySourceAndOrganization, database/phase6a2_enquiry_source.sql),
-- which is also not applied yet: `dotnet ef database update` applies M1 then M2.
--
-- What changes:
--   Organizations             + Slug varchar(30) NULL, unique index (public website address; never set automatically)
--   OrganizationWebsites      NEW: one row per institute (template, Draft/Published/Offline, draft/published content)
--   OrganizationSlugRedirects NEW: old addresses that redirect to the institute's current one
--   PlatformFeatures          + 6 rows, category 'Website':
--        website.template.modern-academy | .professional-institute | .tech-academy | .premium-education
--        website.customization.advanced | website.customization.full
--   PlanFeatures              + ticks: BASIC -> modern-academy
--                                      PROFESSIONAL -> modern-academy, professional-institute, tech-academy, customization.advanced
--                                      ENTERPRISE -> all six
-- Backfill: none. Existing institutes get no website row and no slug (KINI keeps its site at "/").
-- Data loss: none. Only additions; no existing column or row is changed.
--
-- Backup first:
--   mysqldump --single-transaction talentspheredb9 Organizations PlatformFeatures PlanFeatures OrganizationFeatureOverrides __EFMigrationsHistory > database/backups/<date>_before_M2.sql
--
-- Rollback (removes only what M2 added; run after M2, before M1 if rolling both back):
--   dotnet ef database update 20261127082216_AddEnquirySourceAndOrganization --project backend --configuration Release
--   (Down deletes the website plan ticks, overrides and the 6 features, drops both new tables, the index and Organizations.Slug.
--    Rolling back after institutes registered loses their chosen templates and any website content; back up first.)

START TRANSACTION;

ALTER TABLE `Organizations` ADD `Slug` varchar(30) CHARACTER SET utf8mb4 NULL;

CREATE TABLE `OrganizationSlugRedirects` (
    `Id` int NOT NULL AUTO_INCREMENT,
    `OldSlug` varchar(30) CHARACTER SET utf8mb4 NOT NULL,
    `OrganizationId` int NOT NULL,
    `CreatedAt` datetime(6) NOT NULL,
    CONSTRAINT `PK_OrganizationSlugRedirects` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_OrganizationSlugRedirects_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) CHARACTER SET=utf8mb4;

CREATE TABLE `OrganizationWebsites` (
    `Id` int NOT NULL AUTO_INCREMENT,
    `OrganizationId` int NOT NULL,
    `TemplateCode` varchar(60) CHARACTER SET utf8mb4 NOT NULL,
    `Status` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
    `DraftJson` longtext CHARACTER SET utf8mb4 NULL,
    `PublishedJson` longtext CHARACTER SET utf8mb4 NULL,
    `PublishedAt` datetime(6) NULL,
    `PublishedBy` int NULL,
    `CreatedAt` datetime(6) NOT NULL,
    `UpdatedAt` datetime(6) NOT NULL,
    `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
    CONSTRAINT `PK_OrganizationWebsites` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_OrganizationWebsites_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) CHARACTER SET=utf8mb4;

CREATE UNIQUE INDEX `IX_Organizations_Slug` ON `Organizations` (`Slug`);

CREATE UNIQUE INDEX `IX_OrganizationSlugRedirects_OldSlug` ON `OrganizationSlugRedirects` (`OldSlug`);

CREATE INDEX `IX_OrganizationSlugRedirects_OrganizationId` ON `OrganizationSlugRedirects` (`OrganizationId`);

CREATE UNIQUE INDEX `IX_OrganizationWebsites_OrganizationId` ON `OrganizationWebsites` (`OrganizationId`);

INSERT INTO `PlatformFeatures` (`Code`, `Name`, `Category`, `Description`, `IsCore`, `IsActive`, `SortOrder`, `CreatedAt`, `UpdatedAt`) VALUES
('website.template.modern-academy', 'Website template: Modern Academy', 'Website', 'The default public website design.', 0, 1, 46, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
('website.template.professional-institute', 'Website template: Professional Institute', 'Website', NULL, 0, 1, 47, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
('website.template.tech-academy', 'Website template: Tech Academy', 'Website', NULL, 0, 1, 48, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
('website.template.premium-education', 'Website template: Premium Education', 'Website', NULL, 0, 1, 49, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
('website.customization.advanced', 'Website: advanced customization', 'Website', 'Colours, banners and section order.', 0, 1, 50, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
('website.customization.full', 'Website: full customization', 'Website', 'Everything in advanced, plus custom sections and SEO fields.', 0, 1, 51, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6));

INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN ('website.template.modern-academy') WHERE pl.`Code` = 'BASIC';

INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN ('website.template.modern-academy', 'website.template.professional-institute', 'website.template.tech-academy', 'website.customization.advanced') WHERE pl.`Code` = 'PROFESSIONAL';

INSERT INTO `PlanFeatures` (`PlanId`, `FeatureId`, `CreatedAt`) SELECT pl.`PlanId`, f.`FeatureId`, UTC_TIMESTAMP(6) FROM `SubscriptionPlans` pl JOIN `PlatformFeatures` f ON f.`Code` IN ('website.template.modern-academy', 'website.template.professional-institute', 'website.template.tech-academy', 'website.template.premium-education', 'website.customization.advanced', 'website.customization.full') WHERE pl.`Code` = 'ENTERPRISE';

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261127101846_AddInstituteWebsites', '8.0.18');

COMMIT;


