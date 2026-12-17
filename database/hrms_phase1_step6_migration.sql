START TRANSACTION;

CREATE TABLE `AttendanceMonthEvents` (
    `AttendanceMonthEventId` bigint NOT NULL AUTO_INCREMENT,
    `OrganizationId` int NOT NULL,
    `Year` int NOT NULL,
    `Month` int NOT NULL,
    `Event` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
    `ActorUserId` int NULL,
    `ActorRole` varchar(50) CHARACTER SET utf8mb4 NOT NULL,
    `ActorName` varchar(100) CHARACTER SET utf8mb4 NOT NULL,
    `AtUtc` datetime(6) NOT NULL,
    `Reason` varchar(500) CHARACTER SET utf8mb4 NULL,
    `DetailsJson` text CHARACTER SET utf8mb4 NULL,
    `SnapshotVersion` int NULL,
    CONSTRAINT `PK_AttendanceMonthEvents` PRIMARY KEY (`AttendanceMonthEventId`)
) CHARACTER SET=utf8mb4;

CREATE TABLE `AttendanceMonthStatements` (
    `AttendanceMonthStatementId` bigint NOT NULL AUTO_INCREMENT,
    `OrganizationId` int NOT NULL,
    `EmployeeId` int NOT NULL,
    `Year` int NOT NULL,
    `Month` int NOT NULL,
    `Version` int NOT NULL,
    `ActiveKey` tinyint(1) NULL,
    `AttendanceMode` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
    `ScheduledDays` int NOT NULL,
    `PresentDays` int NOT NULL,
    `LateDays` int NOT NULL,
    `HalfDays` int NOT NULL,
    `AbsentDays` int NOT NULL,
    `IncompleteDays` int NOT NULL,
    `PaidLeaveDays` int NOT NULL,
    `UnpaidLeaveDays` int NOT NULL,
    `HolidayDays` int NOT NULL,
    `WeeklyOffDays` int NOT NULL,
    `NotEmployedDays` int NOT NULL,
    `NoClassDays` int NOT NULL,
    `WorkedOnOffDays` int NOT NULL,
    `EarlyLeaveDays` int NOT NULL,
    `OverrideDays` int NOT NULL,
    `ScheduledMinutes` int NOT NULL,
    `WorkedMinutes` int NOT NULL,
    `LateMinutes` int NOT NULL,
    `EarlyMinutes` int NOT NULL,
    `ScheduledClasses` int NOT NULL,
    `HeldClasses` int NOT NULL,
    `MissedClasses` int NOT NULL,
    `VerifiedClasses` int NOT NULL,
    `ScheduledTeachingMinutes` int NOT NULL,
    `CreditedTeachingMinutes` int NOT NULL,
    `BasePayableDays` decimal(6,2) NOT NULL,
    `LateDeductionDays` decimal(6,2) NOT NULL,
    `SandwichDeductionDays` decimal(6,2) NOT NULL,
    `PayableDays` decimal(6,2) NOT NULL,
    `RuleVersion` int NOT NULL,
    `PolicyJson` text CHARACTER SET utf8mb4 NOT NULL,
    `StatementJson` longtext CHARACTER SET utf8mb4 NOT NULL,
    `DayHash` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
    `LockedBy` varchar(100) CHARACTER SET utf8mb4 NOT NULL,
    `LockedAtUtc` datetime(6) NOT NULL,
    `SupersededAtUtc` datetime(6) NULL,
    `SupersededBy` varchar(100) CHARACTER SET utf8mb4 NULL,
    CONSTRAINT `PK_AttendanceMonthStatements` PRIMARY KEY (`AttendanceMonthStatementId`),
    CONSTRAINT `FK_AttendanceMonthStatements_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT
) CHARACTER SET=utf8mb4;

CREATE INDEX `IX_AttendanceMonthEvents_OrganizationId_Year_Month_AtUtc` ON `AttendanceMonthEvents` (`OrganizationId`, `Year`, `Month`, `AtUtc`);

CREATE INDEX `IX_AttendanceMonthStatements_EmployeeId` ON `AttendanceMonthStatements` (`EmployeeId`);

CREATE UNIQUE INDEX `IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mo~1` ON `AttendanceMonthStatements` (`OrganizationId`, `EmployeeId`, `Year`, `Month`, `Version`);

CREATE UNIQUE INDEX `IX_AttendanceMonthStatements_OrganizationId_EmployeeId_Year_Mon~` ON `AttendanceMonthStatements` (`OrganizationId`, `EmployeeId`, `Year`, `Month`, `ActiveKey`);

CREATE INDEX `IX_AttendanceMonthStatements_OrganizationId_Year_Month` ON `AttendanceMonthStatements` (`OrganizationId`, `Year`, `Month`);

INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
VALUES ('20261213111228_AddHrmsMonthStatements', '8.0.18');

COMMIT;

