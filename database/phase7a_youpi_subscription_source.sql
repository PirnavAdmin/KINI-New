START TRANSACTION;

ALTER TABLE `SubscriptionPayments` ADD `GatewayPaymentId` varchar(64) CHARACTER SET utf8mb4 NULL;

ALTER TABLE `SubscriptionPayments` ADD `Source` varchar(20) CHARACTER SET utf8mb4 NOT NULL DEFAULT 'Manual';

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261126142703_AddSubscriptionPaymentSource', '8.0.18');

COMMIT;


