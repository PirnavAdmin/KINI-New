START TRANSACTION;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    ALTER TABLE `EmployeeAttendances` ADD `ShiftId` int NULL;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE TABLE `Shifts` (
        `ShiftId` int NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `Name` varchar(100) CHARACTER SET utf8mb4 NOT NULL,
        `StartTime` time(6) NOT NULL,
        `EndTime` time(6) NOT NULL,
        `BreakMinutes` int NOT NULL,
        `GraceMinutes` int NOT NULL,
        `EarlyLeaveMinutes` int NOT NULL,
        `HalfDayMinMinutes` int NOT NULL,
        `FullDayMinMinutes` int NOT NULL,
        `CrossesMidnight` tinyint(1) NOT NULL,
        `IsDefault` tinyint(1) NOT NULL,
        `IsActive` tinyint(1) NOT NULL,
        `CreatedAtUtc` datetime(6) NOT NULL,
        `CreatedBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        `UpdatedAtUtc` datetime(6) NOT NULL,
        `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        CONSTRAINT `PK_Shifts` PRIMARY KEY (`ShiftId`),
        CONSTRAINT `FK_Shifts_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE TABLE `ShiftAssignments` (
        `ShiftAssignmentId` int NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `EmployeeId` int NOT NULL,
        `ShiftId` int NOT NULL,
        `EffectiveFrom` date NOT NULL,
        `EffectiveTo` date NULL,
        `AssignedBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        `AssignedAtUtc` datetime(6) NOT NULL,
        CONSTRAINT `PK_ShiftAssignments` PRIMARY KEY (`ShiftAssignmentId`),
        CONSTRAINT `FK_ShiftAssignments_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
        CONSTRAINT `FK_ShiftAssignments_Shifts_ShiftId` FOREIGN KEY (`ShiftId`) REFERENCES `Shifts` (`ShiftId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE INDEX `IX_EmployeeAttendances_ShiftId` ON `EmployeeAttendances` (`ShiftId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE INDEX `IX_ShiftAssignments_EmployeeId` ON `ShiftAssignments` (`EmployeeId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE INDEX `IX_ShiftAssignments_OrganizationId_EmployeeId_EffectiveFrom` ON `ShiftAssignments` (`OrganizationId`, `EmployeeId`, `EffectiveFrom`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE INDEX `IX_ShiftAssignments_ShiftId` ON `ShiftAssignments` (`ShiftId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE INDEX `IX_Shifts_OrganizationId_IsDefault` ON `Shifts` (`OrganizationId`, `IsDefault`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    CREATE UNIQUE INDEX `IX_Shifts_OrganizationId_Name` ON `Shifts` (`OrganizationId`, `Name`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    ALTER TABLE `EmployeeAttendances` ADD CONSTRAINT `FK_EmployeeAttendances_Shifts_ShiftId` FOREIGN KEY (`ShiftId`) REFERENCES `Shifts` (`ShiftId`) ON DELETE RESTRICT;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    INSERT INTO `Permissions` (`Module`, `IsActive`) SELECT 'Shifts', 1 FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `Permissions` WHERE `Module` = 'Shifts');

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    INSERT INTO `RolePermissions` (`Role`, `OrganizationId`, `PermissionId`, `CanView`, `CanAdd`, `CanEdit`, `CanDelete`, `CanAccess`) SELECT 'Organization', NULL, p.`PermissionId`, 1, 1, 1, 1, 1 FROM `Permissions` p WHERE p.`Module` = 'Shifts' AND NOT EXISTS (SELECT 1 FROM `RolePermissions` rp WHERE rp.`Role` = 'Organization' AND rp.`OrganizationId` IS NULL AND rp.`PermissionId` = p.`PermissionId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211118_AddHrmsShifts') THEN

    INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
    VALUES ('20261212211118_AddHrmsShifts', '8.0.18');

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

COMMIT;

START TRANSACTION;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE TABLE `Holidays` (
        `HolidayId` int NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `Date` date NOT NULL,
        `Name` varchar(150) CHARACTER SET utf8mb4 NOT NULL,
        `Type` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
        `DepartmentId` int NULL,
        `IsActive` tinyint(1) NOT NULL,
        `CreatedAtUtc` datetime(6) NOT NULL,
        `CreatedBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        CONSTRAINT `PK_Holidays` PRIMARY KEY (`HolidayId`),
        CONSTRAINT `FK_Holidays_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE TABLE `WeeklyOffPolicies` (
        `WeeklyOffPolicyId` int NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `Name` varchar(100) CHARACTER SET utf8mb4 NOT NULL,
        `PatternJson` varchar(1000) CHARACTER SET utf8mb4 NOT NULL,
        `IsDefault` tinyint(1) NOT NULL,
        `IsActive` tinyint(1) NOT NULL,
        `UpdatedAtUtc` datetime(6) NOT NULL,
        `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        CONSTRAINT `PK_WeeklyOffPolicies` PRIMARY KEY (`WeeklyOffPolicyId`),
        CONSTRAINT `FK_WeeklyOffPolicies_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE TABLE `EmployeeWeeklyOffs` (
        `EmployeeWeeklyOffId` int NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `EmployeeId` int NOT NULL,
        `WeeklyOffPolicyId` int NOT NULL,
        `EffectiveFrom` date NOT NULL,
        `EffectiveTo` date NULL,
        CONSTRAINT `PK_EmployeeWeeklyOffs` PRIMARY KEY (`EmployeeWeeklyOffId`),
        CONSTRAINT `FK_EmployeeWeeklyOffs_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
        CONSTRAINT `FK_EmployeeWeeklyOffs_WeeklyOffPolicies_WeeklyOffPolicyId` FOREIGN KEY (`WeeklyOffPolicyId`) REFERENCES `WeeklyOffPolicies` (`WeeklyOffPolicyId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE INDEX `IX_EmployeeWeeklyOffs_EmployeeId` ON `EmployeeWeeklyOffs` (`EmployeeId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE INDEX `IX_EmployeeWeeklyOffs_OrganizationId_EmployeeId_EffectiveFrom` ON `EmployeeWeeklyOffs` (`OrganizationId`, `EmployeeId`, `EffectiveFrom`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE INDEX `IX_EmployeeWeeklyOffs_WeeklyOffPolicyId` ON `EmployeeWeeklyOffs` (`WeeklyOffPolicyId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE UNIQUE INDEX `IX_Holidays_OrganizationId_Date_DepartmentId` ON `Holidays` (`OrganizationId`, `Date`, `DepartmentId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    CREATE INDEX `IX_WeeklyOffPolicies_OrganizationId_IsDefault` ON `WeeklyOffPolicies` (`OrganizationId`, `IsDefault`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211151_AddHrmsWorkCalendar') THEN

    INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
    VALUES ('20261212211151_AddHrmsWorkCalendar', '8.0.18');

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

COMMIT;

START TRANSACTION;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211225_AddHrmsAttendancePolicy') THEN

    CREATE TABLE `AttendancePolicies` (
        `OrganizationId` int NOT NULL,
        `MissedCheckoutGraceMinutes` int NOT NULL,
        `LatesPerHalfDay` int NULL,
        `IncompleteIsPayable` tinyint(1) NOT NULL,
        `HolidayPaid` tinyint(1) NOT NULL,
        `WeeklyOffPaid` tinyint(1) NOT NULL,
        `SandwichRule` tinyint(1) NOT NULL,
        `RequireApprovedDevice` tinyint(1) NOT NULL,
        `SingleStaffSession` tinyint(1) NOT NULL,
        `CheckInIpAllowListJson` varchar(2000) CHARACTER SET utf8mb4 NULL,
        `UpdatedAtUtc` datetime(6) NOT NULL,
        `UpdatedBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        CONSTRAINT `PK_AttendancePolicies` PRIMARY KEY (`OrganizationId`)
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211225_AddHrmsAttendancePolicy') THEN

    INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
    VALUES ('20261212211225_AddHrmsAttendancePolicy', '8.0.18');

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

COMMIT;

START TRANSACTION;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211305_AddHrmsAttendanceDaySummary') THEN

    CREATE TABLE `AttendanceDaySummaries` (
        `AttendanceDaySummaryId` bigint NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `EmployeeId` int NOT NULL,
        `Date` date NOT NULL,
        `ShiftId` int NULL,
        `Status` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
        `ScheduledMinutes` int NOT NULL,
        `WorkedMinutes` int NOT NULL,
        `TeachingMinutes` int NOT NULL,
        `IsLate` tinyint(1) NOT NULL,
        `LateMinutes` int NOT NULL,
        `IsEarlyLeave` tinyint(1) NOT NULL,
        `EarlyMinutes` int NOT NULL,
        `WorkedOnOffDay` tinyint(1) NOT NULL,
        `PayableFraction` decimal(3,2) NOT NULL,
        `Source` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
        `OverrideBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        `OverrideReason` varchar(500) CHARACTER SET utf8mb4 NULL,
        `IsFinal` tinyint(1) NOT NULL,
        `RuleVersion` int NOT NULL,
        `ComputedAtUtc` datetime(6) NOT NULL,
        CONSTRAINT `PK_AttendanceDaySummaries` PRIMARY KEY (`AttendanceDaySummaryId`),
        CONSTRAINT `FK_AttendanceDaySummaries_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211305_AddHrmsAttendanceDaySummary') THEN

    CREATE TABLE `AttendanceMonthLocks` (
        `AttendanceMonthLockId` int NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `Year` int NOT NULL,
        `Month` int NOT NULL,
        `LockedBy` varchar(100) CHARACTER SET utf8mb4 NOT NULL,
        `LockedAtUtc` datetime(6) NOT NULL,
        CONSTRAINT `PK_AttendanceMonthLocks` PRIMARY KEY (`AttendanceMonthLockId`)
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211305_AddHrmsAttendanceDaySummary') THEN

    CREATE INDEX `IX_AttendanceDaySummaries_EmployeeId` ON `AttendanceDaySummaries` (`EmployeeId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211305_AddHrmsAttendanceDaySummary') THEN

    CREATE INDEX `IX_AttendanceDaySummaries_OrganizationId_Date` ON `AttendanceDaySummaries` (`OrganizationId`, `Date`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211305_AddHrmsAttendanceDaySummary') THEN

    CREATE UNIQUE INDEX `IX_AttendanceDaySummaries_OrganizationId_EmployeeId_Date` ON `AttendanceDaySummaries` (`OrganizationId`, `EmployeeId`, `Date`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211305_AddHrmsAttendanceDaySummary') THEN

    CREATE UNIQUE INDEX `IX_AttendanceMonthLocks_OrganizationId_Year_Month` ON `AttendanceMonthLocks` (`OrganizationId`, `Year`, `Month`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211305_AddHrmsAttendanceDaySummary') THEN

    INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
    VALUES ('20261212211305_AddHrmsAttendanceDaySummary', '8.0.18');

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

COMMIT;

START TRANSACTION;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    ALTER TABLE `Users` ADD `ActiveStaffSessionId` varchar(32) CHARACTER SET utf8mb4 NULL;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    ALTER TABLE `EmployeeAttendances` ADD `CheckInDeviceId` int NULL;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    ALTER TABLE `EmployeeAttendances` ADD `CheckInIp` varchar(45) CHARACTER SET utf8mb4 NULL;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    ALTER TABLE `EmployeeAttendances` ADD `CheckOutDeviceId` int NULL;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    ALTER TABLE `EmployeeAttendances` ADD `CheckOutIp` varchar(45) CHARACTER SET utf8mb4 NULL;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    CREATE TABLE `staff_sessions` (
        `Id` bigint NOT NULL AUTO_INCREMENT,
        `SessionId` varchar(32) CHARACTER SET utf8mb4 NOT NULL,
        `UserId` int NOT NULL,
        `OrganizationId` int NOT NULL,
        `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 NULL,
        `UserAgent` varchar(300) CHARACTER SET utf8mb4 NULL,
        `IpAddress` varchar(45) CHARACTER SET utf8mb4 NULL,
        `CreatedAt` datetime(6) NOT NULL,
        `LastActivityAt` datetime(6) NOT NULL,
        `EndedAt` datetime(6) NULL,
        `EndReason` varchar(30) CHARACTER SET utf8mb4 NULL,
        CONSTRAINT `PK_staff_sessions` PRIMARY KEY (`Id`),
        CONSTRAINT `FK_staff_sessions_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    CREATE TABLE `StaffDevices` (
        `StaffDeviceId` int NOT NULL AUTO_INCREMENT,
        `OrganizationId` int NOT NULL,
        `EmployeeId` int NOT NULL,
        `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 NOT NULL,
        `Label` varchar(100) CHARACTER SET utf8mb4 NULL,
        `UserAgent` varchar(300) CHARACTER SET utf8mb4 NULL,
        `Status` varchar(20) CHARACTER SET utf8mb4 NOT NULL,
        `RegisteredAtUtc` datetime(6) NOT NULL,
        `DecidedBy` varchar(100) CHARACTER SET utf8mb4 NULL,
        `DecidedAtUtc` datetime(6) NULL,
        `LastSeenAtUtc` datetime(6) NULL,
        CONSTRAINT `PK_StaffDevices` PRIMARY KEY (`StaffDeviceId`),
        CONSTRAINT `FK_StaffDevices_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT
    ) CHARACTER SET=utf8mb4;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    CREATE UNIQUE INDEX `IX_staff_sessions_SessionId` ON `staff_sessions` (`SessionId`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    CREATE INDEX `IX_staff_sessions_UserId_EndedAt` ON `staff_sessions` (`UserId`, `EndedAt`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    CREATE UNIQUE INDEX `IX_StaffDevices_EmployeeId_DeviceIdHash` ON `StaffDevices` (`EmployeeId`, `DeviceIdHash`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    CREATE INDEX `IX_StaffDevices_OrganizationId_Status` ON `StaffDevices` (`OrganizationId`, `Status`);

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211404_AddHrmsStaffSecurity') THEN

    INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
    VALUES ('20261212211404_AddHrmsStaffSecurity', '8.0.18');

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

COMMIT;

START TRANSACTION;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211449_AddHrmsEmploymentDates') THEN

    ALTER TABLE `Employees` ADD `AttendanceMode` varchar(20) CHARACTER SET utf8mb4 NOT NULL DEFAULT 'Office';

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211449_AddHrmsEmploymentDates') THEN

    ALTER TABLE `Employees` ADD `ExitDate` date NULL;

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

DROP PROCEDURE IF EXISTS MigrationsScript;
DELIMITER //
CREATE PROCEDURE MigrationsScript()
BEGIN
    IF NOT EXISTS(SELECT 1 FROM `__EFMigrationsHistory` WHERE `MigrationId` = '20261212211449_AddHrmsEmploymentDates') THEN

    INSERT INTO `__EFMigrationsHistory` (`MigrationId`, `ProductVersion`)
    VALUES ('20261212211449_AddHrmsEmploymentDates', '8.0.18');

    END IF;
END //
DELIMITER ;
CALL MigrationsScript();
DROP PROCEDURE MigrationsScript;

COMMIT;

