START TRANSACTION;

CREATE TABLE `OrganizationBrandings` (
    `OrganizationBrandingId` int NOT NULL AUTO_INCREMENT,
    `OrganizationId` int NOT NULL,
    `PrimaryColor` varchar(7) CHARACTER SET utf8mb4 NOT NULL,
    `SecondaryColor` varchar(7) CHARACTER SET utf8mb4 NOT NULL,
    `AccentColor` varchar(7) CHARACTER SET utf8mb4 NULL,
    `BackgroundColor` varchar(7) CHARACTER SET utf8mb4 NULL,
    `Tagline` varchar(120) CHARACTER SET utf8mb4 NULL,
    `ApplyToPortals` tinyint(1) NOT NULL DEFAULT TRUE,
    `UpdatedAt` datetime(6) NOT NULL,
    `UpdatedBy` int NULL,
    CONSTRAINT `PK_OrganizationBrandings` PRIMARY KEY (`OrganizationBrandingId`),
    CONSTRAINT `FK_OrganizationBrandings_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE
) CHARACTER SET=utf8mb4;

CREATE UNIQUE INDEX `IX_OrganizationBrandings_OrganizationId` ON `OrganizationBrandings` (`OrganizationId`);

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261205130745_AddOrganizationBranding', '8.0.18');

COMMIT;

