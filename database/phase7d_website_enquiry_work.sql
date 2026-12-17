-- Phase 7D: website enquiry assignment, follow-ups and activity history.
-- APPLIED to the local database talentspheredb9 on 2026-11-30 as EF migration AddWebsiteEnquiryWork
-- (backup: database/backups/talentspheredb9_{get_in_touches,permissions,rolepermissions,employeepermissions,__efmigrationshistory}_before_7d_20261130_172331.json).
-- Not applied anywhere else.
-- Affected: get_in_touches (+AssignedEmployeeId FK Employees ON DELETE SET NULL, AssignedAt, AssignedBy, NextFollowUpAt);
--   new tables website_enquiry_follow_ups and website_enquiry_activities (both cascade with their enquiry);
--   Permissions (+'Website Enquiries') and RolePermissions (+ global default for the Organization role: view/edit/access).
-- Backfill: none. Existing enquiries start unassigned with no follow-ups and no history.
-- Data loss: none (additive).
-- ===== FORWARD =====
START TRANSACTION;

ALTER TABLE `get_in_touches` ADD `AssignedAt` datetime(6) NULL;

ALTER TABLE `get_in_touches` ADD `AssignedBy` varchar(60) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `get_in_touches` ADD `AssignedEmployeeId` int NULL;

ALTER TABLE `get_in_touches` ADD `NextFollowUpAt` datetime(6) NULL;

CREATE TABLE `website_enquiry_activities` (
    `Id` bigint NOT NULL AUTO_INCREMENT,
    `EnquiryId` int NOT NULL,
    `OrganizationId` int NOT NULL,
    `Type` varchar(30) CHARACTER SET utf8mb4 NOT NULL,
    `FromValue` varchar(150) CHARACTER SET utf8mb4 NULL,
    `ToValue` varchar(150) CHARACTER SET utf8mb4 NULL,
    `Note` varchar(1000) CHARACTER SET utf8mb4 NULL,
    `Actor` varchar(60) CHARACTER SET utf8mb4 NOT NULL,
    `ActorName` varchar(150) CHARACTER SET utf8mb4 NULL,
    `CreatedAt` datetime(6) NOT NULL,
    CONSTRAINT `PK_website_enquiry_activities` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_website_enquiry_activities_get_in_touches_EnquiryId` FOREIGN KEY (`EnquiryId`) REFERENCES `get_in_touches` (`Id`) ON DELETE CASCADE
) CHARACTER SET=utf8mb4;

CREATE TABLE `website_enquiry_follow_ups` (
    `Id` int NOT NULL AUTO_INCREMENT,
    `EnquiryId` int NOT NULL,
    `OrganizationId` int NOT NULL,
    `DueAt` datetime(6) NOT NULL,
    `Note` varchar(1000) CHARACTER SET utf8mb4 NOT NULL,
    `Status` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
    `Outcome` varchar(1000) CHARACTER SET utf8mb4 NULL,
    `CreatedAt` datetime(6) NOT NULL,
    `CreatedBy` varchar(60) CHARACTER SET utf8mb4 NOT NULL,
    `CreatedByName` varchar(150) CHARACTER SET utf8mb4 NULL,
    `ClosedAt` datetime(6) NULL,
    `ClosedBy` varchar(60) CHARACTER SET utf8mb4 NULL,
    `ClosedByName` varchar(150) CHARACTER SET utf8mb4 NULL,
    CONSTRAINT `PK_website_enquiry_follow_ups` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_website_enquiry_follow_ups_get_in_touches_EnquiryId` FOREIGN KEY (`EnquiryId`) REFERENCES `get_in_touches` (`Id`) ON DELETE CASCADE
) CHARACTER SET=utf8mb4;

CREATE INDEX `IX_get_in_touches_AssignedEmployeeId` ON `get_in_touches` (`AssignedEmployeeId`);

CREATE INDEX `IX_get_in_touches_OrganizationId_AssignedEmployeeId_CreatedDate` ON `get_in_touches` (`OrganizationId`, `AssignedEmployeeId`, `CreatedDate`);

CREATE INDEX `IX_get_in_touches_OrganizationId_NextFollowUpAt` ON `get_in_touches` (`OrganizationId`, `NextFollowUpAt`);

CREATE INDEX `IX_website_enquiry_activities_EnquiryId_CreatedAt` ON `website_enquiry_activities` (`EnquiryId`, `CreatedAt`);

CREATE INDEX `IX_website_enquiry_follow_ups_EnquiryId_Status_DueAt` ON `website_enquiry_follow_ups` (`EnquiryId`, `Status`, `DueAt`);

CREATE INDEX `IX_website_enquiry_follow_ups_OrganizationId_Status_DueAt` ON `website_enquiry_follow_ups` (`OrganizationId`, `Status`, `DueAt`);

ALTER TABLE `get_in_touches` ADD CONSTRAINT `FK_get_in_touches_Employees_AssignedEmployeeId` FOREIGN KEY (`AssignedEmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE SET NULL;

INSERT INTO `Permissions` (`Module`, `IsActive`) SELECT 'Website Enquiries', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `Permissions` WHERE `Module` = 'Website Enquiries')

INSERT INTO `RolePermissions` (`Role`, `OrganizationId`, `PermissionId`, `CanView`, `CanAdd`, `CanEdit`, `CanDelete`, `CanAccess`) SELECT 'Organization', NULL, p.`PermissionId`, 1, 0, 1, 0, 1 FROM `Permissions` p WHERE p.`Module` = 'Website Enquiries' AND NOT EXISTS (SELECT 1 FROM `RolePermissions` rp WHERE rp.`Role` = 'Organization' AND rp.`OrganizationId` IS NULL AND rp.`PermissionId` = p.`PermissionId`)

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261130115443_AddWebsiteEnquiryWork', '8.0.18');

COMMIT;


-- ===== ROLLBACK =====
-- START TRANSACTION;
-- 
-- DELETE FROM `Permissions` WHERE `Module` = 'Website Enquiries'
-- 
-- ALTER TABLE `get_in_touches` DROP FOREIGN KEY `FK_get_in_touches_Employees_AssignedEmployeeId`;
-- 
-- DROP TABLE `website_enquiry_activities`;
-- 
-- DROP TABLE `website_enquiry_follow_ups`;
-- 
-- ALTER TABLE `get_in_touches` DROP INDEX `IX_get_in_touches_AssignedEmployeeId`;
-- 
-- ALTER TABLE `get_in_touches` DROP INDEX `IX_get_in_touches_OrganizationId_AssignedEmployeeId_CreatedDate`;
-- 
-- ALTER TABLE `get_in_touches` DROP INDEX `IX_get_in_touches_OrganizationId_NextFollowUpAt`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `AssignedAt`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `AssignedBy`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `AssignedEmployeeId`;
-- 
-- ALTER TABLE `get_in_touches` DROP COLUMN `NextFollowUpAt`;
-- 
-- DELETE FROM `__EFMigrationsHistory`
-- WHERE `MigrationId` = '20261130115443_AddWebsiteEnquiryWork';
-- 
-- COMMIT;
-- 
-- 
