START TRANSACTION;

CREATE TABLE `OrganizationYoupiMerchants` (
    `Id` int NOT NULL AUTO_INCREMENT,
    `OrganizationId` int NOT NULL,
    `MerchantId` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
    `MerchantKeyProtected` varchar(500) CHARACTER SET utf8mb4 NOT NULL,
    `WebhookSecretProtected` varchar(500) CHARACTER SET utf8mb4 NOT NULL,
    `RouteKey` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
    `VerifiedUpiId` varchar(100) CHARACTER SET utf8mb4 NOT NULL,
    `IsEnabled` tinyint(1) NOT NULL,
    `LinkedBy` int NULL,
    `LinkedAt` datetime(6) NOT NULL,
    `UpdatedAt` datetime(6) NOT NULL,
    `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
    CONSTRAINT `PK_OrganizationYoupiMerchants` PRIMARY KEY (`Id`),
    CONSTRAINT `FK_OrganizationYoupiMerchants_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) CHARACTER SET=utf8mb4;

CREATE UNIQUE INDEX `IX_OrganizationYoupiMerchants_MerchantId` ON `OrganizationYoupiMerchants` (`MerchantId`);

CREATE UNIQUE INDEX `IX_OrganizationYoupiMerchants_OrganizationId` ON `OrganizationYoupiMerchants` (`OrganizationId`);

CREATE UNIQUE INDEX `IX_OrganizationYoupiMerchants_RouteKey` ON `OrganizationYoupiMerchants` (`RouteKey`);

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261126154534_AddOrganizationYoupiMerchants', '8.0.18');

COMMIT;


