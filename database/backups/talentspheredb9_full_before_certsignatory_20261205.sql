-- MySQL dump 10.13  Distrib 8.4.9, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: talentspheredb9
-- ------------------------------------------------------
-- Server version	8.4.9

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `__efmigrationshistory`
--

DROP TABLE IF EXISTS `__efmigrationshistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `__efmigrationshistory` (
  `MigrationId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProductVersion` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MigrationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `__efmigrationshistory`
--

LOCK TABLES `__efmigrationshistory` WRITE;
/*!40000 ALTER TABLE `__efmigrationshistory` DISABLE KEYS */;
INSERT INTO `__efmigrationshistory` VALUES ('20261022092454_InitialCreate','8.0.18'),('20261027123432_AddPublicCourseVisibility','8.0.18'),('20261102043945_InitialCreate','8.0.18'),('20261105050629_AddCourseEnrollmentUpiPaymentWorkflow','8.0.18'),('20261105070308_AddOrganizationPaymentSettingsPermission','8.0.18'),('20261106115801_FinalUpiPaymentModuleUpdates','8.0.18'),('20261111122426_AddGuestEnrollmentSupport','8.0.18'),('20261118090000_AdoptCourseEnrollmentUpiWorkflow','8.0.18'),('20261118100000_AddLeaveRequestAttachments','8.0.18'),('20261118110000_AddCoursePosterUrl','8.0.18'),('20261118120000_AddOrganizationLogoUrl','8.0.18'),('20261124163754_AddSuperAdminMfaAndPlatformAuditLog','8.0.18'),('20261124172441_AddOrganizationLifecycle','8.0.18'),('20261125005743_AddOrganizationProfileAndTenantCatalogs','8.0.18'),('20261125015207_AddPlatformSubscriptionBilling','8.0.18'),('20261125181714_AddFeatureAccessAndPlatformRoles','8.0.18'),('20261126013534_AddPlatformOperations','8.0.18'),('20261126142703_AddSubscriptionPaymentSource','8.0.18'),('20261126154534_AddOrganizationYoupiMerchants','8.0.18'),('20261127082216_AddEnquirySourceAndOrganization','8.0.18'),('20261127101846_AddInstituteWebsites','8.0.18'),('20261128155243_AddWebsiteTestimonialsAndMentorProfiles','8.0.18'),('20261130101622_AddWebsiteEnquiryStatus','8.0.18'),('20261130103237_AddStudentSingleSession','8.0.18'),('20261130110317_AddExamSecurity','8.0.18'),('20261130115443_AddWebsiteEnquiryWork','8.0.18'),('20261130121626_AddEnquiryConversion','8.0.18'),('20261205050149_AddWebsiteTheme','8.0.18');
/*!40000 ALTER TABLE `__efmigrationshistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assessment_attempt_events`
--

DROP TABLE IF EXISTS `assessment_attempt_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assessment_attempt_events` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `StudentAssessmentId` int NOT NULL,
  `AssessmentId` int NOT NULL,
  `StudentId` int NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `Type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Count` int NOT NULL,
  `Suspicious` tinyint(1) NOT NULL,
  `Detail` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ClientTime` datetime(6) DEFAULT NULL,
  `OccurredAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_assessment_attempt_events_OrganizationId_OccurredAt` (`OrganizationId`,`OccurredAt`),
  KEY `IX_assessment_attempt_events_StudentAssessmentId_OccurredAt` (`StudentAssessmentId`,`OccurredAt`),
  CONSTRAINT `FK_assessment_attempt_events_StudentAssessments_StudentAssessme~` FOREIGN KEY (`StudentAssessmentId`) REFERENCES `studentassessments` (`StudentAssessmentId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assessment_attempt_events`
--

LOCK TABLES `assessment_attempt_events` WRITE;
/*!40000 ALTER TABLE `assessment_attempt_events` DISABLE KEYS */;
INSERT INTO `assessment_attempt_events` VALUES (1,1,3,17,3,'Started',1,0,NULL,NULL,'2026-11-30 11:27:10.142853'),(2,1,3,17,3,'DeviceChanged',1,1,'Continued from another sign-in',NULL,'2026-11-30 11:27:11.664644'),(3,1,3,17,3,'TabHidden',2,1,NULL,NULL,'2026-11-30 11:27:11.763399'),(4,1,3,17,3,'Copy',1,1,NULL,NULL,'2026-11-30 11:27:11.763848'),(5,1,3,17,3,'Reviewed',1,0,'Flagged by OrganizationAdmin:3: Two tab switches early on; check with the student',NULL,'2026-11-30 11:27:12.635681'),(6,1,3,17,3,'Submitted',1,0,NULL,NULL,'2026-11-30 11:27:12.923278'),(7,7,3,18,3,'Started',1,0,NULL,NULL,'2026-11-30 11:27:13.221757'),(8,7,3,18,3,'AutoSubmitted',1,0,'Time ran out',NULL,'2026-11-30 11:27:27.144298'),(9,8,4,19,4,'Started',1,0,NULL,NULL,'2026-11-30 11:27:28.675375'),(10,8,4,19,4,'Submitted',1,0,NULL,NULL,'2026-11-30 11:27:28.824034'),(11,9,3,18,3,'Started',1,0,NULL,NULL,'2026-11-30 11:28:06.939442'),(12,9,3,18,3,'Copy',1,1,NULL,'2026-11-30 11:28:31.114000','2026-11-30 11:28:34.495108'),(13,9,3,18,3,'ContextMenu',1,1,NULL,'2026-11-30 11:28:31.132000','2026-11-30 11:28:34.495748'),(14,9,3,18,3,'Reload',1,1,NULL,'2026-11-30 11:28:39.989000','2026-11-30 11:28:45.082802'),(15,9,3,18,3,'AutoSubmitted',1,0,'Time ran out',NULL,'2026-11-30 11:40:00.518765');
/*!40000 ALTER TABLE `assessment_attempt_events` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assessmentoptions`
--

DROP TABLE IF EXISTS `assessmentoptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assessmentoptions` (
  `OptionId` int NOT NULL AUTO_INCREMENT,
  `QuestionId` int NOT NULL,
  `OptionText` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsCorrect` tinyint(1) NOT NULL,
  PRIMARY KEY (`OptionId`),
  KEY `IX_AssessmentOptions_QuestionId` (`QuestionId`),
  CONSTRAINT `FK_AssessmentOptions_AssessmentQuestions_QuestionId` FOREIGN KEY (`QuestionId`) REFERENCES `assessmentquestions` (`QuestionId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assessmentoptions`
--

LOCK TABLES `assessmentoptions` WRITE;
/*!40000 ALTER TABLE `assessmentoptions` DISABLE KEYS */;
INSERT INTO `assessmentoptions` VALUES (1,3,'useEffect',0),(2,1,'XML',0),(3,4,'Building user interfaces',1),(4,5,'State',0),(5,2,'To define CSS styles',0),(6,1,'JSX',1),(7,2,'To handle side effects in a component',1),(8,4,'Managing relational databases',0),(9,3,'useContext',0),(10,2,'To create class constructors',0),(11,1,'SQL',0),(12,4,'Creating operating systems',0),(13,3,'useState',1),(14,5,'Props',1),(15,1,'YAML',0),(16,2,'To replace all props',0),(17,3,'useMemo',0),(18,4,'Compiling Java programs',0),(19,5,'Effect',0),(20,5,'Ref',0),(21,6,'Building user interfaces',1),(22,6,'Managing relational databases',0),(23,6,'Creating operating systems',0),(24,6,'Compiling Java programs',0),(25,7,'To define CSS styles',0),(26,7,'To handle side effects in a component',1),(27,7,'To create class constructors',0),(28,7,'To replace all props',0),(29,8,'State',0),(30,8,'Props',1),(31,8,'Effect',0),(32,8,'Ref',0),(33,9,'XML',0),(34,9,'JSX',1),(35,9,'SQL',0),(36,9,'YAML',0),(37,10,'useEffect',0),(38,10,'useContext',0),(39,10,'useState',1),(40,10,'useMemo',0),(41,11,'right',1),(42,11,'wrong',0),(43,12,'right',1),(44,12,'wrong',0),(45,13,'right',1),(46,13,'wrong',0),(47,14,'right',1),(48,14,'wrong',0),(49,15,'right',1),(50,15,'wrong',0),(51,16,'right',1),(52,16,'wrong',0);
/*!40000 ALTER TABLE `assessmentoptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assessmentquestions`
--

DROP TABLE IF EXISTS `assessmentquestions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assessmentquestions` (
  `QuestionId` int NOT NULL AUTO_INCREMENT,
  `AssessmentId` int NOT NULL,
  `QuestionText` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `QuestionType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Marks` int NOT NULL,
  `Difficulty` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CorrectAnswer` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `OrderNo` int NOT NULL,
  PRIMARY KEY (`QuestionId`),
  KEY `IX_AssessmentQuestions_AssessmentId` (`AssessmentId`),
  CONSTRAINT `FK_AssessmentQuestions_Assessments_AssessmentId` FOREIGN KEY (`AssessmentId`) REFERENCES `assessments` (`AssessmentId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assessmentquestions`
--

LOCK TABLES `assessmentquestions` WRITE;
/*!40000 ALTER TABLE `assessmentquestions` DISABLE KEYS */;
INSERT INTO `assessmentquestions` VALUES (1,1,'Which syntax extension is commonly used to describe UI in React?','MCQ',5,'Easy','JSX',2),(2,1,'What is the purpose of the useEffect Hook?','MCQ',5,'Medium','To handle side effects in a component',5),(3,1,'Which React Hook is commonly used to manage state in a function component?','MCQ',5,'Medium','useState',4),(4,1,'What is React primarily used for?','MCQ',5,'Easy','Building user interfaces',1),(5,1,'Which React feature lets a component receive data from its parent?','MCQ',5,'Easy','Props',3),(6,2,'What is React primarily used for?','MCQ',5,'Easy','Building user interfaces',1),(7,2,'What is the purpose of the useEffect Hook?','MCQ',5,'Medium','To handle side effects in a component',5),(8,2,'Which React feature lets a component receive data from its parent?','MCQ',5,'Easy','Props',3),(9,2,'Which syntax extension is commonly used to describe UI in React?','MCQ',5,'Easy','JSX',2),(10,2,'Which React Hook is commonly used to manage state in a function component?','MCQ',5,'Medium','useState',4),(11,3,'7J question 1','MCQ',10,'Easy',NULL,1),(12,3,'7J question 2','MCQ',10,'Easy',NULL,2),(13,3,'7J question 3','MCQ',10,'Easy',NULL,3),(14,4,'7J question 1','MCQ',10,'Easy',NULL,1),(15,4,'7J question 2','MCQ',10,'Easy',NULL,2),(16,4,'7J question 3','MCQ',10,'Easy',NULL,3);
/*!40000 ALTER TABLE `assessmentquestions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assessments`
--

DROP TABLE IF EXISTS `assessments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assessments` (
  `AssessmentId` int NOT NULL AUTO_INCREMENT,
  `Title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CourseId` int NOT NULL,
  `BatchId` int NOT NULL,
  `TotalMarks` int NOT NULL,
  `PassingMarks` int NOT NULL,
  `DurationMinutes` int NOT NULL,
  `AssessmentType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StartDate` datetime(6) NOT NULL,
  `EndDate` datetime(6) NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) DEFAULT NULL,
  `AutoSubmitAfterViolations` int DEFAULT NULL,
  `MaxAttempts` int DEFAULT NULL,
  `ShuffleOptions` tinyint(1) NOT NULL DEFAULT '0',
  `ShuffleQuestions` tinyint(1) NOT NULL DEFAULT '0',
  `SuspiciousThreshold` int NOT NULL DEFAULT '5',
  PRIMARY KEY (`AssessmentId`),
  KEY `IX_Assessments_BatchId` (`BatchId`),
  KEY `IX_Assessments_CourseId` (`CourseId`),
  CONSTRAINT `FK_Assessments_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Assessments_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assessments`
--

LOCK TABLES `assessments` WRITE;
/*!40000 ALTER TABLE `assessments` DISABLE KEYS */;
INSERT INTO `assessments` VALUES (1,'Test','',1,3,25,5,36,'MCQ','2026-11-11 07:00:00.000000','2026-11-11 07:36:00.000000','Published','2026-11-11 06:38:07.007219','2026-11-11 06:38:17.563942',NULL,NULL,0,0,5),(2,'Test 2','',1,3,25,5,1440,'MCQ','2026-11-11 07:00:00.000000','2026-11-12 07:00:00.000000','Published','2026-11-11 06:50:45.653031','2026-11-11 06:50:55.780012',NULL,NULL,0,0,5),(3,'7J Test Exam (A)','Phase 7J automated test',12,11,30,20,10,'MCQ','2026-11-30 10:27:00.000000','2026-12-02 11:27:00.000000','Published','2026-11-30 11:27:01.356446','2026-11-30 11:27:04.199184',NULL,NULL,0,0,5),(4,'7J Test Exam (B)','Phase 7J automated test',13,12,30,20,10,'MCQ','2026-11-30 10:27:00.000000','2026-12-02 11:27:00.000000','Published','2026-11-30 11:27:04.405510','2026-11-30 11:27:28.558370',NULL,1,1,1,3);
/*!40000 ALTER TABLE `assessments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendances`
--

DROP TABLE IF EXISTS `attendances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendances` (
  `AttendanceId` int NOT NULL AUTO_INCREMENT,
  `StudentId` int NOT NULL,
  `AttendancePercentage` decimal(5,2) NOT NULL,
  `LiveClassId` int NOT NULL,
  `FirstJoinTime` datetime(6) DEFAULT NULL,
  `LastLeaveTime` datetime(6) DEFAULT NULL,
  `TotalDurationMinutes` int NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsLate` tinyint(1) NOT NULL,
  `LeftEarly` tinyint(1) NOT NULL,
  `IsAutoMarked` tinyint(1) NOT NULL,
  `IsSynced` tinyint(1) NOT NULL,
  `LastSyncedAt` datetime(6) DEFAULT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`AttendanceId`),
  UNIQUE KEY `IX_Attendances_StudentId_LiveClassId` (`StudentId`,`LiveClassId`),
  KEY `IX_Attendances_LiveClassId` (`LiveClassId`),
  CONSTRAINT `FK_Attendances_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `liveclasses` (`LiveClassId`) ON DELETE CASCADE,
  CONSTRAINT `FK_Attendances_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendances`
--

LOCK TABLES `attendances` WRITE;
/*!40000 ALTER TABLE `attendances` DISABLE KEYS */;
/*!40000 ALTER TABLE `attendances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendancesessions`
--

DROP TABLE IF EXISTS `attendancesessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendancesessions` (
  `AttendanceSessionId` int NOT NULL AUTO_INCREMENT,
  `AttendanceId` int NOT NULL,
  `JoinedAt` datetime(6) NOT NULL,
  `LeftAt` datetime(6) DEFAULT NULL,
  `DurationMinutes` int NOT NULL,
  `MeetingParticipantId` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ParticipantEmail` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ParticipantName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsCompleted` tinyint(1) NOT NULL,
  PRIMARY KEY (`AttendanceSessionId`),
  KEY `IX_AttendanceSessions_AttendanceId` (`AttendanceId`),
  CONSTRAINT `FK_AttendanceSessions_Attendances_AttendanceId` FOREIGN KEY (`AttendanceId`) REFERENCES `attendances` (`AttendanceId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendancesessions`
--

LOCK TABLES `attendancesessions` WRITE;
/*!40000 ALTER TABLE `attendancesessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `attendancesessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `batchassignmenthistory`
--

DROP TABLE IF EXISTS `batchassignmenthistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `batchassignmenthistory` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `CourseEnrollmentId` int NOT NULL,
  `PreviousBatchId` int DEFAULT NULL,
  `NewBatchId` int NOT NULL,
  `ActionBy` int DEFAULT NULL,
  `Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_BatchAssignmentHistory_ActionBy` (`ActionBy`),
  KEY `IX_BatchAssignmentHistory_CourseEnrollmentId_CreatedAt` (`CourseEnrollmentId`,`CreatedAt`),
  KEY `IX_BatchAssignmentHistory_NewBatchId` (`NewBatchId`),
  KEY `IX_BatchAssignmentHistory_PreviousBatchId` (`PreviousBatchId`),
  CONSTRAINT `FK_BatchAssignmentHistory_Batches_NewBatchId` FOREIGN KEY (`NewBatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_BatchAssignmentHistory_Batches_PreviousBatchId` FOREIGN KEY (`PreviousBatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_BatchAssignmentHistory_CourseEnrollments_CourseEnrollmentId` FOREIGN KEY (`CourseEnrollmentId`) REFERENCES `courseenrollments` (`Id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_BatchAssignmentHistory_Users_ActionBy` FOREIGN KEY (`ActionBy`) REFERENCES `users` (`UserId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `batchassignmenthistory`
--

LOCK TABLES `batchassignmenthistory` WRITE;
/*!40000 ALTER TABLE `batchassignmenthistory` DISABLE KEYS */;
INSERT INTO `batchassignmenthistory` VALUES (1,3,NULL,6,NULL,'Batch assigned at approval','2026-11-18 05:00:10.337792','OrganizationAdmin:1'),(2,6,NULL,6,NULL,'Batch assigned at approval','2026-11-18 05:49:54.694452','OrganizationAdmin:1'),(3,7,NULL,7,NULL,'Batch assigned at approval','2026-11-24 09:02:41.733127','OrganizationAdmin:1'),(4,8,NULL,7,NULL,'Batch assigned at approval','2026-11-24 09:21:48.954358','OrganizationAdmin:1'),(5,9,NULL,10,NULL,'Batch assigned at approval','2026-11-24 10:26:45.909226','OrganizationAdmin:1');
/*!40000 ALTER TABLE `batchassignmenthistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `batches`
--

DROP TABLE IF EXISTS `batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `batches` (
  `BatchId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `BatchName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MentorId` int NOT NULL,
  `CourseId` int NOT NULL,
  `BatchType` int NOT NULL,
  `StartDate` datetime(6) NOT NULL,
  `EndDate` datetime(6) NOT NULL,
  `Capacity` int NOT NULL,
  `EnrolledStudents` int NOT NULL,
  `LiveClasses` int NOT NULL,
  `RecordedClasses` int NOT NULL,
  `Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` int NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `ModifiedDate` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`BatchId`),
  KEY `IX_Batches_CourseId` (`CourseId`),
  KEY `IX_Batches_MentorId` (`MentorId`),
  KEY `IX_Batches_OrganizationId_BatchName` (`OrganizationId`,`BatchName`),
  CONSTRAINT `FK_Batches_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Batches_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `mentors` (`MentorId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Batches_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `batches`
--

LOCK TABLES `batches` WRITE;
/*!40000 ALTER TABLE `batches` DISABLE KEYS */;
INSERT INTO `batches` VALUES (1,1,'Java Full Stack 1',6,3,0,'2026-11-02 13:00:00.000000','2026-12-02 13:00:00.000000',25,7,0,0,'',1,'2026-11-02 06:50:38.562135','2026-11-13 04:56:43.437203'),(2,1,'Cybersecurity 1',6,5,0,'2026-11-01 13:00:00.000000','2027-01-01 13:00:00.000000',25,5,0,0,'',1,'2026-11-02 06:51:11.134070','2026-11-09 06:19:15.716718'),(3,1,'React.js 1',1,1,0,'2026-11-01 18:30:00.000000','2027-01-01 18:30:00.000000',25,5,0,0,'',1,'2026-11-02 06:51:44.636948','2026-11-11 06:04:48.104114'),(5,1,'ML 1',5,9,0,'2026-11-06 00:00:00.000000','2027-02-06 00:00:00.000000',25,1,0,0,'',1,'2026-11-06 10:23:45.730643',NULL),(6,1,'Python 1',1,2,0,'2026-11-18 00:00:00.000000','2026-12-19 00:00:00.000000',25,1,0,0,'',0,'2026-11-18 04:59:41.250166',NULL),(7,1,'Devops 1',2,7,0,'2026-11-24 00:00:00.000000','2026-12-24 00:00:00.000000',25,2,0,0,'',0,'2026-11-24 09:02:15.740372',NULL),(10,1,'RPA 1',9,11,0,'2026-11-24 00:00:00.000000','2026-12-24 00:00:00.000000',25,1,0,0,'',0,'2026-11-24 10:11:37.219233',NULL),(11,3,'7I Test Batch (completed)',10,12,0,'2026-10-01 10:45:14.000000','2026-10-31 10:45:14.000000',1,0,0,0,NULL,2,'2026-11-30 10:45:14.000000',NULL),(12,4,'7I Test Batch (completed)',11,13,0,'2026-10-01 10:45:14.000000','2026-10-31 10:45:14.000000',1,0,0,0,NULL,2,'2026-11-30 10:45:14.000000',NULL);
/*!40000 ALTER TABLE `batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `batchmodulecompletions`
--

DROP TABLE IF EXISTS `batchmodulecompletions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `batchmodulecompletions` (
  `BatchModuleCompletionId` int NOT NULL AUTO_INCREMENT,
  `BatchId` int NOT NULL,
  `CourseId` int NOT NULL,
  `ModuleId` int NOT NULL,
  `IsCompleted` tinyint(1) DEFAULT NULL,
  `CompletedAtUtc` datetime(6) DEFAULT NULL,
  `CompletedByMentorId` int DEFAULT NULL,
  `Notes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpdatedAtUtc` datetime(6) NOT NULL,
  PRIMARY KEY (`BatchModuleCompletionId`),
  UNIQUE KEY `IX_BatchModuleCompletions_BatchId_ModuleId` (`BatchId`,`ModuleId`),
  KEY `IX_BatchModuleCompletions_CourseId` (`CourseId`),
  KEY `IX_BatchModuleCompletions_ModuleId` (`ModuleId`),
  CONSTRAINT `FK_BatchModuleCompletions_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_BatchModuleCompletions_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `coursemodules` (`ModuleId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_BatchModuleCompletions_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `batchmodulecompletions`
--

LOCK TABLES `batchmodulecompletions` WRITE;
/*!40000 ALTER TABLE `batchmodulecompletions` DISABLE KEYS */;
/*!40000 ALTER TABLE `batchmodulecompletions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `branches`
--

DROP TABLE IF EXISTS `branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `branches` (
  `BranchId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `BranchName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Location` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Status` tinyint(1) NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`BranchId`),
  KEY `IX_Branches_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Branches_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `branches`
--

LOCK TABLES `branches` WRITE;
/*!40000 ALTER TABLE `branches` DISABLE KEYS */;
INSERT INTO `branches` VALUES (1,1,'Kini','Madhapur, Hyderabad',NULL,0,'2026-11-18 08:42:35.997836'),(2,4,'TEST B into A','x',NULL,1,'2026-11-26 12:25:24.458498');
/*!40000 ALTER TABLE `branches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chatattachments`
--

DROP TABLE IF EXISTS `chatattachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chatattachments` (
  `AttachmentId` int NOT NULL AUTO_INCREMENT,
  `ConversationId` int NOT NULL,
  `MessageId` int DEFAULT NULL,
  `OriginalFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoredFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FileType` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FileSize` bigint NOT NULL,
  `StoragePath` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedBy` int NOT NULL,
  `UploadedByType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedAt` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `ChatConversationConversationId` int DEFAULT NULL,
  PRIMARY KEY (`AttachmentId`),
  KEY `IX_ChatAttachments_ChatConversationConversationId` (`ChatConversationConversationId`),
  KEY `IX_ChatAttachments_ConversationId` (`ConversationId`),
  KEY `IX_ChatAttachments_MessageId` (`MessageId`),
  KEY `IX_ChatAttachments_UploadedBy` (`UploadedBy`),
  CONSTRAINT `FK_ChatAttachments_ChatConversations_ChatConversationConversati~` FOREIGN KEY (`ChatConversationConversationId`) REFERENCES `chatconversations` (`ConversationId`),
  CONSTRAINT `FK_ChatAttachments_ChatConversations_ConversationId` FOREIGN KEY (`ConversationId`) REFERENCES `chatconversations` (`ConversationId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chatattachments`
--

LOCK TABLES `chatattachments` WRITE;
/*!40000 ALTER TABLE `chatattachments` DISABLE KEYS */;
/*!40000 ALTER TABLE `chatattachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chatconversations`
--

DROP TABLE IF EXISTS `chatconversations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chatconversations` (
  `ConversationId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `MentorId` int NOT NULL,
  `StudentId` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `LastMessageAt` datetime(6) DEFAULT NULL,
  `IsActive` tinyint(1) NOT NULL,
  PRIMARY KEY (`ConversationId`),
  UNIQUE KEY `IX_ChatConversations_OrganizationId_MentorId_StudentId` (`OrganizationId`,`MentorId`,`StudentId`),
  KEY `IX_ChatConversations_MentorId` (`MentorId`),
  KEY `IX_ChatConversations_StudentId` (`StudentId`),
  CONSTRAINT `FK_ChatConversations_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `mentors` (`MentorId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_ChatConversations_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_ChatConversations_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chatconversations`
--

LOCK TABLES `chatconversations` WRITE;
/*!40000 ALTER TABLE `chatconversations` DISABLE KEYS */;
INSERT INTO `chatconversations` VALUES (1,1,1,12,'2026-11-12 10:05:11.174260','2026-11-12 10:42:39.112322',1),(2,1,2,16,'2026-11-24 09:06:07.992116',NULL,1);
/*!40000 ALTER TABLE `chatconversations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chatmessages`
--

DROP TABLE IF EXISTS `chatmessages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chatmessages` (
  `MessageId` int NOT NULL AUTO_INCREMENT,
  `ConversationId` int NOT NULL,
  `SenderType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SenderId` int NOT NULL,
  `Message` varchar(5000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SentAt` datetime(6) NOT NULL,
  `IsRead` tinyint(1) NOT NULL,
  `ReadAt` datetime(6) DEFAULT NULL,
  `AttachmentId` int DEFAULT NULL,
  PRIMARY KEY (`MessageId`),
  UNIQUE KEY `IX_ChatMessages_AttachmentId` (`AttachmentId`),
  KEY `IX_ChatMessages_ConversationId` (`ConversationId`),
  KEY `IX_ChatMessages_SentAt` (`SentAt`),
  CONSTRAINT `FK_ChatMessages_ChatAttachments_AttachmentId` FOREIGN KEY (`AttachmentId`) REFERENCES `chatattachments` (`AttachmentId`) ON DELETE SET NULL,
  CONSTRAINT `FK_ChatMessages_ChatConversations_ConversationId` FOREIGN KEY (`ConversationId`) REFERENCES `chatconversations` (`ConversationId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chatmessages`
--

LOCK TABLES `chatmessages` WRITE;
/*!40000 ALTER TABLE `chatmessages` DISABLE KEYS */;
INSERT INTO `chatmessages` VALUES (1,1,'Student',12,'Hi','2026-11-12 10:42:39.112322',0,NULL,NULL);
/*!40000 ALTER TABLE `chatmessages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `competencies`
--

DROP TABLE IF EXISTS `competencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `competencies` (
  `CompetencyId` int NOT NULL AUTO_INCREMENT,
  `CompetencyName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `CreatedDate` datetime(6) NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  PRIMARY KEY (`CompetencyId`),
  KEY `IX_Competencies_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Competencies_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `competencies`
--

LOCK TABLES `competencies` WRITE;
/*!40000 ALTER TABLE `competencies` DISABLE KEYS */;
/*!40000 ALTER TABLE `competencies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `coupons`
--

DROP TABLE IF EXISTS `coupons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coupons` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `CouponCode` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DiscountPercentage` decimal(5,2) NOT NULL,
  `DiscountAmount` decimal(18,2) DEFAULT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `ExpiryDate` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coupons`
--

LOCK TABLES `coupons` WRITE;
/*!40000 ALTER TABLE `coupons` DISABLE KEYS */;
/*!40000 ALTER TABLE `coupons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `courseenrollments`
--

DROP TABLE IF EXISTS `courseenrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courseenrollments` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnrollmentNumber` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StudentId` int DEFAULT NULL,
  `CourseId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `CourseFee` decimal(18,2) NOT NULL,
  `FullName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MobileNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Qualification` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CollegeName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Address` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `EnrollmentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CurrentBatchId` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) DEFAULT NULL,
  `PaymentReference` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '',
  `EnrollmentAccessKeyExpiresAt` datetime(6) DEFAULT NULL,
  `EnrollmentAccessKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PaymentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'NotSubmitted',
  `AccountStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'NotCreated',
  `UserId` int DEFAULT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedAt` datetime(6) DEFAULT NULL,
  `RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TermsAcceptedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_CourseEnrollments_EnrollmentNumber` (`EnrollmentNumber`),
  UNIQUE KEY `IX_CourseEnrollments_PaymentReference` (`PaymentReference`),
  UNIQUE KEY `IX_CourseEnrollments_IdempotencyKeyHash` (`IdempotencyKeyHash`),
  KEY `IX_CourseEnrollments_CourseId` (`CourseId`),
  KEY `IX_CourseEnrollments_CurrentBatchId` (`CurrentBatchId`),
  KEY `IX_CourseEnrollments_OrganizationId_EnrollmentStatus` (`OrganizationId`,`EnrollmentStatus`),
  KEY `IX_CourseEnrollments_StudentId_EnrollmentStatus` (`StudentId`,`EnrollmentStatus`),
  KEY `IX_CourseEnrollments_UserId` (`UserId`),
  KEY `IX_CourseEnrollments_OrganizationId_CourseId_Email` (`OrganizationId`,`CourseId`,`Email`),
  CONSTRAINT `FK_CourseEnrollments_Batches_CurrentBatchId` FOREIGN KEY (`CurrentBatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_CourseEnrollments_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_CourseEnrollments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_CourseEnrollments_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_CourseEnrollments_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `users` (`UserId`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `courseenrollments`
--

LOCK TABLES `courseenrollments` WRITE;
/*!40000 ALTER TABLE `courseenrollments` DISABLE KEYS */;
INSERT INTO `courseenrollments` VALUES (1,'KEN-261118-2KMWFF',NULL,5,1,36000.00,'Live Check','guest-b5aee276@example.invalid','9876500001','B.Tech',NULL,'Telangana - 500001','PendingPayment',2,'2026-11-18 03:14:18.065555','2026-11-18 03:14:24.065028','KEN-261118-2KMWFF','2026-12-18 03:14:24.065025','0d6a8a1de12141d93b60ab46084e6998daa765ca56b285a7f1a6523a302d2db5','NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,'b537f4bf-4de9-49fe-b034-844042d4eac3','9190d4a762bfdcefd40f6b04e33a9db695a414f56e2ceba9b2b7aed685ec1cc7','2026-11-18 03:14:17.997062'),(2,'KEN-261118-RQ8P7N',NULL,7,1,45000.00,'kadiveti Narendra','kadivetinarendra2000@gmail.com','6300044926','PhD',NULL,'Karnataka - 530068','PendingPayment',NULL,'2026-11-18 03:21:43.272421','2026-11-18 03:21:43.272421','KEN-261118-RQ8P7N','2026-12-18 03:21:43.272416','6690881e5b0627aec857ad805bebcef4286f854b86b9adedc339329c8bd16767','NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,'0316c3e0-df20-42db-bfba-b8e696fca532','72b22197fbae11e44e2a7784ec13aebbec3d2efc4b7d2063314a50d781ad471b','2026-11-18 03:21:43.243625'),(3,'KEN-261118-W2CLCB',14,2,1,30000.00,'kadiveti Narendra','kadivetinarendra2000@gmail.com','6300044926','PhD',NULL,'Karnataka - 530068','Approved',6,'2026-11-18 04:00:08.390934','2026-11-18 05:05:56.322540','KEN-261118-W2CLCB','2026-12-18 04:00:08.390785','e9d82f5b3b757cb70a835ba881c2dcf9cff9bdd98d44b6ee2ffb1dd9e45622b4','Verified','Active',22,'OrganizationAdmin:1','2026-11-18 05:00:10.406762',NULL,'2b58eb71-6465-418f-aa8b-9ce184041185','bf13f6767d8049bc0498fa6d245c67c48fc2379997c1994a040045e33478f514','2026-11-18 04:00:08.316474'),(4,'KEN-261118-PZK9J6',NULL,8,1,40000.00,'Rohit Sharma','mahesh@gmail.com','6873652695','Bachelor\'s Degree',NULL,'Telangana - 500872','PendingPayment',NULL,'2026-11-18 04:50:13.556066','2026-11-18 04:50:13.556126','KEN-261118-PZK9J6','2026-12-18 04:50:13.555875','033aa28e796c62e94bcc8973df6cc04d7de543641f040879903752a15056de9b','NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,'494fc802-9cf0-432a-99c1-627e0dd9fdd2','83582d07155d8de13371c06f8e58d15a3a0a7e849aa75c5d6050718dc3e84f2d','2026-11-18 04:50:13.452527'),(5,'KEN-261118-WY9GVP',NULL,2,1,30000.00,'Suresh Raina','suresh@gmail.com','6734988252','Master\'s Degree',NULL,'Telangana - 500081','PendingPayment',6,'2026-11-18 05:41:59.163114','2026-11-18 05:41:59.163142','KEN-261118-WY9GVP','2026-12-18 05:41:59.163027','7a95e787b1587f420ce183e06ce8af2ffa25d0dfd741be8e94c17554fd61ef4a','NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,'37dd2fd2-700e-473c-98d5-7d059834f184','673865210e859d924b260ac46583ec983ae7f813480b12ec56d82f73a53ce6e4','2026-11-18 05:41:59.067444'),(6,'KEN-261118-2HVWKA',15,2,1,30000.00,'kadiveti Naren','kadivetinarendra2104@gmail.com','6300044926','High School',NULL,'Karnataka - 530068','Approved',6,'2026-11-18 05:43:14.754586','2026-11-18 05:50:34.017203','KEN-261118-2HVWKA','2026-12-18 05:43:14.754582','7cb509589d8479350422bdcf65897a7de9d32a4890957fd0ad361658a04839a5','Verified','Active',23,'OrganizationAdmin:1','2026-11-18 05:49:54.814771',NULL,'81d463b2-0338-4b57-ac1d-f0ef1fea3fee','a2df8f1e7bf692e85806fb17d8a36327dd10ddf25f89c646b963c26876110b7d','2026-11-18 05:43:14.737484'),(7,'KEN-261124-NVUEZX',16,7,1,45000.00,'narayana venkat','naninarendra2000@gmail.com','6300044926','Master\'s Degree',NULL,'Karnataka - 530068','Approved',7,'2026-11-24 08:55:57.899705','2026-11-24 09:04:56.762200','KEN-261124-NVUEZX','2026-12-24 08:55:57.899480','283adc4eb494b8e570c5b033e05b4d3c6736cccd5ffe7b0b5fed64552c9d88cf','Verified','Active',26,'OrganizationAdmin:1','2026-11-24 09:02:41.852290',NULL,'cb8fbf04-f224-4199-a9bd-95226b613bf8','d26ddd0af9b3b094cbed5120019262c8b7d2bb6f2ef2f931b36b396a62583eb8','2026-11-24 08:55:57.780987'),(8,'KEN-261124-8SDEY9',15,7,1,45000.00,'Nani Narendra','kadivetinarendra2104@gmail.com','6300044926','Master\'s Degree',NULL,'West Bengal - 561731','Approved',7,'2026-11-24 09:17:08.743923','2026-11-24 09:21:48.957562','KEN-261124-8SDEY9','2026-12-24 09:17:08.743919','0df802180662b9715809b4eb001d2134b1d9dbebcd631cb94f84871c397f3975','Verified','Active',23,'OrganizationAdmin:1','2026-11-24 09:21:48.957500',NULL,'3d17cf40-9027-4665-93e7-2c032e6532f5','07459436b77c4fbbc13084fa44a8cdedd1c3f666e7e4573d060ea5201f13e6fa','2026-11-24 09:17:08.685474'),(9,'KEN-261124-ZS7C7R',15,11,1,25000.00,'maniteja pulli','kadivetinarendra2104@gmail.com','6300044926','Master\'s Degree',NULL,'Uttar Pradesh - 122345','Approved',10,'2026-11-24 09:54:21.742670','2026-11-24 10:26:45.921428','KEN-261124-ZS7C7R','2026-12-24 09:54:21.742667','766a93e60d35b5ca4b2f2900f548fe87cfb644a159e20570ba58ed975706cc23','Verified','Active',23,'OrganizationAdmin:1','2026-11-24 10:26:45.914558',NULL,'62afdbc7-da56-4d36-8abc-1554c11ead6f','a4ef19941fc56e6fe164972eb67952d7ce85138ca184b939a04ff7b7faf393c1','2026-11-24 09:54:21.724443'),(10,'KEN-261124-2P7HYG',NULL,5,1,36000.00,'Youpi Test','youpi.test.1795534839363@example.com','9876500000','B.Tech',NULL,NULL,'PendingPayment',NULL,'2026-11-24 15:40:39.749718','2026-11-24 15:40:51.887799','KEN-261124-2P7HYG','2026-12-24 15:40:39.749565','d8717ee88be7f54ff8972a1fc3b1ba6bef74030a042d63fed8a3f1d181ca095b','PendingVerification','NotCreated',NULL,NULL,NULL,NULL,'9a79b78e-44fc-42ad-8114-3391d2f711d2','ac55bb00f1169285afc660924fd59893d7e68d20964cf4caf9bf3f7c69b04f18','2026-11-24 15:40:39.639514'),(11,'KEN-261124-PSBV9E',NULL,5,1,36000.00,'Youpi Uitest','youpi.uitest@example.com','9876500001','Bachelor\'s Degree',NULL,'Andhra Pradesh - 500001','PendingPayment',NULL,'2026-11-24 15:42:58.399711','2026-11-24 15:42:58.399750','KEN-261124-PSBV9E','2026-12-24 15:42:58.399584','fa6721363dbec6541d8d4be246f153d3a5cca6e750a01fbb5ab088545a97c08d','NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,'1b8da97d-7651-4d5f-bb56-af36ab512b12','13e51a0f1f6af830bfcb53fdd3c01631c683ae253b19b490aa53c588c9e3abb1','2026-11-24 15:42:58.296150'),(12,'KEN-261125-VHHXWV',NULL,2,1,30000.00,'kadiveti Narendra','kadivetinarendra2010@gmail.com','6300044926','High School',NULL,'Karnataka - 530068','PendingPayment',NULL,'2026-11-25 01:06:56.134560','2026-11-25 01:06:56.134606','KEN-261125-VHHXWV','2026-12-25 01:06:56.134331','4c38b74e374e97faf535d6d4ba99d1cf0eb0cbdc5079ba1993dd1af60cdcc463','NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,'87796a30-605c-4365-8af5-3f1ab2324e3f','4c7ca9e6d381a75c9eca4325a6fed0cab5d0f727fcc82928012aa2e88b8a0504','2026-11-25 01:06:55.968999'),(13,'KEN-261126-NUVYLD',NULL,12,3,1499.00,'Stagesix StudentA','student.a@kini-test.test','9000000011','Bachelor\'s Degree',NULL,'Karnataka - 560001','PendingApproval',NULL,'2026-11-26 16:02:18.156301','2026-11-26 16:04:30.039262','KEN-261126-NUVYLD','2026-12-26 16:02:18.156195','99eac826bd70267dbb082cf0d9fb2b0d94cc8efa832a8951089ca8b907725ad0','Verified','NotCreated',NULL,NULL,NULL,NULL,'a36a9220-1c2c-43b4-8e09-f78a71e5bdc6','3339f3ad7a6fb6a6c91628b5aa229c7ddc25afb173394dfb48a2447e4ce2b88c','2026-11-26 16:02:18.079248'),(14,'KEN-261126-HXEM4V',NULL,13,4,2499.00,'Stagesix StudentB','student.b@kini-test.test','9000000012','B.Tech',NULL,'Karnataka - 560002','PendingApproval',NULL,'2026-11-26 16:05:13.538987','2026-11-26 16:05:37.983965','KEN-261126-HXEM4V','2026-12-26 16:05:13.538983','f08c39a7060317c1f0200d7473c7fbca4b8e07674d995e6c0413c6d646ccc83c','Verified','NotCreated',NULL,NULL,NULL,NULL,'176d41db-04b0-4c35-9ca1-123e472400f7',NULL,'2026-11-26 16:05:13.522834'),(15,'KEN-261126-E9J89R',NULL,7,1,45000.00,'kadiveti nani','kadivetinnani@gmail.com','6300044926','PhD',NULL,'Uttar Pradesh - 123455','PendingPayment',NULL,'2026-11-26 16:05:31.749105','2026-11-26 16:05:31.749105','KEN-261126-E9J89R','2026-12-26 16:05:31.749102','015dcf22db53c5b1056781d6e5c5969dae173f106d331f9010795706be00bd7b','NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,'1b6c0a35-51ca-4390-ab22-de44f080eba3','979494209c31eea14fb81e6c8580803ed71937838a916cfd5942d0fb08691c14','2026-11-26 16:05:31.657393'),(16,'ENR7G-OLD7acd87',NULL,12,3,1499.00,'old','g7.priya.7acd87@kini-test.test','9000000000',NULL,NULL,NULL,'PendingPayment',NULL,'2026-11-27 12:25:56.182668',NULL,'',NULL,NULL,'NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,NULL,NULL,NULL),(18,'ENR7G-OLD4ad01f',NULL,12,3,1499.00,'old','g7.priya.4ad01f@kini-test.test','9000000000',NULL,NULL,NULL,'PendingPayment',NULL,'2026-11-27 12:26:08.188577',NULL,'ENR7G-OLD4ad01f',NULL,NULL,'NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,NULL,NULL,NULL),(19,'ENR7G-2713C12A',NULL,13,4,1499.00,'7G Test Applicant','g7.ravi.4ad01f@kini-test.test','9000000000',NULL,NULL,NULL,'PendingPayment',NULL,'2026-11-30 12:27:08.198032',NULL,'ENR7G-2713C12A',NULL,NULL,'NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,NULL,NULL,NULL),(20,'ENR7G-5B7A8FD0',NULL,12,3,1499.00,'7G Test Applicant','G7.PRIYA.4AD01F@KINI-TEST.TEST','9000000000',NULL,NULL,NULL,'Approved',NULL,'2026-11-30 12:27:08.207669',NULL,'ENR7G-5B7A8FD0',NULL,NULL,'NotSubmitted','NotCreated',NULL,NULL,'2026-11-30 12:26:08.810221',NULL,NULL,NULL,NULL),(21,'ENR7G-32AA97B4',NULL,12,3,1499.00,'7G Test Applicant','g7.other.4ad01f@kini-test.test','9000000000',NULL,NULL,NULL,'PendingPayment',NULL,'2026-11-30 12:27:08.327109',NULL,'ENR7G-32AA97B4',NULL,NULL,'NotSubmitted','NotCreated',NULL,NULL,NULL,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `courseenrollments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `courselessons`
--

DROP TABLE IF EXISTS `courselessons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courselessons` (
  `LessonId` int NOT NULL AUTO_INCREMENT,
  `TopicId` int NOT NULL,
  `LessonNumber` int NOT NULL,
  `LessonName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`LessonId`),
  KEY `IX_CourseLessons_TopicId` (`TopicId`),
  CONSTRAINT `FK_CourseLessons_CourseTopics_TopicId` FOREIGN KEY (`TopicId`) REFERENCES `coursetopics` (`TopicId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=96 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `courselessons`
--

LOCK TABLES `courselessons` WRITE;
/*!40000 ALTER TABLE `courselessons` DISABLE KEYS */;
INSERT INTO `courselessons` VALUES (1,1,1,'What is React.js?','Understand React and component-based user interfaces.'),(2,1,2,'React Features','Learn declarative rendering, reusable components, and the virtual DOM.'),(3,1,3,'React Application Architecture','Understand the component tree and one-way data flow.'),(4,2,1,'Installing Node.js and Vite','Set up a React project using Node.js, npm, and Vite.'),(5,2,2,'React Project Structure','Explore the main files and folders in a React application.'),(6,2,3,'JSX Syntax','Write UI markup using JSX expressions and attributes.'),(7,3,1,'Functional Components','Create and reuse functional React components.'),(8,3,2,'Props','Pass data from parent to child components.'),(9,3,3,'Conditional Rendering','Display UI elements based on conditions.'),(10,3,4,'Rendering Lists and Keys','Render collections safely with unique keys.'),(11,4,1,'useState Hook','Manage local component state.'),(12,4,2,'Event Handling','Handle clicks, inputs, and other user interactions.'),(13,4,3,'Forms and Controlled Inputs','Build forms with controlled inputs and basic validation.'),(14,5,1,'useEffect Hook','Manage effects, subscriptions, and cleanup.'),(15,5,2,'useRef Hook','Access mutable values and DOM references.'),(16,5,3,'useMemo and useCallback','Understand memoization for selected performance needs.'),(17,5,4,'Custom Hooks','Extract reusable stateful logic into custom hooks.'),(18,6,1,'React Router','Configure routes, navigation, and route parameters.'),(19,6,2,'Context API','Share state without passing props through every level.'),(20,6,3,'State Management Basics','Understand when to use Context or a state management library.'),(21,7,1,'Fetching Data','Retrieve server data using fetch or Axios.'),(22,7,2,'Loading and Error States','Display loading indicators, empty states, and errors.'),(23,7,3,'CRUD Operations','Create, read, update, and delete records through APIs.'),(24,8,1,'CSS and Responsive Layouts','Style components using CSS and responsive design techniques.'),(25,8,2,'Tailwind CSS Basics','Build utility-first React layouts with Tailwind CSS.'),(26,8,3,'Reusable UI Components','Build forms, cards, modals, and tables with reusable patterns.'),(27,8,4,'Form Validation','Validate user input and display useful feedback.'),(28,9,1,'Lazy Loading and Suspense','Split application code and load routes on demand.'),(29,9,2,'React Performance','Identify unnecessary renders and optimize when needed.'),(30,9,3,'Component Testing','Write basic component tests with React Testing Library.'),(31,9,4,'Error Boundaries','Handle rendering failures with error boundaries.'),(32,10,1,'Authentication and Protected Routes','Understand login state and route protection in the frontend.'),(33,10,2,'Environment Variables','Configure public client-side environment values safely.'),(34,10,3,'Build and Deployment','Create production builds and deploy a React application.'),(35,10,4,'Final React Project','Develop and deploy a small React application with API integration.'),(36,11,1,'What is RPA?','Understand software robots and rule-based business process automation.'),(37,11,2,'RPA Benefits and Use Cases','Explore common automation opportunities in business operations.'),(38,11,3,'Attended vs Unattended Automation','Compare automation types and execution models.'),(39,12,1,'RPA Lifecycle','Understand discovery, design, development, testing, and maintenance.'),(40,12,2,'RPA Platforms Overview','Explore UiPath, Automation Anywhere, and Power Automate.'),(41,12,3,'Setting Up an RPA Environment','Install an RPA development tool and create a first project.'),(42,13,1,'Creating a Workflow','Create and run a basic automation project.'),(43,13,2,'Variables and Data Types','Store and manipulate values within a workflow.'),(44,13,3,'Arguments and Reusable Components','Pass data between reusable workflow components.'),(45,14,1,'Conditions and Decisions','Use If and Switch activities to control execution.'),(46,14,2,'Loops and Iteration','Use For Each and While loops for repetitive tasks.'),(47,14,3,'Debugging Workflows','Use breakpoints, logs, and step execution to troubleshoot.'),(48,15,1,'Selectors and UI Elements','Identify and interact with desktop and web controls.'),(49,15,2,'Mouse and Keyboard Actions','Automate clicks, typing, and navigation.'),(50,15,3,'Browser Automation','Open pages, complete forms, and extract information.'),(51,16,1,'Excel Automation','Read, update, and write spreadsheet data.'),(52,16,2,'Data Tables and Filtering','Organize, filter, and transform tabular records.'),(53,16,3,'PDF and Email Automation','Extract document content and automate email workflows.'),(54,17,1,'Exception Handling','Handle application and business exceptions with Try/Catch.'),(55,17,2,'Retries and Wait Strategies','Improve reliability with timeouts, retries, and synchronization.'),(56,17,3,'Logging and Screenshots','Capture execution details for diagnostics and auditing.'),(57,18,1,'Queues and Transactions','Process work items using queue-based automation.'),(58,18,2,'Scheduling and Triggers','Run unattended workflows on schedules or events.'),(59,18,3,'Assets and Credentials','Use secure configuration and credential storage.'),(60,19,1,'Process Documentation','Prepare process maps and solution design documents.'),(61,19,2,'Testing RPA Workflows','Perform unit, integration, and user acceptance testing.'),(62,19,3,'Security and Best Practices','Apply least privilege and protect sensitive business data.'),(63,20,1,'Publishing and Deployment','Package and deploy an automation to a runtime environment.'),(64,20,2,'Monitoring and Maintenance','Track execution, failures, and automation performance.'),(65,20,3,'End-to-End RPA Project','Build a practical invoice, report, or employee onboarding automation.'),(66,21,1,'What is RPA?','Understand software robots and rule-based business process automation.'),(67,21,2,'RPA Benefits and Use Cases','Explore common automation opportunities in business operations.'),(68,21,3,'Attended vs Unattended Automation','Compare automation types and execution models.'),(69,22,1,'RPA Lifecycle','Understand discovery, design, development, testing, and maintenance.'),(70,22,2,'RPA Platforms Overview','Explore UiPath, Automation Anywhere, and Power Automate.'),(71,22,3,'Setting Up an RPA Environment','Install an RPA development tool and create a first project.'),(72,23,1,'Creating a Workflow','Create and run a basic automation project.'),(73,23,2,'Variables and Data Types','Store and manipulate values within a workflow.'),(74,23,3,'Arguments and Reusable Components','Pass data between reusable workflow components.'),(75,24,1,'Conditions and Decisions','Use If and Switch activities to control execution.'),(76,24,2,'Loops and Iteration','Use For Each and While loops for repetitive tasks.'),(77,24,3,'Debugging Workflows','Use breakpoints, logs, and step execution to troubleshoot.'),(78,25,1,'Selectors and UI Elements','Identify and interact with desktop and web controls.'),(79,25,2,'Mouse and Keyboard Actions','Automate clicks, typing, and navigation.'),(80,25,3,'Browser Automation','Open pages, complete forms, and extract information.'),(81,26,1,'Excel Automation','Read, update, and write spreadsheet data.'),(82,26,2,'Data Tables and Filtering','Organize, filter, and transform tabular records.'),(83,26,3,'PDF and Email Automation','Extract document content and automate email workflows.'),(84,27,1,'Exception Handling','Handle application and business exceptions with Try/Catch.'),(85,27,2,'Retries and Wait Strategies','Improve reliability with timeouts, retries, and synchronization.'),(86,27,3,'Logging and Screenshots','Capture execution details for diagnostics and auditing.'),(87,28,1,'Queues and Transactions','Process work items using queue-based automation.'),(88,28,2,'Scheduling and Triggers','Run unattended workflows on schedules or events.'),(89,28,3,'Assets and Credentials','Use secure configuration and credential storage.'),(90,29,1,'Process Documentation','Prepare process maps and solution design documents.'),(91,29,2,'Testing RPA Workflows','Perform unit, integration, and user acceptance testing.'),(92,29,3,'Security and Best Practices','Apply least privilege and protect sensitive business data.'),(93,30,1,'Publishing and Deployment','Package and deploy an automation to a runtime environment.'),(94,30,2,'Monitoring and Maintenance','Track execution, failures, and automation performance.'),(95,30,3,'End-to-End RPA Project','Build a practical invoice, report, or employee onboarding automation.');
/*!40000 ALTER TABLE `courselessons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `coursemodules`
--

DROP TABLE IF EXISTS `coursemodules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coursemodules` (
  `ModuleId` int NOT NULL AUTO_INCREMENT,
  `CourseId` int NOT NULL,
  `ModuleNumber` int NOT NULL,
  `ModuleName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`ModuleId`),
  KEY `IX_CourseModules_CourseId` (`CourseId`),
  CONSTRAINT `FK_CourseModules_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coursemodules`
--

LOCK TABLES `coursemodules` WRITE;
/*!40000 ALTER TABLE `coursemodules` DISABLE KEYS */;
INSERT INTO `coursemodules` VALUES (1,1,1,'React.js Fundamentals','Introduction to React.js, modern frontend development, environment setup, and JSX.'),(2,1,2,'Components, Props and State','Build reusable components and manage interactive user interfaces.'),(3,1,3,'Hooks, Routing and State Management','Use React hooks, navigation, and shared application state.'),(4,1,4,'API Integration and UI Development','Connect React applications to backend APIs and build responsive interfaces.'),(5,1,5,'Advanced React, Testing and Deployment','Optimize, test, secure, and deploy a complete React application.'),(6,11,1,'RPA Fundamentals','Introduction to Robotic Process Automation, its benefits, lifecycle, and practical use cases.'),(7,11,2,'Workflow Design and Basic Automation','Build simple automated workflows using activities, variables, and control flow.'),(8,11,3,'UI Automation and Data Handling','Automate desktop and web interactions and process structured business data.'),(9,11,4,'Advanced RPA and Exception Handling','Create reliable automations with error handling, orchestration, and reusable components.'),(10,11,5,'RPA Projects, Testing and Deployment','Develop, test, deploy, and monitor an end-to-end automation project.'),(11,4,1,'RPA Fundamentals','Introduction to Robotic Process Automation, its benefits, lifecycle, and practical use cases.'),(12,4,2,'Workflow Design and Basic Automation','Build simple automated workflows using activities, variables, and control flow.'),(13,4,3,'UI Automation and Data Handling','Automate desktop and web interactions and process structured business data.'),(14,4,4,'Advanced RPA and Exception Handling','Create reliable automations with error handling, orchestration, and reusable components.'),(15,4,5,'RPA Projects, Testing and Deployment','Develop, test, deploy, and monitor an end-to-end automation project.');
/*!40000 ALTER TABLE `coursemodules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `coursepayments`
--

DROP TABLE IF EXISTS `coursepayments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coursepayments` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnrollmentId` int NOT NULL,
  `UTRNumber` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Amount` decimal(18,2) NOT NULL,
  `PaymentDate` datetime(6) NOT NULL,
  `ScreenshotPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PaymentStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `VerifiedBy` int DEFAULT NULL,
  `VerifiedAt` datetime(6) DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `PaymentMethod` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '',
  `ScreenshotContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ScreenshotSizeBytes` bigint DEFAULT NULL,
  `ScreenshotSha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewedBy` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_CoursePayments_UTRNumber` (`UTRNumber`),
  UNIQUE KEY `IX_CoursePayments_IdempotencyKeyHash` (`IdempotencyKeyHash`),
  KEY `IX_CoursePayments_EnrollmentId_PaymentStatus` (`EnrollmentId`,`PaymentStatus`),
  KEY `IX_CoursePayments_VerifiedBy` (`VerifiedBy`),
  KEY `IX_CoursePayments_ScreenshotSha256` (`ScreenshotSha256`),
  CONSTRAINT `FK_CoursePayments_CourseEnrollments_EnrollmentId` FOREIGN KEY (`EnrollmentId`) REFERENCES `courseenrollments` (`Id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_CoursePayments_Users_VerifiedBy` FOREIGN KEY (`VerifiedBy`) REFERENCES `users` (`UserId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coursepayments`
--

LOCK TABLES `coursepayments` WRITE;
/*!40000 ALTER TABLE `coursepayments` DISABLE KEYS */;
INSERT INTO `coursepayments` VALUES (1,3,'106107844866',30000.00,'2026-11-18 00:00:00.000000','PaymentProofs/1/7a31a1fede4d411f9a4fbf826daf8115.jpg','Verified',NULL,NULL,'2026-11-18 04:04:21.200153','2026-11-18 04:03:20.680848','UPI','image/jpeg',59726,'0c66c618f91c57b9d2e9ff017bacc2e8cccb681a89798fd4b8e52379d178ffd2',NULL,'OrganizationAdmin:1','cf7c2c95249b55aae50fd9b965b4a6c987f3044453d570e49a861bbf05e6e639'),(2,6,'668835633718',30000.00,'2026-11-18 00:00:00.000000','PaymentProofs/1/dd768e0b4dbb49838bd68ce1b9ca17d0.jpg','Verified',NULL,NULL,'2026-11-18 05:49:06.065727','2026-11-18 05:47:57.527401','UPI','image/jpeg',59492,'8743ba3666c408dd53276869cb255cc781eea98630dd15bcb116925aae85563b',NULL,'OrganizationAdmin:1','7480a9ca6e7de82bbce140fb4a95e50e8b326e45e99af06ed9a3a5e4f6e45f62'),(3,7,'402084559727',45000.00,'2026-11-24 00:00:00.000000','PaymentProofs/1/d1db10490b18428a885956880cbe1df7.jpg','Verified',NULL,NULL,'2026-11-24 09:00:50.654152','2026-11-24 09:00:35.553460','UPI','image/jpeg',58374,'1b0e34b3d721149ab276d54ef19dff24c022f0cfd075f9ac381f142f1b539ac5',NULL,'OrganizationAdmin:1','4d3334528abfe53362a6cc9bb3f888da4d52d1c34b8b283501595fc654907666'),(4,8,'T2611241448094490521834',45000.00,'2026-11-24 00:00:00.000000','PaymentProofs/1/e3263745b76e4eec9089ce58082baa5e.png','Verified',NULL,NULL,'2026-11-24 09:21:25.930775','2026-11-24 09:21:03.273292','UPI','image/png',145510,'e4390307833be46737739b96e18e9239228730a986e2800eb9f90a0ee07f5490',NULL,'OrganizationAdmin:1','4ba07676adf6321d6a8ae79ca75c4140d7c193cc822a15316237b699fdefcf52'),(5,9,'T2611241524437929135438',25000.00,'2026-11-24 00:00:00.000000','PaymentProofs/1/cc35ed7206c841e28bae3f715fe72f1e.png','Verified',NULL,NULL,'2026-11-24 09:57:54.735944','2026-11-24 09:56:18.829071','UPI','image/png',145527,'b3911d2a7bb0b73fe78407e3d6b13c6d8ace143747767e85eeb374a4ee76f799',NULL,'OrganizationAdmin:1','4ce65c436ae591262cc53ec1510a62cca3e1f5aedf7e8a25862ee700091158a9'),(6,10,'495534839380',36000.00,'2026-11-24 00:00:00.000000','','PendingVerification',NULL,NULL,NULL,'2026-11-24 15:40:51.290303','YOUPI',NULL,NULL,NULL,NULL,NULL,NULL),(7,13,'412300000011',1499.00,'2026-11-26 00:00:00.000000','','Verified',NULL,NULL,'2026-11-26 16:04:30.038946','2026-11-26 16:03:07.144481','YOUPI',NULL,NULL,NULL,NULL,'OrganizationAdmin:3',NULL),(8,14,'512300000012',2499.00,'2026-11-26 00:00:00.000000','','Verified',NULL,NULL,'2026-11-26 16:05:37.983953','2026-11-26 16:05:25.129208','YOUPI',NULL,NULL,NULL,NULL,'OrganizationAdmin:4',NULL);
/*!40000 ALTER TABLE `coursepayments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `courses`
--

DROP TABLE IF EXISTS `courses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courses` (
  `CourseId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `CourseName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CourseCode` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Duration` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Price` decimal(18,2) NOT NULL,
  `PdfUrl` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` tinyint(1) NOT NULL,
  `IsPublic` tinyint(1) NOT NULL,
  `IsArchived` tinyint(1) NOT NULL,
  `MentorId` int DEFAULT NULL,
  `PosterUrl` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`CourseId`),
  KEY `IX_Courses_MentorId` (`MentorId`),
  KEY `IX_Courses_OrganizationId_CourseName` (`OrganizationId`,`CourseName`),
  CONSTRAINT `FK_Courses_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `mentors` (`MentorId`),
  CONSTRAINT `FK_Courses_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `courses`
--

LOCK TABLES `courses` WRITE;
/*!40000 ALTER TABLE `courses` DISABLE KEYS */;
INSERT INTO `courses` VALUES (1,1,'React.js','',NULL,'3 Months','Intermediate',25000.00,'/coursepdfs/c573107e-bcd4-43fe-9a1c-d8cb12e1924e.pdf',1,1,0,NULL,NULL),(2,1,'Python','',NULL,'3 Months','Advanced',30000.00,'/coursepdfs/084390d9-4990-4429-911d-9b11020a7876.pdf',1,1,0,NULL,NULL),(3,1,'Java Full Stack','',NULL,'3 Months','Intermediate',26500.00,'/coursepdfs/926f142a-18c4-4209-8bc4-bc5626dabece.pdf',1,1,0,NULL,NULL),(4,1,'RPA','',NULL,'2 Months','Intermediate',20000.00,'/coursepdfs/842f7a80-95c1-45fb-b336-fb5a77504bb6.pdf',0,1,0,NULL,NULL),(5,1,'Cybersecurity','',NULL,'3 Months','Advanced',36000.00,'/coursepdfs/a449314b-decc-493a-8c24-f21130a72174.pdf',1,1,0,NULL,'/uploads/course-posters/5_19b2347c75a84a8da08d31b2fe59428e.jpg'),(6,1,'mvc','',NULL,'1 Month','Beginner',30000.00,NULL,0,0,0,NULL,NULL),(7,1,'Devops','',NULL,'3 Months','Beginner',45000.00,NULL,1,1,0,NULL,NULL),(8,1,'MVC','',NULL,'2 Months','Beginner',40000.00,NULL,1,1,0,NULL,NULL),(9,1,'ML','',NULL,'4 Months','Beginner',30000.00,'/coursepdfs/082795cd-6e01-4976-a434-92f29bbab2fc.pdf',1,1,0,NULL,NULL),(10,1,'typescript','',NULL,'1 Month','Beginner',25000.00,NULL,1,1,0,NULL,'/uploads/course-posters/10_a3356a6f38024217b5f53c77816f5b2c.png'),(11,1,'RPA','',NULL,'1 Month','Beginner',25000.00,NULL,1,1,0,NULL,NULL),(12,3,'Stage6 Course A','',NULL,'1 month','Beginner',1499.00,NULL,1,1,0,NULL,NULL),(13,4,'Stage6 Course B','',NULL,'1 month','Beginner',2499.00,NULL,1,1,0,NULL,NULL);
/*!40000 ALTER TABLE `courses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `coursetopics`
--

DROP TABLE IF EXISTS `coursetopics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coursetopics` (
  `TopicId` int NOT NULL AUTO_INCREMENT,
  `ModuleId` int NOT NULL,
  `TopicNumber` int NOT NULL,
  `TopicName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`TopicId`),
  KEY `IX_CourseTopics_ModuleId` (`ModuleId`),
  CONSTRAINT `FK_CourseTopics_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `coursemodules` (`ModuleId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coursetopics`
--

LOCK TABLES `coursetopics` WRITE;
/*!40000 ALTER TABLE `coursetopics` DISABLE KEYS */;
INSERT INTO `coursetopics` VALUES (1,1,1,'Introduction to React.js',NULL),(2,1,2,'Environment Setup and JSX',NULL),(3,2,1,'React Components',NULL),(4,2,2,'State and Events',NULL),(5,3,1,'React Hooks',NULL),(6,3,2,'Routing and Shared State',NULL),(7,4,1,'Working with APIs',NULL),(8,4,2,'Styling and Reusable UI',NULL),(9,5,1,'Performance and Quality',NULL),(10,5,2,'Production and Project',NULL),(11,6,1,'Introduction to RPA',NULL),(12,6,2,'RPA Lifecycle and Tools',NULL),(13,7,1,'Workflow Essentials',NULL),(14,7,2,'Control Flow',NULL),(15,8,1,'User Interface Automation',NULL),(16,8,2,'Data Processing',NULL),(17,9,1,'Reliable Automation',NULL),(18,9,2,'Orchestration and Reuse',NULL),(19,10,1,'Testing and Quality',NULL),(20,10,2,'Deployment and Capstone',NULL),(21,11,1,'Introduction to RPA',NULL),(22,11,2,'RPA Lifecycle and Tools',NULL),(23,12,1,'Workflow Essentials',NULL),(24,12,2,'Control Flow',NULL),(25,13,1,'User Interface Automation',NULL),(26,13,2,'Data Processing',NULL),(27,14,1,'Reliable Automation',NULL),(28,14,2,'Orchestration and Reuse',NULL),(29,15,1,'Testing and Quality',NULL),(30,15,2,'Deployment and Capstone',NULL);
/*!40000 ALTER TABLE `coursetopics` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `departments`
--

DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departments` (
  `DepartmentId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ManagerId` int DEFAULT NULL,
  `BranchId` int DEFAULT NULL,
  PRIMARY KEY (`DepartmentId`),
  KEY `IX_Departments_BranchId` (`BranchId`),
  KEY `IX_Departments_ManagerId` (`ManagerId`),
  KEY `IX_Departments_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Departments_Branches_BranchId` FOREIGN KEY (`BranchId`) REFERENCES `branches` (`BranchId`),
  CONSTRAINT `FK_Departments_Employees_ManagerId` FOREIGN KEY (`ManagerId`) REFERENCES `employees` (`EmployeeId`),
  CONSTRAINT `FK_Departments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `departments`
--

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;
/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeeattendances`
--

DROP TABLE IF EXISTS `employeeattendances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeeattendances` (
  `EmployeeAttendanceId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `AttendanceDate` date NOT NULL,
  `CheckIn` datetime(6) DEFAULT NULL,
  `CheckOut` datetime(6) DEFAULT NULL,
  `WorkingHours` decimal(5,2) NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsLateCheckout` tinyint(1) NOT NULL,
  `Remarks` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`EmployeeAttendanceId`),
  UNIQUE KEY `IX_EmployeeAttendances_OrganizationId_EmployeeId_AttendanceDate` (`OrganizationId`,`EmployeeId`,`AttendanceDate`),
  KEY `IX_EmployeeAttendances_EmployeeId` (`EmployeeId`),
  CONSTRAINT `FK_EmployeeAttendances_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_EmployeeAttendances_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeeattendances`
--

LOCK TABLES `employeeattendances` WRITE;
/*!40000 ALTER TABLE `employeeattendances` DISABLE KEYS */;
INSERT INTO `employeeattendances` VALUES (1,1,1,'2026-11-02','2026-11-02 17:46:11.939603',NULL,0.00,'Pending',0,NULL,0,NULL,NULL),(2,1,1,'2026-11-10','2026-11-10 14:37:29.397342',NULL,0.00,'LateCheckout',1,'Late checkout: employee did not check out by 6:15 PM.',0,NULL,NULL),(3,1,7,'2026-11-18','2026-11-18 14:37:50.169625',NULL,0.00,'LateCheckout',1,'Late checkout: employee did not check out by 6:15 PM.',0,NULL,NULL);
/*!40000 ALTER TABLE `employeeattendances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeedocuments`
--

DROP TABLE IF EXISTS `employeedocuments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeedocuments` (
  `EmployeeDocumentId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeProfileId` int NOT NULL,
  `Category` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DocumentType` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OriginalFileName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoredFileName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoredFilePath` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ContentType` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FileSize` bigint NOT NULL,
  `UploadedAt` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`EmployeeDocumentId`),
  KEY `IX_EmployeeDocuments_EmployeeProfileId` (`EmployeeProfileId`),
  KEY `IX_EmployeeDocuments_OrganizationId_EmployeeProfileId_DocumentT~` (`OrganizationId`,`EmployeeProfileId`,`DocumentType`),
  CONSTRAINT `FK_EmployeeDocuments_EmployeeProfiles_EmployeeProfileId` FOREIGN KEY (`EmployeeProfileId`) REFERENCES `employeeprofiles` (`EmployeeProfileId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeedocuments`
--

LOCK TABLES `employeedocuments` WRITE;
/*!40000 ALTER TABLE `employeedocuments` DISABLE KEYS */;
/*!40000 ALTER TABLE `employeedocuments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeeeducations`
--

DROP TABLE IF EXISTS `employeeeducations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeeeducations` (
  `EmployeeEducationId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeProfileId` int NOT NULL,
  `Qualification` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `University` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Year` int DEFAULT NULL,
  `Percentage` decimal(5,2) DEFAULT NULL,
  `Specialization` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`EmployeeEducationId`),
  KEY `IX_EmployeeEducations_EmployeeProfileId` (`EmployeeProfileId`),
  KEY `IX_EmployeeEducations_OrganizationId_EmployeeProfileId` (`OrganizationId`,`EmployeeProfileId`),
  CONSTRAINT `FK_EmployeeEducations_EmployeeProfiles_EmployeeProfileId` FOREIGN KEY (`EmployeeProfileId`) REFERENCES `employeeprofiles` (`EmployeeProfileId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeeeducations`
--

LOCK TABLES `employeeeducations` WRITE;
/*!40000 ALTER TABLE `employeeeducations` DISABLE KEYS */;
/*!40000 ALTER TABLE `employeeeducations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeeperformances`
--

DROP TABLE IF EXISTS `employeeperformances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeeperformances` (
  `PerformanceId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `Period` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PerformanceScore` decimal(5,2) NOT NULL,
  `TargetCompletion` decimal(5,2) NOT NULL,
  `Attendance` decimal(5,2) NOT NULL,
  `Notes` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`PerformanceId`),
  KEY `IX_EmployeePerformances_EmployeeId` (`EmployeeId`),
  KEY `IX_EmployeePerformances_OrganizationId_EmployeeId_Period` (`OrganizationId`,`EmployeeId`,`Period`),
  CONSTRAINT `FK_EmployeePerformances_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_EmployeePerformances_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeeperformances`
--

LOCK TABLES `employeeperformances` WRITE;
/*!40000 ALTER TABLE `employeeperformances` DISABLE KEYS */;
/*!40000 ALTER TABLE `employeeperformances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeepermissions`
--

DROP TABLE IF EXISTS `employeepermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeepermissions` (
  `EmployeePermissionId` int NOT NULL AUTO_INCREMENT,
  `EmployeeId` int NOT NULL,
  `PermissionId` int NOT NULL,
  `CanView` tinyint(1) NOT NULL,
  `CanAdd` tinyint(1) NOT NULL,
  `CanEdit` tinyint(1) NOT NULL,
  `CanDelete` tinyint(1) NOT NULL,
  `CanAccess` tinyint(1) NOT NULL,
  PRIMARY KEY (`EmployeePermissionId`),
  UNIQUE KEY `IX_EmployeePermissions_EmployeeId_PermissionId` (`EmployeeId`,`PermissionId`),
  KEY `IX_EmployeePermissions_PermissionId` (`PermissionId`),
  CONSTRAINT `FK_EmployeePermissions_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE CASCADE,
  CONSTRAINT `FK_EmployeePermissions_Permissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `permissions` (`PermissionId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=90 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeepermissions`
--

LOCK TABLES `employeepermissions` WRITE;
/*!40000 ALTER TABLE `employeepermissions` DISABLE KEYS */;
INSERT INTO `employeepermissions` VALUES (1,1,1,1,1,1,1,1),(2,1,2,1,1,1,1,1),(3,1,3,1,1,1,1,1),(4,1,4,1,1,1,1,1),(5,1,5,1,1,1,1,1),(6,1,6,1,1,1,1,1),(7,1,7,1,1,1,1,1),(8,1,8,1,1,1,1,1),(9,1,9,1,1,1,1,1),(10,1,10,1,1,1,1,1),(11,1,11,1,1,1,1,1),(12,1,12,1,1,1,1,1),(13,1,13,1,1,1,1,1),(14,1,14,1,1,1,1,1),(15,1,15,1,1,1,1,1),(16,1,17,1,1,1,1,1),(17,5,1,1,1,1,1,1),(18,5,2,1,1,1,1,1),(19,5,3,1,1,1,1,1),(20,5,4,1,1,1,1,1),(21,5,5,1,1,1,1,1),(22,5,6,1,1,1,1,1),(23,5,7,1,1,1,1,1),(24,5,8,1,1,1,1,1),(25,5,9,1,1,1,1,1),(26,5,10,1,1,1,1,1),(27,5,11,1,1,1,1,1),(28,5,12,1,1,1,1,1),(29,5,13,1,1,1,1,1),(30,5,14,1,1,1,1,1),(31,5,15,1,1,1,1,1),(32,5,17,1,1,1,1,1),(33,5,18,1,1,1,1,1),(34,7,1,1,1,1,1,1),(35,7,2,1,1,1,1,1),(36,7,3,1,1,1,1,1),(37,7,4,1,1,1,1,1),(38,7,5,1,1,1,1,1),(39,7,6,1,1,1,1,1),(40,7,7,1,1,1,1,1),(41,7,8,1,1,1,1,1),(42,7,9,1,1,1,1,1),(43,7,10,1,1,1,1,1),(44,7,11,1,1,1,1,1),(45,7,12,1,1,1,1,1),(46,7,13,1,1,1,1,1),(47,7,14,1,1,1,1,1),(48,7,15,1,1,1,1,1),(49,7,17,1,1,1,1,1),(50,7,18,1,1,1,1,1),(51,8,1,1,0,0,0,0),(52,8,2,1,0,0,0,0),(53,8,3,1,0,0,0,0),(54,8,4,1,0,0,0,0),(55,8,5,1,0,0,0,0),(56,8,6,1,0,0,0,0),(57,8,7,1,0,0,0,0),(58,8,8,1,0,0,0,0),(59,8,9,1,0,0,0,0),(60,8,10,1,0,0,0,0),(61,8,11,1,0,0,0,0),(62,8,12,1,0,0,0,0),(63,8,13,1,0,0,0,0),(64,8,14,1,0,0,0,0),(65,8,15,1,0,0,0,0),(66,8,17,1,0,0,0,0),(67,8,18,1,0,0,0,0),(68,11,1,1,1,1,1,1),(69,11,2,1,1,1,1,1),(70,11,3,1,1,1,1,1),(71,11,4,1,1,1,1,1),(72,11,5,1,1,1,1,1),(73,11,6,1,1,1,1,1),(74,11,7,1,1,1,1,1),(75,11,8,1,1,1,1,1),(76,11,9,1,1,1,1,1),(77,11,10,1,1,1,1,1),(78,11,11,1,1,1,1,1),(79,11,12,1,1,1,1,1),(80,11,13,1,1,1,1,1),(81,11,14,1,1,1,1,1),(82,11,15,1,1,1,1,1),(83,11,17,1,1,1,1,1),(84,11,18,1,1,1,1,1),(85,11,19,1,1,1,1,1),(86,11,20,1,1,1,1,1),(87,14,21,1,0,1,0,1),(88,15,21,1,0,0,0,1),(89,16,21,1,0,1,0,1);
/*!40000 ALTER TABLE `employeepermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeeprofiles`
--

DROP TABLE IF EXISTS `employeeprofiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeeprofiles` (
  `EmployeeProfileId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `EmployeeCode` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MiddleName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Gender` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `MaritalStatus` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `DateOfBirth` datetime(6) DEFAULT NULL,
  `AadhaarNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PanNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `BloodGroup` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `HouseNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `StreetArea` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `CityVillage` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `District` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `State` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Country` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Pincode` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `DepartmentId` int DEFAULT NULL,
  `Designation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `JoiningDate` datetime(6) DEFAULT NULL,
  `CustomerId` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `BankName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `AccountHolderName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `AccountNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IFSCCode` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `BranchName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `UANNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PFAccountNumber` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `AnnualCtc` decimal(18,2) DEFAULT NULL,
  `BasicSalaryMonthly` decimal(18,2) DEFAULT NULL,
  `HraMonthly` decimal(18,2) DEFAULT NULL,
  `ConveyanceAllowanceMonthly` decimal(18,2) DEFAULT NULL,
  `MedicalAllowanceMonthly` decimal(18,2) DEFAULT NULL,
  `SpecialAllowanceMonthly` decimal(18,2) DEFAULT NULL,
  `EmployeePfMonthly` decimal(18,2) DEFAULT NULL,
  `EmployerPfMonthly` decimal(18,2) DEFAULT NULL,
  `ProfessionalTaxMonthly` decimal(18,2) DEFAULT NULL,
  `TdsMonthly` decimal(18,2) DEFAULT NULL,
  `OtherDeductionMonthly` decimal(18,2) DEFAULT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `UpdatedDate` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`EmployeeProfileId`),
  UNIQUE KEY `IX_EmployeeProfiles_OrganizationId_EmployeeId` (`OrganizationId`,`EmployeeId`),
  KEY `IX_EmployeeProfiles_DepartmentId` (`DepartmentId`),
  KEY `IX_EmployeeProfiles_EmployeeId` (`EmployeeId`),
  CONSTRAINT `FK_EmployeeProfiles_Departments_DepartmentId` FOREIGN KEY (`DepartmentId`) REFERENCES `departments` (`DepartmentId`) ON DELETE SET NULL,
  CONSTRAINT `FK_EmployeeProfiles_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE CASCADE,
  CONSTRAINT `FK_EmployeeProfiles_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeeprofiles`
--

LOCK TABLES `employeeprofiles` WRITE;
/*!40000 ALTER TABLE `employeeprofiles` DISABLE KEYS */;
INSERT INTO `employeeprofiles` VALUES (1,1,5,'P5',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-05 12:14:38.599873','2026-11-05 12:14:38.600013',0,NULL,NULL),(2,1,1,'P1',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-11 06:40:15.485228','2026-11-11 07:13:28.554462',0,NULL,NULL),(3,1,7,'P7',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-18 06:28:22.267929','2026-11-18 06:28:22.268093',0,NULL,NULL),(4,1,6,'P6',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-18 00:00:00.000000',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-18 15:14:04.978243','2026-11-18 15:14:04.978245',0,NULL,NULL),(5,1,11,'P11',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-24 00:00:00.000000',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-24 09:36:05.274983','2026-11-24 09:36:05.274984',0,NULL,NULL),(6,3,14,'P14',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-30 12:04:29.335381','2026-11-30 12:04:29.335412',0,NULL,NULL),(7,3,15,'P15',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-30 12:04:42.413755','2026-11-30 12:04:42.413756',0,NULL,NULL);
/*!40000 ALTER TABLE `employeeprofiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employees`
--

DROP TABLE IF EXISTS `employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employees` (
  `EmployeeId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `UserId` int DEFAULT NULL,
  `FirstName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LastName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Phone` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Role` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EmployeeType` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProfilePhotoUrl` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `GoogleSubjectId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `DepartmentId` int DEFAULT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`EmployeeId`),
  UNIQUE KEY `IX_Employees_GoogleSubjectId` (`GoogleSubjectId`),
  UNIQUE KEY `IX_Employees_UserId` (`UserId`),
  KEY `IX_Employees_DepartmentId` (`DepartmentId`),
  KEY `IX_Employees_Email` (`Email`),
  KEY `IX_Employees_OrganizationId_Email` (`OrganizationId`,`Email`),
  CONSTRAINT `FK_Employees_Departments_DepartmentId` FOREIGN KEY (`DepartmentId`) REFERENCES `departments` (`DepartmentId`),
  CONSTRAINT `FK_Employees_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Employees_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `users` (`UserId`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employees`
--

LOCK TABLES `employees` WRITE;
/*!40000 ALTER TABLE `employees` DISABLE KEYS */;
INSERT INTO `employees` VALUES (1,1,1,'MAHESH','MAHI','maherishi31@gmail.com','','Mentor','Active','Full-time','$2a$11$lsG0vvDynrRRj99QFafYceJx48tuwy2udNkrCcxDhBtXKIozDdiWW',NULL,NULL,NULL,0,NULL,NULL),(2,1,2,'MANI TEJA','PULLIIIIII','maniteja123@gmail.com','7577638938','Mentor','Active','Full-time','$2a$11$hRfmup8Yq7/F2.kgYPQogeoR9wA1C2P5.GJJfDo/QwmlKRWXGIkgC',NULL,NULL,NULL,0,NULL,NULL),(3,1,3,'nani','hari','nani12@gmail.com','6474738829','Mentor','Active','Full-time','$2a$11$em0r044pxZsTDXv8IcObOO1gg3qRq58EYkfJWaXhyg0lQdcVckRyq',NULL,NULL,NULL,0,NULL,NULL),(4,1,4,'narendra','krishna','narendrakrishna@gmail.com','8974774747','Mentor','Active','Full-time','$2a$11$qiRbtQCbRg6H7dlwEB.4le4yh26H4rJrOgOK84dGpbvX/Xx4nOMf.',NULL,NULL,NULL,0,NULL,NULL),(5,1,12,'poorna','Bhai','srinivasarepally79@gmail.com','8599588576','HR','Active','Full-time','$2a$11$.hXhSb8CQKek7dKcWB7rY.yFH4I3rn1swsjUig6tfXEHVrp6I.Mzq','/uploads/profile-photos/employee/5_723db13a883e42259b5abf3281ae1825.png',NULL,NULL,0,NULL,NULL),(6,1,13,'Luna','Grace','lunagrace123@gmail.com','9989225788','Mentor','Active','Full-time','$2a$11$/myt2hlsG53DTddmcgwth.D5.2DmJUocrVDyVKR9ORTo8dfdSme4i',NULL,NULL,NULL,0,NULL,NULL),(7,1,14,'Hima','Gandikota','himagandikota123@gmail.com','9879564731','Mentor','Active','Full-time','$2a$11$bYwHSMhRJnTMTESQh/ZgduAnppJOdfSj.CIdNhVE6rJbojsC0mIDO',NULL,NULL,NULL,0,NULL,NULL),(8,1,17,'Bhuvan','Dontala','bhuvandontala123@gmail.com','9242678589','HR','Active','Full-time','$2a$11$V4awl8IWkKvyJvHqU9v7UuKIAn3Z7KbszQMsiaWXk84jvcxrTroT2',NULL,NULL,NULL,0,NULL,NULL),(9,1,24,'Mani','Teja','mani@gmail.com','9871442345','Mentor','Active','Part-Time','$2a$11$ASHiIQ88ZA/ntclYyhEIBeM5F14WpVm9OURYKUCjftNEQ2PtTF1te',NULL,NULL,NULL,0,NULL,NULL),(10,1,25,'kadiveti','narenhshd','kadivetinarendra214@gmail.com','7281772187','Mentor','Active','Full-time','$2a$11$UvCccAEozz4HLzvzUo62C.9p9hJGnhH9QJ9BrI.g/zLlccwOfGqfC',NULL,NULL,NULL,0,NULL,NULL),(11,1,27,'venkat','kadiveti','lakshmilaharigandikota@gmail.com','6300044926','Mentor','Active','Full-time','$2a$11$N0fVoAeYAnbZOcFq3.rBe.BQLh.bSUnFBzuJE/Zob1eUXJDFxILl6',NULL,NULL,NULL,0,NULL,NULL),(12,3,NULL,'7I Test','Mentor','7i.mentor.org3@kini-test.test','','Mentor','Inactive','Test','',NULL,NULL,NULL,0,NULL,NULL),(13,4,NULL,'7I Test','Mentor','7i.mentor.org4@kini-test.test','','Mentor','Inactive','Test','',NULL,NULL,NULL,0,NULL,NULL),(14,3,31,'Asha','(7D Test)','7d.staff.e1@kini-test.test','','Employee','Active','Test','',NULL,NULL,NULL,0,NULL,NULL),(15,3,32,'Ravi','(7D Test)','7d.staff.e2@kini-test.test','','Employee','Active','Test','',NULL,NULL,NULL,0,NULL,NULL),(16,4,33,'Meera','(7D Test)','7d.staff.e3@kini-test.test','','Employee','Active','Test','',NULL,NULL,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `employees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeeskills`
--

DROP TABLE IF EXISTS `employeeskills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeeskills` (
  `EmployeeSkillId` int NOT NULL AUTO_INCREMENT,
  `EmployeeId` int NOT NULL,
  `SkillId` int NOT NULL,
  `Level` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Verified` tinyint(1) NOT NULL,
  PRIMARY KEY (`EmployeeSkillId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeeskills`
--

LOCK TABLES `employeeskills` WRITE;
/*!40000 ALTER TABLE `employeeskills` DISABLE KEYS */;
/*!40000 ALTER TABLE `employeeskills` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employeeworkexperiences`
--

DROP TABLE IF EXISTS `employeeworkexperiences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employeeworkexperiences` (
  `EmployeeWorkExperienceId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeProfileId` int NOT NULL,
  `CompanyName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Designation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromDate` datetime(6) DEFAULT NULL,
  `ToDate` datetime(6) DEFAULT NULL,
  `YearsOfExperience` decimal(6,2) DEFAULT NULL,
  `ReasonForLeaving` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`EmployeeWorkExperienceId`),
  KEY `IX_EmployeeWorkExperiences_EmployeeProfileId` (`EmployeeProfileId`),
  KEY `IX_EmployeeWorkExperiences_OrganizationId_EmployeeProfileId` (`OrganizationId`,`EmployeeProfileId`),
  CONSTRAINT `FK_EmployeeWorkExperiences_EmployeeProfiles_EmployeeProfileId` FOREIGN KEY (`EmployeeProfileId`) REFERENCES `employeeprofiles` (`EmployeeProfileId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employeeworkexperiences`
--

LOCK TABLES `employeeworkexperiences` WRITE;
/*!40000 ALTER TABLE `employeeworkexperiences` DISABLE KEYS */;
/*!40000 ALTER TABLE `employeeworkexperiences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `enrollmentapprovalhistory`
--

DROP TABLE IF EXISTS `enrollmentapprovalhistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `enrollmentapprovalhistory` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnrollmentId` int NOT NULL,
  `Action` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActionBy` int DEFAULT NULL,
  `Remarks` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `Actor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `FromStatus` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToStatus` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_EnrollmentApprovalHistory_ActionBy` (`ActionBy`),
  KEY `IX_EnrollmentApprovalHistory_EnrollmentId_CreatedAt` (`EnrollmentId`,`CreatedAt`),
  CONSTRAINT `FK_EnrollmentApprovalHistory_CourseEnrollments_EnrollmentId` FOREIGN KEY (`EnrollmentId`) REFERENCES `courseenrollments` (`Id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_EnrollmentApprovalHistory_Users_ActionBy` FOREIGN KEY (`ActionBy`) REFERENCES `users` (`UserId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `enrollmentapprovalhistory`
--

LOCK TABLES `enrollmentapprovalhistory` WRITE;
/*!40000 ALTER TABLE `enrollmentapprovalhistory` DISABLE KEYS */;
INSERT INTO `enrollmentapprovalhistory` VALUES (1,1,'Created',NULL,NULL,'2026-11-18 03:14:18.242724','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(2,1,'CreateReplayed',NULL,NULL,'2026-11-18 03:14:24.065225','Public','PendingPayment|NotSubmitted|NotCreated','PendingPayment|NotSubmitted|NotCreated'),(3,2,'Created',NULL,NULL,'2026-11-18 03:21:43.276959','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(4,3,'Created',NULL,NULL,'2026-11-18 04:00:08.604601','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(5,3,'PaymentSubmitted',NULL,NULL,'2026-11-18 04:03:20.703174','Public','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(6,3,'PaymentVerified',NULL,NULL,'2026-11-18 04:04:21.200462','OrganizationAdmin:1','PendingPayment|PendingVerification|NotCreated','PendingApproval|Verified|NotCreated'),(7,4,'Created',NULL,NULL,'2026-11-18 04:50:13.794622','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(8,3,'Approved',NULL,NULL,'2026-11-18 05:00:10.408118','OrganizationAdmin:1','PendingApproval|Verified|NotCreated','Approved|Verified|PendingSetup'),(9,3,'AccountActivated',NULL,NULL,'2026-11-18 05:05:56.322536','User:22','Approved|Verified|PendingSetup','Approved|Verified|Active'),(10,5,'Created',NULL,NULL,'2026-11-18 05:41:59.306300','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(11,6,'Created',NULL,NULL,'2026-11-18 05:43:14.756423','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(12,6,'PaymentSubmitted',NULL,NULL,'2026-11-18 05:47:57.548057','Public','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(13,6,'PaymentVerified',NULL,NULL,'2026-11-18 05:49:06.066112','OrganizationAdmin:1','PendingPayment|PendingVerification|NotCreated','PendingApproval|Verified|NotCreated'),(14,6,'Approved',NULL,NULL,'2026-11-18 05:49:54.815358','OrganizationAdmin:1','PendingApproval|Verified|NotCreated','Approved|Verified|PendingSetup'),(15,6,'AccountActivated',NULL,NULL,'2026-11-18 05:50:34.017200','User:23','Approved|Verified|PendingSetup','Approved|Verified|Active'),(16,7,'Created',NULL,NULL,'2026-11-24 08:55:58.185710','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(17,7,'PaymentSubmitted',NULL,NULL,'2026-11-24 09:00:35.589107','Public','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(18,7,'PaymentVerified',NULL,NULL,'2026-11-24 09:00:50.654582','OrganizationAdmin:1','PendingPayment|PendingVerification|NotCreated','PendingApproval|Verified|NotCreated'),(19,7,'Approved',NULL,NULL,'2026-11-24 09:02:41.852535','OrganizationAdmin:1','PendingApproval|Verified|NotCreated','Approved|Verified|PendingSetup'),(20,7,'AccountActivated',NULL,NULL,'2026-11-24 09:04:56.762171','User:26','Approved|Verified|PendingSetup','Approved|Verified|Active'),(21,8,'Created',NULL,NULL,'2026-11-24 09:17:08.801711','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(22,8,'PaymentSubmitted',NULL,NULL,'2026-11-24 09:21:03.291272','Public','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(23,8,'PaymentVerified',NULL,NULL,'2026-11-24 09:21:25.930800','OrganizationAdmin:1','PendingPayment|PendingVerification|NotCreated','PendingApproval|Verified|NotCreated'),(24,8,'ApprovedLinkedExistingAccount',NULL,NULL,'2026-11-24 09:21:48.957550','OrganizationAdmin:1','PendingApproval|Verified|NotCreated','Approved|Verified|Active'),(25,9,'Created',NULL,NULL,'2026-11-24 09:54:21.743469','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(26,9,'PaymentSubmitted',NULL,NULL,'2026-11-24 09:56:18.849215','Public','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(27,9,'PaymentVerified',NULL,NULL,'2026-11-24 09:57:54.735958','OrganizationAdmin:1','PendingPayment|PendingVerification|NotCreated','PendingApproval|Verified|NotCreated'),(28,9,'ApprovedLinkedExistingAccount',NULL,NULL,'2026-11-24 10:26:45.914992','OrganizationAdmin:1','PendingApproval|Verified|NotCreated','Approved|Verified|Active'),(29,10,'Created',NULL,NULL,'2026-11-24 15:40:40.056746','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(30,10,'PaymentDetectedByYoupi',NULL,'YOUPI observed a bank alert (UTR 495534839380); not yet matched to a bank statement.','2026-11-24 15:40:51.292310','YOUPI','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(31,10,'YoupiReconciled',NULL,'Bank statement line matched UTR 495534839380.','2026-11-24 15:40:51.887798','YOUPI','PendingPayment|PendingVerification|NotCreated','PendingPayment|PendingVerification|NotCreated'),(32,11,'Created',NULL,NULL,'2026-11-24 15:42:58.580199','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(33,12,'Created',NULL,NULL,'2026-11-25 01:06:56.355115','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(34,13,'Created',NULL,NULL,'2026-11-26 16:02:18.291418','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(35,13,'PaymentDetectedByYoupi',NULL,'YOUPI observed a bank alert (UTR 412300000011); not yet matched to a bank statement.','2026-11-26 16:03:07.146983','YOUPI','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(36,13,'PaymentVerified',NULL,NULL,'2026-11-26 16:04:30.039105','OrganizationAdmin:3','PendingPayment|PendingVerification|NotCreated','PendingApproval|Verified|NotCreated'),(37,14,'Created',NULL,NULL,'2026-11-26 16:05:13.540028','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(38,14,'PaymentDetectedByYoupi',NULL,'YOUPI observed a bank alert (UTR 512300000012); not yet matched to a bank statement.','2026-11-26 16:05:25.129224','YOUPI','PendingPayment|NotSubmitted|NotCreated','PendingPayment|PendingVerification|NotCreated'),(39,15,'Created',NULL,NULL,'2026-11-26 16:05:31.749655','Public',NULL,'PendingPayment|NotSubmitted|NotCreated'),(40,14,'PaymentVerified',NULL,NULL,'2026-11-26 16:05:37.983963','OrganizationAdmin:4','PendingPayment|PendingVerification|NotCreated','PendingApproval|Verified|NotCreated');
/*!40000 ALTER TABLE `enrollmentapprovalhistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `featurechangehistory`
--

DROP TABLE IF EXISTS `featurechangehistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `featurechangehistory` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `ChangeType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FeatureId` int DEFAULT NULL,
  `FeatureCode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PlanId` int DEFAULT NULL,
  `OrganizationId` int DEFAULT NULL,
  `PreviousValue` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `NewValue` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ChangedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_FeatureChangeHistory_CreatedAt` (`CreatedAt`),
  KEY `IX_FeatureChangeHistory_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_FeatureChangeHistory_PlanId_CreatedAt` (`PlanId`,`CreatedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `featurechangehistory`
--

LOCK TABLES `featurechangehistory` WRITE;
/*!40000 ALTER TABLE `featurechangehistory` DISABLE KEYS */;
/*!40000 ALTER TABLE `featurechangehistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `get_in_touches`
--

DROP TABLE IF EXISTS `get_in_touches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `get_in_touches` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MobileNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Subject` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Message` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `Source` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'New',
  `StatusUpdatedAt` datetime(6) DEFAULT NULL,
  `StatusUpdatedBy` int DEFAULT NULL,
  `AssignedAt` datetime(6) DEFAULT NULL,
  `AssignedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AssignedEmployeeId` int DEFAULT NULL,
  `NextFollowUpAt` datetime(6) DEFAULT NULL,
  `ConversionCourseId` int DEFAULT NULL,
  `ConversionStartedAt` datetime(6) DEFAULT NULL,
  `ConversionStartedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ConvertedAt` datetime(6) DEFAULT NULL,
  `CourseEnrollmentId` int DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_get_in_touches_CourseEnrollmentId` (`CourseEnrollmentId`),
  KEY `IX_get_in_touches_CreatedDate` (`CreatedDate`),
  KEY `IX_get_in_touches_OrganizationId_Source_CreatedDate` (`OrganizationId`,`Source`,`CreatedDate`),
  KEY `IX_get_in_touches_OrganizationId_Status_CreatedDate` (`OrganizationId`,`Status`,`CreatedDate`),
  KEY `IX_get_in_touches_AssignedEmployeeId` (`AssignedEmployeeId`),
  KEY `IX_get_in_touches_OrganizationId_AssignedEmployeeId_CreatedDate` (`OrganizationId`,`AssignedEmployeeId`,`CreatedDate`),
  KEY `IX_get_in_touches_OrganizationId_NextFollowUpAt` (`OrganizationId`,`NextFollowUpAt`),
  KEY `IX_get_in_touches_ConversionCourseId` (`ConversionCourseId`),
  KEY `IX_get_in_touches_OrganizationId_ConvertedAt` (`OrganizationId`,`ConvertedAt`),
  CONSTRAINT `FK_get_in_touches_CourseEnrollments_CourseEnrollmentId` FOREIGN KEY (`CourseEnrollmentId`) REFERENCES `courseenrollments` (`Id`) ON DELETE SET NULL,
  CONSTRAINT `FK_get_in_touches_Courses_ConversionCourseId` FOREIGN KEY (`ConversionCourseId`) REFERENCES `courses` (`CourseId`) ON DELETE SET NULL,
  CONSTRAINT `FK_get_in_touches_Employees_AssignedEmployeeId` FOREIGN KEY (`AssignedEmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `get_in_touches`
--

LOCK TABLES `get_in_touches` WRITE;
/*!40000 ALTER TABLE `get_in_touches` DISABLE KEYS */;
INSERT INTO `get_in_touches` VALUES (1,'nani','nani@gmail.com','6300044926','Demo request: koders','Institute: koders\nType: Coaching centre\n\nhiii','2026-11-28 18:36:18.179446',NULL,'platform-demo','New',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(2,'Contact Test Visitor','visitor.a@kini-test.test','','API test (A)','Phone: +44 20 7946 0000\n\nAutomated test enquiry for Test Institute A.','2026-11-29 07:33:14.954224',3,'institute-site','InProgress','2026-11-30 12:03:39.214814',31,'2026-11-30 12:05:32.175520','OrganizationAdmin:3',14,NULL,NULL,NULL,NULL,NULL,NULL),(3,'Browser Test Visitor','browser.visitor@kini-test.test','9000000003','Browser test (A)','Sent from the public website form during automated testing.','2026-11-29 07:33:53.738208',3,'institute-site','New',NULL,NULL,'2026-11-30 12:03:39.401054','OrganizationAdmin:3',15,NULL,NULL,NULL,NULL,NULL,NULL),(4,'Status Test Visitor','status.visitor@kini-test.test','+44 20 7946 0001','Status test (A)','Checking the enquiry status workflow.','2026-11-30 10:20:04.681264',3,'institute-site','InProgress','2026-11-30 10:20:42.569225',3,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(5,'Contact Test Visitor','visitor.a@kini-test.test','+44 20 7946 0000','API test (A)','Automated test enquiry for Test Institute A.','2026-11-30 10:20:07.074249',3,'institute-site','New',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(6,'Priya 7G','g7.priya.7acd87@kini-test.test','+91 90000 00000','Admission (7G test)','Automated 7G test enquiry for Test Institute A.','2026-11-30 12:25:54.775703',3,'institute-site','InProgress','2026-11-30 12:25:55.515492',NULL,NULL,NULL,NULL,NULL,12,'2026-11-30 12:25:55.483715','OrganizationAdmin:3',NULL,NULL),(7,'Ravi 7G','g7.ravi.7acd87@kini-test.test','+91 90000 00000','Admission (7G test)','Automated 7G test enquiry for Test Institute A.','2026-11-30 12:25:55.089707',3,'institute-site','InProgress','2026-11-30 12:25:55.978297',31,'2026-11-30 12:25:55.750889','OrganizationAdmin:3',14,NULL,12,'2026-11-30 12:25:55.977884','User:31',NULL,NULL),(8,'Priya 7G','g7.priya.4ad01f@kini-test.test','+91 90000 00000','Admission (7G test)','Automated 7G test enquiry for Test Institute A.','2026-11-30 12:26:07.568202',3,'institute-site','Resolved','2026-11-30 12:26:08.845066',NULL,NULL,NULL,NULL,NULL,12,'2026-11-30 12:26:07.731811','OrganizationAdmin:3','2026-11-30 12:26:08.810221',20),(9,'Ravi 7G','g7.ravi.4ad01f@kini-test.test','+91 90000 00000','Admission (7G test)','Automated 7G test enquiry for Test Institute A.','2026-11-30 12:26:07.606531',3,'institute-site','InProgress','2026-11-30 12:26:07.993764',31,'2026-11-30 12:26:07.828605','OrganizationAdmin:3',14,NULL,12,'2026-11-30 12:26:07.993167','User:31',NULL,21);
/*!40000 ALTER TABLE `get_in_touches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `goals`
--

DROP TABLE IF EXISTS `goals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `goals` (
  `GoalId` int NOT NULL AUTO_INCREMENT,
  `Title` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OwnerId` int NOT NULL,
  `Quarter` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`GoalId`),
  KEY `IX_Goals_OwnerId` (`OwnerId`),
  CONSTRAINT `FK_Goals_Employees_OwnerId` FOREIGN KEY (`OwnerId`) REFERENCES `employees` (`EmployeeId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `goals`
--

LOCK TABLES `goals` WRITE;
/*!40000 ALTER TABLE `goals` DISABLE KEYS */;
/*!40000 ALTER TABLE `goals` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hrannouncements`
--

DROP TABLE IF EXISTS `hrannouncements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hrannouncements` (
  `AnnouncementId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Audience` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PublishDate` datetime(6) NOT NULL,
  `ExpiryDate` datetime(6) DEFAULT NULL,
  `CreatedByEmployeeId` int DEFAULT NULL,
  `CreatedBy` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`AnnouncementId`),
  KEY `IX_HrAnnouncements_OrganizationId_PublishDate` (`OrganizationId`,`PublishDate`),
  KEY `IX_HrAnnouncements_OrganizationId_Status` (`OrganizationId`,`Status`),
  CONSTRAINT `FK_HrAnnouncements_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hrannouncements`
--

LOCK TABLES `hrannouncements` WRITE;
/*!40000 ALTER TABLE `hrannouncements` DISABLE KEYS */;
INSERT INTO `hrannouncements` VALUES (1,1,'Tomorrow holiday','hgdjasgk','Mentor','PUBLISHED','2026-11-14 04:20:00.000000','2026-11-15 04:20:00.000000',5,'poorna Bhai',1,'2026-11-18 11:12:33.086002','System'),(2,1,'Test purpose','jhsaas','Mentor','PUBLISHED','2026-11-13 04:24:00.000000','2026-11-14 04:24:00.000000',5,'poorna Bhai',1,'2026-11-13 05:01:26.598391','System'),(3,1,'today holoiday','hii','Mentor','PUBLISHED','2026-11-13 05:06:00.000000','2026-11-14 05:06:00.000000',5,'poorna Bhai',0,NULL,NULL),(4,1,'Work from home','Tomorrow work from home','Mentor','PUBLISHED','2026-11-19 09:56:00.000000','2026-11-19 10:03:00.000000',5,'poorna Bhai',0,NULL,NULL),(5,1,'based on classs','hii mentors','Mentor','PUBLISHED','2026-11-18 10:43:00.000000','2026-11-19 10:43:00.000000',5,'poorna Bhai',0,NULL,NULL),(6,1,'ht mentor','hii mentor','Mentor','PUBLISHED','2026-11-18 10:44:00.000000','2026-11-18 11:45:00.000000',5,'poorna Bhai',0,NULL,NULL);
/*!40000 ALTER TABLE `hrannouncements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hrcalendarevents`
--

DROP TABLE IF EXISTS `hrcalendarevents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hrcalendarevents` (
  `EventId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EventType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `StartDateTime` datetime(6) NOT NULL,
  `EndDateTime` datetime(6) NOT NULL,
  `Location` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `MeetingLink` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AllDay` tinyint(1) NOT NULL,
  `Color` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CourseId` int DEFAULT NULL,
  `BatchId` int DEFAULT NULL,
  `EmployeeId` int DEFAULT NULL,
  `StudentId` int DEFAULT NULL,
  `CreatedBy` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `UpdatedDate` datetime(6) DEFAULT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`EventId`),
  KEY `IX_HrCalendarEvents_BatchId` (`BatchId`),
  KEY `IX_HrCalendarEvents_CourseId` (`CourseId`),
  KEY `IX_HrCalendarEvents_EmployeeId` (`EmployeeId`),
  KEY `IX_HrCalendarEvents_OrganizationId_EventType` (`OrganizationId`,`EventType`),
  KEY `IX_HrCalendarEvents_OrganizationId_StartDateTime` (`OrganizationId`,`StartDateTime`),
  KEY `IX_HrCalendarEvents_StudentId` (`StudentId`),
  CONSTRAINT `FK_HrCalendarEvents_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hrcalendarevents`
--

LOCK TABLES `hrcalendarevents` WRITE;
/*!40000 ALTER TABLE `hrcalendarevents` DISABLE KEYS */;
/*!40000 ALTER TABLE `hrcalendarevents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hrresources`
--

DROP TABLE IF EXISTS `hrresources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hrresources` (
  `ResourceId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `Name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `FileType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OriginalFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoredFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoredFilePath` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedBy` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedByEmployeeId` int DEFAULT NULL,
  `FileSize` bigint NOT NULL,
  `UploadedDate` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`ResourceId`),
  KEY `IX_HrResources_OrganizationId_Category` (`OrganizationId`,`Category`),
  KEY `IX_HrResources_OrganizationId_UploadedByEmployeeId` (`OrganizationId`,`UploadedByEmployeeId`),
  CONSTRAINT `FK_HrResources_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hrresources`
--

LOCK TABLES `hrresources` WRITE;
/*!40000 ALTER TABLE `hrresources` DISABLE KEYS */;
/*!40000 ALTER TABLE `hrresources` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hrsettings`
--

DROP TABLE IF EXISTS `hrsettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hrsettings` (
  `HrSettingsId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `LeaveRequests` tinyint(1) NOT NULL,
  `AttendanceAlerts` tinyint(1) NOT NULL,
  `EmployeeUpdates` tinyint(1) NOT NULL,
  `BatchScheduleUpdates` tinyint(1) NOT NULL,
  `PerformanceUpdates` tinyint(1) NOT NULL,
  `InstituteAnnouncements` tinyint(1) NOT NULL,
  `DarkMode` tinyint(1) NOT NULL,
  `CompactView` tinyint(1) NOT NULL,
  `SidebarCollapsedByDefault` tinyint(1) NOT NULL,
  `AccentColor` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PhotoUrl` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TwoFactorEnabled` tinyint(1) NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `UpdatedDate` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`HrSettingsId`),
  UNIQUE KEY `IX_HrSettings_OrganizationId_EmployeeId` (`OrganizationId`,`EmployeeId`),
  KEY `IX_HrSettings_EmployeeId` (`EmployeeId`),
  CONSTRAINT `FK_HrSettings_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrSettings_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hrsettings`
--

LOCK TABLES `hrsettings` WRITE;
/*!40000 ALTER TABLE `hrsettings` DISABLE KEYS */;
INSERT INTO `hrsettings` VALUES (1,1,5,1,1,1,1,0,1,0,0,0,'#2563eb',NULL,0,'2026-11-18 11:24:11.529811','2026-11-18 11:24:11.529961',0,NULL,NULL);
/*!40000 ALTER TABLE `hrsettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoices` (
  `InvoiceId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `InvoiceNumber` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StudentId` int NOT NULL,
  `CourseId` int NOT NULL,
  `BillingAddress` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PlaceOfSupply` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TaxType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SubTotal` decimal(18,2) NOT NULL,
  `DiscountAmount` decimal(18,2) NOT NULL,
  `TaxableAmount` decimal(18,2) NOT NULL,
  `TaxPercentage` decimal(5,2) NOT NULL,
  `TaxAmount` decimal(18,2) NOT NULL,
  `TotalAmount` decimal(18,2) NOT NULL,
  `PaidAmount` decimal(18,2) NOT NULL,
  `BalanceAmount` decimal(18,2) NOT NULL,
  `IssueDate` datetime(6) NOT NULL,
  `DueDate` datetime(6) NOT NULL,
  `PaidDate` datetime(6) DEFAULT NULL,
  `CancelledDate` datetime(6) DEFAULT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Notes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CancellationReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`InvoiceId`),
  UNIQUE KEY `IX_Invoices_OrganizationId_InvoiceNumber` (`OrganizationId`,`InvoiceNumber`),
  KEY `IX_Invoices_CourseId` (`CourseId`),
  KEY `IX_Invoices_OrganizationId_IsDeleted` (`OrganizationId`,`IsDeleted`),
  KEY `IX_Invoices_StudentId` (`StudentId`),
  CONSTRAINT `FK_Invoices_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Invoices_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Invoices_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoices`
--

LOCK TABLES `invoices` WRITE;
/*!40000 ALTER TABLE `invoices` DISABLE KEYS */;
INSERT INTO `invoices` VALUES (1,1,'INV-KEN-261118-2HVWKA',15,2,'Karnataka - 530068',NULL,'INR','None',30000.00,0.00,30000.00,0.00,0.00,30000.00,30000.00,0.00,'2026-11-18 05:49:06.065727','2026-11-18 05:49:06.065727','2026-11-18 05:49:06.065727',NULL,'Paid','UPI payment (UTR 668835633718). Enrollment KEN-261118-2HVWKA.',NULL,0,NULL,NULL),(2,1,'INV-KEN-261124-NVUEZX',16,7,'Karnataka - 530068',NULL,'INR','None',45000.00,0.00,45000.00,0.00,0.00,45000.00,45000.00,0.00,'2026-11-24 09:00:50.654152','2026-11-24 09:00:50.654152','2026-11-24 09:00:50.654152',NULL,'Paid','UPI payment (UTR 402084559727). Enrollment KEN-261124-NVUEZX.',NULL,0,NULL,NULL),(3,1,'INV-KEN-261124-8SDEY9',15,7,'West Bengal - 561731',NULL,'INR','None',45000.00,0.00,45000.00,0.00,0.00,45000.00,45000.00,0.00,'2026-11-24 09:21:25.930775','2026-11-24 09:21:25.930775','2026-11-24 09:21:25.930775',NULL,'Paid','UPI payment (UTR T2611241448094490521834). Enrollment KEN-261124-8SDEY9.',NULL,0,NULL,NULL),(4,1,'INV-KEN-261124-ZS7C7R',15,11,'Uttar Pradesh - 122345',NULL,'INR','None',25000.00,0.00,25000.00,0.00,0.00,25000.00,25000.00,0.00,'2026-11-24 09:57:54.735944','2026-11-24 09:57:54.735944','2026-11-24 09:57:54.735944',NULL,'Paid','UPI payment (UTR T2611241524437929135438). Enrollment KEN-261124-ZS7C7R.',NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leaverequestattachments`
--

DROP TABLE IF EXISTS `leaverequestattachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leaverequestattachments` (
  `LeaveRequestAttachmentId` int NOT NULL AUTO_INCREMENT,
  `LeaveRequestId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `UploadedByUserId` int NOT NULL,
  `OriginalFileName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SizeBytes` bigint NOT NULL,
  `Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StoragePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`LeaveRequestAttachmentId`),
  KEY `IX_LeaveRequestAttachments_LeaveRequestId` (`LeaveRequestId`),
  KEY `IX_LeaveRequestAttachments_OrganizationId_LeaveRequestId` (`OrganizationId`,`LeaveRequestId`),
  CONSTRAINT `FK_LeaveRequestAttachments_LeaveRequests_LeaveRequestId` FOREIGN KEY (`LeaveRequestId`) REFERENCES `leaverequests` (`LeaveRequestId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leaverequestattachments`
--

LOCK TABLES `leaverequestattachments` WRITE;
/*!40000 ALTER TABLE `leaverequestattachments` DISABLE KEYS */;
INSERT INTO `leaverequestattachments` VALUES (1,3,1,1,'WhatsApp Image 2026-11-18 at 9.26.54 AM.jpeg','image/jpeg',88035,'0a18fb1fd64131dd47b77dd88fc601717171f68aeaa3e5e9c77c9b00e6fab20f','leaveattachments/1/952d1f700fc946328fecb06ef580610b.jpg','2026-11-18 07:21:11.039649');
/*!40000 ALTER TABLE `leaverequestattachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leaverequests`
--

DROP TABLE IF EXISTS `leaverequests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leaverequests` (
  `LeaveRequestId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `LeaveType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `StartDate` date NOT NULL,
  `EndDate` date NOT NULL,
  `Reason` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ApprovedBy` int DEFAULT NULL,
  `ApprovedOn` datetime(6) DEFAULT NULL,
  `AppliedOn` datetime(6) NOT NULL,
  `RejectionReason` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`LeaveRequestId`),
  KEY `IX_LeaveRequests_EmployeeId` (`EmployeeId`),
  KEY `IX_LeaveRequests_OrganizationId_EmployeeId_StartDate_EndDate` (`OrganizationId`,`EmployeeId`,`StartDate`,`EndDate`),
  CONSTRAINT `FK_LeaveRequests_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_LeaveRequests_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leaverequests`
--

LOCK TABLES `leaverequests` WRITE;
/*!40000 ALTER TABLE `leaverequests` DISABLE KEYS */;
INSERT INTO `leaverequests` VALUES (1,1,1,'Sick','2026-11-03','2026-11-03','HEALTH','Pending',NULL,NULL,'2026-11-02 12:21:02.766780',NULL,0,NULL,NULL),(2,1,1,'Casual','2026-11-13','2026-11-13','trdg','Approved',12,'2026-11-13 04:16:51.963510','2026-11-13 04:16:31.895379',NULL,0,NULL,NULL),(3,1,1,'Sick','2026-11-18','2026-11-19','dgj,hngf','Approved',12,'2026-11-18 08:26:33.487620','2026-11-18 07:21:10.181604',NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `leaverequests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `liveclasses`
--

DROP TABLE IF EXISTS `liveclasses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `liveclasses` (
  `LiveClassId` int NOT NULL AUTO_INCREMENT,
  `ClassTitle` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CourseId` int NOT NULL,
  `BatchId` int NOT NULL,
  `MentorId` int NOT NULL,
  `ScheduledDate` datetime(6) NOT NULL,
  `StartTime` time(6) NOT NULL,
  `EndTime` time(6) NOT NULL,
  `MeetingPlatform` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MeetingLink` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `HostLink` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `MeetingId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `MeetingPassword` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `RecordingEnabled` tinyint(1) NOT NULL,
  `RecordingUrl` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `RecordingPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `RecordingName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `RecordingUploadedAt` datetime(6) DEFAULT NULL,
  `ModulePdfPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ModulePdfName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) DEFAULT NULL,
  `ReminderSent` tinyint(1) NOT NULL,
  `ModuleId` int NOT NULL,
  PRIMARY KEY (`LiveClassId`),
  KEY `IX_LiveClasses_BatchId` (`BatchId`),
  KEY `IX_LiveClasses_CourseId` (`CourseId`),
  KEY `IX_LiveClasses_MentorId` (`MentorId`),
  KEY `IX_LiveClasses_ModuleId` (`ModuleId`),
  CONSTRAINT `FK_LiveClasses_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `batches` (`BatchId`) ON DELETE CASCADE,
  CONSTRAINT `FK_LiveClasses_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `coursemodules` (`ModuleId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_LiveClasses_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE CASCADE,
  CONSTRAINT `FK_LiveClasses_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `mentors` (`MentorId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `liveclasses`
--

LOCK TABLES `liveclasses` WRITE;
/*!40000 ALTER TABLE `liveclasses` DISABLE KEYS */;
/*!40000 ALTER TABLE `liveclasses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `meetingevents`
--

DROP TABLE IF EXISTS `meetingevents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `meetingevents` (
  `MeetingEventId` int NOT NULL AUTO_INCREMENT,
  `LiveClassId` int NOT NULL,
  `StudentId` int DEFAULT NULL,
  `EventId` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `MeetingId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ParticipantId` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ParticipantEmail` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ParticipantName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EventType` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `EventTime` datetime(6) NOT NULL,
  `IsProcessed` tinyint(1) NOT NULL,
  PRIMARY KEY (`MeetingEventId`),
  UNIQUE KEY `IX_MeetingEvents_EventId` (`EventId`),
  KEY `IX_MeetingEvents_IsProcessed` (`IsProcessed`),
  KEY `IX_MeetingEvents_LiveClassId` (`LiveClassId`),
  KEY `IX_MeetingEvents_LiveClassId_IsProcessed` (`LiveClassId`,`IsProcessed`),
  KEY `IX_MeetingEvents_MeetingId` (`MeetingId`),
  CONSTRAINT `FK_MeetingEvents_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `liveclasses` (`LiveClassId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `meetingevents`
--

LOCK TABLES `meetingevents` WRITE;
/*!40000 ALTER TABLE `meetingevents` DISABLE KEYS */;
/*!40000 ALTER TABLE `meetingevents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `meetingplatforms`
--

DROP TABLE IF EXISTS `meetingplatforms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `meetingplatforms` (
  `MeetingPlatformId` int NOT NULL AUTO_INCREMENT,
  `PlatformName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MeetingPlatformId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `meetingplatforms`
--

LOCK TABLES `meetingplatforms` WRITE;
/*!40000 ALTER TABLE `meetingplatforms` DISABLE KEYS */;
/*!40000 ALTER TABLE `meetingplatforms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mentors`
--

DROP TABLE IF EXISTS `mentors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mentors` (
  `MentorId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `EmployeeId` int NOT NULL,
  `FirstName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LastName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Phone` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` tinyint(1) NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PublicBio` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PublicTitle` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ShowOnWebsite` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`MentorId`),
  KEY `IX_Mentors_EmployeeId` (`EmployeeId`),
  KEY `IX_Mentors_OrganizationId_Email` (`OrganizationId`,`Email`),
  CONSTRAINT `FK_Mentors_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Mentors_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mentors`
--

LOCK TABLES `mentors` WRITE;
/*!40000 ALTER TABLE `mentors` DISABLE KEYS */;
INSERT INTO `mentors` VALUES (1,1,1,'MAHESH','MAHI','maherishi31@gmail.com','8499488477','$2a$11$lsG0vvDynrRRj99QFafYceJx48tuwy2udNkrCcxDhBtXKIozDdiWW',1,'2026-11-02 06:45:42.225923',0,NULL,NULL,NULL,NULL,0),(2,1,2,'MANI TEJA','PULLIIIIII','maniteja123@gmail.com','7577638938','$2a$11$hRfmup8Yq7/F2.kgYPQogeoR9wA1C2P5.GJJfDo/QwmlKRWXGIkgC',1,'2026-11-02 06:47:05.684972',0,NULL,NULL,NULL,NULL,0),(3,1,3,'nani','hari','nani12@gmail.com','6474738829','$2a$11$em0r044pxZsTDXv8IcObOO1gg3qRq58EYkfJWaXhyg0lQdcVckRyq',1,'2026-11-02 06:48:23.030107',0,NULL,NULL,NULL,NULL,0),(4,1,4,'narendra','krishna','narendrakrishna@gmail.com','8974774747','$2a$11$qiRbtQCbRg6H7dlwEB.4le4yh26H4rJrOgOK84dGpbvX/Xx4nOMf.',1,'2026-11-02 06:49:06.335533',0,NULL,NULL,NULL,NULL,0),(5,1,6,'Luna','Grace','lunagrace123@gmail.com','9989225788','$2a$11$/myt2hlsG53DTddmcgwth.D5.2DmJUocrVDyVKR9ORTo8dfdSme4i',1,'2026-11-06 05:40:51.192168',0,NULL,NULL,NULL,NULL,0),(6,1,7,'Hima','Gandikota','himagandikota123@gmail.com','9879564731','$2a$11$bYwHSMhRJnTMTESQh/ZgduAnppJOdfSj.CIdNhVE6rJbojsC0mIDO',1,'2026-11-06 10:10:28.889918',0,NULL,NULL,NULL,NULL,0),(7,1,9,'Mani','Teja','mani@gmail.com','9871442345','$2a$11$ASHiIQ88ZA/ntclYyhEIBeM5F14WpVm9OURYKUCjftNEQ2PtTF1te',1,'2026-11-18 07:25:01.184551',0,NULL,NULL,NULL,NULL,0),(8,1,10,'kadiveti','narenhshd','kadivetinarendra214@gmail.com','7281772187','$2a$11$UvCccAEozz4HLzvzUo62C.9p9hJGnhH9QJ9BrI.g/zLlccwOfGqfC',1,'2026-11-18 14:57:13.957976',0,NULL,NULL,NULL,NULL,0),(9,1,11,'venkat','kadiveti','lakshmilaharigandikota@gmail.com','6300044926','$2a$11$N0fVoAeYAnbZOcFq3.rBe.BQLh.bSUnFBzuJE/Zob1eUXJDFxILl6',1,'2026-11-24 09:35:55.891798',0,NULL,NULL,NULL,NULL,0),(10,3,12,'7I Test','Mentor','7i.mentor.org3@kini-test.test','','',0,'2026-11-30 10:45:14.000000',0,NULL,NULL,NULL,NULL,0),(11,4,13,'7I Test','Mentor','7i.mentor.org4@kini-test.test','','',0,'2026-11-30 10:45:14.000000',0,NULL,NULL,NULL,NULL,0);
/*!40000 ALTER TABLE `mentors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `NotificationId` int NOT NULL AUTO_INCREMENT,
  `StudentId` int DEFAULT NULL,
  `MentorId` int DEFAULT NULL,
  `OrganizationId` int DEFAULT NULL,
  `Title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Message` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `NotificationType` int NOT NULL,
  `ReferenceId` int NOT NULL,
  `ReferenceType` int NOT NULL,
  `IsRead` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `ReadAt` datetime(6) DEFAULT NULL,
  `CreatedByMentorId` int DEFAULT NULL,
  `EmployeeId` int DEFAULT NULL,
  `DedupKey` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Link` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SuperAdminId` int DEFAULT NULL,
  PRIMARY KEY (`NotificationId`),
  UNIQUE KEY `IX_Notifications_DedupKey` (`DedupKey`),
  KEY `IX_Notifications_CreatedByMentorId` (`CreatedByMentorId`),
  KEY `IX_Notifications_EmployeeId` (`EmployeeId`),
  KEY `IX_Notifications_MentorId` (`MentorId`),
  KEY `IX_Notifications_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_Notifications_OrganizationId_IsRead` (`OrganizationId`,`IsRead`),
  KEY `IX_Notifications_StudentId` (`StudentId`),
  KEY `IX_Notifications_SuperAdminId_IsRead` (`SuperAdminId`,`IsRead`),
  CONSTRAINT `FK_Notifications_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `employees` (`EmployeeId`),
  CONSTRAINT `FK_Notifications_Mentors_CreatedByMentorId` FOREIGN KEY (`CreatedByMentorId`) REFERENCES `mentors` (`MentorId`),
  CONSTRAINT `FK_Notifications_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `mentors` (`MentorId`),
  CONSTRAINT `FK_Notifications_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE CASCADE,
  CONSTRAINT `FK_Notifications_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE CASCADE,
  CONSTRAINT `FK_Notifications_SuperAdmins_SuperAdminId` FOREIGN KEY (`SuperAdminId`) REFERENCES `superadmins` (`SuperAdminId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=228 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (1,NULL,NULL,1,'New Course Created','Course \'React.js\' has been created.',23,1,3,0,'2026-11-02 06:31:39.822416',NULL,NULL,NULL,NULL,NULL,NULL),(2,NULL,NULL,1,'New Course Created','Course \'Python\' has been created.',23,2,3,0,'2026-11-02 06:32:42.206775',NULL,NULL,NULL,NULL,NULL,NULL),(3,NULL,NULL,1,'New Course Created','Course \'Java Full Stack\' has been created.',23,3,3,0,'2026-11-02 06:33:25.156913',NULL,NULL,NULL,NULL,NULL,NULL),(4,NULL,NULL,1,'New Course Created','Course \'RPA\' has been created.',23,4,3,0,'2026-11-02 06:34:22.284373',NULL,NULL,NULL,NULL,NULL,NULL),(5,NULL,NULL,1,'New Course Created','Course \'Cybersecurity\' has been created.',23,5,3,0,'2026-11-02 06:35:08.585056',NULL,NULL,NULL,NULL,NULL,NULL),(6,NULL,NULL,1,'New Mentor Created','MAHESH MAHI has been added as a mentor.',12,1,6,0,'2026-11-02 06:45:47.672956',NULL,NULL,NULL,NULL,NULL,NULL),(7,NULL,NULL,1,'New Mentor Created','MANI TEJA PULLIIIIII has been added as a mentor.',12,2,6,0,'2026-11-02 06:47:10.303403',NULL,NULL,NULL,NULL,NULL,NULL),(8,NULL,NULL,1,'New Mentor Created','nani hari has been added as a mentor.',12,3,6,0,'2026-11-02 06:48:26.664432',NULL,NULL,NULL,NULL,NULL,NULL),(9,NULL,NULL,1,'New Mentor Created','narendra krishna has been added as a mentor.',12,4,6,0,'2026-11-02 06:49:09.589680',NULL,NULL,NULL,NULL,NULL,NULL),(10,NULL,NULL,1,'New Batch Created','Batch \'Java Full Stack 1\' has been created.',25,1,4,0,'2026-11-02 06:50:38.777395',NULL,NULL,NULL,NULL,NULL,NULL),(11,NULL,NULL,1,'New Batch Created','Batch \'Cybersecurity 1\' has been created.',25,2,4,0,'2026-11-02 06:51:11.177291',NULL,NULL,NULL,NULL,NULL,NULL),(12,NULL,NULL,1,'New Batch Created','Batch \'React.js 1\' has been created.',25,3,4,0,'2026-11-02 06:51:44.671394',NULL,NULL,NULL,NULL,NULL,NULL),(13,NULL,NULL,1,'New Batch Created','Batch \'RPA 1\' has been created.',25,4,4,0,'2026-11-02 06:52:13.838826',NULL,NULL,NULL,NULL,NULL,NULL),(14,NULL,NULL,1,'Student Enrollment Approved','Test Student has been approved for enrollment.',9,1,5,0,'2026-11-02 06:52:49.628654',NULL,NULL,NULL,NULL,NULL,NULL),(15,NULL,NULL,1,'Student Enrollment Approved','Test MAHI has been approved for enrollment.',9,2,5,0,'2026-11-02 08:58:27.020746',NULL,NULL,NULL,NULL,NULL,NULL),(16,NULL,NULL,1,'New Course Created','Course \'mvc\' has been created.',23,6,3,0,'2026-11-02 09:43:06.390590',NULL,NULL,NULL,NULL,NULL,NULL),(17,NULL,NULL,1,'New Course Created','Course \'Devops\' has been created.',23,7,3,0,'2026-11-02 10:04:05.150420',NULL,NULL,NULL,NULL,NULL,NULL),(18,NULL,NULL,1,'New Course Created','Course \'MVC\' has been created.',23,8,3,0,'2026-11-02 10:06:30.674301',NULL,NULL,NULL,NULL,NULL,NULL),(19,NULL,NULL,1,'Batch Updated','Batch \'Java Full Stack 1\' has been updated.',26,1,4,0,'2026-11-02 10:08:16.271947',NULL,NULL,NULL,NULL,NULL,NULL),(20,NULL,NULL,1,'Mentor Assigned to Batch','A mentor has been assigned to batch \'Java Full Stack 1\'.',13,1,4,0,'2026-11-02 10:08:16.304352',NULL,NULL,NULL,NULL,NULL,NULL),(21,NULL,NULL,1,'Batch Updated','Batch \'React.js 1\' has been updated.',26,3,4,0,'2026-11-02 10:12:28.564892',NULL,NULL,NULL,NULL,NULL,NULL),(22,NULL,NULL,1,'Mentor Assigned to Batch','A mentor has been assigned to batch \'React.js 1\'.',13,3,4,0,'2026-11-02 10:12:28.599186',NULL,NULL,NULL,NULL,NULL,NULL),(23,NULL,NULL,1,'Batch Updated','Batch \'RPA 11\' has been updated.',26,4,4,0,'2026-11-02 10:13:45.033682',NULL,NULL,NULL,NULL,NULL,NULL),(24,NULL,NULL,1,'Student Enrollment Approved','maheshhhhh DHONI has been approved for enrollment.',9,3,5,0,'2026-11-02 11:08:35.025628',NULL,NULL,NULL,NULL,NULL,NULL),(25,NULL,NULL,1,'Student Enrollment Approved','srinivas viajy has been approved for enrollment.',9,4,5,0,'2026-11-02 11:08:53.131193',NULL,NULL,NULL,NULL,NULL,NULL),(26,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 1 have been updated.',38,1,9,0,'2026-11-02 11:46:00.438700',NULL,NULL,NULL,NULL,NULL,NULL),(27,NULL,NULL,1,'New Leave Request','MAHESH MAHI has submitted a Sick leave request from 03-11-2026 to 03-11-2026.',19,1,11,0,'2026-11-02 12:21:03.111157',NULL,NULL,NULL,NULL,NULL,NULL),(28,NULL,NULL,1,'Student Enrollment Approved','Test Student has been approved for enrollment.',9,5,5,0,'2026-11-03 10:11:55.651337',NULL,NULL,NULL,NULL,NULL,NULL),(29,NULL,NULL,1,'Student Enrollment Approved','Rahul Kumar has been approved for enrollment.',9,6,5,0,'2026-11-03 11:51:52.529416',NULL,NULL,NULL,NULL,NULL,NULL),(30,NULL,NULL,1,'Student Enrollment Approved','vishal babu has been approved for enrollment.',9,7,5,0,'2026-11-03 12:05:15.253964',NULL,NULL,NULL,NULL,NULL,NULL),(31,NULL,NULL,1,'New HR User Created','poorna Bhai has been added as an HR user.',18,5,10,0,'2026-11-05 12:13:35.454035',NULL,NULL,NULL,NULL,NULL,NULL),(32,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 5 have been updated.',38,5,9,0,'2026-11-05 12:14:53.308316',NULL,NULL,NULL,NULL,NULL,NULL),(33,NULL,NULL,1,'New Course Created','Course \'ML\' has been created.',23,9,3,0,'2026-11-06 05:37:14.052214',NULL,NULL,NULL,NULL,NULL,NULL),(34,NULL,NULL,1,'New Mentor Created','Luna Grace has been added as a mentor.',12,6,6,0,'2026-11-06 05:40:57.177873',NULL,NULL,NULL,NULL,NULL,NULL),(35,NULL,NULL,1,'New Mentor Created','Hima Gandikota has been added as a mentor.',12,7,6,0,'2026-11-06 10:10:35.168905',NULL,NULL,NULL,NULL,NULL,NULL),(36,NULL,NULL,1,'New Batch Created','Batch \'ML 1\' has been created.',25,5,4,0,'2026-11-06 10:23:45.960769',NULL,NULL,NULL,NULL,NULL,NULL),(37,NULL,NULL,1,'Student Enrollment Approved','Luna John has been approved for enrollment.',9,8,5,0,'2026-11-06 10:24:24.320517',NULL,NULL,NULL,NULL,NULL,NULL),(38,NULL,NULL,1,'Student Enrollment Approved','Durvan Dontala has been approved for enrollment.',9,9,5,0,'2026-11-06 10:28:01.553823',NULL,NULL,NULL,NULL,NULL,NULL),(39,NULL,NULL,1,'New HR User Created','Bhuvan Dontala has been added as an HR user.',18,8,10,0,'2026-11-06 10:32:24.908964',NULL,NULL,NULL,NULL,NULL,NULL),(40,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 7 have been updated.',38,7,9,0,'2026-11-06 10:34:56.530871',NULL,NULL,NULL,NULL,NULL,NULL),(41,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 8 have been updated.',38,8,9,0,'2026-11-06 10:36:05.939205',NULL,NULL,NULL,NULL,NULL,NULL),(42,NULL,NULL,1,'Student Assigned to Batch','Venkata Vedansh has been assigned to batch \'Cybersecurity 1\'.',11,10,5,0,'2026-11-09 05:30:40.581026',NULL,NULL,NULL,NULL,NULL,NULL),(43,NULL,NULL,1,'Student Enrollment Approved','Venkata Vedansh has been approved for enrollment.',9,10,5,0,'2026-11-09 05:37:22.624877',NULL,NULL,NULL,NULL,NULL,NULL),(44,NULL,NULL,1,'Student Assigned to Batch','Test MAHI has been assigned to batch \'Cybersecurity 1\'.',11,2,5,0,'2026-11-09 05:43:13.155774',NULL,NULL,NULL,NULL,NULL,NULL),(45,NULL,NULL,1,'Employee Deactivated','Hima Gandikota has been deactivated.',16,7,9,0,'2026-11-09 06:13:41.448418',NULL,NULL,NULL,NULL,NULL,NULL),(46,NULL,NULL,1,'Batch Updated','Batch \'Cybersecurity 1\' has been updated.',26,2,4,0,'2026-11-09 06:18:36.796071',NULL,NULL,NULL,NULL,NULL,NULL),(47,NULL,NULL,1,'Mentor Assigned to Batch','A mentor has been assigned to batch \'Cybersecurity 1\'.',13,2,4,0,'2026-11-09 06:18:36.822498',NULL,NULL,NULL,NULL,NULL,NULL),(48,NULL,NULL,1,'Batch Updated','Batch \'Cybersecurity 1\' has been updated.',26,2,4,0,'2026-11-09 06:19:15.800125',NULL,NULL,NULL,NULL,NULL,NULL),(49,NULL,NULL,1,'Batch Updated','Batch \'Java Full Stack 1\' has been updated.',26,1,4,0,'2026-11-09 06:19:42.269822',NULL,NULL,NULL,NULL,NULL,NULL),(50,NULL,NULL,1,'Mentor Assigned to Batch','A mentor has been assigned to batch \'Java Full Stack 1\'.',13,1,4,0,'2026-11-09 06:19:42.297482',NULL,NULL,NULL,NULL,NULL,NULL),(51,NULL,NULL,1,'Course Updated','Course \'Cybersecurit\' has been updated.',24,5,3,0,'2026-11-09 06:26:59.673480',NULL,NULL,NULL,NULL,NULL,NULL),(52,NULL,NULL,1,'Course Updated','Course \'Cybersecurity\' has been updated.',24,5,3,0,'2026-11-09 06:27:09.472063',NULL,NULL,NULL,NULL,NULL,NULL),(53,NULL,NULL,1,'Course Updated','Course \'mjjjjjjjjjc\' has been updated.',24,7,3,0,'2026-11-09 06:27:44.376902',NULL,NULL,NULL,NULL,NULL,NULL),(54,NULL,NULL,1,'Course Updated','Course \'Devops\' has been updated.',24,7,3,0,'2026-11-09 06:27:56.005296',NULL,NULL,NULL,NULL,NULL,NULL),(55,NULL,NULL,1,'Student Assigned to Batch','vishal babu has been assigned to batch \'Java Full Stack 1\'.',11,7,5,0,'2026-11-11 05:54:38.319132',NULL,NULL,NULL,NULL,NULL,NULL),(56,NULL,NULL,1,'Student Assigned to Batch','Mukesh yedida has been assigned to batch \'React.js 1\'.',11,11,5,0,'2026-11-11 06:04:48.186632',NULL,NULL,NULL,NULL,NULL,NULL),(57,NULL,NULL,1,'Student Enrollment Approved','Mukesh yedida has been approved for enrollment.',9,11,5,0,'2026-11-11 06:05:20.164032',NULL,NULL,NULL,NULL,NULL,NULL),(58,NULL,NULL,1,'New Assessment Created','Assessment \'Test\' has been created for batch \'React.js 1\'.',28,1,2,0,'2026-11-11 06:38:07.272803',NULL,NULL,NULL,NULL,NULL,NULL),(59,NULL,NULL,1,'Student Enrollment Approved','Narendra Kumar has been approved for enrollment.',9,12,5,0,'2026-11-11 06:42:55.377336',NULL,NULL,NULL,NULL,NULL,NULL),(60,NULL,NULL,1,'Employee Profile Updated','MAHESHhhhhhhhhhhhhhh MAHI\'s employee profile has been updated.',15,1,9,0,'2026-11-11 06:45:44.853626',NULL,NULL,NULL,NULL,NULL,NULL),(61,NULL,NULL,1,'Employee Profile Updated','MAHESH MAHI\'s employee profile has been updated.',15,1,9,0,'2026-11-11 06:48:28.541092',NULL,NULL,NULL,NULL,NULL,NULL),(62,NULL,NULL,1,'New Assessment Created','Assessment \'Test 2\' has been created for batch \'React.js 1\'.',28,2,2,0,'2026-11-11 06:50:45.706845',NULL,NULL,NULL,NULL,NULL,NULL),(63,NULL,NULL,1,'Employee Profile Updated','MAHESH Bhaiiiiiiiiiiiiiii MAHI\'s employee profile has been updated.',15,1,9,0,'2026-11-11 07:12:56.112690',NULL,NULL,NULL,NULL,NULL,NULL),(64,NULL,NULL,1,'Employee Profile Updated','MAHESH MAHI\'s employee profile has been updated.',15,1,9,0,'2026-11-11 07:13:28.582878',NULL,NULL,NULL,NULL,NULL,NULL),(65,NULL,NULL,1,'Student Enrollment Approved','saiiiii rapur has been approved for enrollment.',9,13,5,0,'2026-11-11 09:38:00.602819',NULL,NULL,NULL,NULL,NULL,NULL),(66,NULL,1,NULL,'New Chat Message','Narendra Kumar: Hi',41,1,17,1,'2026-11-12 10:42:39.494905','2026-11-13 04:21:32.604772',NULL,NULL,NULL,NULL,NULL),(67,NULL,NULL,1,'New Leave Request','MAHESH MAHI has submitted a Casual leave request from 13-11-2026 to 13-11-2026.',19,2,11,0,'2026-11-13 04:16:32.310407',NULL,NULL,NULL,NULL,NULL,NULL),(68,NULL,NULL,1,'Leave Request Approved','MAHESH MAHI\'s leave request has been approved.',20,2,11,0,'2026-11-13 04:16:52.005333',NULL,NULL,NULL,NULL,NULL,NULL),(69,NULL,NULL,NULL,'Leave Request Approved','Your leave request has been approved.',20,2,11,0,'2026-11-13 04:16:52.040258',NULL,NULL,1,NULL,NULL,NULL),(70,NULL,NULL,1,'Student Assigned to Batch','Narendra Kumar has been assigned to batch \'Java Full Stack 1\'.',11,12,5,0,'2026-11-13 04:56:43.900020',NULL,NULL,NULL,NULL,NULL,NULL),(71,NULL,NULL,1,'Payment proof submitted','kadiveti Narendra submitted UPI payment proof for Python (KEN-261118-W2CLCB). Verify it against your bank statement.',31,3,13,0,'2026-11-18 04:03:20.875710',NULL,NULL,NULL,NULL,NULL,NULL),(72,NULL,NULL,1,'New Batch Created','Batch \'Python 1\' has been created.',25,6,4,0,'2026-11-18 04:59:41.835652',NULL,NULL,NULL,NULL,NULL,NULL),(73,NULL,NULL,1,'Payment proof submitted','kadiveti Naren submitted UPI payment proof for Python (KEN-261118-2HVWKA). Verify it against your bank statement.',31,6,13,0,'2026-11-18 05:47:57.869765',NULL,NULL,NULL,NULL,NULL,NULL),(74,NULL,NULL,1,'New Leave Request','MAHESH MAHI has submitted a Sick leave request from 18-11-2026 to 19-11-2026.',19,3,11,0,'2026-11-18 07:21:10.586362',NULL,NULL,NULL,NULL,NULL,NULL),(75,NULL,NULL,1,'New Mentor Created','Mani Teja has been added as a mentor.',12,9,6,0,'2026-11-18 07:25:05.470007',NULL,NULL,NULL,NULL,NULL,NULL),(76,NULL,NULL,1,'Employee Created','Employee Mani Teja was created successfully.',14,9,9,0,'2026-11-18 07:25:05.485403',NULL,NULL,NULL,NULL,NULL,NULL),(77,NULL,NULL,1,'Leave Request Approved','MAHESH MAHI\'s leave request has been approved.',20,3,11,0,'2026-11-18 08:26:33.581396',NULL,NULL,NULL,NULL,NULL,NULL),(78,NULL,NULL,NULL,'Leave Request Approved','Your leave request has been approved.',20,3,11,0,'2026-11-18 08:26:33.637100',NULL,NULL,1,NULL,NULL,NULL),(79,NULL,NULL,1,'New Course Created','Course \'typescript\' has been created.',23,10,3,0,'2026-11-18 08:49:55.253340',NULL,NULL,NULL,NULL,NULL,NULL),(80,NULL,NULL,1,'Course Updated','Course \'typescript\' has been updated.',24,10,3,0,'2026-11-18 08:55:47.720758',NULL,NULL,NULL,NULL,NULL,NULL),(81,NULL,NULL,1,'Course Updated','Course \'Cybersecurity\' has been updated.',24,5,3,0,'2026-11-18 09:13:27.236966',NULL,NULL,NULL,NULL,NULL,NULL),(82,NULL,NULL,1,'New Mentor Created','kadiveti narenhshd has been added as a mentor.',12,10,6,0,'2026-11-18 14:57:26.572680',NULL,NULL,NULL,NULL,NULL,NULL),(83,NULL,NULL,1,'Employee Deactivated','Luna Grace has been deactivated.',16,6,9,0,'2026-11-18 15:14:07.708930',NULL,NULL,NULL,NULL,NULL,NULL),(84,NULL,NULL,1,'Payment proof submitted','narayana venkat submitted UPI payment proof for Devops (KEN-261124-NVUEZX). Verify it against your bank statement.',31,7,13,0,'2026-11-24 09:00:35.770022',NULL,NULL,NULL,NULL,NULL,NULL),(85,NULL,NULL,1,'New Batch Created','Batch \'Devops 1\' has been created.',25,7,4,0,'2026-11-24 09:02:16.024705',NULL,NULL,NULL,NULL,NULL,NULL),(86,NULL,NULL,1,'Payment proof submitted','Nani Narendra submitted UPI payment proof for Devops (KEN-261124-8SDEY9). Verify it against your bank statement.',31,8,13,0,'2026-11-24 09:21:03.362537',NULL,NULL,NULL,NULL,NULL,NULL),(87,NULL,NULL,1,'New Course Created','Course \'RPA\' has been created.',23,11,3,0,'2026-11-24 09:32:39.870866',NULL,NULL,NULL,NULL,NULL,NULL),(88,NULL,NULL,1,'New Batch Created','Batch \'RPA 2\' has been created.',25,8,4,0,'2026-11-24 09:33:31.575109',NULL,NULL,NULL,NULL,NULL,NULL),(89,NULL,NULL,1,'New Mentor Created','venkat kadiveti has been added as a mentor.',12,11,6,0,'2026-11-24 09:36:08.296461',NULL,NULL,NULL,NULL,NULL,NULL),(90,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 11 have been updated.',38,11,9,0,'2026-11-24 09:38:43.928214',NULL,NULL,NULL,NULL,NULL,NULL),(91,NULL,NULL,1,'Batch Updated','Batch \'RPA 2\' has been updated.',26,8,4,0,'2026-11-24 09:40:03.985915',NULL,NULL,NULL,NULL,NULL,NULL),(92,NULL,NULL,1,'Mentor Assigned to Batch','A mentor has been assigned to batch \'RPA 2\'.',13,8,4,0,'2026-11-24 09:40:04.002986',NULL,NULL,NULL,NULL,NULL,NULL),(93,NULL,9,NULL,'Live Class Scheduled','You successfully scheduled rpa test for 24 Nov 2026 at 03:15 PM.',1,1,1,0,'2026-11-24 09:46:06.357145',NULL,9,NULL,NULL,NULL,NULL),(94,NULL,9,NULL,'Class Started','You started rpa test.',5,1,1,0,'2026-11-24 09:46:34.386112',NULL,9,NULL,NULL,NULL,NULL),(95,NULL,NULL,1,'Payment proof submitted','maniteja pulli submitted UPI payment proof for RPA (KEN-261124-ZS7C7R). Verify it against your bank statement.',31,9,13,0,'2026-11-24 09:56:18.873985',NULL,NULL,NULL,NULL,NULL,NULL),(96,NULL,NULL,1,'New Batch Created','Batch \'RPA 3\' has been created.',25,9,4,0,'2026-11-24 10:00:22.380069',NULL,NULL,NULL,NULL,NULL,NULL),(97,NULL,NULL,1,'New Batch Created','Batch \'RPA 1\' has been created.',25,10,4,0,'2026-11-24 10:11:37.231447',NULL,NULL,NULL,NULL,NULL,NULL),(98,NULL,NULL,1,'UPI payment detected','YOUPI detected a UPI payment from Youpi Test for Cybersecurity (KEN-261124-2P7HYG, UTR 495534839380). Verify it against your bank statement.',31,10,13,0,'2026-11-24 15:40:51.569201',NULL,NULL,NULL,NULL,NULL,NULL),(99,NULL,NULL,NULL,'New institute waiting for approval: Test Institute A','Test Institute A (Testville) registered and is waiting for approval.',61,3,30,0,'2026-11-26 12:04:45.455974',NULL,NULL,NULL,'org:3:applied:sa:1','/super-admin/approvals',1),(100,NULL,NULL,NULL,'New institute waiting for approval: Test Institute A','Test Institute A (Testville) registered and is waiting for approval.',61,3,30,0,'2026-11-26 12:04:45.759022',NULL,NULL,NULL,'org:3:applied:sa:2','/super-admin/approvals',2),(101,NULL,NULL,NULL,'New institute waiting for approval: Test Institute A','Test Institute A (Testville) registered and is waiting for approval.',61,3,30,0,'2026-11-26 12:04:45.784967',NULL,NULL,NULL,'org:3:applied:sa:3','/super-admin/approvals',3),(102,NULL,NULL,NULL,'Institute approved: Test Institute A','Test Institute A (ORG-0003) was approved.',62,3,30,0,'2026-11-26 12:05:58.012757',NULL,NULL,NULL,'org:3:approved:202611261205:sa:1','/super-admin/organizations/3',1),(103,NULL,NULL,NULL,'Institute approved: Test Institute A','Test Institute A (ORG-0003) was approved.',62,3,30,0,'2026-11-26 12:05:58.026347',NULL,NULL,NULL,'org:3:approved:202611261205:sa:2','/super-admin/organizations/3',2),(104,NULL,NULL,NULL,'Institute approved: Test Institute A','Test Institute A (ORG-0003) was approved.',62,3,30,0,'2026-11-26 12:05:58.036362',NULL,NULL,NULL,'org:3:approved:202611261205:sa:3','/super-admin/organizations/3',3),(105,NULL,NULL,NULL,'Institute approved: Test Institute A','Test Institute A (ORG-0003) was approved.',62,3,30,0,'2026-11-26 12:05:58.052410',NULL,NULL,NULL,'org:3:approved:202611261205:sa:5','/super-admin/organizations/3',5),(106,NULL,NULL,NULL,'Institute approved: Test Institute A','Test Institute A (ORG-0003) was approved.',62,3,30,0,'2026-11-26 12:05:58.063726',NULL,NULL,NULL,'org:3:approved:202611261205:sa:6','/super-admin/organizations/3',6),(107,NULL,NULL,4,'Free trial started','Professional is active until 10 Dec 2026.',29,1,13,0,'2026-11-26 12:07:06.150310',NULL,NULL,NULL,NULL,NULL,NULL),(108,NULL,NULL,NULL,'Payment to verify: Test Institute A','SO-20261126-290508AA · Basic · ₹1,999.00',64,1,32,0,'2026-11-26 12:10:03.468047',NULL,NULL,NULL,'payment:1:submitted:sa:1','/super-admin/payments',1),(109,NULL,NULL,NULL,'Payment to verify: Test Institute A','SO-20261126-290508AA · Basic · ₹1,999.00',64,1,32,0,'2026-11-26 12:10:03.486634',NULL,NULL,NULL,'payment:1:submitted:sa:2','/super-admin/payments',2),(110,NULL,NULL,NULL,'Payment to verify: Test Institute A','SO-20261126-290508AA · Basic · ₹1,999.00',64,1,32,0,'2026-11-26 12:10:03.506934',NULL,NULL,NULL,'payment:1:submitted:sa:4','/super-admin/payments',4),(111,NULL,NULL,3,'Subscription active','Basic is active until 26 Dec 2026.',29,2,13,0,'2026-11-26 12:10:23.920671',NULL,NULL,NULL,NULL,NULL,NULL),(112,NULL,NULL,NULL,'New High ticket from Test Institute A','SUP-2026-000001: TEST A: invoice not visible <b>bold?</b>',71,1,33,0,'2026-11-26 12:13:50.460038',NULL,NULL,NULL,'ticket:1:created:sa:1','/super-admin/support/1',1),(113,NULL,NULL,NULL,'New High ticket from Test Institute A','SUP-2026-000001: TEST A: invoice not visible <b>bold?</b>',71,1,33,0,'2026-11-26 12:13:50.477801',NULL,NULL,NULL,'ticket:1:created:sa:2','/super-admin/support/1',2),(114,NULL,NULL,NULL,'New High ticket from Test Institute A','SUP-2026-000001: TEST A: invoice not visible <b>bold?</b>',71,1,33,0,'2026-11-26 12:13:50.492822',NULL,NULL,NULL,'ticket:1:created:sa:3','/super-admin/support/1',3),(115,NULL,NULL,NULL,'New High ticket from Test Institute A','SUP-2026-000001: TEST A: invoice not visible <b>bold?</b>',71,1,33,0,'2026-11-26 12:13:50.508226',NULL,NULL,NULL,'ticket:1:created:sa:5','/super-admin/support/1',5),(116,NULL,NULL,3,'New reply on SUP-2026-000001','Hi, we are checking your invoice. <script>x</script>',73,1,33,0,'2026-11-26 12:14:23.485946',NULL,NULL,NULL,'ticket:1:msg:2:org:3','/organization/support/1',NULL),(117,NULL,NULL,3,'TEST: Basic plan notice <i>x</i>','Local test announcement for Basic-plan institutes only.\n<script>alert(1)</script>',75,1,34,0,'2026-11-26 12:14:43.952212',NULL,NULL,NULL,'announcement:1:org:3','/organization/dashboard',NULL),(118,NULL,NULL,4,'Your Kini EduHub free trial ends in 14 days','The free trial of  Test Institute B  (Professional) ends on  10 Dec 2026 .  Renew from  My Subscription  to keep full access. Renewing early keeps every remaining day.',31,1,13,0,'2026-11-26 12:19:33.826861',NULL,NULL,NULL,NULL,NULL,NULL),(119,NULL,NULL,3,'Your Kini EduHub subscription ends in 30 days','The subscription of  Test Institute A  (Basic) ends on  26 Dec 2026 .  Renew from  My Subscription  to keep full access. Renewing early keeps every remaining day.',31,2,13,0,'2026-11-26 12:19:35.972609',NULL,NULL,NULL,NULL,NULL,NULL),(120,NULL,NULL,3,'SUP-2026-000001 resolved','Invoice now visible after verification.',74,1,33,1,'2026-11-26 12:27:56.332643','2026-11-26 14:00:46.678846',NULL,NULL,'ticket:1:resolved:0:org:3','/organization/support/1',NULL),(121,NULL,NULL,NULL,'SUP-2026-000001 reopened','Test Institute A reopened the ticket: Still missing the PDF.',73,1,33,0,'2026-11-26 12:27:56.572782',NULL,NULL,NULL,'ticket:1:reopen:1:sa:1','/super-admin/support/1',1),(122,NULL,NULL,NULL,'SUP-2026-000001 reopened','Test Institute A reopened the ticket: Still missing the PDF.',73,1,33,0,'2026-11-26 12:27:56.581771',NULL,NULL,NULL,'ticket:1:reopen:1:sa:2','/super-admin/support/1',2),(123,NULL,NULL,NULL,'SUP-2026-000001 reopened','Test Institute A reopened the ticket: Still missing the PDF.',73,1,33,0,'2026-11-26 12:27:56.588682',NULL,NULL,NULL,'ticket:1:reopen:1:sa:3','/super-admin/support/1',3),(124,NULL,NULL,NULL,'SUP-2026-000001 reopened','Test Institute A reopened the ticket: Still missing the PDF.',73,1,33,0,'2026-11-26 12:27:56.598664',NULL,NULL,NULL,'ticket:1:reopen:1:sa:5','/super-admin/support/1',5),(125,NULL,NULL,3,'New reply on SUP-2026-000001','hii',73,1,33,0,'2026-11-26 14:05:33.303380',NULL,NULL,NULL,'ticket:1:msg:7:org:3','/organization/support/1',NULL),(126,NULL,NULL,NULL,'Payment to verify: Test Institute A','SO-20261126-4F859459 · Basic · ₹1,999.00 · detected by YOUPI',64,2,32,0,'2026-11-26 15:16:16.403914',NULL,NULL,NULL,'payment:2:submitted:sa:1','/super-admin/payments',1),(127,NULL,NULL,NULL,'Payment to verify: Test Institute A','SO-20261126-4F859459 · Basic · ₹1,999.00 · detected by YOUPI',64,2,32,0,'2026-11-26 15:16:17.105919',NULL,NULL,NULL,'payment:2:submitted:sa:2','/super-admin/payments',2),(128,NULL,NULL,NULL,'Payment to verify: Test Institute A','SO-20261126-4F859459 · Basic · ₹1,999.00 · detected by YOUPI',64,2,32,0,'2026-11-26 15:16:17.134961',NULL,NULL,NULL,'payment:2:submitted:sa:4','/super-admin/payments',4),(129,NULL,NULL,3,'Subscription active','Basic is active until 26 Jan 2027.',29,3,13,0,'2026-11-26 15:17:17.293240',NULL,NULL,NULL,NULL,NULL,NULL),(130,NULL,NULL,NULL,'Subscription renewed: Test Institute A','Basic renewed (₹1,999.00).',69,2,32,0,'2026-11-26 15:17:17.356701',NULL,NULL,NULL,'payment:2:renewed:sa:1','/super-admin/subscriptions',1),(131,NULL,NULL,NULL,'Subscription renewed: Test Institute A','Basic renewed (₹1,999.00).',69,2,32,0,'2026-11-26 15:17:17.366949',NULL,NULL,NULL,'payment:2:renewed:sa:2','/super-admin/subscriptions',2),(132,NULL,NULL,NULL,'Subscription renewed: Test Institute A','Basic renewed (₹1,999.00).',69,2,32,0,'2026-11-26 15:17:17.379767',NULL,NULL,NULL,'payment:2:renewed:sa:3','/super-admin/subscriptions',3),(133,NULL,NULL,NULL,'Subscription renewed: Test Institute A','Basic renewed (₹1,999.00).',69,2,32,0,'2026-11-26 15:17:17.388098',NULL,NULL,NULL,'payment:2:renewed:sa:4','/super-admin/subscriptions',4),(134,NULL,NULL,NULL,'Subscription renewed: Test Institute A','Basic renewed (₹1,999.00).',69,2,32,0,'2026-11-26 15:17:17.398258',NULL,NULL,NULL,'payment:2:renewed:sa:5','/super-admin/subscriptions',5),(135,NULL,NULL,NULL,'Subscription renewed: Test Institute A','Basic renewed (₹1,999.00).',69,2,32,0,'2026-11-26 15:17:17.406233',NULL,NULL,NULL,'payment:2:renewed:sa:6','/super-admin/subscriptions',6),(136,NULL,NULL,3,'New Course Created','Course \'Stage6 Course A\' has been created.',23,12,3,0,'2026-11-26 15:58:06.627348',NULL,NULL,NULL,NULL,NULL,NULL),(137,NULL,NULL,4,'New Course Created','Course \'Stage6 Course B\' has been created.',23,13,3,0,'2026-11-26 15:58:07.436043',NULL,NULL,NULL,NULL,NULL,NULL),(138,NULL,NULL,3,'UPI payment detected','YOUPI detected a UPI payment from Stagesix StudentA for Stage6 Course A (KEN-261126-NUVYLD, UTR 412300000011). Verify it against your bank statement.',31,13,13,0,'2026-11-26 16:03:07.246968',NULL,NULL,NULL,NULL,NULL,NULL),(139,NULL,NULL,4,'UPI payment detected','YOUPI detected a UPI payment from Stagesix StudentB for Stage6 Course B (KEN-261126-HXEM4V, UTR 512300000012). Verify it against your bank statement.',31,14,13,0,'2026-11-26 16:05:25.159478',NULL,NULL,NULL,NULL,NULL,NULL),(140,NULL,NULL,NULL,'New institute waiting for approval: 1000coder','1000coder (srikalhasti) registered and is waiting for approval.',61,5,30,0,'2026-11-27 08:10:12.538278',NULL,NULL,NULL,'org:5:applied:sa:1','/super-admin/approvals',1),(141,NULL,NULL,NULL,'New institute waiting for approval: 1000coder','1000coder (srikalhasti) registered and is waiting for approval.',61,5,30,0,'2026-11-27 08:10:12.738330',NULL,NULL,NULL,'org:5:applied:sa:2','/super-admin/approvals',2),(142,NULL,NULL,NULL,'New institute waiting for approval: 1000coder','1000coder (srikalhasti) registered and is waiting for approval.',61,5,30,0,'2026-11-27 08:10:12.790993',NULL,NULL,NULL,'org:5:applied:sa:3','/super-admin/approvals',3),(143,NULL,NULL,NULL,'New institute waiting for approval: 1000coder','1000coder (srikalhasti) registered and is waiting for approval.',61,6,30,0,'2026-11-27 09:45:26.205101',NULL,NULL,NULL,'org:6:applied:sa:1','/super-admin/approvals',1),(144,NULL,NULL,NULL,'New institute waiting for approval: 1000coder','1000coder (srikalhasti) registered and is waiting for approval.',61,6,30,0,'2026-11-27 09:45:26.222344',NULL,NULL,NULL,'org:6:applied:sa:2','/super-admin/approvals',2),(145,NULL,NULL,NULL,'New institute waiting for approval: 1000coder','1000coder (srikalhasti) registered and is waiting for approval.',61,6,30,0,'2026-11-27 09:45:26.240106',NULL,NULL,NULL,'org:6:applied:sa:3','/super-admin/approvals',3),(146,NULL,NULL,6,'Free trial started','Basic is active until 11 Dec 2026.',29,5,13,0,'2026-11-27 10:04:19.955815',NULL,NULL,NULL,NULL,NULL,NULL),(147,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0006) was approved.',62,6,30,0,'2026-11-27 10:04:20.335433',NULL,NULL,NULL,'org:6:approved:202611271004:sa:1','/super-admin/organizations/6',1),(148,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0006) was approved.',62,6,30,0,'2026-11-27 10:04:20.394031',NULL,NULL,NULL,'org:6:approved:202611271004:sa:2','/super-admin/organizations/6',2),(149,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0006) was approved.',62,6,30,0,'2026-11-27 10:04:20.462982',NULL,NULL,NULL,'org:6:approved:202611271004:sa:3','/super-admin/organizations/6',3),(150,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0006) was approved.',62,6,30,0,'2026-11-27 10:04:20.528011',NULL,NULL,NULL,'org:6:approved:202611271004:sa:5','/super-admin/organizations/6',5),(151,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0006) was approved.',62,6,30,0,'2026-11-27 10:04:20.572985',NULL,NULL,NULL,'org:6:approved:202611271004:sa:6','/super-admin/organizations/6',6),(152,NULL,NULL,NULL,'New institute waiting for approval: itschool','itschool (city not given) registered and is waiting for approval.',61,7,30,0,'2026-11-27 10:08:36.493781',NULL,NULL,NULL,'org:7:applied:sa:1','/super-admin/approvals',1),(153,NULL,NULL,NULL,'New institute waiting for approval: itschool','itschool (city not given) registered and is waiting for approval.',61,7,30,0,'2026-11-27 10:08:36.510795',NULL,NULL,NULL,'org:7:applied:sa:2','/super-admin/approvals',2),(154,NULL,NULL,NULL,'New institute waiting for approval: itschool','itschool (city not given) registered and is waiting for approval.',61,7,30,0,'2026-11-27 10:08:36.527757',NULL,NULL,NULL,'org:7:applied:sa:3','/super-admin/approvals',3),(155,NULL,NULL,NULL,'New institute waiting for approval: 1000coderwrrr','1000coderwrrr (city not given) registered and is waiting for approval.',61,8,30,0,'2026-11-27 10:18:59.868045',NULL,NULL,NULL,'org:8:applied:sa:1','/super-admin/approvals',1),(156,NULL,NULL,NULL,'New institute waiting for approval: 1000coderwrrr','1000coderwrrr (city not given) registered and is waiting for approval.',61,8,30,0,'2026-11-27 10:18:59.888599',NULL,NULL,NULL,'org:8:applied:sa:2','/super-admin/approvals',2),(157,NULL,NULL,NULL,'New institute waiting for approval: 1000coderwrrr','1000coderwrrr (city not given) registered and is waiting for approval.',61,8,30,0,'2026-11-27 10:18:59.909760',NULL,NULL,NULL,'org:8:applied:sa:3','/super-admin/approvals',3),(158,NULL,NULL,NULL,'New institute waiting for approval: itschool','itschool (city not given) registered and is waiting for approval.',61,9,30,0,'2026-11-27 10:23:34.851610',NULL,NULL,NULL,'org:9:applied:sa:1','/super-admin/approvals',1),(159,NULL,NULL,NULL,'New institute waiting for approval: itschool','itschool (city not given) registered and is waiting for approval.',61,9,30,0,'2026-11-27 10:23:34.879411',NULL,NULL,NULL,'org:9:applied:sa:2','/super-admin/approvals',2),(160,NULL,NULL,NULL,'New institute waiting for approval: itschool','itschool (city not given) registered and is waiting for approval.',61,9,30,0,'2026-11-27 10:23:34.912676',NULL,NULL,NULL,'org:9:applied:sa:3','/super-admin/approvals',3),(161,NULL,NULL,6,'Your Kini EduHub free trial ends in 14 days','The free trial of  1000coder  (Basic) ends on  11 Dec 2026 .  Renew from  My Subscription  to keep full access. Renewing early keeps every remaining day.',31,4,13,0,'2026-11-27 10:25:56.939010',NULL,NULL,NULL,NULL,NULL,NULL),(162,NULL,NULL,NULL,'New institute waiting for approval: 1000coder12','1000coder12 (city not given) registered and is waiting for approval.',61,10,30,0,'2026-11-27 10:37:04.944399',NULL,NULL,NULL,'org:10:applied:sa:1','/super-admin/approvals',1),(163,NULL,NULL,NULL,'New institute waiting for approval: 1000coder12','1000coder12 (city not given) registered and is waiting for approval.',61,10,30,0,'2026-11-27 10:37:05.043341',NULL,NULL,NULL,'org:10:applied:sa:2','/super-admin/approvals',2),(164,NULL,NULL,NULL,'New institute waiting for approval: 1000coder12','1000coder12 (city not given) registered and is waiting for approval.',61,10,30,0,'2026-11-27 10:37:05.087739',NULL,NULL,NULL,'org:10:applied:sa:3','/super-admin/approvals',3),(165,NULL,NULL,NULL,'New institute waiting for approval: Website Template Test Institute','Website Template Test Institute (Mysuru) registered and is waiting for approval.',61,11,30,0,'2026-11-27 10:42:42.088933',NULL,NULL,NULL,'org:11:applied:sa:1','/super-admin/approvals',1),(166,NULL,NULL,NULL,'New institute waiting for approval: Website Template Test Institute','Website Template Test Institute (Mysuru) registered and is waiting for approval.',61,11,30,0,'2026-11-27 10:42:42.115679',NULL,NULL,NULL,'org:11:applied:sa:2','/super-admin/approvals',2),(167,NULL,NULL,NULL,'New institute waiting for approval: Website Template Test Institute','Website Template Test Institute (Mysuru) registered and is waiting for approval.',61,11,30,0,'2026-11-27 10:42:42.138853',NULL,NULL,NULL,'org:11:applied:sa:3','/super-admin/approvals',3),(168,NULL,NULL,NULL,'New institute waiting for approval: pirnavcoders','pirnavcoders (city not given) registered and is waiting for approval.',61,12,30,0,'2026-11-28 05:43:15.247624',NULL,NULL,NULL,'org:12:applied:sa:1','/super-admin/approvals',1),(169,NULL,NULL,NULL,'New institute waiting for approval: pirnavcoders','pirnavcoders (city not given) registered and is waiting for approval.',61,12,30,0,'2026-11-28 05:43:15.467312',NULL,NULL,NULL,'org:12:applied:sa:2','/super-admin/approvals',2),(170,NULL,NULL,NULL,'New institute waiting for approval: pirnavcoders','pirnavcoders (city not given) registered and is waiting for approval.',61,12,30,0,'2026-11-28 05:43:15.506855',NULL,NULL,NULL,'org:12:applied:sa:3','/super-admin/approvals',3),(171,NULL,NULL,NULL,'Payment to verify: pirnavcoders','SO-20261128-7962F71A · Basic · ₹1,999.00',64,3,32,0,'2026-11-28 06:08:21.227157',NULL,NULL,NULL,'payment:3:submitted:sa:1','/super-admin/payments',1),(172,NULL,NULL,NULL,'Payment to verify: pirnavcoders','SO-20261128-7962F71A · Basic · ₹1,999.00',64,3,32,0,'2026-11-28 06:08:21.247991',NULL,NULL,NULL,'payment:3:submitted:sa:2','/super-admin/payments',2),(173,NULL,NULL,NULL,'Payment to verify: pirnavcoders','SO-20261128-7962F71A · Basic · ₹1,999.00',64,3,32,0,'2026-11-28 06:08:21.275452',NULL,NULL,NULL,'payment:3:submitted:sa:4','/super-admin/payments',4),(174,NULL,NULL,NULL,'Institute approved: pirnavcoders','pirnavcoders (ORG-0012) was approved.',62,12,30,0,'2026-11-28 06:09:06.494359',NULL,NULL,NULL,'org:12:approved:202611280609:sa:1','/super-admin/organizations/12',1),(175,NULL,NULL,NULL,'Institute approved: pirnavcoders','pirnavcoders (ORG-0012) was approved.',62,12,30,0,'2026-11-28 06:09:06.542806',NULL,NULL,NULL,'org:12:approved:202611280609:sa:2','/super-admin/organizations/12',2),(176,NULL,NULL,NULL,'Institute approved: pirnavcoders','pirnavcoders (ORG-0012) was approved.',62,12,30,0,'2026-11-28 06:09:06.586163',NULL,NULL,NULL,'org:12:approved:202611280609:sa:3','/super-admin/organizations/12',3),(177,NULL,NULL,NULL,'Institute approved: pirnavcoders','pirnavcoders (ORG-0012) was approved.',62,12,30,0,'2026-11-28 06:09:06.661241',NULL,NULL,NULL,'org:12:approved:202611280609:sa:5','/super-admin/organizations/12',5),(178,NULL,NULL,NULL,'Institute approved: pirnavcoders','pirnavcoders (ORG-0012) was approved.',62,12,30,0,'2026-11-28 06:09:06.705257',NULL,NULL,NULL,'org:12:approved:202611280609:sa:6','/super-admin/organizations/12',6),(179,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0005) was approved.',62,5,30,0,'2026-11-28 06:14:31.840519',NULL,NULL,NULL,'org:5:approved:202611280614:sa:1','/super-admin/organizations/5',1),(180,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0005) was approved.',62,5,30,0,'2026-11-28 06:14:31.887824',NULL,NULL,NULL,'org:5:approved:202611280614:sa:2','/super-admin/organizations/5',2),(181,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0005) was approved.',62,5,30,0,'2026-11-28 06:14:31.936384',NULL,NULL,NULL,'org:5:approved:202611280614:sa:3','/super-admin/organizations/5',3),(182,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0005) was approved.',62,5,30,0,'2026-11-28 06:14:32.000330',NULL,NULL,NULL,'org:5:approved:202611280614:sa:5','/super-admin/organizations/5',5),(183,NULL,NULL,NULL,'Institute approved: 1000coder','1000coder (ORG-0005) was approved.',62,5,30,0,'2026-11-28 06:14:32.038693',NULL,NULL,NULL,'org:5:approved:202611280614:sa:6','/super-admin/organizations/5',6),(184,NULL,NULL,NULL,'New institute waiting for approval: 1000coders','1000coders (city not given) registered and is waiting for approval.',61,13,30,0,'2026-11-28 17:25:18.409295',NULL,NULL,NULL,'org:13:applied:sa:1','/super-admin/approvals',1),(185,NULL,NULL,NULL,'New institute waiting for approval: 1000coders','1000coders (city not given) registered and is waiting for approval.',61,13,30,0,'2026-11-28 17:25:18.551163',NULL,NULL,NULL,'org:13:applied:sa:2','/super-admin/approvals',2),(186,NULL,NULL,NULL,'New institute waiting for approval: 1000coders','1000coders (city not given) registered and is waiting for approval.',61,13,30,0,'2026-11-28 17:25:18.570670',NULL,NULL,NULL,'org:13:applied:sa:3','/super-admin/approvals',3),(187,NULL,NULL,NULL,'New institute waiting for approval: nanicoders','nanicoders (city not given) registered and is waiting for approval.',61,14,30,0,'2026-11-28 17:44:29.282112',NULL,NULL,NULL,'org:14:applied:sa:1','/super-admin/approvals',1),(188,NULL,NULL,NULL,'New institute waiting for approval: nanicoders','nanicoders (city not given) registered and is waiting for approval.',61,14,30,0,'2026-11-28 17:44:29.302085',NULL,NULL,NULL,'org:14:applied:sa:2','/super-admin/approvals',2),(189,NULL,NULL,NULL,'New institute waiting for approval: nanicoders','nanicoders (city not given) registered and is waiting for approval.',61,14,30,0,'2026-11-28 17:44:29.315715',NULL,NULL,NULL,'org:14:applied:sa:3','/super-admin/approvals',3),(190,NULL,NULL,14,'Free trial started','Professional is active until 12 Dec 2026.',29,14,13,0,'2026-11-28 17:44:56.097894',NULL,NULL,NULL,NULL,NULL,NULL),(191,NULL,NULL,NULL,'Institute approved: nanicoders','nanicoders (ORG-0014) was approved.',62,14,30,0,'2026-11-28 17:44:56.400451',NULL,NULL,NULL,'org:14:approved:202611281744:sa:1','/super-admin/organizations/14',1),(192,NULL,NULL,NULL,'Institute approved: nanicoders','nanicoders (ORG-0014) was approved.',62,14,30,0,'2026-11-28 17:44:56.470275',NULL,NULL,NULL,'org:14:approved:202611281744:sa:2','/super-admin/organizations/14',2),(193,NULL,NULL,NULL,'Institute approved: nanicoders','nanicoders (ORG-0014) was approved.',62,14,30,0,'2026-11-28 17:44:56.529455',NULL,NULL,NULL,'org:14:approved:202611281744:sa:3','/super-admin/organizations/14',3),(194,NULL,NULL,NULL,'Institute approved: nanicoders','nanicoders (ORG-0014) was approved.',62,14,30,0,'2026-11-28 17:44:56.621497',NULL,NULL,NULL,'org:14:approved:202611281744:sa:5','/super-admin/organizations/14',5),(195,NULL,NULL,NULL,'Institute approved: nanicoders','nanicoders (ORG-0014) was approved.',62,14,30,0,'2026-11-28 17:44:56.673717',NULL,NULL,NULL,'org:14:approved:202611281744:sa:6','/super-admin/organizations/14',6),(196,NULL,NULL,14,'Your Kini EduHub free trial ends in 14 days','The free trial of  nanicoders  (Professional) ends on  12 Dec 2026 .  Renew from  My Subscription  to keep full access. Renewing early keeps every remaining day.',31,13,13,0,'2026-11-28 18:04:15.539566',NULL,NULL,NULL,NULL,NULL,NULL),(197,NULL,NULL,NULL,'New Low ticket from KINI','SUP-2026-000002: test 21',71,2,33,0,'2026-11-29 06:12:00.250777',NULL,NULL,NULL,'ticket:2:created:sa:1','/super-admin/support/2',1),(198,NULL,NULL,NULL,'New Low ticket from KINI','SUP-2026-000002: test 21',71,2,33,0,'2026-11-29 06:12:00.838299',NULL,NULL,NULL,'ticket:2:created:sa:2','/super-admin/support/2',2),(199,NULL,NULL,NULL,'New Low ticket from KINI','SUP-2026-000002: test 21',71,2,33,0,'2026-11-29 06:12:00.870875',NULL,NULL,NULL,'ticket:2:created:sa:3','/super-admin/support/2',3),(200,NULL,NULL,NULL,'New Low ticket from KINI','SUP-2026-000002: test 21',71,2,33,0,'2026-11-29 06:12:00.915755',NULL,NULL,NULL,'ticket:2:created:sa:5','/super-admin/support/2',5),(201,NULL,NULL,NULL,'New Low ticket from KINI','SUP-2026-000002: test 21',71,2,33,0,'2026-11-29 06:12:00.954059',NULL,NULL,NULL,'ticket:2:created:sa:7','/super-admin/support/2',7),(202,NULL,NULL,NULL,'New Low ticket from KINI','SUP-2026-000002: test 21',71,2,33,0,'2026-11-29 06:12:00.987756',NULL,NULL,NULL,'ticket:2:created:sa:8','/super-admin/support/2',8),(203,NULL,NULL,1,'New reply on SUP-2026-000002','hii',73,2,33,0,'2026-11-29 06:12:25.629234',NULL,NULL,NULL,'ticket:2:msg:8:org:1','/organization/support/2',NULL),(204,NULL,NULL,NULL,'SUP-2026-000001 is overdue (resolution)','High · TEST A: invoice not visible <b>bold?</b>',72,1,33,0,'2026-11-30 10:10:39.921843',NULL,NULL,NULL,'ticket:1:overdue:resolution:202611300927:sa:3','/super-admin/support/1',3),(205,NULL,NULL,NULL,'SUP-2026-000001 is overdue (resolution)','High · TEST A: invoice not visible <b>bold?</b>',72,1,33,0,'2026-11-30 10:10:40.292606',NULL,NULL,NULL,'ticket:1:overdue:resolution:202611300927:sa:5','/super-admin/support/1',5),(206,NULL,NULL,3,'New Assessment Created','Assessment \'7J Test Exam (A)\' has been created for batch \'7I Test Batch (completed)\'.',28,3,2,0,'2026-11-30 11:27:03.039442',NULL,NULL,NULL,NULL,NULL,NULL),(207,NULL,NULL,4,'New Assessment Created','Assessment \'7J Test Exam (B)\' has been created for batch \'7I Test Batch (completed)\'.',28,4,2,0,'2026-11-30 11:27:04.435315',NULL,NULL,NULL,NULL,NULL,NULL),(208,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:01.684502',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:1','/super-admin/subscriptions',1),(209,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.006968',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:2','/super-admin/subscriptions',2),(210,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.023939',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:3','/super-admin/subscriptions',3),(211,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.038467',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:4','/super-admin/subscriptions',4),(212,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.052917',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:5','/super-admin/subscriptions',5),(213,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.066909',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:6','/super-admin/subscriptions',6),(214,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.079610',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:7','/super-admin/subscriptions',7),(215,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.098094',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:8','/super-admin/subscriptions',8),(216,NULL,NULL,NULL,'Subscription expiring: Test Institute B','Professional ends 2026-12-10.',67,1,31,0,'2026-12-04 04:12:02.114099',NULL,NULL,NULL,'sub:1:expiring:20261210:sa:9','/super-admin/subscriptions',9),(217,NULL,NULL,4,'Your Kini EduHub free trial ends in 7 days','The free trial of  Test Institute B  (Professional) ends on  10 Dec 2026 .  Renew from  My Subscription  to keep full access. Renewing early keeps every remaining day.',31,1,13,0,'2026-12-04 04:12:07.608322',NULL,NULL,NULL,NULL,NULL,NULL),(218,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.045970',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:1','/super-admin/subscriptions',1),(219,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.184896',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:2','/super-admin/subscriptions',2),(220,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.196436',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:3','/super-admin/subscriptions',3),(221,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.204456',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:4','/super-admin/subscriptions',4),(222,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.213278',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:5','/super-admin/subscriptions',5),(223,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.221621',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:6','/super-admin/subscriptions',6),(224,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.230581',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:7','/super-admin/subscriptions',7),(225,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.239907',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:8','/super-admin/subscriptions',8),(226,NULL,NULL,NULL,'Subscription expiring: 1000coder','Basic ends 2026-12-11.',67,4,31,0,'2026-12-05 03:21:19.248454',NULL,NULL,NULL,'sub:4:expiring:20261211:sa:9','/super-admin/subscriptions',9),(227,NULL,NULL,6,'Your Kini EduHub free trial ends in 7 days','The free trial of  1000coder  (Basic) ends on  11 Dec 2026 .  Renew from  My Subscription  to keep full access. Renewing early keeps every remaining day.',31,4,13,0,'2026-12-05 03:21:24.064690',NULL,NULL,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `Amount` decimal(18,2) NOT NULL,
  `Currency` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CouponCode` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Discount` decimal(18,2) NOT NULL,
  `FinalAmount` decimal(18,2) NOT NULL,
  `CreatedOn` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizationfeatureoverrides`
--

DROP TABLE IF EXISTS `organizationfeatureoverrides`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizationfeatureoverrides` (
  `OverrideId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `FeatureId` int NOT NULL,
  `Mode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpiresAt` datetime(6) DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`OverrideId`),
  UNIQUE KEY `IX_OrganizationFeatureOverrides_OrganizationId_FeatureId` (`OrganizationId`,`FeatureId`),
  KEY `IX_OrganizationFeatureOverrides_FeatureId` (`FeatureId`),
  CONSTRAINT `FK_OrganizationFeatureOverrides_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_OrganizationFeatureOverrides_PlatformFeatures_FeatureId` FOREIGN KEY (`FeatureId`) REFERENCES `platformfeatures` (`FeatureId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizationfeatureoverrides`
--

LOCK TABLES `organizationfeatureoverrides` WRITE;
/*!40000 ALTER TABLE `organizationfeatureoverrides` DISABLE KEYS */;
/*!40000 ALTER TABLE `organizationfeatureoverrides` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizationpaymentsettings`
--

DROP TABLE IF EXISTS `organizationpaymentsettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizationpaymentsettings` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `UpiId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PayeeName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `QrCodePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationPaymentSettings_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_OrganizationPaymentSettings_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizationpaymentsettings`
--

LOCK TABLES `organizationpaymentsettings` WRITE;
/*!40000 ALTER TABLE `organizationpaymentsettings` DISABLE KEYS */;
INSERT INTO `organizationpaymentsettings` VALUES (1,1,'6300044926@ptsbi','kini','UpiQrCodes/1/da58b8d671bc44eb801afa998aa0d828.jpg',1,'2026-11-18 03:58:10.380112','2026-11-18 09:49:01.587432'),(2,3,'inst-a-test@testupi','Test Institute A',NULL,1,'2026-11-26 15:58:06.937304',NULL),(3,4,'inst-b-test@testupi','Test Institute B',NULL,1,'2026-11-26 15:58:07.470515','2026-11-26 16:05:18.828816');
/*!40000 ALTER TABLE `organizationpaymentsettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizations`
--

DROP TABLE IF EXISTS `organizations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizations` (
  `OrganizationId` int NOT NULL AUTO_INCREMENT,
  `OrganizationName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Phone` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Industry` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Country` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Website` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `GoogleSubjectId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `LogoUrl` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ActivationTokenExpiresAt` datetime(6) DEFAULT NULL,
  `ActivationTokenHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Address` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ApprovedAt` datetime(6) DEFAULT NULL,
  `City` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `GstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OwnerName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `State` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Active',
  `StatusChangedAt` datetime(6) DEFAULT NULL,
  `StatusReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AlternatePhone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ArchivedAt` datetime(6) DEFAULT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'INR',
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OrganizationCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OrganizationType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PinCode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TimeZone` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Asia/Kolkata',
  `SubscriptionPolicy` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Enforced',
  `Slug` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`OrganizationId`),
  UNIQUE KEY `IX_Organizations_GoogleSubjectId` (`GoogleSubjectId`),
  UNIQUE KEY `IX_Organizations_OrganizationCode` (`OrganizationCode`),
  UNIQUE KEY `IX_Organizations_Slug` (`Slug`),
  KEY `IX_Organizations_Email` (`Email`),
  KEY `IX_Organizations_ActivationTokenHash` (`ActivationTokenHash`),
  KEY `IX_Organizations_Status` (`Status`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizations`
--

LOCK TABLES `organizations` WRITE;
/*!40000 ALTER TABLE `organizations` DISABLE KEYS */;
INSERT INTO `organizations` VALUES (1,'KINI','chinnilahari1225@gmail.com','8938848847','Education','India','https://kiniedx.com/','$2a$11$CLAvfCq8vV2vfiJqSO1bEeiZNX7UCR6yNCtm2j9ceK6QNxRnQO5QG',NULL,'2026-11-02 05:41:02.760038','/uploads/organization-logos/1_663026e360f247729ca9cd960da03b64.jpg',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'Active',NULL,NULL,NULL,NULL,'INR',NULL,'ORG-0001',NULL,NULL,'Asia/Kolkata','Legacy','kin'),(2,'narsh it','venkatkadiveti68@gmail.com','916300044926','Technical Training','India','','$2a$11$yF082SpefmpR08ItxaFt1.bwZ9P8GNGiIax8j0G7FuZ8m3YTw04U.',NULL,'2026-11-25 06:18:04.532547','/uploads/organization-logos/2_4e13e9c38d97443a85f69217e4442ba7.png',NULL,NULL,'D.No: 3/253, Thomdamanadu Srikalahasti Mandal, Tirupati District Andhra Pradesh – 517644 India\nD.No: 3/253, Thomdamanadu Srikalahasti Mandal, Tirupati District Andhra Pradesh – 517644 India','2026-11-25 06:18:06.244110','bangalore',NULL,'kadiveti Narendra','Karnataka','Active','2026-11-25 06:18:04.532547',NULL,NULL,NULL,'INR',NULL,'ORG-0002','Training Institute','530068','Asia/Kolkata','Enforced',NULL),(3,'Test Institute A','owner.a@kini-test.test','9000000001','Technical Training','India','','$2a$11$CMPoDiiIly4ASZyJVJHZD./kD1QgcY60z2V3r7dYasz8Y1u8V8Oau',NULL,'2026-11-26 12:04:44.973131',NULL,NULL,NULL,NULL,'2026-11-26 12:05:57.940395','Testville',NULL,'Test Owner A','Karnataka','Active','2026-11-26 12:05:57.940393',NULL,NULL,NULL,'INR',NULL,'ORG-0003',NULL,NULL,'Asia/Kolkata','Enforced','test-institute-a'),(4,'Test Institute B','owner.b@kini-test.test','9000000002','Technical Training','India','','$2a$11$bSUpsNoxo0PZoPfvLdJOHe4c0Og80EXS6/EgyyqQ5Ckufw3DE1bxS',NULL,'2026-11-26 12:06:43.789355',NULL,NULL,NULL,NULL,'2026-11-26 12:06:43.810368','Testville',NULL,'Test Owner B','Karnataka','Active','2026-11-26 12:06:43.789355',NULL,NULL,NULL,'INR',NULL,'ORG-0004','Coaching Centre',NULL,'Asia/Kolkata','Enforced','test-institute-b'),(5,'1000coder','kadivetinarendra2104@gmail.com','6300044926','Technical Training','India','https://www.fourfab.com/','',NULL,'2026-11-27 08:10:11.592146',NULL,'2026-12-05 16:38:38.073399','c40925f7e56ea45ba44ddfa3a72dc2497260e9636e519c19524a40c307df34b7',NULL,'2026-11-28 06:14:31.789412','srikalhasti',NULL,'kadiveti narendra2104','ap','Active','2026-11-28 06:14:31.789411',NULL,NULL,NULL,'INR',NULL,'ORG-0005',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(6,'1000coder','naninarendra2000@gmail.com','6300044926','Technical Training','India','https://www.fourfab.com/','$2a$11$Zgu4GYkOzGQNyQCIJ3lxWeWyMUPkARFTlJiFyVgDxSj3oArPzmZiC',NULL,'2026-11-27 09:45:25.916154','/uploads/organization-logos/6_da7d4953265546628ff2f943011c1698.png',NULL,NULL,NULL,'2026-11-27 10:04:14.209791','srikalhasti',NULL,'kadiveti narendra2104','ap','Active','2026-11-27 10:04:14.209787',NULL,NULL,NULL,'INR',NULL,'ORG-0006',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(7,'itschool','kadivetinarendra204@gmail.com','6300044926','Technical Training','India','https://www.fourfab.com/','',NULL,'2026-11-27 10:08:36.413927',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'kadiveti narendra2104',NULL,'PendingApproval','2026-11-27 10:08:36.413927',NULL,NULL,NULL,'INR',NULL,'ORG-0007',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(8,'1000coderwrrr','kadivetinarendra20@gmail.com','6300044926','Technical Training','India','https://www.fourfab.com/','',NULL,'2026-11-27 10:18:59.655860',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'kadiveti narendra2104',NULL,'PendingApproval','2026-11-27 10:18:59.655860',NULL,NULL,NULL,'INR',NULL,'ORG-0008',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(9,'itschool','kadivetinarendra24@gmail.com','6300044926','Technical Training','India','','',NULL,'2026-11-27 10:23:34.718171',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'kadiveti narendra',NULL,'PendingApproval','2026-11-27 10:23:34.718171',NULL,NULL,NULL,'INR',NULL,'ORG-0009',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(10,'1000coder12','kadivetinarendra214@gmail.com','6300044929','Technical Training','India','','',NULL,'2026-11-27 10:37:04.228609',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'kadiveti',NULL,'PendingApproval','2026-11-27 10:37:04.228609',NULL,NULL,NULL,'INR',NULL,'ORG-0010',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(11,'Website Template Test Institute','website.template@kini-test.test','9876501234','Technical Training','India','','',NULL,'2026-11-27 10:42:41.863120',NULL,NULL,NULL,NULL,NULL,'Mysuru',NULL,'Template Tester',NULL,'PendingApproval','2026-11-27 10:42:41.863120',NULL,NULL,NULL,'INR',NULL,'ORG-0011',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(12,'pirnavcoders','venkatkadiveti248@gmail.com','6300044926','Technical Training','India','','',NULL,'2026-11-28 05:43:14.763823',NULL,'2026-12-05 17:29:50.443654','18df8a772db7ab2a4d6819722eabe4452e08ac7efa0ee62f119b2dda6698f395',NULL,'2026-11-28 06:09:06.363449',NULL,NULL,'nani',NULL,'Active','2026-11-28 06:09:06.363448',NULL,NULL,NULL,'INR',NULL,'ORG-0012','Training Institute',NULL,'Asia/Kolkata','Enforced',NULL),(13,'1000coders','venkatkadiveti0206@gmail.com','6300044926','Technical Training','India','','',NULL,'2026-11-28 17:25:17.874911',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'kadiveti',NULL,'PendingApproval','2026-11-28 17:25:17.874911',NULL,NULL,NULL,'INR',NULL,'ORG-0013',NULL,NULL,'Asia/Kolkata','Enforced',NULL),(14,'nanicoders','thallapakaamani@gmail.com','6300044926','Technical Training','India','','$2a$11$rIEmenGhHUSx9reNqD9..eHWHkUdik9eb4p.abseO6yW/8XU5uykS',NULL,'2026-11-28 17:44:29.107565',NULL,NULL,NULL,NULL,'2026-11-28 17:44:51.518404',NULL,NULL,'kadiveti',NULL,'Active','2026-11-28 17:44:51.518402',NULL,NULL,NULL,'INR',NULL,'ORG-0014',NULL,NULL,'Asia/Kolkata','Enforced','nanicode');
/*!40000 ALTER TABLE `organizations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizationslugredirects`
--

DROP TABLE IF EXISTS `organizationslugredirects`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizationslugredirects` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OldSlug` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationSlugRedirects_OldSlug` (`OldSlug`),
  KEY `IX_OrganizationSlugRedirects_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_OrganizationSlugRedirects_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizationslugredirects`
--

LOCK TABLES `organizationslugredirects` WRITE;
/*!40000 ALTER TABLE `organizationslugredirects` DISABLE KEYS */;
INSERT INTO `organizationslugredirects` VALUES (2,'test-academy-a',3,'2026-11-27 10:57:16.638262');
/*!40000 ALTER TABLE `organizationslugredirects` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizationtestimonials`
--

DROP TABLE IF EXISTS `organizationtestimonials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizationtestimonials` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `AuthorName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AuthorDetail` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Quote` varchar(600) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsPublished` tinyint(1) NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_OrganizationTestimonials_OrganizationId_IsPublished_SortOrder` (`OrganizationId`,`IsPublished`,`SortOrder`),
  CONSTRAINT `FK_OrganizationTestimonials_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizationtestimonials`
--

LOCK TABLES `organizationtestimonials` WRITE;
/*!40000 ALTER TABLE `organizationtestimonials` DISABLE KEYS */;
/*!40000 ALTER TABLE `organizationtestimonials` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizationusagelimits`
--

DROP TABLE IF EXISTS `organizationusagelimits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizationusagelimits` (
  `OrganizationId` int NOT NULL,
  `MaxStudents` int DEFAULT NULL,
  `MaxMentors` int DEFAULT NULL,
  `MaxEmployees` int DEFAULT NULL,
  `MaxBranches` int DEFAULT NULL,
  `MaxCourses` int DEFAULT NULL,
  `MaxBatches` int DEFAULT NULL,
  `MaxStorageMb` int DEFAULT NULL,
  `MaxConcurrentClasses` int DEFAULT NULL,
  `Reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`OrganizationId`),
  CONSTRAINT `FK_OrganizationUsageLimits_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizationusagelimits`
--

LOCK TABLES `organizationusagelimits` WRITE;
/*!40000 ALTER TABLE `organizationusagelimits` DISABLE KEYS */;
/*!40000 ALTER TABLE `organizationusagelimits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizationwebsites`
--

DROP TABLE IF EXISTS `organizationwebsites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizationwebsites` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `TemplateCode` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DraftJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PublishedJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PublishedAt` datetime(6) DEFAULT NULL,
  `PublishedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ThemeDraftJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ThemePublishedAt` datetime(6) DEFAULT NULL,
  `ThemePublishedBy` int DEFAULT NULL,
  `ThemePublishedJson` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ThemeUpdatedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationWebsites_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_OrganizationWebsites_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizationwebsites`
--

LOCK TABLES `organizationwebsites` WRITE;
/*!40000 ALTER TABLE `organizationwebsites` DISABLE KEYS */;
INSERT INTO `organizationwebsites` VALUES (1,10,'modern-academy','Draft',NULL,NULL,NULL,NULL,'2026-11-27 10:37:04.228609','2026-11-27 10:37:04.228609','910948a80f974c5089cf6cc644c95fe0',NULL,NULL,NULL,NULL,NULL),(2,11,'professional-institute','Draft',NULL,NULL,NULL,NULL,'2026-11-27 10:42:41.863120','2026-11-27 10:42:41.863120','6fd7d6c2f13149feaabeb72ce6f27ac0',NULL,NULL,NULL,NULL,NULL),(3,3,'modern-academy','Published','{\"template\":\"modern-academy\",\"tagline\":\"Hands-on courses in Testville\",\"about\":\"Test Institute A runs small, practical batches.\",\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":false,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":null,\"seoTitle\":null,\"seoDescription\":null,\"getInTouchEnabled\":true,\"getInTouchHeading\":\"Get in Touch\",\"getInTouchDescription\":\"Questions about our programs? Talk to us.\",\"getInTouchMessage\":\"Counselling on weekdays, 10 AM to 6 PM.\",\"getInTouchButtonText\":\"Talk to Our Team\",\"getInTouchButtonAction\":\"whatsapp\",\"contactEnabled\":true,\"contactHeading\":\"Contact Us\",\"contactDescription\":\"Reach our admissions team.\",\"contactPerson\":\"Admissions Office\",\"contactPhone\":\"\\u002B91 90000 00001\",\"contactEmail\":\"admissions.a@kini-test.test\",\"contactAddress\":\"Test Building, Test Street\",\"contactCity\":\"Testville\",\"contactState\":\"Karnataka\",\"contactCountry\":\"India\",\"contactMapsUrl\":\"https://maps.app.goo.gl/kiniTestOnly\",\"contactWhatsApp\":\"919000000002\",\"contactFormEnabled\":true,\"contactFormPhone\":true,\"contactFormSubject\":true,\"contactFormSubmitText\":\"Send Message\"}','{\"template\":\"modern-academy\",\"tagline\":\"Hands-on courses in Testville\",\"about\":\"Test Institute A runs small, practical batches.\",\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":false,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":null,\"seoTitle\":null,\"seoDescription\":null,\"getInTouchEnabled\":true,\"getInTouchHeading\":\"Get in Touch\",\"getInTouchDescription\":\"Questions about our programs? Talk to us.\",\"getInTouchMessage\":\"Counselling on weekdays, 10 AM to 6 PM.\",\"getInTouchButtonText\":\"Talk to Our Team\",\"getInTouchButtonAction\":\"whatsapp\",\"contactEnabled\":true,\"contactHeading\":\"Contact Us\",\"contactDescription\":\"Reach our admissions team.\",\"contactPerson\":\"Admissions Office\",\"contactPhone\":\"\\u002B91 90000 00001\",\"contactEmail\":\"admissions.a@kini-test.test\",\"contactAddress\":\"Test Building, Test Street\",\"contactCity\":\"Testville\",\"contactState\":\"Karnataka\",\"contactCountry\":\"India\",\"contactMapsUrl\":\"https://maps.app.goo.gl/kiniTestOnly\",\"contactWhatsApp\":\"919000000002\",\"contactFormEnabled\":true,\"contactFormPhone\":true,\"contactFormSubject\":true,\"contactFormSubmitText\":\"Send Message\"}','2026-11-30 10:20:13.209314',3,'2026-11-27 10:54:07.494373','2026-11-30 10:20:13.209315','95af74414209457da41575ff24fe0b19',NULL,NULL,NULL,NULL,NULL),(4,4,'professional-institute','Published','{\"template\":\"professional-institute\",\"tagline\":\"Cloud and DevOps, taught on real projects.\",\"about\":\"Test Institute B trains working engineers in small evening batches.\",\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":true,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":\"/uploads/website-banners/4_abe5a140211c4511a5c6d23fe2368973.png\",\"seoTitle\":null,\"seoDescription\":null}','{\"template\":\"professional-institute\",\"tagline\":\"Cloud and DevOps, taught on real projects.\",\"about\":\"Test Institute B trains working engineers in small evening batches.\",\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":true,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":\"/uploads/website-banners/4_abe5a140211c4511a5c6d23fe2368973.png\",\"seoTitle\":null,\"seoDescription\":null}','2026-11-28 15:43:31.589083',4,'2026-11-27 10:54:07.494373','2026-11-28 15:43:31.589086','3d29a746ab384007a05117c986cb5ef2',NULL,NULL,NULL,NULL,NULL),(5,12,'modern-academy','Draft',NULL,NULL,NULL,NULL,'2026-11-28 05:43:14.763823','2026-11-28 05:43:14.763823','38b632b3d3f14410aad730b133b8ff77',NULL,NULL,NULL,NULL,NULL),(6,13,'professional-institute','Draft',NULL,NULL,NULL,NULL,'2026-11-28 17:25:17.874911','2026-11-28 17:25:17.874911','da7b6745d33144a3b6a839fd74e97a5f',NULL,NULL,NULL,NULL,NULL),(7,14,'modern-academy','Published','{\"template\":\"modern-academy\",\"tagline\":null,\"about\":null,\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":true,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":\"/uploads/website-banners/14_0250104368f140d5a31caa6ebc4bc6a6.png\",\"seoTitle\":null,\"seoDescription\":null}','{\"template\":\"modern-academy\",\"tagline\":null,\"about\":null,\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":true,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":\"/uploads/website-banners/14_0250104368f140d5a31caa6ebc4bc6a6.png\",\"seoTitle\":null,\"seoDescription\":null}','2026-11-28 17:58:12.008607',14,'2026-11-28 17:44:29.107565','2026-11-28 17:58:12.008608','8e64d6e4f82645d981add41cfde6cff4',NULL,NULL,NULL,NULL,NULL),(8,1,'modern-academy','Published','{\"template\":\"modern-academy\",\"tagline\":null,\"about\":null,\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":true,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":null,\"seoTitle\":null,\"seoDescription\":null,\"getInTouchEnabled\":false,\"getInTouchHeading\":null,\"getInTouchDescription\":null,\"getInTouchMessage\":null,\"getInTouchButtonText\":null,\"getInTouchButtonAction\":null,\"contactEnabled\":false,\"contactHeading\":null,\"contactDescription\":null,\"contactPerson\":null,\"contactPhone\":null,\"contactEmail\":null,\"contactAddress\":null,\"contactCity\":null,\"contactState\":null,\"contactCountry\":null,\"contactMapsUrl\":null,\"contactWhatsApp\":null,\"contactFormEnabled\":true,\"contactFormPhone\":true,\"contactFormSubject\":true,\"contactFormSubmitText\":null}','{\"template\":\"modern-academy\",\"tagline\":null,\"about\":null,\"showBatches\":true,\"showHowToJoin\":true,\"showPhone\":true,\"showEmail\":true,\"showAddress\":true,\"bannerUrl\":null,\"seoTitle\":null,\"seoDescription\":null,\"getInTouchEnabled\":false,\"getInTouchHeading\":null,\"getInTouchDescription\":null,\"getInTouchMessage\":null,\"getInTouchButtonText\":null,\"getInTouchButtonAction\":null,\"contactEnabled\":false,\"contactHeading\":null,\"contactDescription\":null,\"contactPerson\":null,\"contactPhone\":null,\"contactEmail\":null,\"contactAddress\":null,\"contactCity\":null,\"contactState\":null,\"contactCountry\":null,\"contactMapsUrl\":null,\"contactWhatsApp\":null,\"contactFormEnabled\":true,\"contactFormPhone\":true,\"contactFormSubject\":true,\"contactFormSubmitText\":null}','2026-12-05 06:08:16.529198',1,'2026-12-05 06:08:16.461747','2026-12-05 06:08:16.529390','f4d2a67fc57b452db1cdd7f37c2f8856',NULL,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `organizationwebsites` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizationyoupimerchants`
--

DROP TABLE IF EXISTS `organizationyoupimerchants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizationyoupimerchants` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `MerchantId` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MerchantKeyProtected` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `WebhookSecretProtected` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RouteKey` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `VerifiedUpiId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsEnabled` tinyint(1) NOT NULL,
  `LinkedBy` int DEFAULT NULL,
  `LinkedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_OrganizationYoupiMerchants_MerchantId` (`MerchantId`),
  UNIQUE KEY `IX_OrganizationYoupiMerchants_OrganizationId` (`OrganizationId`),
  UNIQUE KEY `IX_OrganizationYoupiMerchants_RouteKey` (`RouteKey`),
  CONSTRAINT `FK_OrganizationYoupiMerchants_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizationyoupimerchants`
--

LOCK TABLES `organizationyoupimerchants` WRITE;
/*!40000 ALTER TABLE `organizationyoupimerchants` DISABLE KEYS */;
INSERT INTO `organizationyoupimerchants` VALUES (1,3,'177400a1-24f0-4455-aa55-8e5e95553411','v1:QZTpX8rxOFXKqDjxcGsx7EXRSJ1eqfjSs/2oHbK9dEKXm1nY/+UKImBeW64NjFqrbWqYiSImCoP0bOKNazoxs5gtiHw=','v1:4/AEHQeupLyPB7BJy6ddXWIkN0XEaWoHXjpB/FlfHY4pqavZZtyl3eIvATnaG5HNdasPIniQnKqPTiCRzPf4rmmD2XKVfYHxHE41r9Z63XxU+CHBrFTLqPYkxBw=','9fc90ec17b749b51ceee85cfa5b66f22c11ea41bccb89aee','inst-a-test@testupi',1,2,'2026-11-26 15:59:27.572317','2026-11-26 15:59:27.572317','43dbeed63f9f4afbb0e1562d4c497af2'),(2,4,'d2df9b23-1f22-49a6-bb4f-9e427a8fabb3','v1:iV8iaMLsRcbUWzWYoaAkjei5mKm1eV0XwBgUx/9qS7t1Sele47Y6Icgjx5+3skFHx6gTnFogP2prKLQ0FF348WYIYRo=','v1:oK28jyGmsy/fFi7R2DCdKeFgxUkNeZLIWoO9sG2IecV/TZ7Zeo51ruaBcnwbeo2jCgLzafekaPQNEYJniPVHfjwav5e1vG7VQHqo6NTjTn8bkUc+ljc0ESawDG8=','0c77b15a04f60b9f9d6eb4e5538566a177f44c670730fddc','inst-b-test@testupi',1,2,'2026-11-26 15:59:52.816578','2026-11-26 15:59:52.816578','65c76f7a2632496bbade2d00c1570eee');
/*!40000 ALTER TABLE `organizationyoupimerchants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `otpverifications`
--

DROP TABLE IF EXISTS `otpverifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `otpverifications` (
  `OtpVerificationId` int NOT NULL AUTO_INCREMENT,
  `Identifier` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Otp` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OtpType` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsVerified` tinyint(1) NOT NULL,
  `IsUsed` tinyint(1) NOT NULL,
  `ExpiryTime` datetime(6) NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`OtpVerificationId`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `otpverifications`
--

LOCK TABLES `otpverifications` WRITE;
/*!40000 ALTER TABLE `otpverifications` DISABLE KEYS */;
INSERT INTO `otpverifications` VALUES (1,'kadivetinarendra2104@gmail.com','780471','email',1,0,'2026-11-24 09:31:03.130522','2026-11-24 09:26:03.232354'),(2,'naninarendra2000@gmail.com','853b5938db7c74f555158c8feb0b16888c164672173ba6e8fe450f2317b9abc1','SuperAdminPasswordReset',1,1,'2026-11-29 05:05:00.506080','2026-11-29 04:55:00.509787'),(3,'naninarendra2000@gmail.com','caa1593a429381c2d30370b08b6d3a2cf20666a3678eabdda3e5bf585fed8c96','SuperAdminPasswordReset',0,1,'2026-11-30 02:02:53.852013','2026-11-30 01:52:53.852643'),(4,'naninarendra2000@gmail.com','75a2ec7f59efaf32993d7b3ad9d4aa56fa3d9c8d54fbbd5025d8c62d4254263a','SuperAdminPasswordReset',1,1,'2026-11-30 02:07:09.773792','2026-11-30 01:57:09.774490');
/*!40000 ALTER TABLE `otpverifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `passwordsetuptokens`
--

DROP TABLE IF EXISTS `passwordsetuptokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `passwordsetuptokens` (
  `PasswordSetupTokenId` int NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `CourseEnrollmentId` int DEFAULT NULL,
  `TokenHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Purpose` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpiresAt` datetime(6) NOT NULL,
  `UsedAt` datetime(6) DEFAULT NULL,
  `RevokedAt` datetime(6) DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`PasswordSetupTokenId`),
  UNIQUE KEY `IX_PasswordSetupTokens_TokenHash` (`TokenHash`),
  KEY `IX_PasswordSetupTokens_CourseEnrollmentId` (`CourseEnrollmentId`),
  KEY `IX_PasswordSetupTokens_UserId_UsedAt` (`UserId`,`UsedAt`),
  CONSTRAINT `FK_PasswordSetupTokens_CourseEnrollments_CourseEnrollmentId` FOREIGN KEY (`CourseEnrollmentId`) REFERENCES `courseenrollments` (`Id`) ON DELETE SET NULL,
  CONSTRAINT `FK_PasswordSetupTokens_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `users` (`UserId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `passwordsetuptokens`
--

LOCK TABLES `passwordsetuptokens` WRITE;
/*!40000 ALTER TABLE `passwordsetuptokens` DISABLE KEYS */;
INSERT INTO `passwordsetuptokens` VALUES (1,22,3,'7873fafc5abebda408d45c8d46c296b822c8a287802a21097d1100336457de56','InitialSetup','2026-11-20 05:00:10.190829','2026-11-18 05:05:56.032999',NULL,'2026-11-18 05:00:10.190829'),(2,23,6,'fa46398f52625be298dd37f306c0644ab43f2ab016e92518cef42450f4de4a11','InitialSetup','2026-11-20 05:49:54.438338','2026-11-18 05:50:33.711573',NULL,'2026-11-18 05:49:54.438338'),(3,23,NULL,'b2e9b803cf610027cd394a0c6b5b86cf35ccb0217e40449a7391ad801d846f4f','PasswordReset','2026-11-18 06:36:32.249495','2026-11-18 06:27:17.590526',NULL,'2026-11-18 06:26:32.249495'),(4,26,7,'ca6fa1d5ee426504894ef83dd913b7d1d082c6fba2974c8b152035fc3b890658','InitialSetup','2026-11-26 09:02:41.523398','2026-11-24 09:04:56.402519',NULL,'2026-11-24 09:02:41.523398'),(5,23,NULL,'820bbb065a33c6b4f38f7d70dd1602cb1516f1653b880459857fbe76012126ed','PasswordReset','2026-11-24 09:36:38.317243','2026-11-24 09:27:05.976610',NULL,'2026-11-24 09:26:38.317243');
/*!40000 ALTER TABLE `passwordsetuptokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `OrderId` int NOT NULL,
  `PaymentId` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Amount` decimal(18,2) NOT NULL,
  `PaidOn` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `PermissionId` int NOT NULL AUTO_INCREMENT,
  `Module` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  PRIMARY KEY (`PermissionId`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES (1,'Dashboard',1),(2,'Employees',1),(3,'Courses',1),(4,'Batches',1),(5,'Attendance',1),(6,'Assessments',1),(7,'Reports',1),(8,'LiveClass',1),(9,'EmployeeProfile',1),(10,'Students',1),(11,'Leave Management',1),(12,'Performance',1),(13,'Resources',1),(14,'Announcements',1),(15,'Settings',1),(17,'Calendar',1),(18,'OrganizationPaymentSettings',1),(19,'Payment Verification',1),(20,'Enrollment Approval',1),(21,'Website Enquiries',1);
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `planfeatures`
--

DROP TABLE IF EXISTS `planfeatures`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `planfeatures` (
  `PlanFeatureId` int NOT NULL AUTO_INCREMENT,
  `PlanId` int NOT NULL,
  `FeatureId` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`PlanFeatureId`),
  UNIQUE KEY `IX_PlanFeatures_PlanId_FeatureId` (`PlanId`,`FeatureId`),
  KEY `IX_PlanFeatures_FeatureId` (`FeatureId`),
  CONSTRAINT `FK_PlanFeatures_PlatformFeatures_FeatureId` FOREIGN KEY (`FeatureId`) REFERENCES `platformfeatures` (`FeatureId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_PlanFeatures_SubscriptionPlans_PlanId` FOREIGN KEY (`PlanId`) REFERENCES `subscriptionplans` (`PlanId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=172 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `planfeatures`
--

LOCK TABLES `planfeatures` WRITE;
/*!40000 ALTER TABLE `planfeatures` DISABLE KEYS */;
INSERT INTO `planfeatures` VALUES (1,1,11,'2026-11-25 18:21:51.463096'),(2,1,4,'2026-11-25 18:21:51.463096'),(3,1,13,'2026-11-25 18:21:51.463096'),(4,1,5,'2026-11-25 18:21:51.463096'),(5,1,8,'2026-11-25 18:21:51.463096'),(6,1,3,'2026-11-25 18:21:51.463096'),(7,1,6,'2026-11-25 18:21:51.463096'),(8,1,15,'2026-11-25 18:21:51.463096'),(9,1,2,'2026-11-25 18:21:51.463096'),(10,1,12,'2026-11-25 18:21:51.463096'),(11,1,7,'2026-11-25 18:21:51.463096'),(12,1,10,'2026-11-25 18:21:51.463096'),(13,1,1,'2026-11-25 18:21:51.463096'),(14,1,14,'2026-11-25 18:21:51.463096'),(15,1,9,'2026-11-25 18:21:51.463096'),(16,1,17,'2026-11-25 18:21:51.463096'),(17,1,16,'2026-11-25 18:21:51.463096'),(18,1,18,'2026-11-25 18:21:51.463096'),(19,1,20,'2026-11-25 18:21:51.463096'),(20,1,21,'2026-11-25 18:21:51.463096'),(21,1,19,'2026-11-25 18:21:51.463096'),(32,2,11,'2026-11-25 18:21:51.491684'),(33,2,4,'2026-11-25 18:21:51.491684'),(34,2,13,'2026-11-25 18:21:51.491684'),(35,2,5,'2026-11-25 18:21:51.491684'),(36,2,8,'2026-11-25 18:21:51.491684'),(37,2,3,'2026-11-25 18:21:51.491684'),(38,2,6,'2026-11-25 18:21:51.491684'),(39,2,15,'2026-11-25 18:21:51.491684'),(40,2,2,'2026-11-25 18:21:51.491684'),(41,2,12,'2026-11-25 18:21:51.491684'),(42,2,7,'2026-11-25 18:21:51.491684'),(43,2,10,'2026-11-25 18:21:51.491684'),(44,2,1,'2026-11-25 18:21:51.491684'),(45,2,14,'2026-11-25 18:21:51.491684'),(46,2,9,'2026-11-25 18:21:51.491684'),(47,2,17,'2026-11-25 18:21:51.491684'),(48,2,23,'2026-11-25 18:21:51.491684'),(49,2,16,'2026-11-25 18:21:51.491684'),(50,2,24,'2026-11-25 18:21:51.491684'),(51,2,18,'2026-11-25 18:21:51.491684'),(52,2,20,'2026-11-25 18:21:51.491684'),(53,2,21,'2026-11-25 18:21:51.491684'),(54,2,25,'2026-11-25 18:21:51.491684'),(55,2,19,'2026-11-25 18:21:51.491684'),(56,2,22,'2026-11-25 18:21:51.491684'),(57,2,43,'2026-11-25 18:21:51.491684'),(58,2,45,'2026-11-25 18:21:51.491684'),(59,2,42,'2026-11-25 18:21:51.491684'),(60,2,34,'2026-11-25 18:21:51.491684'),(61,2,35,'2026-11-25 18:21:51.491684'),(62,2,28,'2026-11-25 18:21:51.491684'),(63,2,26,'2026-11-25 18:21:51.491684'),(64,2,36,'2026-11-25 18:21:51.491684'),(65,2,30,'2026-11-25 18:21:51.491684'),(66,2,29,'2026-11-25 18:21:51.491684'),(67,2,27,'2026-11-25 18:21:51.491684'),(68,2,31,'2026-11-25 18:21:51.491684'),(69,2,32,'2026-11-25 18:21:51.491684'),(70,2,33,'2026-11-25 18:21:51.491684'),(71,2,38,'2026-11-25 18:21:51.491684'),(72,2,37,'2026-11-25 18:21:51.491684'),(95,3,11,'2026-11-25 18:21:51.504474'),(96,3,4,'2026-11-25 18:21:51.504474'),(97,3,13,'2026-11-25 18:21:51.504474'),(98,3,5,'2026-11-25 18:21:51.504474'),(99,3,8,'2026-11-25 18:21:51.504474'),(100,3,3,'2026-11-25 18:21:51.504474'),(101,3,6,'2026-11-25 18:21:51.504474'),(102,3,15,'2026-11-25 18:21:51.504474'),(103,3,2,'2026-11-25 18:21:51.504474'),(104,3,12,'2026-11-25 18:21:51.504474'),(105,3,7,'2026-11-25 18:21:51.504474'),(106,3,10,'2026-11-25 18:21:51.504474'),(107,3,1,'2026-11-25 18:21:51.504474'),(108,3,14,'2026-11-25 18:21:51.504474'),(109,3,9,'2026-11-25 18:21:51.504474'),(110,3,17,'2026-11-25 18:21:51.504474'),(111,3,23,'2026-11-25 18:21:51.504474'),(112,3,16,'2026-11-25 18:21:51.504474'),(113,3,24,'2026-11-25 18:21:51.504474'),(114,3,18,'2026-11-25 18:21:51.504474'),(115,3,20,'2026-11-25 18:21:51.504474'),(116,3,21,'2026-11-25 18:21:51.504474'),(117,3,25,'2026-11-25 18:21:51.504474'),(118,3,19,'2026-11-25 18:21:51.504474'),(119,3,22,'2026-11-25 18:21:51.504474'),(120,3,43,'2026-11-25 18:21:51.504474'),(121,3,39,'2026-11-25 18:21:51.504474'),(122,3,41,'2026-11-25 18:21:51.504474'),(123,3,40,'2026-11-25 18:21:51.504474'),(124,3,44,'2026-11-25 18:21:51.504474'),(125,3,45,'2026-11-25 18:21:51.504474'),(126,3,42,'2026-11-25 18:21:51.504474'),(127,3,34,'2026-11-25 18:21:51.504474'),(128,3,35,'2026-11-25 18:21:51.504474'),(129,3,28,'2026-11-25 18:21:51.504474'),(130,3,26,'2026-11-25 18:21:51.504474'),(131,3,36,'2026-11-25 18:21:51.504474'),(132,3,30,'2026-11-25 18:21:51.504474'),(133,3,29,'2026-11-25 18:21:51.504474'),(134,3,27,'2026-11-25 18:21:51.504474'),(135,3,31,'2026-11-25 18:21:51.504474'),(136,3,32,'2026-11-25 18:21:51.504474'),(137,3,33,'2026-11-25 18:21:51.504474'),(138,3,38,'2026-11-25 18:21:51.504474'),(139,3,37,'2026-11-25 18:21:51.504474'),(158,1,46,'2026-11-27 10:23:54.524901'),(159,2,50,'2026-11-27 10:23:54.537639'),(160,2,46,'2026-11-27 10:23:54.537639'),(161,2,47,'2026-11-27 10:23:54.537639'),(162,2,48,'2026-11-27 10:23:54.537639'),(166,3,50,'2026-11-27 10:23:54.546483'),(167,3,51,'2026-11-27 10:23:54.546483'),(168,3,46,'2026-11-27 10:23:54.546483'),(169,3,49,'2026-11-27 10:23:54.546483'),(170,3,47,'2026-11-27 10:23:54.546483'),(171,3,48,'2026-11-27 10:23:54.546483');
/*!40000 ALTER TABLE `planfeatures` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformannouncementreads`
--

DROP TABLE IF EXISTS `platformannouncementreads`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformannouncementreads` (
  `AnnouncementId` int NOT NULL,
  `ReaderType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ReaderId` int NOT NULL,
  `ReadAt` datetime(6) NOT NULL,
  PRIMARY KEY (`AnnouncementId`,`ReaderType`,`ReaderId`),
  CONSTRAINT `FK_PlatformAnnouncementReads_PlatformAnnouncements_Announcement~` FOREIGN KEY (`AnnouncementId`) REFERENCES `platformannouncements` (`AnnouncementId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformannouncementreads`
--

LOCK TABLES `platformannouncementreads` WRITE;
/*!40000 ALTER TABLE `platformannouncementreads` DISABLE KEYS */;
INSERT INTO `platformannouncementreads` VALUES (1,'OrganizationAdmin',3,'2026-11-26 14:00:28.967906');
/*!40000 ALTER TABLE `platformannouncementreads` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformannouncements`
--

DROP TABLE IF EXISTS `platformannouncements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformannouncements` (
  `AnnouncementId` int NOT NULL AUTO_INCREMENT,
  `Title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Body` varchar(5000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Type` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Priority` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TargetScope` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AudienceJson` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PublishAt` datetime(6) DEFAULT NULL,
  `ExpiresAt` datetime(6) DEFAULT NULL,
  `PublishedAt` datetime(6) DEFAULT NULL,
  `NotifiedAt` datetime(6) DEFAULT NULL,
  `AttachmentPath` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AttachmentName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AttachmentType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedBy` int DEFAULT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`AnnouncementId`),
  KEY `IX_PlatformAnnouncements_ExpiresAt` (`ExpiresAt`),
  KEY `IX_PlatformAnnouncements_Status_PublishAt` (`Status`,`PublishAt`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformannouncements`
--

LOCK TABLES `platformannouncements` WRITE;
/*!40000 ALTER TABLE `platformannouncements` DISABLE KEYS */;
INSERT INTO `platformannouncements` VALUES (1,'TEST: Basic plan notice <i>x</i>','Local test announcement for Basic-plan institutes only.\n<script>alert(1)</script>','GeneralInformation','High','Plans','[\"OrganizationAdmins\"]','Published',NULL,NULL,'2026-11-26 12:14:43.933494','2026-11-26 12:14:43.952502',NULL,NULL,NULL,3,3,'2026-11-26 12:14:43.710403','2026-11-26 12:14:43.952758','dd239bb397074396907d9ba4bc67f3b0');
/*!40000 ALTER TABLE `platformannouncements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformannouncementtargets`
--

DROP TABLE IF EXISTS `platformannouncementtargets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformannouncementtargets` (
  `AnnouncementId` int NOT NULL,
  `TargetType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TargetId` int NOT NULL,
  PRIMARY KEY (`AnnouncementId`,`TargetType`,`TargetId`),
  KEY `IX_PlatformAnnouncementTargets_TargetType_TargetId` (`TargetType`,`TargetId`),
  CONSTRAINT `FK_PlatformAnnouncementTargets_PlatformAnnouncements_Announceme~` FOREIGN KEY (`AnnouncementId`) REFERENCES `platformannouncements` (`AnnouncementId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformannouncementtargets`
--

LOCK TABLES `platformannouncementtargets` WRITE;
/*!40000 ALTER TABLE `platformannouncementtargets` DISABLE KEYS */;
INSERT INTO `platformannouncementtargets` VALUES (1,'Plan',1);
/*!40000 ALTER TABLE `platformannouncementtargets` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformauditlogs`
--

DROP TABLE IF EXISTS `platformauditlogs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformauditlogs` (
  `PlatformAuditLogId` bigint NOT NULL AUTO_INCREMENT,
  `ActorType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorId` int DEFAULT NULL,
  `ActorEmail` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Action` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `TargetType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TargetId` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Details` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IpAddress` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`PlatformAuditLogId`),
  KEY `IX_PlatformAuditLogs_Action_CreatedAt` (`Action`,`CreatedAt`),
  KEY `IX_PlatformAuditLogs_CreatedAt` (`CreatedAt`)
) ENGINE=InnoDB AUTO_INCREMENT=241 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformauditlogs`
--

LOCK TABLES `platformauditlogs` WRITE;
/*!40000 ALTER TABLE `platformauditlogs` DISABLE KEYS */;
INSERT INTO `platformauditlogs` VALUES (1,'Anonymous',NULL,'probe.nobody@example.com','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-24 16:51:02.170452'),(2,'Anonymous',NULL,'probe.nobody@example.com','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-24 16:57:41.235761'),(3,'Anonymous',NULL,'probe.browser@example.com','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-24 16:59:08.640384'),(4,'Anonymous',NULL,'probe.browser@example.com','SignIn.Failed',NULL,NULL,'Unknown email','127.0.0.1','2026-11-24 16:59:08.748797'),(5,'SuperAdmin',1,'admin@talentsphere.com','SignIn.MfaSetupRequired',NULL,NULL,'Signed in with password; two-step sign-in not set up yet','::1','2026-11-24 17:02:24.233481'),(6,'SuperAdmin',1,'admin@talentsphere.com','Mfa.SetupStarted',NULL,NULL,NULL,'::1','2026-11-24 17:02:24.726149'),(7,'SuperAdmin',1,'admin@talentsphere.com','Mfa.Enabled',NULL,NULL,'Authenticator app confirmed','::1','2026-11-24 17:06:26.070072'),(8,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-24 17:29:17.893165'),(9,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-24 17:29:45.347827'),(10,'Anonymous',NULL,'probe.p2@example.com','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-24 17:35:50.025508'),(11,'Anonymous',NULL,'probe.p3@example.com','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-24 17:55:19.526649'),(12,'Anonymous',NULL,'probe.p3@example.com','Password.ResetRequested',NULL,NULL,'No active account for this email','::1','2026-11-24 17:55:20.165431'),(13,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-24 17:57:42.432358'),(14,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-24 17:58:41.771320'),(15,'SuperAdmin',1,NULL,'Organization.Exported','Organization',NULL,'1 organizations exported','::1','2026-11-25 01:18:02.899013'),(16,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-25 03:16:25.611345'),(17,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-25 03:17:13.984542'),(18,'SuperAdmin',1,NULL,'Plan.Created','SubscriptionPlan',NULL,'Basic (BASIC)','::1','2026-11-25 03:18:08.542690'),(19,'SuperAdmin',1,NULL,'Plan.Created','SubscriptionPlan',NULL,'Professional (PROFESSIONAL)','::1','2026-11-25 03:18:08.679913'),(20,'SuperAdmin',1,NULL,'Plan.Created','SubscriptionPlan',NULL,'Enterprise (ENTERPRISE)','::1','2026-11-25 03:18:08.722724'),(21,'SuperAdmin',1,NULL,'Organization.Created','Organization','2','narsh it added and activated','127.0.0.1','2026-11-25 06:18:06.260548'),(22,'Anonymous',NULL,'nobody@example.invalid','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-25 18:23:28.108700'),(23,'Anonymous',NULL,'nobody@example.invalid','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-25 18:48:57.991615'),(24,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-25 22:56:46.438543'),(25,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-25 22:56:58.336014'),(26,'SuperAdmin',1,NULL,'Organization.Updated','Organization','2','narsh it: changed email','::1','2026-11-25 23:04:20.383263'),(27,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','2','narsh it','::1','2026-11-25 23:07:12.662210'),(28,'OrganizationOwner',NULL,'venkatkadiveti68@gmail.com','Organization.OwnerActivated','Organization','2','narsh it','::1','2026-11-25 23:09:18.694884'),(29,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.MfaSetupRequired',NULL,NULL,'Signed in with password; two-step sign-in not set up yet','::1','2026-11-26 12:03:02.574220'),(30,'SuperAdmin',2,'sa.test@kini-test.test','Mfa.SetupStarted',NULL,NULL,NULL,'::1','2026-11-26 12:03:03.571397'),(31,'SuperAdmin',2,'sa.test@kini-test.test','Mfa.Enabled',NULL,NULL,'Authenticator app confirmed','::1','2026-11-26 12:03:36.682111'),(32,'Anonymous',NULL,'owner.a@kini-test.test','Organization.Applied','Organization','3','Test Institute A applied to join','::1','2026-11-26 12:04:45.340311'),(33,'SuperAdmin',2,NULL,'Organization.Approved','Organization','3','Test Institute A','::1','2026-11-26 12:05:57.947438'),(34,'SuperAdmin',3,'admin.test@kini-test.test','SignIn.MfaSetupRequired',NULL,NULL,'Signed in with password; two-step sign-in not set up yet','::1','2026-11-26 12:06:35.526107'),(35,'SuperAdmin',3,'admin.test@kini-test.test','Mfa.SetupStarted',NULL,NULL,NULL,'::1','2026-11-26 12:06:35.565084'),(36,'SuperAdmin',3,'admin.test@kini-test.test','Mfa.Enabled',NULL,NULL,'Authenticator app confirmed','::1','2026-11-26 12:06:35.595778'),(37,'SuperAdmin',4,'finance.test@kini-test.test','SignIn.MfaSetupRequired',NULL,NULL,'Signed in with password; two-step sign-in not set up yet','::1','2026-11-26 12:06:35.783141'),(38,'SuperAdmin',4,'finance.test@kini-test.test','Mfa.SetupStarted',NULL,NULL,NULL,'::1','2026-11-26 12:06:35.811202'),(39,'SuperAdmin',4,'finance.test@kini-test.test','Mfa.Enabled',NULL,NULL,'Authenticator app confirmed','::1','2026-11-26 12:06:35.842394'),(40,'SuperAdmin',5,'support.test@kini-test.test','SignIn.MfaSetupRequired',NULL,NULL,'Signed in with password; two-step sign-in not set up yet','::1','2026-11-26 12:06:36.001303'),(41,'SuperAdmin',5,'support.test@kini-test.test','Mfa.SetupStarted',NULL,NULL,NULL,'::1','2026-11-26 12:06:36.029271'),(42,'SuperAdmin',5,'support.test@kini-test.test','Mfa.Enabled',NULL,NULL,'Authenticator app confirmed','::1','2026-11-26 12:06:36.056829'),(43,'SuperAdmin',6,'auditor.test@kini-test.test','SignIn.MfaSetupRequired',NULL,NULL,'Signed in with password; two-step sign-in not set up yet','::1','2026-11-26 12:06:36.250272'),(44,'SuperAdmin',6,'auditor.test@kini-test.test','Mfa.SetupStarted',NULL,NULL,NULL,'::1','2026-11-26 12:06:36.274916'),(45,'SuperAdmin',6,'auditor.test@kini-test.test','Mfa.Enabled',NULL,NULL,'Authenticator app confirmed','::1','2026-11-26 12:06:36.300218'),(46,'SuperAdmin',3,NULL,'Organization.Created','Organization','4','Test Institute B added and activated','::1','2026-11-26 12:06:43.810462'),(47,'SuperAdmin',3,NULL,'Subscription.TrialRequested','Organization','4','Test Institute B: Trial Professional Trial 0.00 INR','::1','2026-11-26 12:07:03.963000'),(48,'SuperAdmin',3,NULL,'Subscription.TrialStarted','Organization','4','Test Institute B: Professional Trial until 2026-12-10','::1','2026-11-26 12:07:04.064759'),(49,'SuperAdmin',2,NULL,'PaymentSettings.Updated','PlatformPaymentSettings','1','Changed: owner name, business name, UPI ID, instructions','::1','2026-11-26 12:07:45.656532'),(50,'SuperAdmin',2,NULL,'Subscription.CheckoutCreated','Organization','3','Test Institute A: New Basic Monthly 1999.00 INR','::1','2026-11-26 12:07:46.182033'),(51,'OrganizationOwner',NULL,'owner.a@kini-test.test','Organization.OwnerActivated','Organization','3','Test Institute A','::1','2026-11-26 12:07:58.339065'),(52,'OrganizationOwner',NULL,'owner.b@kini-test.test','Organization.OwnerActivated','Organization','4','Test Institute B','::1','2026-11-26 12:07:58.704869'),(53,'OrganizationAdmin',NULL,NULL,'Payment.Submitted','Organization','3','Test Institute A: SO-20261126-290508AA 1999.00 INR','::1','2026-11-26 12:10:03.361740'),(54,'SuperAdmin',4,NULL,'Payment.Verified','Organization','3','Test Institute A: SO-20261126-290508AA 1999.00 INR UTR …0001','::1','2026-11-26 12:10:20.875638'),(55,'SuperAdmin',4,NULL,'Subscription.Activated','Organization','3','Test Institute A: Basic Monthly until 2026-12-26','::1','2026-11-26 12:10:20.913304'),(56,'System',NULL,NULL,'Invoice.Generated','Organization','3','KINI-2026-00001 for Test Institute A: 1999.00 INR','::1','2026-11-26 12:10:20.999480'),(57,'OrganizationAdmin',NULL,'owner.a@kini-test.test','Support.TicketCreated','SupportTicket','1','SUP-2026-000001: TEST A: invoice not visible <b>bold?</b> (High)','::1','2026-11-26 12:13:50.408977'),(58,'SuperAdmin',5,'support.test@kini-test.test','Support.InternalNoteAdded','SupportTicket','1','SUP-2026-000001','::1','2026-11-26 12:14:23.408480'),(59,'SuperAdmin',5,'support.test@kini-test.test','Support.Replied','SupportTicket','1','SUP-2026-000001','::1','2026-11-26 12:14:23.489095'),(60,'SuperAdmin',3,'admin.test@kini-test.test','Announcement.Created','Announcement','1','Draft: TEST: Basic plan notice <i>x</i>','::1','2026-11-26 12:14:43.837430'),(61,'SuperAdmin',3,'admin.test@kini-test.test','Announcement.Published','Announcement','1','TEST: Basic plan notice <i>x</i>','::1','2026-11-26 12:14:43.933563'),(62,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','payments','Platform payment report (CSV); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:16:47.106642'),(63,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','payments','Platform payment report (XLSX); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:16:48.965409'),(64,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','payments','Platform payment report (PDF); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:16:49.126073'),(65,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','organizations','Organization report (CSV); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:16:49.163465'),(66,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','organizations','Organization report (XLSX); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:16:49.213785'),(67,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','organizations','Organization report (PDF); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:16:49.274653'),(68,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','payments','Platform payment report (CSV); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:16:49.345258'),(69,'SuperAdmin',4,'finance.test@kini-test.test','Report.Exported','Report','payments','Platform payment report (CSV); Date range: 2025-12-01 to 2026-11-26 (UTC)','::1','2026-11-26 12:17:00.460703'),(70,'SuperAdmin',5,'support.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-26 12:20:33.672721'),(71,'SuperAdmin',5,'support.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-26 12:20:47.969608'),(72,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-26 12:26:38.309014'),(73,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-26 12:26:38.455121'),(74,'SuperAdmin',2,NULL,'PlatformSettings.Updated','PlatformSettings','maintenance','Section: maintenance','::1','2026-11-26 12:27:07.469009'),(75,'SuperAdmin',2,NULL,'PlatformSettings.Updated','PlatformSettings','maintenance','Section: maintenance','::1','2026-11-26 12:27:22.702236'),(76,'SuperAdmin',5,'support.test@kini-test.test','Support.TicketResolved','SupportTicket','1','SUP-2026-000001: Resolved','::1','2026-11-26 12:27:56.423197'),(77,'OrganizationAdmin',NULL,'owner.a@kini-test.test','Support.TicketReopened','SupportTicket','1','SUP-2026-000001 by organization','::1','2026-11-26 12:27:56.557890'),(78,'SuperAdmin',5,'support.test@kini-test.test','Support.Replied','SupportTicket','1','SUP-2026-000001','::1','2026-11-26 14:05:33.337092'),(79,'OrganizationAdmin',NULL,NULL,'Subscription.CheckoutCreated','Organization','3','Test Institute A: Renewal Basic Monthly 1999.00 INR','::1','2026-11-26 15:06:11.565290'),(80,'System',NULL,'YOUPI','Payment.DetectedByYoupi','Organization','3','Test Institute A: SO-20261126-4F859459 1999.00 INR UTR …8901 (bank alert observed, not yet matched to a statement)','::1','2026-11-26 15:16:15.900916'),(81,'SuperAdmin',4,NULL,'Payment.Verified','Organization','3','Test Institute A: SO-20261126-4F859459 1999.00 INR UTR …8901','::1','2026-11-26 15:17:14.071760'),(82,'SuperAdmin',4,NULL,'Subscription.Renewed','Organization','3','Test Institute A: Basic Monthly until 2027-01-26','::1','2026-11-26 15:17:14.216163'),(83,'System',NULL,NULL,'Invoice.Generated','Organization','3','KINI-2026-00002 for Test Institute A: 1999.00 INR','::1','2026-11-26 15:17:14.353051'),(84,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong password','::1','2026-11-26 15:33:19.141779'),(85,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong password','::1','2026-11-26 15:33:28.121974'),(86,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong password','::1','2026-11-26 15:33:31.665333'),(87,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong password','::1','2026-11-26 15:33:59.027407'),(88,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-26 15:36:40.422669'),(89,'SuperAdmin',1,'admin@talentsphere.com','SignIn.LockedOut',NULL,NULL,'Wrong authenticator code; locked for 15 minutes','::1','2026-11-26 15:37:13.550657'),(90,'SuperAdmin',2,NULL,'Organization.YoupiMerchantLinked','Organization','3','Test Institute A: YOUPI merchant 177400a1-24f0-4455-aa55-8e5e95553411 collecting into inst-a-test@testupi','::1','2026-11-26 15:59:27.654012'),(91,'SuperAdmin',2,NULL,'Organization.YoupiMerchantLinked','Organization','4','Test Institute B: YOUPI merchant d2df9b23-1f22-49a6-bb4f-9e427a8fabb3 collecting into inst-b-test@testupi','::1','2026-11-26 15:59:52.819282'),(92,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-27 07:11:24.080378'),(93,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-27 07:11:47.508064'),(94,'Anonymous',NULL,'kadivetinarendra2104@gmail.com','Organization.Applied','Organization','5','1000coder applied to join','::1','2026-11-27 08:10:12.235906'),(95,'Applicant',NULL,'kadivetinarendra2104@gmail.com','Subscription.CheckoutCreated','Organization','5','1000coder: New Basic Monthly 1999.00 INR','::1','2026-11-27 08:10:19.958784'),(96,'Anonymous',NULL,'naninarendra2000@gmail.com','Organization.Applied','Organization','6','1000coder applied to join','::1','2026-11-27 09:45:26.141333'),(97,'Applicant',NULL,'naninarendra2000@gmail.com','Subscription.TrialRequested','Organization','6','1000coder: Trial Basic Trial 0.00 INR','::1','2026-11-27 09:45:30.811249'),(98,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-27 09:47:32.504842'),(99,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-27 09:47:32.632457'),(100,'Anonymous',NULL,'nobody.check@kini-test.test','SignIn.Failed',NULL,NULL,'Unknown email','::1','2026-11-27 09:58:58.305389'),(101,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-27 10:03:29.497221'),(102,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-27 10:03:49.882157'),(103,'SuperAdmin',1,NULL,'Organization.Approved','Organization','6','1000coder','::1','2026-11-27 10:04:14.231922'),(104,'SuperAdmin',1,NULL,'Subscription.TrialStarted','Organization','6','1000coder: Basic Trial until 2026-12-11','::1','2026-11-27 10:04:15.484634'),(105,'OrganizationOwner',NULL,'naninarendra2000@gmail.com','Organization.OwnerActivated','Organization','6','1000coder','::1','2026-11-27 10:06:23.195181'),(106,'Anonymous',NULL,'kadivetinarendra204@gmail.com','Organization.Applied','Organization','7','itschool applied to join','::1','2026-11-27 10:08:36.448688'),(107,'Applicant',NULL,'kadivetinarendra204@gmail.com','Subscription.CheckoutCreated','Organization','7','itschool: New Professional Monthly 4999.00 INR','::1','2026-11-27 10:08:40.650087'),(108,'Anonymous',NULL,'kadivetinarendra20@gmail.com','Organization.Applied','Organization','8','1000coderwrrr applied to join','::1','2026-11-27 10:18:59.795943'),(109,'Applicant',NULL,'kadivetinarendra20@gmail.com','Subscription.CheckoutCreated','Organization','8','1000coderwrrr: New Professional Monthly 4999.00 INR','::1','2026-11-27 10:19:03.743567'),(110,'Anonymous',NULL,'kadivetinarendra24@gmail.com','Organization.Applied','Organization','9','itschool applied to join','::1','2026-11-27 10:23:34.783395'),(111,'Applicant',NULL,'kadivetinarendra24@gmail.com','Subscription.CheckoutCreated','Organization','9','itschool: New Professional Monthly 4999.00 INR','::1','2026-11-27 10:23:38.734347'),(112,'Anonymous',NULL,'kadivetinarendra214@gmail.com','Organization.Applied','Organization','10','1000coder12 applied to join','::1','2026-11-27 10:37:04.628147'),(113,'Applicant',NULL,'kadivetinarendra214@gmail.com','Subscription.CheckoutCreated','Organization','10','1000coder12: New Professional Monthly 4999.00 INR','::1','2026-11-27 10:37:07.768023'),(114,'Anonymous',NULL,'website.template@kini-test.test','Organization.Applied','Organization','11','Website Template Test Institute applied to join','::1','2026-11-27 10:42:42.001639'),(115,'Applicant',NULL,'website.template@kini-test.test','Subscription.TrialRequested','Organization','11','Website Template Test Institute: Trial Professional Trial 0.00 INR','::1','2026-11-27 10:42:44.368103'),(116,'SuperAdmin',2,NULL,'Organization.WebsiteAddressChanged','Organization','3','Test Institute A: (none) -> test-institute-a','::1','2026-11-27 10:54:06.983882'),(117,'SuperAdmin',2,NULL,'Organization.WebsiteAddressChanged','Organization','4','Test Institute B: (none) -> test-institute-b','::1','2026-11-27 10:54:07.387253'),(118,'SuperAdmin',2,NULL,'Organization.WebsiteAddressChanged','Organization','3','Test Institute A: test-institute-a -> test-academy-a','::1','2026-11-27 10:56:49.972342'),(119,'SuperAdmin',2,NULL,'Organization.WebsiteTakenOffline','Organization','4','Test Institute B: Smoke test of take-offline','::1','2026-11-27 10:56:50.329016'),(120,'SuperAdmin',2,NULL,'Organization.WebsiteRestored','Organization','4','Test Institute B','::1','2026-11-27 10:56:50.418003'),(121,'SuperAdmin',2,NULL,'Organization.WebsiteAddressChanged','Organization','3','Test Institute A: test-academy-a -> test-institute-a','::1','2026-11-27 10:57:16.638882'),(122,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 05:33:10.932717'),(123,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 05:33:27.996652'),(124,'SuperAdmin',1,NULL,'PlatformSettings.Updated','PlatformSettings','general','Section: general','::1','2026-11-28 05:34:41.044957'),(125,'SuperAdmin',1,NULL,'PlatformSettings.Updated','PlatformSettings','branding','Section: branding','::1','2026-11-28 05:36:09.917370'),(126,'SuperAdmin',1,NULL,'PlatformSettings.Updated','PlatformSettings','branding','Section: branding','::1','2026-11-28 05:36:19.544261'),(127,'SuperAdmin',1,NULL,'PaymentSettings.Updated','PlatformPaymentSettings','1','Changed: UPI QR code','::1','2026-11-28 05:39:27.488682'),(128,'SuperAdmin',1,NULL,'PaymentSettings.Updated','PlatformPaymentSettings','1','Changed: UPI ID','::1','2026-11-28 05:40:09.062430'),(129,'Anonymous',NULL,'venkatkadiveti0206@gmail.com','Organization.Applied','Organization','12','pirnavcoders applied to join','::1','2026-11-28 05:43:15.059715'),(130,'Applicant',NULL,'venkatkadiveti0206@gmail.com','Subscription.CheckoutCreated','Organization','12','pirnavcoders: New Basic Monthly 1999.00 INR','::1','2026-11-28 05:43:19.512102'),(131,'Applicant',NULL,'venkatkadiveti0206@gmail.com','Payment.Submitted','Organization','12','pirnavcoders: SO-20261128-7962F71A 1999.00 INR','::1','2026-11-28 06:08:21.033260'),(132,'SuperAdmin',1,NULL,'Organization.Approved','Organization','12','pirnavcoders','::1','2026-11-28 06:09:06.366871'),(133,'SuperAdmin',1,NULL,'Organization.Updated','Organization','12','pirnavcoders: changed email','::1','2026-11-28 06:10:40.090123'),(134,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 06:10:51.124402'),(135,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 06:11:45.768497'),(136,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 06:12:47.156066'),(137,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 06:13:32.553625'),(138,'SuperAdmin',1,NULL,'Organization.Approved','Organization','5','1000coder','::1','2026-11-28 06:14:31.789458'),(139,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','5','1000coder','::1','2026-11-28 06:15:13.807420'),(140,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 10:46:54.248437'),(141,'OrganizationAdmin',NULL,NULL,'Subscription.CheckoutCreated','Organization','1','KINI: New Basic Monthly 1999.00 INR','::1','2026-11-28 10:49:14.086118'),(142,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','3','Test Institute A (user 3)','::1','2026-11-28 15:43:10.447351'),(143,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','4','Test Institute B (user 4)','::1','2026-11-28 15:43:11.304509'),(144,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','4','Test Institute B (user 4)','::1','2026-11-28 15:43:31.589131'),(145,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 16:01:54.103358'),(146,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong authenticator code','::1','2026-11-28 16:02:12.919912'),(147,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong authenticator code','::1','2026-11-28 16:02:49.622531'),(148,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 16:04:09.781535'),(149,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 16:04:26.238689'),(150,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','5','1000coder','::1','2026-11-28 16:05:20.226478'),(151,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 16:07:40.186580'),(152,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','5','1000coder','::1','2026-11-28 16:07:54.135382'),(153,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','5','1000coder','::1','2026-11-28 16:08:43.338346'),(154,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','5','1000coder','::1','2026-11-28 16:12:24.479538'),(155,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 16:30:26.812176'),(156,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 16:32:28.910398'),(157,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 16:32:30.389683'),(158,'SuperAdmin',2,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 16:32:30.747175'),(159,'SuperAdmin',2,NULL,'Organization.ActivationResent','Organization','5','1000coder','::1','2026-11-28 16:32:35.545457'),(160,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 16:34:05.818406'),(161,'SuperAdmin',3,'admin.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 16:38:24.298891'),(162,'SuperAdmin',3,'admin.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 16:38:25.192659'),(163,'SuperAdmin',4,'finance.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 16:38:25.782871'),(164,'SuperAdmin',4,'finance.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 16:38:25.825588'),(165,'SuperAdmin',5,'support.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 16:38:26.329622'),(166,'SuperAdmin',5,'support.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 16:38:26.379433'),(167,'SuperAdmin',6,'auditor.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 16:38:27.004075'),(168,'SuperAdmin',6,'auditor.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 16:38:30.050872'),(169,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','5','1000coder','::1','2026-11-28 16:38:38.073439'),(170,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 16:38:51.807645'),(171,'Anonymous',NULL,'venkatkadiveti0206@gmail.com','Organization.Applied','Organization','13','1000coders applied to join','::1','2026-11-28 17:25:18.258382'),(172,'Applicant',NULL,'venkatkadiveti0206@gmail.com','Subscription.CheckoutCreated','Organization','13','1000coders: New Professional Monthly 4999.00 INR','::1','2026-11-28 17:25:22.934790'),(173,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 17:26:27.291740'),(174,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 17:27:41.173449'),(175,'SuperAdmin',1,NULL,'Organization.Updated','Organization','12','pirnavcoders: changed type','::1','2026-11-28 17:28:52.119146'),(176,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 17:29:01.469016'),(177,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','12','pirnavcoders','::1','2026-11-28 17:29:50.443681'),(178,'Anonymous',NULL,'kadivetinarendra0206@gmail.com','Organization.Applied','Organization','14','nanicoders applied to join','::1','2026-11-28 17:44:29.221336'),(179,'Applicant',NULL,'kadivetinarendra0206@gmail.com','Subscription.TrialRequested','Organization','14','nanicoders: Trial Professional Trial 0.00 INR','::1','2026-11-28 17:44:33.621356'),(180,'SuperAdmin',1,NULL,'Organization.Approved','Organization','14','nanicoders','::1','2026-11-28 17:44:51.518748'),(181,'SuperAdmin',1,NULL,'Subscription.TrialStarted','Organization','14','nanicoders: Professional Trial until 2026-12-12','::1','2026-11-28 17:44:52.458225'),(182,'SuperAdmin',1,NULL,'Organization.Updated','Organization','14','nanicoders: changed email','::1','2026-11-28 17:46:27.325367'),(183,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','14','nanicoders','::1','2026-11-28 17:46:51.170171'),(184,'SuperAdmin',1,NULL,'Organization.Updated','Organization','14','nanicoders: changed email','::1','2026-11-28 17:48:19.031780'),(185,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','14','nanicoders','::1','2026-11-28 17:48:25.615192'),(186,'SuperAdmin',1,NULL,'Organization.ActivationResent','Organization','14','nanicoders','::1','2026-11-28 17:49:11.182359'),(187,'SuperAdmin',1,'admin@talentsphere.com','SignOut',NULL,NULL,NULL,'::1','2026-11-28 17:52:06.615721'),(188,'OrganizationOwner',NULL,'thallapakaamani@gmail.com','Organization.OwnerActivated','Organization','14','nanicoders','::1','2026-11-28 17:53:00.464796'),(189,'Organization',NULL,NULL,'Organization.WebsiteAddressSet','Organization','14','nanicoders: nanicode (user 14)','::1','2026-11-28 17:56:59.791739'),(190,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','14','nanicoders (user 14)','::1','2026-11-28 17:57:17.243758'),(191,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','14','nanicoders (user 14)','::1','2026-11-28 17:58:12.008645'),(192,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-28 19:00:35.790271'),(193,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-28 19:00:48.163370'),(194,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-29 01:07:32.911203'),(195,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-29 01:07:33.035833'),(196,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-29 04:44:01.522056'),(197,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-29 04:44:41.945333'),(198,'SuperAdmin',2,NULL,'PlatformUser.Created','SuperAdmin','7','probe.adduser@kini-test.test','::1','2026-11-29 04:47:49.957825'),(199,'SuperAdmin',2,NULL,'PlatformUser.RolesChanged','SuperAdmin','7','probe.adduser@kini-test.test: +PLATFORM_SUPPORT −. Initial roles','::1','2026-11-29 04:47:50.286901'),(200,'SuperAdmin',2,NULL,'PlatformUser.Created','SuperAdmin','8','probe.ui@kini-test.test','::1','2026-11-29 04:49:14.975624'),(201,'SuperAdmin',2,NULL,'PlatformUser.RolesChanged','SuperAdmin','8','probe.ui@kini-test.test: +PLATFORM_SUPPORT −. Initial roles','::1','2026-11-29 04:49:15.155613'),(202,'SuperAdmin',1,NULL,'PlatformUser.Created','SuperAdmin','9','naninarendra2000@gmail.com','::1','2026-11-29 04:54:08.693932'),(203,'SuperAdmin',1,NULL,'PlatformUser.RolesChanged','SuperAdmin','9','naninarendra2000@gmail.com: +PLATFORM_AUDITOR −. Initial roles','::1','2026-11-29 04:54:08.860070'),(204,'SuperAdmin',9,'naninarendra2000@gmail.com','Password.ResetRequested',NULL,NULL,'Reset code emailed','::1','2026-11-29 04:55:00.550175'),(205,'SuperAdmin',9,'naninarendra2000@gmail.com','Password.Reset',NULL,NULL,'Password reset with emailed code','::1','2026-11-29 04:57:19.238742'),(206,'SuperAdmin',9,'naninarendra2000@gmail.com','SignIn.MfaSetupRequired',NULL,NULL,'Signed in with password; two-step sign-in not set up yet','::1','2026-11-29 04:57:31.954505'),(207,'SuperAdmin',9,'naninarendra2000@gmail.com','Mfa.SetupStarted',NULL,NULL,NULL,'::1','2026-11-29 04:57:32.225690'),(208,'SuperAdmin',9,'naninarendra2000@gmail.com','Mfa.SetupCodeRejected',NULL,NULL,NULL,'::1','2026-11-29 04:58:13.043051'),(209,'SuperAdmin',9,'naninarendra2000@gmail.com','Mfa.Enabled',NULL,NULL,'Authenticator app confirmed','::1','2026-11-29 04:59:51.578106'),(210,'OrganizationAdmin',NULL,'chinnilahari1225@gmail.com','Support.TicketCreated','SupportTicket','2','SUP-2026-000002: test 21 (Low)','::1','2026-11-29 06:11:59.991183'),(211,'SuperAdmin',1,'admin@talentsphere.com','Support.Replied','SupportTicket','2','SUP-2026-000002','::1','2026-11-29 06:12:25.639050'),(212,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','3','Test Institute A (user 3)','::1','2026-11-29 07:33:14.467863'),(213,'SuperAdmin',9,'naninarendra2000@gmail.com','Password.ResetRequested',NULL,NULL,'Reset code emailed','::1','2026-11-30 01:52:53.913289'),(214,'SuperAdmin',9,'naninarendra2000@gmail.com','Password.ResetCodeRejected',NULL,NULL,NULL,'::1','2026-11-30 01:55:34.200278'),(215,'SuperAdmin',9,'naninarendra2000@gmail.com','Password.ResetRequested',NULL,NULL,'Reset code emailed','::1','2026-11-30 01:57:09.777610'),(216,'SuperAdmin',9,'naninarendra2000@gmail.com','Password.Reset',NULL,NULL,'Password reset with emailed code','::1','2026-11-30 01:58:57.667898'),(217,'SuperAdmin',9,'naninarendra2000@gmail.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-30 01:59:07.748073'),(218,'SuperAdmin',9,'naninarendra2000@gmail.com','SignIn.Failed',NULL,NULL,'Wrong authenticator code','::1','2026-11-30 01:59:43.162056'),(219,'SuperAdmin',9,'naninarendra2000@gmail.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-30 02:00:13.749419'),(220,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','3','Test Institute A (user 3)','::1','2026-11-30 10:20:06.866776'),(221,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','3','Test Institute A (user 3)','::1','2026-11-30 10:20:13.209474'),(222,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-30 10:47:43.186715'),(223,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-30 10:47:43.288816'),(224,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong password','::1','2026-11-30 16:41:22.289616'),(225,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong password','::1','2026-11-30 16:41:34.426328'),(226,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Failed',NULL,NULL,'Wrong password','::1','2026-11-30 16:41:48.096909'),(227,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-30 16:42:03.666069'),(228,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-30 16:46:43.323494'),(229,'SuperAdmin',3,'admin.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-30 16:52:18.343604'),(230,'SuperAdmin',3,'admin.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-30 16:52:18.557628'),(231,'SuperAdmin',4,'finance.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-11-30 17:30:29.170483'),(232,'SuperAdmin',4,'finance.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-11-30 17:30:30.373570'),(233,'SuperAdmin',1,'admin@talentsphere.com','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-12-03 08:20:09.498105'),(234,'SuperAdmin',1,'admin@talentsphere.com','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-12-03 08:21:13.121267'),(235,'SuperAdmin',1,NULL,'PlatformSettings.LogoUpdated','PlatformSettings','branding',NULL,'::1','2026-12-03 08:25:37.271174'),(236,'SuperAdmin',1,NULL,'PlatformSettings.Updated','PlatformSettings','branding','Section: branding','::1','2026-12-03 08:25:41.188844'),(237,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.PasswordAccepted',NULL,NULL,'Waiting for authenticator code','::1','2026-12-03 08:34:11.613638'),(238,'SuperAdmin',2,'sa.test@kini-test.test','SignIn.Succeeded',NULL,NULL,'Password and authenticator code','::1','2026-12-03 08:34:11.936233'),(239,'Organization',NULL,NULL,'Organization.WebsiteAddressSet','Organization','1','KINI: kin (user 1)','::1','2026-12-05 06:08:02.795333'),(240,'Organization',NULL,NULL,'Organization.WebsitePublished','Organization','1','KINI (user 1)','::1','2026-12-05 06:08:16.529672');
/*!40000 ALTER TABLE `platformauditlogs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformemailoutbox`
--

DROP TABLE IF EXISTS `platformemailoutbox`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformemailoutbox` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `ToEmail` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Subject` varchar(250) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `HtmlBody` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DedupKey` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Attempts` int NOT NULL,
  `NextAttemptAt` datetime(6) NOT NULL,
  `LastError` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `SentAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_PlatformEmailOutbox_DedupKey` (`DedupKey`),
  KEY `IX_PlatformEmailOutbox_Status_NextAttemptAt` (`Status`,`NextAttemptAt`)
) ENGINE=InnoDB AUTO_INCREMENT=89 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformemailoutbox`
--

LOCK TABLES `platformemailoutbox` WRITE;
/*!40000 ALTER TABLE `platformemailoutbox` DISABLE KEYS */;
INSERT INTO `platformemailoutbox` VALUES (1,'admin@talentsphere.com','New institute waiting for approval: Test Institute A','<p>Test Institute A (Testville) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:applied:sa:1','Failed',0,'2026-11-26 12:04:45.708103','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:04:45.708147',NULL),(2,'sa.test@kini-test.test','New institute waiting for approval: Test Institute A','<p>Test Institute A (Testville) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:applied:sa:2','Failed',0,'2026-11-26 12:04:45.762094','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:04:45.762095',NULL),(3,'admin.test@kini-test.test','New institute waiting for approval: Test Institute A','<p>Test Institute A (Testville) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:applied:sa:3','Failed',0,'2026-11-26 12:04:45.787365','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:04:45.787367',NULL),(4,'admin@talentsphere.com','Institute approved: Test Institute A','<p>Test Institute A (ORG-0003) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/3\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:approved:202611261205:sa:1','Failed',0,'2026-11-26 12:05:58.016724','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:05:58.016725',NULL),(5,'sa.test@kini-test.test','Institute approved: Test Institute A','<p>Test Institute A (ORG-0003) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/3\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:approved:202611261205:sa:2','Failed',0,'2026-11-26 12:05:58.027936','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:05:58.027936',NULL),(6,'admin.test@kini-test.test','Institute approved: Test Institute A','<p>Test Institute A (ORG-0003) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/3\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:approved:202611261205:sa:3','Failed',0,'2026-11-26 12:05:58.039372','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:05:58.039374',NULL),(7,'support.test@kini-test.test','Institute approved: Test Institute A','<p>Test Institute A (ORG-0003) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/3\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:approved:202611261205:sa:5','Failed',0,'2026-11-26 12:05:58.054731','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:05:58.054732',NULL),(8,'auditor.test@kini-test.test','Institute approved: Test Institute A','<p>Test Institute A (ORG-0003) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/3\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:3:approved:202611261205:sa:6','Failed',0,'2026-11-26 12:05:58.065710','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:05:58.065711',NULL),(9,'admin@talentsphere.com','Payment to verify: Test Institute A','<p>SO-20261126-290508AA &#183; Basic &#183; ₹1,999.00</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:1:submitted:sa:1','Failed',0,'2026-11-26 12:10:03.479585','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:10:03.479586',NULL),(10,'sa.test@kini-test.test','Payment to verify: Test Institute A','<p>SO-20261126-290508AA &#183; Basic &#183; ₹1,999.00</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:1:submitted:sa:2','Failed',0,'2026-11-26 12:10:03.488905','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:10:03.488906',NULL),(11,'finance.test@kini-test.test','Payment to verify: Test Institute A','<p>SO-20261126-290508AA &#183; Basic &#183; ₹1,999.00</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:1:submitted:sa:4','Failed',0,'2026-11-26 12:10:03.509038','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:10:03.509038',NULL),(12,'admin@talentsphere.com','New High ticket from Test Institute A','<p>SUP-2026-000001: TEST A: invoice not visible &lt;b&gt;bold?&lt;/b&gt;</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:created:sa:1','Failed',0,'2026-11-26 12:13:50.471133','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:13:50.471135',NULL),(13,'sa.test@kini-test.test','New High ticket from Test Institute A','<p>SUP-2026-000001: TEST A: invoice not visible &lt;b&gt;bold?&lt;/b&gt;</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:created:sa:2','Failed',0,'2026-11-26 12:13:50.480745','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:13:50.480745',NULL),(14,'admin.test@kini-test.test','New High ticket from Test Institute A','<p>SUP-2026-000001: TEST A: invoice not visible &lt;b&gt;bold?&lt;/b&gt;</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:created:sa:3','Failed',0,'2026-11-26 12:13:50.495038','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:13:50.495039',NULL),(15,'support.test@kini-test.test','New High ticket from Test Institute A','<p>SUP-2026-000001: TEST A: invoice not visible &lt;b&gt;bold?&lt;/b&gt;</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:created:sa:5','Failed',0,'2026-11-26 12:13:50.510041','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:13:50.510042',NULL),(16,'owner.a@kini-test.test','New reply on SUP-2026-000001','<p>Hi, we are checking your invoice. &lt;script&gt;x&lt;/script&gt;</p><p><a href=\"http://localhost:5173/organization/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:msg:2:org:3','Failed',0,'2026-11-26 12:14:23.488998','Cancelled: local Phase 6 browser test, never sent','2026-11-26 12:14:23.488999',NULL),(17,'owner.a@kini-test.test','SUP-2026-000001 resolved','<p>Invoice now visible after verification.</p><p><a href=\"http://localhost:5173/organization/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:resolved:0:org:3','Sent',1,'2026-11-26 12:27:56.402685',NULL,'2026-11-26 12:27:56.402714','2026-11-26 12:30:51.931615'),(18,'admin@talentsphere.com','SUP-2026-000001 reopened','<p>Test Institute A reopened the ticket: Still missing the PDF.</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:reopen:1:sa:1','Sent',1,'2026-11-26 12:27:56.576910',NULL,'2026-11-26 12:27:56.576911','2026-11-26 12:30:55.781773'),(19,'sa.test@kini-test.test','SUP-2026-000001 reopened','<p>Test Institute A reopened the ticket: Still missing the PDF.</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:reopen:1:sa:2','Sent',1,'2026-11-26 12:27:56.583240',NULL,'2026-11-26 12:27:56.583240','2026-11-26 12:30:59.362126'),(20,'admin.test@kini-test.test','SUP-2026-000001 reopened','<p>Test Institute A reopened the ticket: Still missing the PDF.</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:reopen:1:sa:3','Sent',1,'2026-11-26 12:27:56.589985',NULL,'2026-11-26 12:27:56.589985','2026-11-26 12:31:02.994938'),(21,'support.test@kini-test.test','SUP-2026-000001 reopened','<p>Test Institute A reopened the ticket: Still missing the PDF.</p><p><a href=\"http://localhost:5173/super-admin/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:reopen:1:sa:5','Sent',1,'2026-11-26 12:27:56.599896',NULL,'2026-11-26 12:27:56.599897','2026-11-26 12:31:07.009947'),(22,'owner.a@kini-test.test','New reply on SUP-2026-000001','<p>hii</p><p><a href=\"http://localhost:5173/organization/support/1\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:1:msg:7:org:3','Sent',1,'2026-11-26 14:05:33.332085',NULL,'2026-11-26 14:05:33.332158','2026-11-26 14:06:19.233495'),(23,'admin@talentsphere.com','Payment to verify: Test Institute A','<p>SO-20261126-4F859459 &#183; Basic &#183; ₹1,999.00 &#183; detected by YOUPI</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:submitted:sa:1','Failed',0,'2026-11-26 15:16:17.022066','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:16:17.022133',NULL),(24,'sa.test@kini-test.test','Payment to verify: Test Institute A','<p>SO-20261126-4F859459 &#183; Basic &#183; ₹1,999.00 &#183; detected by YOUPI</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:submitted:sa:2','Failed',0,'2026-11-26 15:16:17.110410','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:16:17.110412',NULL),(25,'finance.test@kini-test.test','Payment to verify: Test Institute A','<p>SO-20261126-4F859459 &#183; Basic &#183; ₹1,999.00 &#183; detected by YOUPI</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:submitted:sa:4','Failed',0,'2026-11-26 15:16:17.138105','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:16:17.138106',NULL),(26,'admin@talentsphere.com','Subscription renewed: Test Institute A','<p>Basic renewed (₹1,999.00).</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:renewed:sa:1','Failed',0,'2026-11-26 15:17:17.360924','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:17:17.360924',NULL),(27,'sa.test@kini-test.test','Subscription renewed: Test Institute A','<p>Basic renewed (₹1,999.00).</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:renewed:sa:2','Failed',0,'2026-11-26 15:17:17.368599','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:17:17.368600',NULL),(28,'admin.test@kini-test.test','Subscription renewed: Test Institute A','<p>Basic renewed (₹1,999.00).</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:renewed:sa:3','Failed',0,'2026-11-26 15:17:17.381288','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:17:17.381288',NULL),(29,'finance.test@kini-test.test','Subscription renewed: Test Institute A','<p>Basic renewed (₹1,999.00).</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:renewed:sa:4','Failed',0,'2026-11-26 15:17:17.389526','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:17:17.389526',NULL),(30,'support.test@kini-test.test','Subscription renewed: Test Institute A','<p>Basic renewed (₹1,999.00).</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:renewed:sa:5','Failed',0,'2026-11-26 15:17:17.399669','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:17:17.399670',NULL),(31,'auditor.test@kini-test.test','Subscription renewed: Test Institute A','<p>Basic renewed (₹1,999.00).</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:2:renewed:sa:6','Failed',0,'2026-11-26 15:17:17.409927','Cancelled: local YOUPI stage 2 test, never sent','2026-11-26 15:17:17.409928',NULL),(32,'admin@talentsphere.com','New institute waiting for approval: 1000coder','<p>1000coder (srikalhasti) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:applied:sa:1','Sent',1,'2026-11-27 08:10:12.675828',NULL,'2026-11-27 08:10:12.675881','2026-11-27 08:10:51.211784'),(33,'sa.test@kini-test.test','New institute waiting for approval: 1000coder','<p>1000coder (srikalhasti) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:applied:sa:2','Sent',1,'2026-11-27 08:10:12.743047',NULL,'2026-11-27 08:10:12.743048','2026-11-27 08:10:55.730488'),(34,'admin.test@kini-test.test','New institute waiting for approval: 1000coder','<p>1000coder (srikalhasti) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:applied:sa:3','Sent',1,'2026-11-27 08:10:12.793834',NULL,'2026-11-27 08:10:12.793835','2026-11-27 08:10:59.698994'),(35,'admin@talentsphere.com','New institute waiting for approval: 1000coder','<p>1000coder (srikalhasti) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:applied:sa:1','Sent',1,'2026-11-27 09:45:26.214105',NULL,'2026-11-27 09:45:26.214106','2026-11-27 09:46:14.243744'),(36,'sa.test@kini-test.test','New institute waiting for approval: 1000coder','<p>1000coder (srikalhasti) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:applied:sa:2','Sent',1,'2026-11-27 09:45:26.224604',NULL,'2026-11-27 09:45:26.224604','2026-11-27 09:46:18.144969'),(37,'admin.test@kini-test.test','New institute waiting for approval: 1000coder','<p>1000coder (srikalhasti) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:applied:sa:3','Sent',1,'2026-11-27 09:45:26.242004',NULL,'2026-11-27 09:45:26.242004','2026-11-27 09:46:21.875255'),(38,'admin@talentsphere.com','Institute approved: 1000coder','<p>1000coder (ORG-0006) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/6\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:approved:202611271004:sa:1','Sent',1,'2026-11-27 10:04:20.358397',NULL,'2026-11-27 10:04:20.358398','2026-11-27 10:04:28.463552'),(39,'sa.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0006) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/6\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:approved:202611271004:sa:2','Sent',1,'2026-11-27 10:04:20.410351',NULL,'2026-11-27 10:04:20.410353','2026-11-27 10:04:32.448504'),(40,'admin.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0006) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/6\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:approved:202611271004:sa:3','Sent',1,'2026-11-27 10:04:20.471222',NULL,'2026-11-27 10:04:20.471224','2026-11-27 10:04:36.102627'),(41,'support.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0006) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/6\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:approved:202611271004:sa:5','Sent',1,'2026-11-27 10:04:20.538953',NULL,'2026-11-27 10:04:20.538957','2026-11-27 10:04:40.304698'),(42,'auditor.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0006) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/6\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:6:approved:202611271004:sa:6','Sent',1,'2026-11-27 10:04:20.581959',NULL,'2026-11-27 10:04:20.581964','2026-11-27 10:04:46.594017'),(43,'admin@talentsphere.com','New institute waiting for approval: itschool','<p>itschool (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:7:applied:sa:1','Sent',1,'2026-11-27 10:08:36.498714',NULL,'2026-11-27 10:08:36.498715','2026-11-27 10:08:50.854516'),(44,'sa.test@kini-test.test','New institute waiting for approval: itschool','<p>itschool (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:7:applied:sa:2','Sent',1,'2026-11-27 10:08:36.512893',NULL,'2026-11-27 10:08:36.512894','2026-11-27 10:08:56.948560'),(45,'admin.test@kini-test.test','New institute waiting for approval: itschool','<p>itschool (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:7:applied:sa:3','Sent',1,'2026-11-27 10:08:36.529543',NULL,'2026-11-27 10:08:36.529543','2026-11-27 10:09:01.253498'),(46,'admin@talentsphere.com','New institute waiting for approval: 1000coderwrrr','<p>1000coderwrrr (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:8:applied:sa:1','Sent',1,'2026-11-27 10:18:59.878040',NULL,'2026-11-27 10:18:59.878041','2026-11-27 10:19:06.147397'),(47,'sa.test@kini-test.test','New institute waiting for approval: 1000coderwrrr','<p>1000coderwrrr (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:8:applied:sa:2','Sent',1,'2026-11-27 10:18:59.891356',NULL,'2026-11-27 10:18:59.891358','2026-11-27 10:19:09.725517'),(48,'admin.test@kini-test.test','New institute waiting for approval: 1000coderwrrr','<p>1000coderwrrr (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:8:applied:sa:3','Sent',1,'2026-11-27 10:18:59.912911',NULL,'2026-11-27 10:18:59.912912','2026-11-27 10:19:13.722227'),(49,'admin@talentsphere.com','New institute waiting for approval: itschool','<p>itschool (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:9:applied:sa:1','Sent',1,'2026-11-27 10:23:34.860717',NULL,'2026-11-27 10:23:34.860718','2026-11-28 16:32:37.165241'),(50,'sa.test@kini-test.test','New institute waiting for approval: itschool','<p>itschool (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:9:applied:sa:2','Sent',1,'2026-11-27 10:23:34.886651',NULL,'2026-11-27 10:23:34.886652','2026-11-28 16:32:41.606899'),(51,'admin.test@kini-test.test','New institute waiting for approval: itschool','<p>itschool (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:9:applied:sa:3','Sent',1,'2026-11-27 10:23:34.916895',NULL,'2026-11-27 10:23:34.916896','2026-11-28 16:32:45.718634'),(52,'admin@talentsphere.com','New institute waiting for approval: 1000coder12','<p>1000coder12 (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:10:applied:sa:1','Sent',1,'2026-11-27 10:37:04.975027',NULL,'2026-11-27 10:37:04.975137','2026-11-28 16:32:49.574584'),(53,'sa.test@kini-test.test','New institute waiting for approval: 1000coder12','<p>1000coder12 (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:10:applied:sa:2','Sent',1,'2026-11-27 10:37:05.048186',NULL,'2026-11-27 10:37:05.048186','2026-11-28 16:32:53.308253'),(54,'admin.test@kini-test.test','New institute waiting for approval: 1000coder12','<p>1000coder12 (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:10:applied:sa:3','Sent',1,'2026-11-27 10:37:05.091750',NULL,'2026-11-27 10:37:05.091751','2026-11-28 16:32:57.588511'),(55,'admin@talentsphere.com','New institute waiting for approval: Website Template Test Institute','<p>Website Template Test Institute (Mysuru) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:11:applied:sa:1','Sent',1,'2026-11-27 10:42:42.100443',NULL,'2026-11-27 10:42:42.100444','2026-11-28 16:33:01.707395'),(56,'sa.test@kini-test.test','New institute waiting for approval: Website Template Test Institute','<p>Website Template Test Institute (Mysuru) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:11:applied:sa:2','Sent',1,'2026-11-27 10:42:42.118372',NULL,'2026-11-27 10:42:42.118373','2026-11-28 16:33:05.679111'),(57,'admin.test@kini-test.test','New institute waiting for approval: Website Template Test Institute','<p>Website Template Test Institute (Mysuru) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:11:applied:sa:3','Sent',1,'2026-11-27 10:42:42.142634',NULL,'2026-11-27 10:42:42.142635','2026-11-28 16:33:09.684869'),(58,'admin@talentsphere.com','New institute waiting for approval: pirnavcoders','<p>pirnavcoders (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:applied:sa:1','Sent',1,'2026-11-28 05:43:15.396606',NULL,'2026-11-28 05:43:15.396681','2026-11-28 16:33:13.546419'),(59,'sa.test@kini-test.test','New institute waiting for approval: pirnavcoders','<p>pirnavcoders (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:applied:sa:2','Sent',1,'2026-11-28 05:43:15.470512',NULL,'2026-11-28 05:43:15.470513','2026-11-28 16:33:17.863904'),(60,'admin.test@kini-test.test','New institute waiting for approval: pirnavcoders','<p>pirnavcoders (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:applied:sa:3','Sent',1,'2026-11-28 05:43:15.509251',NULL,'2026-11-28 05:43:15.509251','2026-11-28 16:33:22.066390'),(61,'admin@talentsphere.com','Payment to verify: pirnavcoders','<p>SO-20261128-7962F71A &#183; Basic &#183; ₹1,999.00</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:3:submitted:sa:1','Sent',1,'2026-11-28 06:08:21.237648',NULL,'2026-11-28 06:08:21.237649','2026-11-28 16:33:25.899110'),(62,'sa.test@kini-test.test','Payment to verify: pirnavcoders','<p>SO-20261128-7962F71A &#183; Basic &#183; ₹1,999.00</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:3:submitted:sa:2','Sent',1,'2026-11-28 06:08:21.249798',NULL,'2026-11-28 06:08:21.249799','2026-11-28 16:33:29.843943'),(63,'finance.test@kini-test.test','Payment to verify: pirnavcoders','<p>SO-20261128-7962F71A &#183; Basic &#183; ₹1,999.00</p><p><a href=\"http://localhost:5173/super-admin/payments\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:payment:3:submitted:sa:4','Sent',1,'2026-11-28 06:08:21.277604',NULL,'2026-11-28 06:08:21.277606','2026-11-28 16:33:33.837568'),(64,'admin@talentsphere.com','Institute approved: pirnavcoders','<p>pirnavcoders (ORG-0012) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/12\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:approved:202611280609:sa:1','Sent',1,'2026-11-28 06:09:06.508645',NULL,'2026-11-28 06:09:06.508650','2026-11-28 16:33:37.947346'),(65,'sa.test@kini-test.test','Institute approved: pirnavcoders','<p>pirnavcoders (ORG-0012) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/12\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:approved:202611280609:sa:2','Sent',1,'2026-11-28 06:09:06.549479',NULL,'2026-11-28 06:09:06.549480','2026-11-28 16:33:42.022069'),(66,'admin.test@kini-test.test','Institute approved: pirnavcoders','<p>pirnavcoders (ORG-0012) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/12\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:approved:202611280609:sa:3','Sent',1,'2026-11-28 06:09:06.599713',NULL,'2026-11-28 06:09:06.599714','2026-11-28 16:33:46.527014'),(67,'support.test@kini-test.test','Institute approved: pirnavcoders','<p>pirnavcoders (ORG-0012) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/12\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:approved:202611280609:sa:5','Sent',1,'2026-11-28 06:09:06.669908',NULL,'2026-11-28 06:09:06.669909','2026-11-28 16:33:50.151130'),(68,'auditor.test@kini-test.test','Institute approved: pirnavcoders','<p>pirnavcoders (ORG-0012) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/12\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:12:approved:202611280609:sa:6','Sent',1,'2026-11-28 06:09:06.712060',NULL,'2026-11-28 06:09:06.712061','2026-11-28 16:33:53.573208'),(69,'admin@talentsphere.com','Institute approved: 1000coder','<p>1000coder (ORG-0005) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/5\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:approved:202611280614:sa:1','Sent',1,'2026-11-28 06:14:31.854780',NULL,'2026-11-28 06:14:31.854784','2026-11-28 16:34:57.704562'),(70,'sa.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0005) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/5\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:approved:202611280614:sa:2','Failed',0,'2026-11-28 06:14:31.896654','Cancelled on request: test address (.test), not deliverable','2026-11-28 06:14:31.896656',NULL),(71,'admin.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0005) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/5\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:approved:202611280614:sa:3','Failed',0,'2026-11-28 06:14:31.941220','Cancelled on request: test address (.test), not deliverable','2026-11-28 06:14:31.941222',NULL),(72,'support.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0005) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/5\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:approved:202611280614:sa:5','Failed',0,'2026-11-28 06:14:32.010757','Cancelled on request: test address (.test), not deliverable','2026-11-28 06:14:32.010758',NULL),(73,'auditor.test@kini-test.test','Institute approved: 1000coder','<p>1000coder (ORG-0005) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/5\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:5:approved:202611280614:sa:6','Failed',0,'2026-11-28 06:14:32.051749','Cancelled on request: test address (.test), not deliverable','2026-11-28 06:14:32.051750',NULL),(74,'admin@talentsphere.com','New institute waiting for approval: 1000coders','<p>1000coders (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:13:applied:sa:1','Sent',1,'2026-11-28 17:25:18.536889',NULL,'2026-11-28 17:25:18.536966','2026-11-28 17:25:32.874450'),(75,'admin@talentsphere.com','New institute waiting for approval: nanicoders','<p>nanicoders (city not given) registered and is waiting for approval.</p><p><a href=\"http://localhost:5173/super-admin/approvals\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:14:applied:sa:1','Sent',1,'2026-11-28 17:44:29.290215',NULL,'2026-11-28 17:44:29.290216','2026-11-28 17:44:38.762461'),(76,'admin@talentsphere.com','Institute approved: nanicoders','<p>nanicoders (ORG-0014) was approved.</p><p><a href=\"http://localhost:5173/super-admin/organizations/14\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:org:14:approved:202611281744:sa:1','Sent',1,'2026-11-28 17:44:56.419824',NULL,'2026-11-28 17:44:56.419825','2026-11-28 17:45:42.332746'),(77,'admin@talentsphere.com','New Low ticket from KINI','<p>SUP-2026-000002: test 21</p><p><a href=\"http://localhost:5173/super-admin/support/2\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:2:created:sa:1','Sent',1,'2026-11-29 06:12:00.643415',NULL,'2026-11-29 06:12:00.643471','2026-11-29 06:13:00.712872'),(78,'probe.adduser@kini-test.test','New Low ticket from KINI','<p>SUP-2026-000002: test 21</p><p><a href=\"http://localhost:5173/super-admin/support/2\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:2:created:sa:7','Sent',1,'2026-11-29 06:12:00.963850',NULL,'2026-11-29 06:12:00.963851','2026-11-29 06:13:04.700130'),(79,'probe.ui@kini-test.test','New Low ticket from KINI','<p>SUP-2026-000002: test 21</p><p><a href=\"http://localhost:5173/super-admin/support/2\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:2:created:sa:8','Sent',1,'2026-11-29 06:12:00.992293',NULL,'2026-11-29 06:12:00.992295','2026-11-29 06:13:09.614359'),(80,'kadivetinarendra2104@gmail.com','New reply on SUP-2026-000002','<p>hii</p><p><a href=\"http://localhost:5173/organization/support/2\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:ticket:2:msg:8:org:1','Sent',1,'2026-11-29 06:12:25.637727',NULL,'2026-11-29 06:12:25.637728','2026-11-29 06:13:14.019683'),(81,'admin@talentsphere.com','Subscription expiring: Test Institute B','<p>Professional ends 2026-12-10.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:1:expiring:20261210:sa:1','Sent',1,'2026-12-04 04:12:01.907216',NULL,'2026-12-04 04:12:01.907337','2026-12-04 04:12:54.920967'),(82,'probe.adduser@kini-test.test','Subscription expiring: Test Institute B','<p>Professional ends 2026-12-10.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:1:expiring:20261210:sa:7','Sent',1,'2026-12-04 04:12:02.083620',NULL,'2026-12-04 04:12:02.083621','2026-12-04 04:12:58.022706'),(83,'probe.ui@kini-test.test','Subscription expiring: Test Institute B','<p>Professional ends 2026-12-10.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:1:expiring:20261210:sa:8','Sent',1,'2026-12-04 04:12:02.101417',NULL,'2026-12-04 04:12:02.101417','2026-12-04 04:13:01.421521'),(84,'naninarendra2000@gmail.com','Subscription expiring: Test Institute B','<p>Professional ends 2026-12-10.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:1:expiring:20261210:sa:9','Sent',1,'2026-12-04 04:12:02.117881',NULL,'2026-12-04 04:12:02.117882','2026-12-04 04:13:04.676012'),(85,'admin@talentsphere.com','Subscription expiring: 1000coder','<p>Basic ends 2026-12-11.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:4:expiring:20261211:sa:1','Sent',1,'2026-12-05 03:21:19.139190',NULL,'2026-12-05 03:21:19.139223','2026-12-05 03:22:12.867213'),(86,'probe.adduser@kini-test.test','Subscription expiring: 1000coder','<p>Basic ends 2026-12-11.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:4:expiring:20261211:sa:7','Sent',1,'2026-12-05 03:21:19.232653',NULL,'2026-12-05 03:21:19.232654','2026-12-05 03:22:16.466232'),(87,'probe.ui@kini-test.test','Subscription expiring: 1000coder','<p>Basic ends 2026-12-11.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:4:expiring:20261211:sa:8','Sent',1,'2026-12-05 03:21:19.241830',NULL,'2026-12-05 03:21:19.241830','2026-12-05 03:22:20.082513'),(88,'naninarendra2000@gmail.com','Subscription expiring: 1000coder','<p>Basic ends 2026-12-11.</p><p><a href=\"http://localhost:5173/super-admin/subscriptions\">Open in Kini EduHub</a></p><p style=\"color:#64748b;font-size:12px\">You can change which emails you receive under Notification preferences.</p>','mail:sub:4:expiring:20261211:sa:9','Sent',1,'2026-12-05 03:21:19.250082',NULL,'2026-12-05 03:21:19.250082','2026-12-05 03:22:23.472094');
/*!40000 ALTER TABLE `platformemailoutbox` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformfeatures`
--

DROP TABLE IF EXISTS `platformfeatures`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformfeatures` (
  `FeatureId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsCore` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`FeatureId`),
  UNIQUE KEY `IX_PlatformFeatures_Code` (`Code`)
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformfeatures`
--

LOCK TABLES `platformfeatures` WRITE;
/*!40000 ALTER TABLE `platformfeatures` DISABLE KEYS */;
INSERT INTO `platformfeatures` VALUES (1,'academic.student-portal','Student Portal','Academic',NULL,1,1,1,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(2,'academic.mentor-portal','Mentor Portal','Academic',NULL,0,1,2,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(3,'academic.courses','Course Management','Academic',NULL,0,1,3,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(4,'academic.batches','Batch Management','Academic',NULL,0,1,4,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(5,'academic.class-scheduling','Class Scheduling','Academic',NULL,0,1,5,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(6,'academic.live-classes','Live Classes','Academic',NULL,0,1,6,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(7,'academic.recordings','Class Recordings','Academic',NULL,0,1,7,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(8,'academic.course-materials','Course Materials','Academic',NULL,0,1,8,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(9,'academic.syllabus','Syllabus Management','Academic',NULL,0,1,9,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(10,'academic.student-attendance','Student Attendance','Academic',NULL,0,1,10,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(11,'academic.assessments','Assessments','Academic',NULL,0,1,11,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(12,'academic.quizzes','Quizzes','Academic',NULL,0,1,12,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(13,'academic.certificates','Certificates','Academic',NULL,0,1,13,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(14,'academic.student-progress','Student Progress','Academic',NULL,0,1,14,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(15,'academic.mentor-chat','Mentor Chat','Academic',NULL,0,1,15,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(16,'admin.dashboard','Organization Dashboard','Administration',NULL,1,1,16,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(17,'admin.admissions','Admissions','Administration',NULL,0,1,17,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(18,'admin.enrollment-approvals','Enrollment Approvals','Administration',NULL,0,1,18,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(19,'admin.payment-verification','Payment Verification','Administration',NULL,0,1,19,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(20,'admin.fees-payments','Fees and Payments','Administration',NULL,0,1,20,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(21,'admin.invoices','Invoices','Administration',NULL,0,1,21,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(22,'admin.revenue-reports','Revenue Reports','Administration',NULL,0,1,22,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(23,'admin.branches','Branch Management','Administration',NULL,0,1,23,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(24,'admin.employees','Employee Management','Administration',NULL,0,1,24,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(25,'admin.operations-portal','Operations Portal','Administration',NULL,0,1,25,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(26,'hr.dashboard','HR Dashboard','HR',NULL,0,1,26,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(27,'hr.onboarding','Employee Onboarding','HR',NULL,0,1,27,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(28,'hr.attendance','Employee Attendance','HR',NULL,0,1,28,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(29,'hr.leave','Leave Management','HR',NULL,0,1,29,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(30,'hr.holidays','Holidays','HR',NULL,0,1,30,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(31,'hr.payroll','Payroll','HR',NULL,0,1,31,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(32,'hr.payslips','Payslips','HR',NULL,0,1,32,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(33,'hr.recruitment','Recruitment','HR',NULL,0,1,33,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(34,'hr.appraisals','Appraisals','HR',NULL,0,1,34,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(35,'hr.assets','Asset Management','HR',NULL,0,1,35,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(36,'hr.exit','Exit Management','HR',NULL,0,1,36,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(37,'hr.tickets','HR Tickets','HR',NULL,0,1,37,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(38,'hr.reports','HR Reports','HR',NULL,0,1,38,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(39,'adv.ai-career-coach','AI Career Coach','Advanced',NULL,0,1,39,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(40,'adv.chatbot','Kini Assistant Chatbot','Advanced',NULL,0,1,40,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(41,'adv.analytics','Advanced Analytics','Advanced',NULL,0,1,41,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(42,'adv.upi-gateway','Online UPI Gateway','Advanced',NULL,0,1,42,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(43,'adv.advanced-reports','Advanced Reports','Advanced',NULL,0,1,43,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(44,'adv.custom-branding','Custom Branding','Advanced',NULL,0,1,44,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(45,'adv.data-export','Data Export','Advanced',NULL,0,1,45,'2026-11-25 18:21:51.242054','2026-11-25 18:21:51.242054'),(46,'website.template.modern-academy','Website template: Modern Academy','Website','The default public website design.',0,1,46,'2026-11-27 10:23:54.515230','2026-11-27 10:23:54.515230'),(47,'website.template.professional-institute','Website template: Professional Institute','Website',NULL,0,1,47,'2026-11-27 10:23:54.515230','2026-11-27 10:23:54.515230'),(48,'website.template.tech-academy','Website template: Tech Academy','Website',NULL,0,1,48,'2026-11-27 10:23:54.515230','2026-11-27 10:23:54.515230'),(49,'website.template.premium-education','Website template: Premium Education','Website',NULL,0,1,49,'2026-11-27 10:23:54.515230','2026-11-27 10:23:54.515230'),(50,'website.customization.advanced','Website: advanced customization','Website','Colours, banners and section order.',0,1,50,'2026-11-27 10:23:54.515230','2026-11-27 10:23:54.515230'),(51,'website.customization.full','Website: full customization','Website','Everything in advanced, plus custom sections and SEO fields.',0,1,51,'2026-11-27 10:23:54.515230','2026-11-27 10:23:54.515230');
/*!40000 ALTER TABLE `platformfeatures` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformnotificationpreferences`
--

DROP TABLE IF EXISTS `platformnotificationpreferences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformnotificationpreferences` (
  `RecipientType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RecipientId` int NOT NULL,
  `NotificationType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `InApp` tinyint(1) NOT NULL,
  `Email` tinyint(1) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`RecipientType`,`RecipientId`,`NotificationType`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformnotificationpreferences`
--

LOCK TABLES `platformnotificationpreferences` WRITE;
/*!40000 ALTER TABLE `platformnotificationpreferences` DISABLE KEYS */;
INSERT INTO `platformnotificationpreferences` VALUES ('SuperAdmin',2,'OrganizationApproved',1,0,'2026-11-28 16:38:23.785191'),('SuperAdmin',2,'OrganizationPendingApproval',1,0,'2026-11-28 16:38:23.781847'),('SuperAdmin',2,'OrganizationRegistered',1,0,'2026-11-28 16:38:23.778260'),('SuperAdmin',2,'OrganizationRejected',1,0,'2026-11-28 16:38:23.787568'),('SuperAdmin',2,'PlatformAnnouncement',1,0,'2026-11-28 16:38:23.814901'),('SuperAdmin',2,'PlatformMaintenance',1,0,'2026-11-28 16:38:23.817504'),('SuperAdmin',2,'SubscriptionExpired',1,0,'2026-11-28 16:38:23.799219'),('SuperAdmin',2,'SubscriptionExpiring',1,0,'2026-11-28 16:38:23.796958'),('SuperAdmin',2,'SubscriptionPaymentRejected',1,0,'2026-11-28 16:38:23.794741'),('SuperAdmin',2,'SubscriptionPaymentSubmitted',1,0,'2026-11-28 16:38:23.789912'),('SuperAdmin',2,'SubscriptionPaymentVerified',1,0,'2026-11-28 16:38:23.792373'),('SuperAdmin',2,'SubscriptionRenewed',1,0,'2026-11-28 16:38:23.802892'),('SuperAdmin',2,'SupportTicketAssigned',1,0,'2026-11-28 16:38:23.810389'),('SuperAdmin',2,'SupportTicketCreated',1,0,'2026-11-28 16:38:23.807918'),('SuperAdmin',2,'SupportTicketReply',1,0,'2026-11-28 16:38:23.812693'),('SuperAdmin',2,'UsageLimitReached',1,0,'2026-11-28 16:38:23.805633'),('SuperAdmin',3,'OrganizationApproved',1,0,'2026-11-28 16:38:25.390192'),('SuperAdmin',3,'OrganizationPendingApproval',1,0,'2026-11-28 16:38:25.387223'),('SuperAdmin',3,'OrganizationRegistered',1,0,'2026-11-28 16:38:25.384199'),('SuperAdmin',3,'OrganizationRejected',1,0,'2026-11-28 16:38:25.393402'),('SuperAdmin',3,'PlatformAnnouncement',1,0,'2026-11-28 16:38:25.427808'),('SuperAdmin',3,'PlatformMaintenance',1,0,'2026-11-28 16:38:25.430564'),('SuperAdmin',3,'SubscriptionExpired',1,0,'2026-11-28 16:38:25.411178'),('SuperAdmin',3,'SubscriptionExpiring',1,0,'2026-11-28 16:38:25.408524'),('SuperAdmin',3,'SubscriptionPaymentRejected',1,0,'2026-11-28 16:38:25.405371'),('SuperAdmin',3,'SubscriptionPaymentSubmitted',1,0,'2026-11-28 16:38:25.396367'),('SuperAdmin',3,'SubscriptionPaymentVerified',1,0,'2026-11-28 16:38:25.400235'),('SuperAdmin',3,'SubscriptionRenewed',1,0,'2026-11-28 16:38:25.413792'),('SuperAdmin',3,'SupportTicketAssigned',1,0,'2026-11-28 16:38:25.422535'),('SuperAdmin',3,'SupportTicketCreated',1,0,'2026-11-28 16:38:25.420303'),('SuperAdmin',3,'SupportTicketReply',1,0,'2026-11-28 16:38:25.425333'),('SuperAdmin',3,'UsageLimitReached',1,0,'2026-11-28 16:38:25.416859'),('SuperAdmin',4,'OrganizationApproved',1,0,'2026-11-28 16:38:25.926336'),('SuperAdmin',4,'OrganizationPendingApproval',1,0,'2026-11-28 16:38:25.924254'),('SuperAdmin',4,'OrganizationRegistered',1,0,'2026-11-28 16:38:25.922201'),('SuperAdmin',4,'OrganizationRejected',1,0,'2026-11-28 16:38:25.928576'),('SuperAdmin',4,'PlatformAnnouncement',1,0,'2026-11-28 16:38:25.954867'),('SuperAdmin',4,'PlatformMaintenance',1,0,'2026-11-28 16:38:25.957202'),('SuperAdmin',4,'SubscriptionExpired',1,0,'2026-11-28 16:38:25.940475'),('SuperAdmin',4,'SubscriptionExpiring',1,0,'2026-11-28 16:38:25.938342'),('SuperAdmin',4,'SubscriptionPaymentRejected',1,0,'2026-11-28 16:38:25.935919'),('SuperAdmin',4,'SubscriptionPaymentSubmitted',1,0,'2026-11-28 16:38:25.930628'),('SuperAdmin',4,'SubscriptionPaymentVerified',1,0,'2026-11-28 16:38:25.933462'),('SuperAdmin',4,'SubscriptionRenewed',1,0,'2026-11-28 16:38:25.942376'),('SuperAdmin',4,'SupportTicketAssigned',1,0,'2026-11-28 16:38:25.948517'),('SuperAdmin',4,'SupportTicketCreated',1,0,'2026-11-28 16:38:25.946462'),('SuperAdmin',4,'SupportTicketReply',1,0,'2026-11-28 16:38:25.952274'),('SuperAdmin',4,'UsageLimitReached',1,0,'2026-11-28 16:38:25.944329'),('SuperAdmin',5,'OrganizationApproved',1,0,'2026-11-28 16:38:26.642834'),('SuperAdmin',5,'OrganizationPendingApproval',1,0,'2026-11-28 16:38:26.636973'),('SuperAdmin',5,'OrganizationRegistered',1,0,'2026-11-28 16:38:26.632789'),('SuperAdmin',5,'OrganizationRejected',1,0,'2026-11-28 16:38:26.647065'),('SuperAdmin',5,'PlatformAnnouncement',1,0,'2026-11-28 16:38:26.706553'),('SuperAdmin',5,'PlatformMaintenance',1,0,'2026-11-28 16:38:26.711236'),('SuperAdmin',5,'SubscriptionExpired',1,0,'2026-11-28 16:38:26.673455'),('SuperAdmin',5,'SubscriptionExpiring',1,0,'2026-11-28 16:38:26.669559'),('SuperAdmin',5,'SubscriptionPaymentRejected',1,0,'2026-11-28 16:38:26.663839'),('SuperAdmin',5,'SubscriptionPaymentSubmitted',1,0,'2026-11-28 16:38:26.652804'),('SuperAdmin',5,'SubscriptionPaymentVerified',1,0,'2026-11-28 16:38:26.659571'),('SuperAdmin',5,'SubscriptionRenewed',1,0,'2026-11-28 16:38:26.678995'),('SuperAdmin',5,'SupportTicketAssigned',1,0,'2026-11-28 16:38:26.696260'),('SuperAdmin',5,'SupportTicketCreated',1,0,'2026-11-28 16:38:26.692149'),('SuperAdmin',5,'SupportTicketReply',1,0,'2026-11-28 16:38:26.701461'),('SuperAdmin',5,'UsageLimitReached',1,0,'2026-11-28 16:38:26.686213'),('SuperAdmin',6,'OrganizationApproved',1,0,'2026-11-28 16:38:30.184061'),('SuperAdmin',6,'OrganizationPendingApproval',1,0,'2026-11-28 16:38:30.181506'),('SuperAdmin',6,'OrganizationRegistered',1,0,'2026-11-28 16:38:30.178090'),('SuperAdmin',6,'OrganizationRejected',1,0,'2026-11-28 16:38:30.186408'),('SuperAdmin',6,'PlatformAnnouncement',1,0,'2026-11-28 16:38:30.210906'),('SuperAdmin',6,'PlatformMaintenance',1,0,'2026-11-28 16:38:30.212597'),('SuperAdmin',6,'SubscriptionExpired',1,0,'2026-11-28 16:38:30.198128'),('SuperAdmin',6,'SubscriptionExpiring',1,0,'2026-11-28 16:38:30.195839'),('SuperAdmin',6,'SubscriptionPaymentRejected',1,0,'2026-11-28 16:38:30.193539'),('SuperAdmin',6,'SubscriptionPaymentSubmitted',1,0,'2026-11-28 16:38:30.188205'),('SuperAdmin',6,'SubscriptionPaymentVerified',1,0,'2026-11-28 16:38:30.189989'),('SuperAdmin',6,'SubscriptionRenewed',1,0,'2026-11-28 16:38:30.200821'),('SuperAdmin',6,'SupportTicketAssigned',1,0,'2026-11-28 16:38:30.206943'),('SuperAdmin',6,'SupportTicketCreated',1,0,'2026-11-28 16:38:30.204998'),('SuperAdmin',6,'SupportTicketReply',1,0,'2026-11-28 16:38:30.209122'),('SuperAdmin',6,'UsageLimitReached',1,0,'2026-11-28 16:38:30.202944');
/*!40000 ALTER TABLE `platformnotificationpreferences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformpaymentsettings`
--

DROP TABLE IF EXISTS `platformpaymentsettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformpaymentsettings` (
  `Id` int NOT NULL,
  `OwnerName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BusinessName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BusinessAddress` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `GstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UpiId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `QrCodePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BankName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AccountHolderName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AccountNumberProtected` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `AccountNumberLast4` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Ifsc` varchar(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ShowBankDetails` tinyint(1) NOT NULL,
  `Instructions` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `InvoicePrefix` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `NextInvoiceSequence` int NOT NULL,
  `TaxEnabled` tinyint(1) NOT NULL,
  `TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TaxPercent` decimal(5,2) NOT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformpaymentsettings`
--

LOCK TABLES `platformpaymentsettings` WRITE;
/*!40000 ALTER TABLE `platformpaymentsettings` DISABLE KEYS */;
INSERT INTO `platformpaymentsettings` VALUES (1,'Test Payee','Kini Test Payments (local test)',NULL,NULL,'7093327367@ybl','platformpayment/0/627a1b7158de402a81ff943ddde2012c.jpg',NULL,NULL,NULL,NULL,NULL,0,'LOCAL TEST ONLY','INR','KINI',3,0,NULL,0.00,1,'2026-11-28 05:40:09.062368','e332ffe6105941b5a1dc2e317f358511');
/*!40000 ALTER TABLE `platformpaymentsettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformpermissions`
--

DROP TABLE IF EXISTS `platformpermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformpermissions` (
  `PermissionId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Module` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Action` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`PermissionId`),
  UNIQUE KEY `IX_PlatformPermissions_Code` (`Code`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformpermissions`
--

LOCK TABLES `platformpermissions` WRITE;
/*!40000 ALTER TABLE `platformpermissions` DISABLE KEYS */;
INSERT INTO `platformpermissions` VALUES (1,'organizations.view','organizations','view',NULL),(2,'organizations.create','organizations','create',NULL),(3,'organizations.edit','organizations','edit',NULL),(4,'organizations.approve','organizations','approve',NULL),(5,'organizations.reject','organizations','reject',NULL),(6,'organizations.suspend','organizations','suspend',NULL),(7,'organizations.activate','organizations','activate',NULL),(8,'organizations.archive','organizations','archive',NULL),(9,'organizations.export','organizations','export',NULL),(10,'subscriptions.view','subscriptions','view',NULL),(11,'subscriptions.manage','subscriptions','manage',NULL),(12,'plans.view','plans','view',NULL),(13,'plans.manage','plans','manage',NULL),(14,'payments.view','payments','view',NULL),(15,'payments.verify','payments','verify',NULL),(16,'payments.reject','payments','reject',NULL),(17,'invoices.view','invoices','view',NULL),(18,'invoices.export','invoices','export',NULL),(19,'invoices.email','invoices','email',NULL),(20,'revenue.view','revenue','view',NULL),(21,'revenue.export','revenue','export',NULL),(22,'features.view','features','view',NULL),(23,'features.manage','features','manage',NULL),(24,'roles.view','roles','view',NULL),(25,'roles.manage','roles','manage',NULL),(26,'platform-users.view','platform-users','view',NULL),(27,'platform-users.manage','platform-users','manage',NULL),(28,'audit.view','audit','view',NULL),(29,'audit.export','audit','export',NULL),(30,'settings.view','settings','view',NULL),(31,'settings.manage','settings','manage',NULL),(32,'dashboard.view','dashboard','view',NULL),(33,'support.view','support','view','Read platform support tickets, including internal notes'),(34,'support.reply','support','reply','Reply and add internal notes on own or unassigned tickets'),(35,'support.assign','support','assign','Assign unassigned tickets (to self or others)'),(36,'support.resolve','support','resolve','Change status, resolve, close and reopen own or unassigned tickets'),(37,'support.manage','support','manage','Act on any ticket, reassign, change SLA policies'),(38,'support.export','support','export','Export support ticket reports'),(39,'announcements.view','announcements','view','View platform announcements'),(40,'announcements.create','announcements','create','Create announcement drafts'),(41,'announcements.edit','announcements','edit','Edit announcements'),(42,'announcements.publish','announcements','publish','Publish, schedule and unpublish announcements'),(43,'announcements.archive','announcements','archive','Archive announcements'),(44,'reports.view','reports','view','View platform reports and analytics'),(45,'reports.export','reports','export','Export platform reports'),(46,'notifications.view','notifications','view','Receive and read platform notifications'),(47,'organizations.monitor','organizations','monitor','View organization activity monitoring');
/*!40000 ALTER TABLE `platformpermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformrolepermissions`
--

DROP TABLE IF EXISTS `platformrolepermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformrolepermissions` (
  `RoleId` int NOT NULL,
  `PermissionId` int NOT NULL,
  PRIMARY KEY (`RoleId`,`PermissionId`),
  KEY `IX_PlatformRolePermissions_PermissionId` (`PermissionId`),
  CONSTRAINT `FK_PlatformRolePermissions_PlatformPermissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `platformpermissions` (`PermissionId`) ON DELETE CASCADE,
  CONSTRAINT `FK_PlatformRolePermissions_PlatformRoles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `platformroles` (`RoleId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformrolepermissions`
--

LOCK TABLES `platformrolepermissions` WRITE;
/*!40000 ALTER TABLE `platformrolepermissions` DISABLE KEYS */;
INSERT INTO `platformrolepermissions` VALUES (1,1),(2,1),(4,1),(5,1),(1,2),(2,2),(1,3),(2,3),(1,4),(2,4),(1,5),(2,5),(1,6),(2,6),(1,7),(2,7),(1,8),(1,9),(2,9),(1,10),(2,10),(3,10),(4,10),(5,10),(1,11),(2,11),(1,12),(2,12),(1,13),(1,14),(3,14),(5,14),(1,15),(3,15),(1,16),(3,16),(1,17),(3,17),(5,17),(1,18),(3,18),(1,19),(3,19),(1,20),(3,20),(5,20),(1,21),(3,21),(1,22),(1,23),(1,24),(1,25),(1,26),(1,27),(1,28),(5,28),(1,29),(5,29),(1,30),(1,31),(1,32),(2,32),(3,32),(4,32),(5,32),(1,33),(2,33),(4,33),(5,33),(1,34),(2,34),(4,34),(1,35),(2,35),(4,35),(1,36),(2,36),(4,36),(1,37),(2,37),(1,38),(2,38),(1,39),(2,39),(4,39),(5,39),(1,40),(2,40),(1,41),(2,41),(1,42),(2,42),(1,43),(2,43),(1,44),(2,44),(3,44),(4,44),(5,44),(1,45),(2,45),(3,45),(1,46),(2,46),(3,46),(4,46),(5,46),(1,47),(2,47),(5,47);
/*!40000 ALTER TABLE `platformrolepermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformroles`
--

DROP TABLE IF EXISTS `platformroles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformroles` (
  `RoleId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IsSystem` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`RoleId`),
  UNIQUE KEY `IX_PlatformRoles_Code` (`Code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformroles`
--

LOCK TABLES `platformroles` WRITE;
/*!40000 ALTER TABLE `platformroles` DISABLE KEYS */;
INSERT INTO `platformroles` VALUES (1,'SUPER_ADMIN','Super Admin','Complete platform administration.',1,1,'2026-11-25 18:21:51.276014','2026-11-25 18:21:51.276014','15b2c99ae8fd11f1acd2c03eba577318'),(2,'PLATFORM_ADMIN','Platform Admin','Manages organizations, applications and subscriptions.',1,1,'2026-11-25 18:21:51.276014','2026-11-25 18:21:51.276014','15b2e7dbe8fd11f1acd2c03eba577318'),(3,'PLATFORM_FINANCE','Platform Finance','Verifies subscription payments; invoices and revenue.',1,1,'2026-11-25 18:21:51.276014','2026-11-25 18:21:51.276014','15b2eb73e8fd11f1acd2c03eba577318'),(4,'PLATFORM_SUPPORT','Platform Support','Read-only organization and subscription summaries for support.',1,1,'2026-11-25 18:21:51.276014','2026-11-25 18:21:51.276014','15b2ecdbe8fd11f1acd2c03eba577318'),(5,'PLATFORM_AUDITOR','Platform Auditor','Reads audit logs and financial records; changes nothing.',1,1,'2026-11-25 18:21:51.276014','2026-11-25 18:21:51.276014','15b2ee05e8fd11f1acd2c03eba577318');
/*!40000 ALTER TABLE `platformroles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformsettings`
--

DROP TABLE IF EXISTS `platformsettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformsettings` (
  `Key` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ValueJson` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `UpdatedBy` int DEFAULT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`Key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformsettings`
--

LOCK TABLES `platformsettings` WRITE;
/*!40000 ALTER TABLE `platformsettings` DISABLE KEYS */;
INSERT INTO `platformsettings` VALUES ('branding','{\"logoPath\":\"platform/0/6ae62cbf151548c685f8505cdd774c9f.png\",\"primaryColor\":\"#1F6BE5\",\"secondaryColor\":\"#B99D88\",\"footerText\":\"\"}','2026-12-03 08:25:41.188814',1,'12a90bd67305474eb4fdd2fe6ae571b0'),('general','{\"platformName\":\"kini\",\"supportEmail\":\"\",\"supportPhone\":\"\",\"businessAddress\":\"\",\"defaultCurrency\":\"INR\",\"defaultTimeZone\":\"Asia/Kolkata\",\"logoPath\":null}','2026-11-28 05:34:41.044683',1,'2040b9dec1314c55af56319b7d202ac9'),('maintenance','{\"noticeEnabled\":false,\"message\":\"\",\"startsAt\":null,\"endsAt\":null}','2026-11-26 12:27:22.702208',2,'090a5700eb874dd4b64498aae04e22d5'),('notifications','{\"inAppEnabled\":true,\"emailEnabled\":true,\"renewalReminderDays\":[30,15,7,3,1],\"supportEmailToAssignee\":true,\"supportEmailToOrganization\":true}','2026-11-26 01:43:41.206906',NULL,'ceccbb59e93a11f1acd2c03eba577318'),('support','{\"categories\":[\"Login and Authentication\",\"Student Management\",\"Mentor Management\",\"Course Management\",\"Batch Management\",\"Live Classes\",\"Attendance\",\"Assessments\",\"Student Payments\",\"Subscription Payments\",\"Invoice Issues\",\"HR Management\",\"Feature Access\",\"Technical Issues\",\"Bug Report\",\"Feature Request\",\"Other\"],\"defaultPriority\":\"Medium\",\"maxAttachmentMb\":5,\"businessHours\":{\"timeZone\":\"Asia/Kolkata\",\"days\":[1,2,3,4,5,6],\"start\":\"09:00\",\"end\":\"18:00\"},\"escalation\":{\"warnBeforeDueMinutes\":30,\"notifyRoleOnOverdue\":\"PLATFORM_ADMIN\"},\"organizationReopenDays\":14}','2026-11-26 01:43:41.206906',NULL,'ceccba47e93a11f1acd2c03eba577318');
/*!40000 ALTER TABLE `platformsettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformsupportattachments`
--

DROP TABLE IF EXISTS `platformsupportattachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformsupportattachments` (
  `AttachmentId` bigint NOT NULL AUTO_INCREMENT,
  `TicketId` int NOT NULL,
  `MessageId` bigint DEFAULT NULL,
  `IsInternal` tinyint(1) NOT NULL,
  `StoragePath` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OriginalFileName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ContentType` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SizeBytes` bigint NOT NULL,
  `Sha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedByType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UploadedById` int DEFAULT NULL,
  `ScanStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`AttachmentId`),
  KEY `IX_PlatformSupportAttachments_MessageId` (`MessageId`),
  KEY `IX_PlatformSupportAttachments_TicketId` (`TicketId`),
  CONSTRAINT `FK_PlatformSupportAttachments_PlatformSupportMessages_MessageId` FOREIGN KEY (`MessageId`) REFERENCES `platformsupportmessages` (`MessageId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_PlatformSupportAttachments_PlatformSupportTickets_TicketId` FOREIGN KEY (`TicketId`) REFERENCES `platformsupporttickets` (`TicketId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformsupportattachments`
--

LOCK TABLES `platformsupportattachments` WRITE;
/*!40000 ALTER TABLE `platformsupportattachments` DISABLE KEYS */;
INSERT INTO `platformsupportattachments` VALUES (1,1,NULL,0,'support/3/4720ba770e354f47a7dfb660b17f3837.png','test-a-screenshot.png','image/png',1585,'9003c9d18fe81507e221807b9bb84965b75d5a73d382d27b3897b1b513cb6f33','Organization',3,'NotScanned','2026-11-26 12:13:50.356449');
/*!40000 ALTER TABLE `platformsupportattachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformsupportmessages`
--

DROP TABLE IF EXISTS `platformsupportmessages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformsupportmessages` (
  `MessageId` bigint NOT NULL AUTO_INCREMENT,
  `TicketId` int NOT NULL,
  `AuthorType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AuthorId` int DEFAULT NULL,
  `AuthorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Body` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsInternal` tinyint(1) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`MessageId`),
  KEY `IX_PlatformSupportMessages_TicketId_CreatedAt` (`TicketId`,`CreatedAt`),
  CONSTRAINT `FK_PlatformSupportMessages_PlatformSupportTickets_TicketId` FOREIGN KEY (`TicketId`) REFERENCES `platformsupporttickets` (`TicketId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformsupportmessages`
--

LOCK TABLES `platformsupportmessages` WRITE;
/*!40000 ALTER TABLE `platformsupportmessages` DISABLE KEYS */;
INSERT INTO `platformsupportmessages` VALUES (1,1,'Platform',5,'Test Platform Support','INTERNAL: check invoice job',1,'2026-11-26 12:14:23.374452'),(2,1,'Platform',5,'Test Platform Support','Hi, we are checking your invoice. <script>x</script>',0,'2026-11-26 12:14:23.458147'),(3,1,'Organization',3,'Test Institute A','exe test',0,'2026-11-26 12:14:23.540701'),(4,1,'Organization',3,'Test Institute A','spoof test',0,'2026-11-26 12:14:23.564291'),(5,1,'Platform',5,'Test Platform Support','Resolved: Invoice now visible after verification.',0,'2026-11-26 12:27:56.268745'),(6,1,'Organization',3,'Test Institute A','Reopened: Still missing the PDF.',0,'2026-11-26 12:27:56.506397'),(7,1,'Platform',5,'Test Platform Support','hii',0,'2026-11-26 14:05:33.070940'),(8,2,'Platform',1,'admin@talentsphere.com','hii',0,'2026-11-29 06:12:25.532793');
/*!40000 ALTER TABLE `platformsupportmessages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformsupportslapolicies`
--

DROP TABLE IF EXISTS `platformsupportslapolicies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformsupportslapolicies` (
  `Priority` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FirstResponseMinutes` int NOT NULL,
  `ResolutionMinutes` int NOT NULL,
  `RoundTheClock` tinyint(1) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `UpdatedBy` int DEFAULT NULL,
  PRIMARY KEY (`Priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformsupportslapolicies`
--

LOCK TABLES `platformsupportslapolicies` WRITE;
/*!40000 ALTER TABLE `platformsupportslapolicies` DISABLE KEYS */;
INSERT INTO `platformsupportslapolicies` VALUES ('Critical',60,480,1,1,'2026-11-26 01:43:41.199082',NULL),('High',240,1440,0,1,'2026-11-26 01:43:41.199082',NULL),('Low',1440,7200,0,1,'2026-11-26 01:43:41.199082',NULL),('Medium',720,4320,0,1,'2026-11-26 01:43:41.199082',NULL);
/*!40000 ALTER TABLE `platformsupportslapolicies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformsupporttickethistory`
--

DROP TABLE IF EXISTS `platformsupporttickethistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformsupporttickethistory` (
  `HistoryId` bigint NOT NULL AUTO_INCREMENT,
  `TicketId` int NOT NULL,
  `Action` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromValue` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToValue` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ActorType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorId` int DEFAULT NULL,
  `ActorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Note` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`HistoryId`),
  KEY `IX_PlatformSupportTicketHistory_TicketId_CreatedAt` (`TicketId`,`CreatedAt`),
  CONSTRAINT `FK_PlatformSupportTicketHistory_PlatformSupportTickets_TicketId` FOREIGN KEY (`TicketId`) REFERENCES `platformsupporttickets` (`TicketId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformsupporttickethistory`
--

LOCK TABLES `platformsupporttickethistory` WRITE;
/*!40000 ALTER TABLE `platformsupporttickethistory` DISABLE KEYS */;
INSERT INTO `platformsupporttickethistory` VALUES (1,1,'Created',NULL,'Open','Organization',3,'Test Institute A',NULL,'2026-11-26 12:13:50.293909'),(2,1,'InternalNote',NULL,NULL,'Platform',5,'Test Platform Support',NULL,'2026-11-26 12:14:23.408103'),(3,1,'Assigned',NULL,'Test Platform Support','Platform',5,'Test Platform Support','Assigned on first reply','2026-11-26 12:14:23.467866'),(4,1,'PublicReply',NULL,NULL,'Platform',5,'Test Platform Support',NULL,'2026-11-26 12:14:23.468006'),(5,1,'StatusChanged','Open','InProgress','Platform',5,'Test Platform Support',NULL,'2026-11-26 12:14:23.474650'),(6,1,'StatusChanged','InProgress','Resolved','Platform',5,'Test Platform Support','Invoice now visible after verification.','2026-11-26 12:27:56.248567'),(7,1,'Reopened','Resolved','Reopened','Organization',3,'Test Institute A','Still missing the PDF.','2026-11-26 12:27:56.507681'),(8,1,'PublicReply',NULL,NULL,'Platform',5,'Test Platform Support',NULL,'2026-11-26 14:05:33.247915'),(9,1,'StatusChanged','Reopened','InProgress','Platform',5,'Test Platform Support',NULL,'2026-11-26 14:05:33.265341'),(10,2,'Created',NULL,'Open','Organization',1,'KINI',NULL,'2026-11-29 06:11:59.854046'),(11,2,'Assigned',NULL,'admin@talentsphere.com','Platform',1,'admin@talentsphere.com','Assigned on first reply','2026-11-29 06:12:25.607240'),(12,2,'PublicReply',NULL,NULL,'Platform',1,'admin@talentsphere.com',NULL,'2026-11-29 06:12:25.607458'),(13,2,'StatusChanged','Open','InProgress','Platform',1,'admin@talentsphere.com',NULL,'2026-11-29 06:12:25.611625');
/*!40000 ALTER TABLE `platformsupporttickethistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformsupporttickets`
--

DROP TABLE IF EXISTS `platformsupporttickets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformsupporttickets` (
  `TicketId` int NOT NULL AUTO_INCREMENT,
  `TicketNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OrganizationId` int NOT NULL,
  `CreatedByType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedById` int DEFAULT NULL,
  `CreatedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ContactEmail` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Subject` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(8000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RelatedModule` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Priority` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `AssignedToSuperAdminId` int DEFAULT NULL,
  `FirstResponseDueAt` datetime(6) DEFAULT NULL,
  `FirstResponseAt` datetime(6) DEFAULT NULL,
  `ResolutionDueAt` datetime(6) DEFAULT NULL,
  `ResolvedAt` datetime(6) DEFAULT NULL,
  `ClosedAt` datetime(6) DEFAULT NULL,
  `SlaPausedAt` datetime(6) DEFAULT NULL,
  `SlaPausedSeconds` bigint NOT NULL,
  `ReopenCount` int NOT NULL,
  `LastActivityAt` datetime(6) NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`TicketId`),
  UNIQUE KEY `IX_PlatformSupportTickets_TicketNumber` (`TicketNumber`),
  KEY `IX_PlatformSupportTickets_AssignedToSuperAdminId_Status` (`AssignedToSuperAdminId`,`Status`),
  KEY `IX_PlatformSupportTickets_CreatedAt` (`CreatedAt`),
  KEY `IX_PlatformSupportTickets_OrganizationId_Status` (`OrganizationId`,`Status`),
  KEY `IX_PlatformSupportTickets_Status_Priority` (`Status`,`Priority`),
  CONSTRAINT `FK_PlatformSupportTickets_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_PlatformSupportTickets_SuperAdmins_AssignedToSuperAdminId` FOREIGN KEY (`AssignedToSuperAdminId`) REFERENCES `superadmins` (`SuperAdminId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformsupporttickets`
--

LOCK TABLES `platformsupporttickets` WRITE;
/*!40000 ALTER TABLE `platformsupporttickets` DISABLE KEYS */;
INSERT INTO `platformsupporttickets` VALUES (1,'SUP-2026-000001',3,'OrganizationAdmin',3,'Test Owner A','owner.a@kini-test.test','TEST A: invoice not visible <b>bold?</b>','Local test ticket from Test Institute A. <img src=x onerror=alert(1)> should show as text.','Invoice Issues','Login','High','InProgress',5,'2026-11-27 07:13:49.925322','2026-11-26 12:14:23.467957','2026-11-30 09:27:56.508004',NULL,NULL,NULL,0,1,'2026-11-26 14:05:33.333400','2026-11-26 12:13:49.925322','2026-11-26 14:05:33.333360','37d80e672d3143f5a5c612fe9e46ce30'),(2,'SUP-2026-000002',1,'OrganizationAdmin',1,'KINI','kadivetinarendra2104@gmail.com','test 21','hiiiii this not working','Student Management','Students','Low','InProgress',1,'2026-12-02 09:30:00.000000','2026-11-29 06:12:25.607452','2026-12-15 06:30:00.000000',NULL,NULL,NULL,0,0,'2026-11-29 06:12:25.638717','2026-11-29 06:11:58.970803','2026-11-29 06:12:25.638716','89d7d84fc37b4d6e9bdad48872e9cd52');
/*!40000 ALTER TABLE `platformsupporttickets` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platformuserroles`
--

DROP TABLE IF EXISTS `platformuserroles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platformuserroles` (
  `SuperAdminId` int NOT NULL,
  `RoleId` int NOT NULL,
  `AssignedAt` datetime(6) NOT NULL,
  `AssignedBy` int DEFAULT NULL,
  PRIMARY KEY (`SuperAdminId`,`RoleId`),
  KEY `IX_PlatformUserRoles_RoleId` (`RoleId`),
  CONSTRAINT `FK_PlatformUserRoles_PlatformRoles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `platformroles` (`RoleId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_PlatformUserRoles_SuperAdmins_SuperAdminId` FOREIGN KEY (`SuperAdminId`) REFERENCES `superadmins` (`SuperAdminId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platformuserroles`
--

LOCK TABLES `platformuserroles` WRITE;
/*!40000 ALTER TABLE `platformuserroles` DISABLE KEYS */;
INSERT INTO `platformuserroles` VALUES (1,1,'2026-11-25 18:21:51.450834',NULL),(2,1,'2026-11-26 11:57:47.615094',NULL),(3,2,'2026-11-26 11:57:47.806457',NULL),(4,3,'2026-11-26 11:57:47.995041',NULL),(5,4,'2026-11-26 11:57:48.165973',NULL),(6,5,'2026-11-26 11:57:48.337957',NULL),(7,4,'2026-11-29 04:47:50.202210',2),(8,4,'2026-11-29 04:49:15.137484',2),(9,5,'2026-11-29 04:54:08.855279',1);
/*!40000 ALTER TABLE `platformuserroles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `registrations`
--

DROP TABLE IF EXISTS `registrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registrations` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MobileNumber` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Qualification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Program` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_registrations_Email` (`Email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registrations`
--

LOCK TABLES `registrations` WRITE;
/*!40000 ALTER TABLE `registrations` DISABLE KEYS */;
/*!40000 ALTER TABLE `registrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rolecompetencies`
--

DROP TABLE IF EXISTS `rolecompetencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rolecompetencies` (
  `RoleCompetencyId` int NOT NULL AUTO_INCREMENT,
  `RoleId` int NOT NULL,
  `CompetencyId` int NOT NULL,
  `RequiredLevel` int NOT NULL,
  PRIMARY KEY (`RoleCompetencyId`),
  KEY `IX_RoleCompetencies_CompetencyId` (`CompetencyId`),
  KEY `IX_RoleCompetencies_RoleId` (`RoleId`),
  CONSTRAINT `FK_RoleCompetencies_Competencies_CompetencyId` FOREIGN KEY (`CompetencyId`) REFERENCES `competencies` (`CompetencyId`) ON DELETE CASCADE,
  CONSTRAINT `FK_RoleCompetencies_Roles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `roles` (`RoleId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rolecompetencies`
--

LOCK TABLES `rolecompetencies` WRITE;
/*!40000 ALTER TABLE `rolecompetencies` DISABLE KEYS */;
/*!40000 ALTER TABLE `rolecompetencies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rolepermissions`
--

DROP TABLE IF EXISTS `rolepermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rolepermissions` (
  `RolePermissionId` int NOT NULL AUTO_INCREMENT,
  `Role` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `PermissionId` int NOT NULL,
  `CanView` tinyint(1) NOT NULL,
  `CanAdd` tinyint(1) NOT NULL,
  `CanEdit` tinyint(1) NOT NULL,
  `CanDelete` tinyint(1) NOT NULL,
  `CanAccess` tinyint(1) NOT NULL,
  PRIMARY KEY (`RolePermissionId`),
  UNIQUE KEY `IX_RolePermissions_OrganizationId_Role_PermissionId` (`OrganizationId`,`Role`,`PermissionId`),
  KEY `IX_RolePermissions_PermissionId` (`PermissionId`),
  CONSTRAINT `FK_RolePermissions_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE CASCADE,
  CONSTRAINT `FK_RolePermissions_Permissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `permissions` (`PermissionId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=131 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rolepermissions`
--

LOCK TABLES `rolepermissions` WRITE;
/*!40000 ALTER TABLE `rolepermissions` DISABLE KEYS */;
INSERT INTO `rolepermissions` VALUES (1,'SuperAdmin',NULL,1,1,1,1,1,1),(2,'SuperAdmin',NULL,2,1,1,1,1,1),(3,'SuperAdmin',NULL,3,1,1,1,1,1),(4,'SuperAdmin',NULL,4,1,1,1,1,1),(5,'SuperAdmin',NULL,5,1,1,1,1,1),(6,'SuperAdmin',NULL,6,1,1,1,1,1),(7,'SuperAdmin',NULL,7,1,1,1,1,1),(8,'HR',NULL,1,1,0,0,0,1),(9,'HR',NULL,2,1,1,1,0,1),(10,'HR',NULL,3,1,1,1,0,1),(11,'HR',NULL,4,1,1,1,0,1),(12,'HR',NULL,5,1,0,1,0,1),(13,'HR',NULL,6,1,0,0,0,1),(14,'HR',NULL,7,1,0,0,0,1),(15,'HR',NULL,11,1,1,1,0,1),(22,'Mentor',NULL,1,1,0,0,0,1),(23,'Mentor',NULL,2,0,0,0,0,0),(24,'Mentor',NULL,3,1,0,1,0,1),(25,'Mentor',NULL,4,1,0,1,0,1),(26,'Mentor',NULL,5,1,1,1,0,1),(27,'Mentor',NULL,6,1,1,1,0,1),(28,'Mentor',NULL,7,1,0,0,0,1),(29,'Employee',NULL,1,1,0,0,0,1),(30,'Employee',NULL,2,0,0,0,0,0),(31,'Employee',NULL,3,1,0,0,0,1),(32,'Employee',NULL,4,1,0,0,0,1),(33,'Employee',NULL,5,1,0,0,0,1),(34,'Employee',NULL,6,1,0,0,0,1),(35,'Employee',NULL,7,0,0,0,0,0),(36,'Organization',NULL,1,1,0,0,0,1),(37,'Organization',NULL,2,1,1,1,0,1),(38,'Organization',NULL,3,1,1,1,0,1),(39,'Organization',NULL,4,1,1,1,0,1),(40,'Organization',NULL,5,1,0,0,0,1),(41,'Organization',NULL,6,1,0,0,0,1),(42,'Organization',NULL,7,1,0,0,0,1),(43,'Student',NULL,1,1,0,0,0,1),(44,'Student',NULL,2,0,0,0,0,0),(45,'Student',NULL,3,1,0,0,0,1),(46,'Student',NULL,4,1,0,0,0,1),(47,'Student',NULL,5,1,0,0,0,1),(48,'Student',NULL,6,1,0,0,0,1),(49,'Student',NULL,7,0,0,0,0,0),(57,'SuperAdmin',NULL,8,1,1,1,1,1),(58,'SuperAdmin',NULL,9,1,1,1,1,1),(59,'HR',NULL,8,1,1,1,0,1),(60,'HR',NULL,9,1,1,1,0,1),(61,'OperationAssociate',NULL,8,1,1,1,0,1),(62,'OperationAssociate',NULL,9,1,1,1,0,1),(63,'Mentor',NULL,8,1,1,1,0,1),(64,'Mentor',NULL,9,1,1,1,0,1),(65,'Employee',NULL,8,1,0,0,0,1),(66,'Employee',NULL,9,1,1,1,0,1),(67,'Organization',NULL,8,1,1,1,0,1),(68,'Organization',NULL,9,1,1,1,0,1),(69,'Student',NULL,8,1,0,0,0,1),(70,'Student',NULL,9,0,0,0,0,0),(71,'OperationAssociate',NULL,1,1,0,0,0,1),(72,'OperationAssociate',NULL,2,1,0,0,0,1),(73,'OperationAssociate',NULL,3,1,0,0,0,1),(74,'OperationAssociate',NULL,4,1,1,1,0,1),(75,'OperationAssociate',NULL,5,1,1,1,0,1),(76,'OperationAssociate',NULL,6,1,0,0,0,1),(77,'OperationAssociate',NULL,7,1,0,0,0,1),(89,'HRRecruiter',NULL,1,1,0,0,0,1),(90,'HRRecruiter',NULL,2,1,1,1,0,1),(91,'HRRecruiter',NULL,3,1,1,1,0,1),(92,'HRRecruiter',NULL,4,1,1,1,0,1),(93,'HRRecruiter',NULL,5,1,0,1,0,1),(94,'HRRecruiter',NULL,6,1,0,0,0,1),(95,'HRRecruiter',NULL,7,1,0,0,0,1),(96,'HRRecruiter',NULL,8,1,1,1,0,1),(97,'HRRecruiter',NULL,9,1,1,1,0,1),(98,'HRExecutive',NULL,1,1,0,0,0,1),(99,'HRExecutive',NULL,2,1,1,1,0,1),(100,'HRExecutive',NULL,3,1,1,1,0,1),(101,'HRExecutive',NULL,4,1,1,1,0,1),(102,'HRExecutive',NULL,5,1,0,1,0,1),(103,'HRExecutive',NULL,6,1,0,0,0,1),(104,'HRExecutive',NULL,7,1,0,0,0,1),(105,'HRExecutive',NULL,8,1,1,1,0,1),(106,'HRExecutive',NULL,9,1,1,1,0,1),(107,'SuperAdmin',NULL,10,1,1,1,1,1),(108,'Organization',NULL,10,1,1,1,1,1),(109,'HR',NULL,10,1,1,1,1,1),(110,'HRRecruiter',NULL,10,1,1,1,0,1),(111,'HRExecutive',NULL,10,1,1,1,0,1),(112,'OperationAssociate',NULL,10,1,1,1,0,1),(113,'Mentor',NULL,10,1,0,0,0,1),(114,'Employee',NULL,10,0,0,0,0,0),(115,'Student',NULL,10,0,0,0,0,0),(116,'HR',NULL,12,1,0,0,0,1),(117,'HR',NULL,13,1,1,1,1,1),(118,'HR',NULL,14,1,1,1,1,1),(119,'HR',NULL,15,1,0,1,0,1),(121,'HR',NULL,17,1,1,1,1,1),(122,'Organization',NULL,18,1,1,1,0,1),(123,'SuperAdmin',NULL,19,1,0,1,0,1),(124,'Organization',NULL,19,1,0,1,0,1),(125,'SuperAdmin',NULL,20,1,0,1,0,1),(126,'Organization',NULL,20,1,0,1,0,1),(130,'Organization',NULL,21,1,0,1,0,1);
/*!40000 ALTER TABLE `rolepermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `RoleId` int NOT NULL AUTO_INCREMENT,
  `RoleName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `OrganizationId` int DEFAULT NULL,
  PRIMARY KEY (`RoleId`),
  KEY `IX_Roles_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Roles_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `skills`
--

DROP TABLE IF EXISTS `skills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `skills` (
  `SkillId` int NOT NULL AUTO_INCREMENT,
  `Name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Type` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  PRIMARY KEY (`SkillId`),
  KEY `IX_Skills_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Skills_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `skills`
--

LOCK TABLES `skills` WRITE;
/*!40000 ALTER TABLE `skills` DISABLE KEYS */;
/*!40000 ALTER TABLE `skills` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_login_events`
--

DROP TABLE IF EXISTS `student_login_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_login_events` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `Outcome` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Detail` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Suspicious` tinyint(1) NOT NULL,
  `SuspiciousReason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `DeviceType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Browser` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OperatingSystem` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_student_login_events_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_student_login_events_OrganizationId_Suspicious_CreatedAt` (`OrganizationId`,`Suspicious`,`CreatedAt`),
  KEY `IX_student_login_events_UserId_CreatedAt` (`UserId`,`CreatedAt`),
  CONSTRAINT `FK_student_login_events_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `users` (`UserId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_login_events`
--

LOCK TABLES `student_login_events` WRITE;
/*!40000 ALTER TABLE `student_login_events` DISABLE KEYS */;
INSERT INTO `student_login_events` VALUES (1,28,3,'Success',NULL,0,NULL,'9e7d0c910871626b8602534074ca5e8459716340f7214bd3056e0e148da6e87b','Desktop','Chrome','Windows','::1','2026-11-30 10:46:36.559584'),(2,28,3,'Success','ReplacedOtherDevice',0,NULL,'9c3d418fd5ccf27021162238c14e38086b39caa37eea17193bcd56f7a9928c9f','Mobile','Safari','iOS','::1','2026-11-30 10:46:37.396486'),(3,28,3,'Success',NULL,0,NULL,'9c3d418fd5ccf27021162238c14e38086b39caa37eea17193bcd56f7a9928c9f','Mobile','Safari','iOS','::1','2026-11-30 10:46:37.673864'),(4,28,3,'Success','ReplacedOtherDevice',1,'3 different devices in 24 hours','f6f0955fc0f471e4c0402006e12c2195b378280fc07ce19ae8874cee9b7d85c0','Tablet','Safari','iOS','::1','2026-11-30 10:46:37.935666'),(5,28,3,'Success','ReplacedOtherDevice',1,'4 different devices in 24 hours','3bb3a6802022fb9fd4185d9e0e931e0e7bbdf3d6ff34a66ab6480e5a281bf5e7','Desktop','Chrome','Windows','::1','2026-11-30 10:46:37.970211'),(6,28,3,'Success','ReplacedOtherDevice',1,'5 different devices in 24 hours','da46ee3e1e657df0d8525eb6dec9b38141273ce5be37cd083ad5f2308c1c2e3c','Tablet','Safari','iOS','::1','2026-11-30 10:46:37.969213'),(7,28,3,'Success','ReplacedOtherDevice',1,'6 different devices in 24 hours','b491e9d7038796db11a3295e7466cf5070ed3610fa9dd40aa4949ac5309ec737','Desktop','Chrome','Windows','::1','2026-11-30 10:46:37.973603'),(8,28,3,'Success','ReplacedOtherDevice',1,'7 different devices in 24 hours','8ac802ecc078ce1544efdc9f7a981cba9de351d26a6ce2be157d6dc542dbd431','Tablet','Safari','iOS','::1','2026-11-30 10:46:37.986285'),(9,28,3,'Failed','WrongPassword',0,NULL,NULL,'Desktop','Chrome','Windows','::1','2026-11-30 10:46:38.519327'),(10,28,3,'Success',NULL,1,'8 different devices in 24 hours','cf071892817bb8cca751f1e77c5ef2dc4fe45109622fffb7b5fc247a8b342f0f','Desktop','Chrome','Windows','::1','2026-11-30 10:46:38.729212'),(11,29,3,'Success',NULL,0,NULL,'f43f9d9d73c9b7fbdb10579ed600871b77f3a2d567d3219c4e4bfe19a05edc2a','Desktop','Chrome','Windows','::1','2026-11-30 10:46:38.933617'),(12,30,4,'Success',NULL,0,NULL,'72043371d0617416fe7d2dc47ce22a0dcbb27eb89bdf5f2f74755a6266d5d1f0','Desktop','Chrome','Windows','::1','2026-11-30 10:46:39.198823'),(13,28,3,'Success','ReplacedOtherDevice',1,'9 different devices in 24 hours','ced498ada9bb936cf2c123b76e6a0062601c4ff256c0fd977a8fea5bf6557abc','Mobile','Safari','iOS','::1','2026-11-30 10:46:39.411239'),(14,29,3,'Success',NULL,0,NULL,'48bf7fc994cd9d43e4f217b3a4c9fe089edba307598f141e052c577a8d4bafbe','Desktop','Chrome','Windows','::1','2026-11-30 10:47:11.654820'),(15,29,3,'Success',NULL,1,'3 different devices in 24 hours','fb471385734339a69e122d1d1ecc96cf99e27c0550ef2e7c4db533041019063e','Desktop','Chrome','Windows','::1','2026-11-30 10:48:14.578535'),(16,29,3,'Success','ReplacedOtherDevice',1,'4 different devices in 24 hours','68e1227cb0b188ac320d40907fb0431de84e7488bc110ff8d0573c12faa1c2d3','Mobile','Safari','iOS','::1','2026-11-30 10:48:28.879105'),(17,28,3,'Success','ReplacedOtherDevice',1,'10 different devices in 24 hours','131d29a6b8f914c47a5f8907b7f97ccfa1cefe6444be6a43f774363338e92284','Desktop','Chrome','Windows','::1','2026-11-30 11:27:05.475220'),(18,29,3,'Success','ReplacedOtherDevice',1,'5 different devices in 24 hours','570fa3b63fe5909581054b4904ef51179323753a5d8db5b1ae8c76c2f5dba2f8','Desktop','Chrome','Windows','::1','2026-11-30 11:27:08.709640'),(19,30,4,'Success',NULL,0,NULL,'a0ac66ab37f64b035c52444f7de496888e12b45db57e62bffc0dde6bd860c9e3','Desktop','Chrome','Windows','::1','2026-11-30 11:27:09.239898'),(20,28,3,'Success','ReplacedOtherDevice',1,'11 different devices in 24 hours','bdef127c5cc310f0b096d0af76b10e94b6b21ebac06d26518f6c66717961d922','Mobile','Safari','iOS','::1','2026-11-30 11:27:11.545681'),(21,29,3,'Success','ReplacedOtherDevice',1,'6 different devices in 24 hours','484968a02272981b8c967436223ba6a1591af984ca9951603ba7caaec6cf589d','Desktop','Chrome','Windows','::1','2026-11-30 11:28:06.708471'),(22,28,3,'Success','ReplacedOtherDevice',1,'12 different devices in 24 hours','3e66c492d6ff638c0112808a6175561c18f779d68a10661aac719c96766f9525','Desktop','Chrome','Windows','::1','2026-11-30 12:03:39.768190');
/*!40000 ALTER TABLE `student_login_events` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_sessions`
--

DROP TABLE IF EXISTS `student_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_sessions` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `SessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `UserId` int NOT NULL,
  `OrganizationId` int DEFAULT NULL,
  `DeviceIdHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DeviceType` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Browser` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `OperatingSystem` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `UserAgent` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IpAddress` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PasswordStamp` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `LastActivityAt` datetime(6) NOT NULL,
  `EndedAt` datetime(6) DEFAULT NULL,
  `EndReason` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `EndedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_student_sessions_SessionId` (`SessionId`),
  KEY `IX_student_sessions_OrganizationId_EndedAt_LastActivityAt` (`OrganizationId`,`EndedAt`,`LastActivityAt`),
  KEY `IX_student_sessions_UserId_EndedAt` (`UserId`,`EndedAt`),
  CONSTRAINT `FK_student_sessions_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `users` (`UserId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_sessions`
--

LOCK TABLES `student_sessions` WRITE;
/*!40000 ALTER TABLE `student_sessions` DISABLE KEYS */;
INSERT INTO `student_sessions` VALUES (1,'760b0fed51fb364f814581be3f7f3577',28,3,'9e7d0c910871626b8602534074ca5e8459716340f7214bd3056e0e148da6e87b','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36','::1','14bde4983f41c1db','2026-11-30 10:46:36.559584','2026-11-30 10:46:36.559584','2026-11-30 10:46:37.396486','Replaced','Student'),(2,'e2183c6df44f4c9c511a2371faaa4607',28,3,'9c3d418fd5ccf27021162238c14e38086b39caa37eea17193bcd56f7a9928c9f','Mobile','Safari','iOS','Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Mobile/15E148 Safari/604.1','::1','14bde4983f41c1db','2026-11-30 10:46:37.396486','2026-11-30 10:46:37.396486','2026-11-30 10:46:37.673864','Replaced','Student'),(3,'f7ea6518c1ad26e9dd32bd3d1be3f01b',28,3,'9c3d418fd5ccf27021162238c14e38086b39caa37eea17193bcd56f7a9928c9f','Mobile','Safari','iOS','Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Mobile/15E148 Safari/604.1','::1','14bde4983f41c1db','2026-11-30 10:46:37.673864','2026-11-30 10:46:37.673864','2026-11-30 10:46:37.935666','Replaced','Student'),(4,'b1a947aa852fa9dbb78cafd0edbe839d',28,3,'f6f0955fc0f471e4c0402006e12c2195b378280fc07ce19ae8874cee9b7d85c0','Tablet','Safari','iOS','Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Safari/604.1','::1','14bde4983f41c1db','2026-11-30 10:46:37.935666','2026-11-30 10:46:37.935666','2026-11-30 10:46:37.970211','Replaced','Student'),(5,'4f9d50ad8b0131981ab1ef3702caabad',28,3,'3bb3a6802022fb9fd4185d9e0e931e0e7bbdf3d6ff34a66ab6480e5a281bf5e7','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36','::1','14bde4983f41c1db','2026-11-30 10:46:37.970211','2026-11-30 10:46:37.970211','2026-11-30 10:46:37.969213','Replaced','Student'),(6,'831d0e1e4979bfbc0f6fe86168bc3472',28,3,'da46ee3e1e657df0d8525eb6dec9b38141273ce5be37cd083ad5f2308c1c2e3c','Tablet','Safari','iOS','Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Safari/604.1','::1','14bde4983f41c1db','2026-11-30 10:46:37.969213','2026-11-30 10:46:37.969213','2026-11-30 10:46:37.973603','Replaced','Student'),(7,'5867fc45bccda9f3d83af482e4634894',28,3,'b491e9d7038796db11a3295e7466cf5070ed3610fa9dd40aa4949ac5309ec737','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36','::1','14bde4983f41c1db','2026-11-30 10:46:37.973603','2026-11-30 10:46:37.973603','2026-11-30 10:46:37.986285','Replaced','Student'),(8,'ad68060f46847f3c0ea8f7390be1e480',28,3,'8ac802ecc078ce1544efdc9f7a981cba9de351d26a6ce2be157d6dc542dbd431','Tablet','Safari','iOS','Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Safari/604.1','::1','14bde4983f41c1db','2026-11-30 10:46:37.986285','2026-11-30 10:46:37.986285','2026-11-30 10:46:38.203625','Logout','Student'),(9,'5f56e4266bdd86c722a188ea6925f258',28,3,'cf071892817bb8cca751f1e77c5ef2dc4fe45109622fffb7b5fc247a8b342f0f','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36','::1','14bde4983f41c1db','2026-11-30 10:46:38.729212','2026-11-30 10:46:38.729212','2026-11-30 10:46:39.411239','Replaced','Student'),(10,'60b7e354d3c54067ea358ccd522ad2e5',29,3,'f43f9d9d73c9b7fbdb10579ed600871b77f3a2d567d3219c4e4bfe19a05edc2a','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36','::1','790b98ef9c36d82f','2026-11-30 10:46:38.933617','2026-11-30 10:46:38.933617','2026-11-30 10:46:40.189462','ForcedByAdmin','OrganizationAdmin:3'),(11,'8296f043682717e0db96c0c7443983a5',30,4,'72043371d0617416fe7d2dc47ce22a0dcbb27eb89bdf5f2f74755a6266d5d1f0','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36','::1','4f0bc7d26f263552','2026-11-30 10:46:39.198823','2026-11-30 10:46:39.198823','2026-11-30 10:47:11.438470','PasswordChanged','System'),(12,'237a702c3af265fc4c574910055121eb',28,3,'ced498ada9bb936cf2c123b76e6a0062601c4ff256c0fd977a8fea5bf6557abc','Mobile','Safari','iOS','Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 Version/17.0 Mobile/15E148 Safari/604.1','::1','14bde4983f41c1db','2026-11-30 10:46:39.411239','2026-11-30 10:46:39.411239','2026-11-30 11:27:05.475220','Replaced','Student'),(13,'384453bc541485746fdf17e7a484dcbe',29,3,'48bf7fc994cd9d43e4f217b3a4c9fe089edba307598f141e052c577a8d4bafbe','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36','::1','790b98ef9c36d82f','2026-11-30 10:47:11.654820','2026-11-30 10:47:11.654820','2026-11-30 10:47:42.741687','AccountDeleted','System'),(14,'cef1839e999fd6b1cb3c419b091dc80b',29,3,'fb471385734339a69e122d1d1ecc96cf99e27c0550ef2e7c4db533041019063e','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0 Safari/537.36','::1','790b98ef9c36d82f','2026-11-30 10:48:14.578535','2026-11-30 10:48:14.578535','2026-11-30 10:48:28.879105','Replaced','Student'),(15,'491b2d2c27ddfa32b2f5b1079ffcb956',29,3,'68e1227cb0b188ac320d40907fb0431de84e7488bc110ff8d0573c12faa1c2d3','Mobile','Safari','iOS','Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) Mobile/15E148 Safari/604.1','::1','790b98ef9c36d82f','2026-11-30 10:48:28.879105','2026-11-30 10:48:28.879105','2026-11-30 11:27:08.709640','Replaced','Student'),(16,'5e76b7be5e0255f9313a8199d6ba3578',28,3,'131d29a6b8f914c47a5f8907b7f97ccfa1cefe6444be6a43f774363338e92284','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0 Safari/537.36','::1','14bde4983f41c1db','2026-11-30 11:27:05.475220','2026-11-30 11:27:05.475220','2026-11-30 11:27:11.545681','Replaced','Student'),(17,'07dde5afc76dde1399dc3024017f6df9',29,3,'570fa3b63fe5909581054b4904ef51179323753a5d8db5b1ae8c76c2f5dba2f8','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0 Safari/537.36','::1','790b98ef9c36d82f','2026-11-30 11:27:08.709640','2026-11-30 11:27:08.709640','2026-11-30 11:28:06.708471','Replaced','Student'),(18,'e76efa484810a740d95e047a88384b7f',30,4,'a0ac66ab37f64b035c52444f7de496888e12b45db57e62bffc0dde6bd860c9e3','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0 Safari/537.36','::1','4f0bc7d26f263552','2026-11-30 11:27:09.239898','2026-11-30 11:27:09.239898',NULL,NULL,NULL),(19,'6047e0ff108eb2d752f35a29a067b433',28,3,'bdef127c5cc310f0b096d0af76b10e94b6b21ebac06d26518f6c66717961d922','Mobile','Safari','iOS','Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) Mobile/15E148 Safari/604.1','::1','14bde4983f41c1db','2026-11-30 11:27:11.545681','2026-11-30 11:27:11.545681','2026-11-30 12:03:39.768190','Replaced','Student'),(20,'c316476c40ef2a7cc8c1989c2a6d6c25',29,3,'484968a02272981b8c967436223ba6a1591af984ca9951603ba7caaec6cf589d','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0 Safari/537.36','::1','790b98ef9c36d82f','2026-11-30 11:28:06.708471','2026-11-30 11:28:06.708471',NULL,NULL,NULL),(21,'eb127da852900b844cc1f5448e485693',28,3,'3e66c492d6ff638c0112808a6175561c18f779d68a10661aac719c96766f9525','Desktop','Chrome','Windows','Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0 Safari/537.36','::1','14bde4983f41c1db','2026-11-30 12:03:39.768190','2026-11-30 12:03:39.768190',NULL,NULL,NULL);
/*!40000 ALTER TABLE `student_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `studentassessmentanswers`
--

DROP TABLE IF EXISTS `studentassessmentanswers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `studentassessmentanswers` (
  `AnswerId` int NOT NULL AUTO_INCREMENT,
  `StudentAssessmentId` int NOT NULL,
  `QuestionId` int NOT NULL,
  `SelectedOptionId` int DEFAULT NULL,
  `AnswerText` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsCorrect` tinyint(1) NOT NULL,
  `MarksAwarded` decimal(18,2) NOT NULL,
  `SavedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`AnswerId`),
  UNIQUE KEY `IX_StudentAssessmentAnswers_StudentAssessmentId_QuestionId` (`StudentAssessmentId`,`QuestionId`),
  KEY `IX_StudentAssessmentAnswers_QuestionId` (`QuestionId`),
  CONSTRAINT `FK_StudentAssessmentAnswers_AssessmentQuestions_QuestionId` FOREIGN KEY (`QuestionId`) REFERENCES `assessmentquestions` (`QuestionId`) ON DELETE CASCADE,
  CONSTRAINT `FK_StudentAssessmentAnswers_StudentAssessments_StudentAssessmen~` FOREIGN KEY (`StudentAssessmentId`) REFERENCES `studentassessments` (`StudentAssessmentId`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `studentassessmentanswers`
--

LOCK TABLES `studentassessmentanswers` WRITE;
/*!40000 ALTER TABLE `studentassessmentanswers` DISABLE KEYS */;
INSERT INTO `studentassessmentanswers` VALUES (1,1,11,41,NULL,1,10.00,'2026-11-30 11:27:10.900794'),(2,1,12,43,NULL,1,10.00,'2026-11-30 11:27:11.081441'),(3,1,13,46,NULL,0,0.00,'2026-11-30 11:27:12.876123'),(4,7,11,41,NULL,1,10.00,'2026-11-30 11:27:13.300839'),(5,9,11,41,NULL,1,10.00,'2026-11-30 11:28:28.589128');
/*!40000 ALTER TABLE `studentassessmentanswers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `studentassessments`
--

DROP TABLE IF EXISTS `studentassessments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `studentassessments` (
  `StudentAssessmentId` int NOT NULL AUTO_INCREMENT,
  `AssessmentId` int NOT NULL,
  `StudentId` int NOT NULL,
  `StartedAt` datetime(6) NOT NULL,
  `SubmittedAt` datetime(6) DEFAULT NULL,
  `Score` decimal(18,2) NOT NULL,
  `Percentage` decimal(5,2) NOT NULL,
  `Result` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActiveMarker` tinyint unsigned DEFAULT NULL,
  `AttemptNo` int NOT NULL DEFAULT '1',
  `DeadlineAt` datetime(6) DEFAULT NULL,
  `ReviewNote` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ReviewStatus` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'None',
  `ReviewedAt` datetime(6) DEFAULT NULL,
  `ReviewedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ShuffleSeed` int NOT NULL DEFAULT '0',
  `SubmittedBy` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SuspiciousEvents` int NOT NULL DEFAULT '0',
  `TotalEvents` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`StudentAssessmentId`),
  UNIQUE KEY `IX_StudentAssessments_StudentId_AssessmentId_ActiveMarker` (`StudentId`,`AssessmentId`,`ActiveMarker`),
  KEY `IX_StudentAssessments_AssessmentId` (`AssessmentId`),
  KEY `IX_StudentAssessments_Status_DeadlineAt` (`Status`,`DeadlineAt`),
  CONSTRAINT `FK_StudentAssessments_Assessments_AssessmentId` FOREIGN KEY (`AssessmentId`) REFERENCES `assessments` (`AssessmentId`) ON DELETE CASCADE,
  CONSTRAINT `FK_StudentAssessments_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `studentassessments`
--

LOCK TABLES `studentassessments` WRITE;
/*!40000 ALTER TABLE `studentassessments` DISABLE KEYS */;
INSERT INTO `studentassessments` VALUES (1,3,17,'2026-11-30 11:27:09.752314','2026-11-30 11:27:12.923055',20.00,66.67,'Pass','Submitted',NULL,1,'2026-11-30 11:37:09.752314','Two tab switches early on; check with the student','Flagged','2026-11-30 11:27:12.635555','OrganizationAdmin:3','6047e0ff108eb2d752f35a29a067b433',1888259932,'Student',4,6),(7,3,18,'2026-11-30 11:27:13.199315','2026-11-30 11:27:27.144284',10.00,33.33,'Fail','Submitted',NULL,1,'2026-11-30 11:25:13.000000',NULL,'None',NULL,NULL,'07dde5afc76dde1399dc3024017f6df9',2016700779,'Timer',0,2),(8,4,19,'2026-11-30 11:27:28.653780','2026-11-30 11:27:28.824025',0.00,0.00,'Fail','Submitted',NULL,1,'2026-11-30 11:37:28.653780',NULL,'None',NULL,NULL,'e76efa484810a740d95e047a88384b7f',1723760402,'Student',0,2),(9,3,18,'2026-11-30 11:28:06.919460','2026-11-30 11:40:00.516106',10.00,33.33,'Fail','Submitted',NULL,2,'2026-11-30 11:38:06.919460',NULL,'None',NULL,NULL,'c316476c40ef2a7cc8c1989c2a6d6c25',1042770062,'Timer',3,5);
/*!40000 ALTER TABLE `studentassessments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `studentenrollments`
--

DROP TABLE IF EXISTS `studentenrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `studentenrollments` (
  `EnrollmentId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `StudentId` int NOT NULL,
  `CourseId` int NOT NULL,
  `BatchId` int NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `EnrolledAt` datetime(6) NOT NULL,
  `EndedAt` datetime(6) DEFAULT NULL,
  `ActiveCourseId` int GENERATED ALWAYS AS ((case when (`IsActive` = 1) then `CourseId` else NULL end)) STORED,
  PRIMARY KEY (`EnrollmentId`),
  UNIQUE KEY `UX_StudentEnrollments_ActiveCourse` (`OrganizationId`,`StudentId`,`ActiveCourseId`),
  KEY `IX_StudentEnrollments_BatchId` (`BatchId`),
  KEY `IX_StudentEnrollments_CourseId` (`CourseId`),
  KEY `IX_StudentEnrollments_OrganizationId_BatchId_IsActive` (`OrganizationId`,`BatchId`,`IsActive`),
  KEY `IX_StudentEnrollments_StudentId` (`StudentId`),
  CONSTRAINT `FK_StudentEnrollments_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_StudentEnrollments_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_StudentEnrollments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_StudentEnrollments_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `studentenrollments`
--

LOCK TABLES `studentenrollments` WRITE;
/*!40000 ALTER TABLE `studentenrollments` DISABLE KEYS */;
INSERT INTO `studentenrollments` (`EnrollmentId`, `OrganizationId`, `StudentId`, `CourseId`, `BatchId`, `IsActive`, `EnrolledAt`, `EndedAt`) VALUES (1,1,1,1,3,1,'2026-11-02 06:52:48.629490',NULL),(2,1,2,3,1,1,'2026-11-02 08:58:26.179666',NULL),(3,1,3,3,1,1,'2026-11-02 10:11:25.797695',NULL),(4,1,4,5,2,1,'2026-11-02 11:08:52.357951',NULL),(5,1,5,3,1,1,'2026-11-03 10:03:58.470745',NULL),(6,1,6,5,2,1,'2026-11-03 11:47:45.584705',NULL),(7,1,7,5,2,1,'2026-11-03 12:04:58.783533',NULL),(8,1,8,9,5,1,'2026-11-06 10:24:22.926780',NULL),(9,1,9,1,3,1,'2026-11-06 10:27:40.997864',NULL),(10,1,10,3,1,1,'2026-11-09 05:30:37.713830',NULL),(11,1,10,5,2,1,'2026-11-09 05:30:40.497244',NULL),(12,1,2,5,2,1,'2026-11-09 05:43:13.072256',NULL),(13,1,7,3,1,1,'2026-11-11 05:54:37.652787',NULL),(14,1,11,3,1,1,'2026-11-11 06:04:45.975480',NULL),(15,1,11,1,3,1,'2026-11-11 06:04:48.104114',NULL),(16,1,12,1,3,1,'2026-11-11 06:41:13.054334',NULL),(17,1,13,1,3,1,'2026-11-11 08:59:38.562488',NULL),(18,1,12,3,1,1,'2026-11-13 04:56:43.437203',NULL),(19,1,14,2,6,1,'2026-11-18 05:00:08.700956',NULL),(20,1,15,2,6,1,'2026-11-18 05:49:51.972888',NULL),(21,1,16,7,7,1,'2026-11-24 09:02:40.495856',NULL),(22,1,15,7,7,1,'2026-11-24 09:21:48.899033',NULL),(23,1,15,11,10,1,'2026-11-24 10:26:45.823595',NULL);
/*!40000 ALTER TABLE `studentenrollments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `students`
--

DROP TABLE IF EXISTS `students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students` (
  `StudentId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `FirstName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LastName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Phone` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CourseId` int NOT NULL,
  `BatchId` int NOT NULL,
  `MentorId` int DEFAULT NULL,
  `CourseDates` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Attendance` decimal(5,2) NOT NULL,
  `AssessmentsCleared` int NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `GoogleSubjectId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ProfilePhotoUrl` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`StudentId`),
  UNIQUE KEY `IX_Students_GoogleSubjectId` (`GoogleSubjectId`),
  KEY `IX_Students_BatchId` (`BatchId`),
  KEY `IX_Students_CourseId` (`CourseId`),
  KEY `IX_Students_Email` (`Email`),
  KEY `IX_Students_MentorId` (`MentorId`),
  KEY `IX_Students_OrganizationId_Email` (`OrganizationId`,`Email`),
  CONSTRAINT `FK_Students_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Students_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Students_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `mentors` (`MentorId`),
  CONSTRAINT `FK_Students_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `students`
--

LOCK TABLES `students` WRITE;
/*!40000 ALTER TABLE `students` DISABLE KEYS */;
INSERT INTO `students` VALUES (1,1,'Test','Student','test.student@example.com','9876543210',1,3,3,'',0.00,0,'Active','',NULL,NULL,1,'2026-11-02 11:09:33.055044','OrganizationAdmin'),(2,1,'Test','MAHI','srinivas1234@gmail.com','9876543211',3,1,1,'',0.00,0,'Inactive','',NULL,NULL,0,NULL,NULL),(3,1,'mahesh','DHONI','maheshdhoni@gmail.com','7566566433',3,1,6,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(4,1,'srinivas','viajy','srinish@gmail.com','7476566388',5,2,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(5,1,'Test','Student','YOUR_PERSONAL_GMAIL@gmail.com','9876543210',3,1,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(6,1,'Rahul','Kumar','your_test_email@gmail.com','9876543210',5,2,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(7,1,'vishal','babu','vishalgoud664@gmail.com','7981948102',5,2,1,'',0.00,0,'Active','',NULL,'/uploads/profile-photos/student/7_fbc01e2c8bb54a3b9de81dfacb1f07f4.jpg',0,NULL,NULL),(8,1,'Luna','John','lunajohn123@gmail.com','9643777288',9,5,5,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(9,1,'Durvan','Dontala','durvandontala123@gmail.com','9848026571',1,3,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(10,1,'Venkata','Vedansh','vedansh@gmail.com','6324527432',3,1,1,'',0.00,0,'Active','',NULL,NULL,1,'2026-11-09 05:38:39.129127','OrganizationAdmin'),(11,1,'Mukesh','yedida','mukesh@gmail.com','8125336729',3,1,6,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(12,1,'Narendra','Kumar','narendra@gmail.com','7645623542',1,3,1,'',0.00,0,'Active','',NULL,'/uploads/profile-photos/student/12_ae3ccaa84fe748b6917f74d05160bf69.png',0,NULL,NULL),(13,1,'saiiiii','rapur','sairapur@gmail.com','8777584499',1,3,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(14,1,'kadiveti','Narendra','kadivetinarendra2000@gmail.com','6300044926',2,6,1,NULL,0.00,0,'Active','',NULL,NULL,1,'2026-11-18 05:36:53.957441','OrganizationAdmin'),(15,1,'kadiveti','Naren','kadivetinarendra2104@gmail.com','6300044926',2,6,1,NULL,0.00,0,'Active','','117291132279218592051',NULL,0,NULL,NULL),(16,1,'narayana','venkat','naninarendra2000@gmail.com','6300044926',7,7,2,NULL,0.00,0,'Active','',NULL,'/uploads/profile-photos/student/16_cae258f3d679474499d89e36d108b7c0.jpeg',0,NULL,NULL),(17,3,'7I Test','Student A1','7i.student.a1@kini-test.test','',12,11,NULL,NULL,0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(18,3,'7I Test','Student A2','7i.student.a2@kini-test.test','',12,11,NULL,NULL,0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(19,4,'7I Test','Student B1','7i.student.b1@kini-test.test','',13,12,NULL,NULL,0.00,0,'Active','',NULL,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `students` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptionhistory`
--

DROP TABLE IF EXISTS `subscriptionhistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptionhistory` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `SubscriptionId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Action` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToStatus` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `FromPlanId` int DEFAULT NULL,
  `ToPlanId` int DEFAULT NULL,
  `PeriodStart` datetime(6) DEFAULT NULL,
  `PeriodEnd` datetime(6) DEFAULT NULL,
  `OrderId` int DEFAULT NULL,
  `ActorType` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorId` int DEFAULT NULL,
  `Notes` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_SubscriptionHistory_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_SubscriptionHistory_SubscriptionId_CreatedAt` (`SubscriptionId`,`CreatedAt`),
  CONSTRAINT `FK_SubscriptionHistory_Subscriptions_SubscriptionId` FOREIGN KEY (`SubscriptionId`) REFERENCES `subscriptions` (`SubscriptionId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptionhistory`
--

LOCK TABLES `subscriptionhistory` WRITE;
/*!40000 ALTER TABLE `subscriptionhistory` DISABLE KEYS */;
INSERT INTO `subscriptionhistory` VALUES (1,1,4,'Created',NULL,'PendingVerification',NULL,2,NULL,NULL,1,'SuperAdmin',3,'Trial · Professional · Trial · 0.00 INR','2026-11-26 12:07:03.939672'),(2,1,4,'TrialStarted','PendingVerification','Trial',2,2,'2026-11-26 12:07:03.990059','2026-12-10 12:07:03.990059',1,'SuperAdmin',3,NULL,'2026-11-26 12:07:04.064562'),(3,2,3,'Created',NULL,'PendingPayment',NULL,1,NULL,NULL,2,'SuperAdmin',2,'New · Basic · Monthly · 1999.00 INR','2026-11-26 12:07:46.181520'),(4,2,3,'Activated','PendingVerification','Active',1,1,'2026-11-26 12:10:20.894966','2026-12-26 12:10:20.894966',2,'SuperAdmin',4,NULL,'2026-11-26 12:10:20.911854'),(5,2,3,'CheckoutStarted',NULL,'Active',NULL,1,NULL,NULL,3,'OrganizationAdmin',3,'Renewal · Basic · Monthly · 1999.00 INR','2026-11-26 15:06:11.512034'),(6,2,3,'Renewed','Active','Active',1,1,'2026-11-26 12:10:20.894966','2027-01-26 12:10:20.894966',3,'SuperAdmin',4,NULL,'2026-11-26 15:17:14.183517'),(7,3,5,'Created',NULL,'PendingPayment',NULL,1,NULL,NULL,4,'Applicant',NULL,'New · Basic · Monthly · 1999.00 INR','2026-11-27 08:10:19.896345'),(8,4,6,'Created',NULL,'PendingVerification',NULL,1,NULL,NULL,5,'Applicant',NULL,'Trial · Basic · Trial · 0.00 INR','2026-11-27 09:45:30.809301'),(9,4,6,'TrialStarted','PendingVerification','Trial',1,1,'2026-11-27 10:04:14.661410','2026-12-11 10:04:14.661410',5,'SuperAdmin',1,NULL,'2026-11-27 10:04:15.467779'),(10,5,7,'Created',NULL,'PendingPayment',NULL,2,NULL,NULL,6,'Applicant',NULL,'New · Professional · Monthly · 4999.00 INR','2026-11-27 10:08:40.649394'),(11,6,8,'Created',NULL,'PendingPayment',NULL,2,NULL,NULL,7,'Applicant',NULL,'New · Professional · Monthly · 4999.00 INR','2026-11-27 10:19:03.742507'),(12,7,9,'Created',NULL,'PendingPayment',NULL,2,NULL,NULL,8,'Applicant',NULL,'New · Professional · Monthly · 4999.00 INR','2026-11-27 10:23:38.733312'),(13,8,10,'Created',NULL,'PendingPayment',NULL,2,NULL,NULL,9,'Applicant',NULL,'New · Professional · Monthly · 4999.00 INR','2026-11-27 10:37:07.701065'),(14,9,11,'Created',NULL,'PendingVerification',NULL,2,NULL,NULL,10,'Applicant',NULL,'Trial · Professional · Trial · 0.00 INR','2026-11-27 10:42:44.367163'),(15,10,12,'Created',NULL,'PendingPayment',NULL,1,NULL,NULL,11,'Applicant',NULL,'New · Basic · Monthly · 1999.00 INR','2026-11-28 05:43:19.461673'),(16,11,1,'Created',NULL,'PendingPayment',NULL,1,NULL,NULL,12,'OrganizationAdmin',1,'New · Basic · Monthly · 1999.00 INR','2026-11-28 10:49:14.084153'),(17,12,13,'Created',NULL,'PendingPayment',NULL,2,NULL,NULL,13,'Applicant',NULL,'New · Professional · Monthly · 4999.00 INR','2026-11-28 17:25:22.886076'),(18,13,14,'Created',NULL,'PendingVerification',NULL,2,NULL,NULL,14,'Applicant',NULL,'Trial · Professional · Trial · 0.00 INR','2026-11-28 17:44:33.618218'),(19,13,14,'TrialStarted','PendingVerification','Trial',2,2,'2026-11-28 17:44:51.612729','2026-12-12 17:44:51.612729',14,'SuperAdmin',1,NULL,'2026-11-28 17:44:52.457907');
/*!40000 ALTER TABLE `subscriptionhistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptioninvoices`
--

DROP TABLE IF EXISTS `subscriptioninvoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptioninvoices` (
  `InvoiceId` int NOT NULL AUTO_INCREMENT,
  `InvoiceNumber` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int NOT NULL,
  `OrderId` int NOT NULL,
  `PaymentId` int DEFAULT NULL,
  `SellerName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SellerAddress` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `SellerGstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BuyerCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerAddress` varchar(700) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerGstNumber` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `BuyerEmail` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `PlanName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PeriodStart` datetime(6) NOT NULL,
  `PeriodEnd` datetime(6) NOT NULL,
  `BaseAmount` decimal(18,2) NOT NULL,
  `DiscountAmount` decimal(18,2) NOT NULL,
  `TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TaxPercent` decimal(5,2) NOT NULL,
  `TaxAmount` decimal(18,2) NOT NULL,
  `TotalAmount` decimal(18,2) NOT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PaymentReference` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IssuedAt` datetime(6) NOT NULL,
  `EmailedAt` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`InvoiceId`),
  UNIQUE KEY `IX_SubscriptionInvoices_InvoiceNumber` (`InvoiceNumber`),
  UNIQUE KEY `IX_SubscriptionInvoices_OrderId` (`OrderId`),
  KEY `IX_SubscriptionInvoices_IssuedAt` (`IssuedAt`),
  KEY `IX_SubscriptionInvoices_OrganizationId_IssuedAt` (`OrganizationId`,`IssuedAt`),
  KEY `IX_SubscriptionInvoices_PaymentId` (`PaymentId`),
  CONSTRAINT `FK_SubscriptionInvoices_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_SubscriptionInvoices_SubscriptionOrders_OrderId` FOREIGN KEY (`OrderId`) REFERENCES `subscriptionorders` (`OrderId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_SubscriptionInvoices_SubscriptionPayments_PaymentId` FOREIGN KEY (`PaymentId`) REFERENCES `subscriptionpayments` (`PaymentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptioninvoices`
--

LOCK TABLES `subscriptioninvoices` WRITE;
/*!40000 ALTER TABLE `subscriptioninvoices` DISABLE KEYS */;
INSERT INTO `subscriptioninvoices` VALUES (1,'KINI-2026-00001',3,2,1,'Kini Test Payments (local test)',NULL,NULL,'Test Institute A','ORG-0003','Testville, Karnataka, India',NULL,'owner.a@kini-test.test','Basic','Monthly','2026-11-26 12:10:20.894966','2026-12-26 12:10:20.894966',1999.00,0.00,NULL,0.00,0.00,1999.00,'INR','900000000001','Paid','2026-11-26 12:10:20.925323',NULL),(2,'KINI-2026-00002',3,3,2,'Kini Test Payments (local test)',NULL,NULL,'Test Institute A','ORG-0003','Testville, Karnataka, India',NULL,'owner.a@kini-test.test','Basic','Monthly','2026-11-26 12:10:20.894966','2027-01-26 12:10:20.894966',1999.00,0.00,NULL,0.00,0.00,1999.00,'INR','612345678901','Paid','2026-11-26 15:17:14.273328',NULL);
/*!40000 ALTER TABLE `subscriptioninvoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptionnotifications`
--

DROP TABLE IF EXISTS `subscriptionnotifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptionnotifications` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `SubscriptionId` int NOT NULL,
  `Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PeriodEnd` datetime(6) NOT NULL,
  `Channel` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SentAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `IX_SubscriptionNotifications_SubscriptionId_Kind_PeriodEnd_Chan~` (`SubscriptionId`,`Kind`,`PeriodEnd`,`Channel`),
  CONSTRAINT `FK_SubscriptionNotifications_Subscriptions_SubscriptionId` FOREIGN KEY (`SubscriptionId`) REFERENCES `subscriptions` (`SubscriptionId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptionnotifications`
--

LOCK TABLES `subscriptionnotifications` WRITE;
/*!40000 ALTER TABLE `subscriptionnotifications` DISABLE KEYS */;
INSERT INTO `subscriptionnotifications` VALUES (1,1,'D15','2026-12-10 12:07:03.990059','Email','2026-11-26 12:19:30.797650'),(2,1,'D15','2026-12-10 12:07:03.990059','InApp','2026-11-26 12:19:30.797650'),(3,2,'D30','2026-12-26 12:10:20.894966','Email','2026-11-26 12:19:30.797650'),(4,2,'D30','2026-12-26 12:10:20.894966','InApp','2026-11-26 12:19:30.797650'),(5,4,'D15','2026-12-11 10:04:14.661410','Email','2026-11-27 10:25:53.211647'),(6,4,'D15','2026-12-11 10:04:14.661410','InApp','2026-11-27 10:25:53.211647'),(7,13,'D15','2026-12-12 17:44:51.612729','Email','2026-11-28 18:04:11.404072'),(8,13,'D15','2026-12-12 17:44:51.612729','InApp','2026-11-28 18:04:11.404072'),(9,1,'D7','2026-12-10 12:07:03.990059','Email','2026-12-04 04:12:00.569805'),(10,1,'D7','2026-12-10 12:07:03.990059','InApp','2026-12-04 04:12:00.569805'),(11,4,'D7','2026-12-11 10:04:14.661410','Email','2026-12-05 03:21:18.477358'),(12,4,'D7','2026-12-11 10:04:14.661410','InApp','2026-12-05 03:21:18.477358');
/*!40000 ALTER TABLE `subscriptionnotifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptionorders`
--

DROP TABLE IF EXISTS `subscriptionorders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptionorders` (
  `OrderId` int NOT NULL AUTO_INCREMENT,
  `OrderNumber` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OrganizationId` int NOT NULL,
  `SubscriptionId` int DEFAULT NULL,
  `PlanId` int NOT NULL,
  `Kind` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PeriodMonths` int NOT NULL,
  `PlanCode` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PlanName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `BaseAmount` decimal(18,2) NOT NULL,
  `DiscountAmount` decimal(18,2) NOT NULL,
  `TaxLabel` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `TaxPercent` decimal(5,2) NOT NULL,
  `TaxAmount` decimal(18,2) NOT NULL,
  `TotalAmount` decimal(18,2) NOT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreditDays` int NOT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ExpiresAt` datetime(6) NOT NULL,
  `AccessKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `IdempotencyKeyHash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedBySuperAdminId` int DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`OrderId`),
  UNIQUE KEY `IX_SubscriptionOrders_OrderNumber` (`OrderNumber`),
  UNIQUE KEY `IX_SubscriptionOrders_OrganizationId_IdempotencyKeyHash` (`OrganizationId`,`IdempotencyKeyHash`),
  KEY `IX_SubscriptionOrders_AccessKeyHash` (`AccessKeyHash`),
  KEY `IX_SubscriptionOrders_OrganizationId_Status` (`OrganizationId`,`Status`),
  KEY `IX_SubscriptionOrders_PlanId` (`PlanId`),
  KEY `IX_SubscriptionOrders_SubscriptionId` (`SubscriptionId`),
  CONSTRAINT `FK_SubscriptionOrders_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_SubscriptionOrders_SubscriptionPlans_PlanId` FOREIGN KEY (`PlanId`) REFERENCES `subscriptionplans` (`PlanId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_SubscriptionOrders_Subscriptions_SubscriptionId` FOREIGN KEY (`SubscriptionId`) REFERENCES `subscriptions` (`SubscriptionId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptionorders`
--

LOCK TABLES `subscriptionorders` WRITE;
/*!40000 ALTER TABLE `subscriptionorders` DISABLE KEYS */;
INSERT INTO `subscriptionorders` VALUES (1,'SO-20261126-1595A129',4,1,2,'Trial','Trial',0,'PROFESSIONAL','Professional',0.00,0.00,NULL,0.00,0.00,0.00,'INR',14,'Completed','2026-12-03 12:07:03.758894',NULL,NULL,3,'2026-11-26 12:07:03.758894','2026-11-26 12:07:03.990059','cbe1e6d97d2d4a619aae5f4b608ab7dc'),(2,'SO-20261126-290508AA',3,2,1,'New','Monthly',1,'BASIC','Basic',1999.00,0.00,NULL,0.00,0.00,1999.00,'INR',0,'Completed','2026-12-03 12:07:46.139477',NULL,NULL,2,'2026-11-26 12:07:46.139477','2026-11-26 12:10:20.894966','0a408d38f02243e8aae663f087de1513'),(3,'SO-20261126-4F859459',3,2,1,'Renewal','Monthly',1,'BASIC','Basic',1999.00,0.00,NULL,0.00,0.00,1999.00,'INR',0,'Completed','2026-12-03 15:06:10.998842',NULL,NULL,NULL,'2026-11-26 15:06:10.998842','2026-11-26 15:17:14.120445','2104342b8d2b47f095f297f1c07c049e'),(4,'SO-20261127-EE73982C',5,3,1,'New','Monthly',1,'BASIC','Basic',1999.00,0.00,NULL,0.00,0.00,1999.00,'INR',0,'AwaitingPayment','2026-12-04 08:10:19.214126','2a44856d7665ac22b80b9e13502bd6cbf344654f7bf7608d29d0fc5dcffa3177',NULL,NULL,'2026-11-27 08:10:19.214126','2026-11-27 08:10:19.214126','393caa2078b24786aaf987fb40968b74'),(5,'SO-20261127-AA870370',6,4,1,'Trial','Trial',0,'BASIC','Basic',0.00,0.00,NULL,0.00,0.00,0.00,'INR',14,'Completed','2026-12-04 09:45:30.757986','13edbd2c0b6dffa62cd2385642341185c1af7b0799d3eb6afe3f7ff013130c36',NULL,NULL,'2026-11-27 09:45:30.757986','2026-11-27 10:04:14.661410','36380f34352b44edbd5dca1f95c02283'),(6,'SO-20261127-6A900360',7,5,2,'New','Monthly',1,'PROFESSIONAL','Professional',4999.00,0.00,NULL,0.00,0.00,4999.00,'INR',0,'AwaitingPayment','2026-12-04 10:08:40.625464','e40cef6f6e904edc71ab8feb65d28028dfdcfddfa7c14371009b0cb27a235201',NULL,NULL,'2026-11-27 10:08:40.625464','2026-11-27 10:08:40.625464','219b8bb280a5490cb7af4e7256414f29'),(7,'SO-20261127-0A5EEDD3',8,6,2,'New','Monthly',1,'PROFESSIONAL','Professional',4999.00,0.00,NULL,0.00,0.00,4999.00,'INR',0,'AwaitingPayment','2026-12-04 10:19:03.711449','d75d2b73459a614a68d504a709bcf00193a72381453709006ea79d4b3169ccf6',NULL,NULL,'2026-11-27 10:19:03.711449','2026-11-27 10:19:03.711449','278575fe9d554e96b1b9d2d48e71fb5c'),(8,'SO-20261127-B4B65ED1',9,7,2,'New','Monthly',1,'PROFESSIONAL','Professional',4999.00,0.00,NULL,0.00,0.00,4999.00,'INR',0,'AwaitingPayment','2026-12-04 10:23:38.707920','f80557abce86f417c2aa0d587568208c4ac40214b0c7be29df7b224b3af593ff',NULL,NULL,'2026-11-27 10:23:38.707920','2026-11-27 10:23:38.707920','2366c84fa10941d99961e8bb5b7877ff'),(9,'SO-20261127-8799D25F',10,8,2,'New','Monthly',1,'PROFESSIONAL','Professional',4999.00,0.00,NULL,0.00,0.00,4999.00,'INR',0,'AwaitingPayment','2026-12-04 10:37:07.423752','f342afcd9cca4ef58aaaf895e3a9a26b6f341b2126bafa947be34988a6e14504',NULL,NULL,'2026-11-27 10:37:07.423752','2026-11-27 10:37:07.423752','53d804adccb94552bf5c9997c20d729e'),(10,'SO-20261127-AC5FD290',11,9,2,'Trial','Trial',0,'PROFESSIONAL','Professional',0.00,0.00,NULL,0.00,0.00,0.00,'INR',14,'Paid','2026-12-04 10:42:44.334429','536a48b3788eddd364c36b918922f866889f0ba0d8fef9c496ea943bdc52f40f',NULL,NULL,'2026-11-27 10:42:44.334429','2026-11-27 10:42:44.334429','eed553dea8a243d3abaf4e589decc748'),(11,'SO-20261128-7962F71A',12,10,1,'New','Monthly',1,'BASIC','Basic',1999.00,0.00,NULL,0.00,0.00,1999.00,'INR',0,'PendingVerification','2026-12-05 05:43:19.252700','5c0f6039cedb9f37f5993f1b5d76dcfb4e1d866fd70325ae2e362d75c578dfe0',NULL,NULL,'2026-11-28 05:43:19.252700','2026-11-28 06:08:20.816847','6be5d7abdda94b6eba332b5062896ac7'),(12,'SO-20261128-37B46681',1,11,1,'New','Monthly',1,'BASIC','Basic',1999.00,0.00,NULL,0.00,0.00,1999.00,'INR',0,'AwaitingPayment','2026-12-05 10:49:13.965828',NULL,NULL,NULL,'2026-11-28 10:49:13.965828','2026-11-28 10:49:13.965828','ef2153b2206f4e8295f75f37b9108150'),(13,'SO-20261128-6B90894D',13,12,2,'New','Monthly',1,'PROFESSIONAL','Professional',4999.00,0.00,NULL,0.00,0.00,4999.00,'INR',0,'AwaitingPayment','2026-12-05 17:25:22.567839','019f69ba6c7378937eedb11382b81313ceaaf9de0fcdbe30cad9ac05b5bf7946',NULL,NULL,'2026-11-28 17:25:22.567839','2026-11-28 17:25:22.567839','5e141b0402504a418bde4af88b3bb6e8'),(14,'SO-20261128-A4D3263A',14,13,2,'Trial','Trial',0,'PROFESSIONAL','Professional',0.00,0.00,NULL,0.00,0.00,0.00,'INR',14,'Completed','2026-12-05 17:44:33.565572','c58dd531003c01f187f23ec199d781ddf3534c778f2b552fce6423c059e7e60d',NULL,NULL,'2026-11-28 17:44:33.565572','2026-11-28 17:44:51.612729','8211fbd04aca45e9910c3881ef80ccfc');
/*!40000 ALTER TABLE `subscriptionorders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptionpayments`
--

DROP TABLE IF EXISTS `subscriptionpayments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptionpayments` (
  `PaymentId` int NOT NULL AUTO_INCREMENT,
  `OrderId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Utr` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Amount` decimal(18,2) NOT NULL,
  `PaidOn` datetime(6) NOT NULL,
  `ProofPath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProofContentType` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProofSizeBytes` bigint NOT NULL,
  `ProofSha256` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `RejectionReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `VerifiedBy` int DEFAULT NULL,
  `VerifiedAt` datetime(6) DEFAULT NULL,
  `SubmittedAt` datetime(6) NOT NULL,
  `ActiveUtrKey` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `VerifiedOrderKey` int DEFAULT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `GatewayPaymentId` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Manual',
  PRIMARY KEY (`PaymentId`),
  UNIQUE KEY `IX_SubscriptionPayments_ActiveUtrKey` (`ActiveUtrKey`),
  UNIQUE KEY `IX_SubscriptionPayments_VerifiedOrderKey` (`VerifiedOrderKey`),
  KEY `IX_SubscriptionPayments_OrderId` (`OrderId`),
  KEY `IX_SubscriptionPayments_OrganizationId` (`OrganizationId`),
  KEY `IX_SubscriptionPayments_Status_SubmittedAt` (`Status`,`SubmittedAt`),
  KEY `IX_SubscriptionPayments_Utr` (`Utr`),
  CONSTRAINT `FK_SubscriptionPayments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_SubscriptionPayments_SubscriptionOrders_OrderId` FOREIGN KEY (`OrderId`) REFERENCES `subscriptionorders` (`OrderId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptionpayments`
--

LOCK TABLES `subscriptionpayments` WRITE;
/*!40000 ALTER TABLE `subscriptionpayments` DISABLE KEYS */;
INSERT INTO `subscriptionpayments` VALUES (1,2,3,'900000000001',1999.00,'2026-11-26 00:00:00.000000','subscriptionpayments/3/ccbe5aeaf9d94059aa06c7d9975ff1b8.png','image/png',6090,'a614dc171f610ace45f9e5063dd3941879fbfc7f906f51ab6420a6ba689d60a4','Verified',NULL,4,'2026-11-26 12:10:20.857781','2026-11-26 12:10:03.231129','900000000001',2,'2026-11-26 12:10:20.857781','e9b672cf2d3a4e79bfc1d741005f9ce7',NULL,'Manual'),(2,3,3,'612345678901',1999.00,'2026-11-26 00:00:00.000000','','',0,'','Verified',NULL,4,'2026-11-26 15:17:14.055008','2026-11-26 15:16:15.790190','612345678901',3,'2026-11-26 15:17:14.055008','a55b3b39c8ea4a7a945233442e01e2d8','ca2a737a-c35b-4c25-abf3-7df9af0ee5f7','YOUPI'),(3,11,12,'6332444862067',1999.00,'2026-11-28 00:00:00.000000','subscriptionpayments/12/61050eed92b64a4d96cfed861e3eb78a.jpg','image/jpeg',44126,'2a6ff60e0959b03796a62278f77d4ae7d367701de44b2f160b4660a3e0147843','PendingVerification',NULL,NULL,NULL,'2026-11-28 06:08:20.816847','6332444862067',NULL,'2026-11-28 06:08:20.816847','9e1fc89a689f4070b62fb59ce69300e0',NULL,'Manual');
/*!40000 ALTER TABLE `subscriptionpayments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptionplans`
--

DROP TABLE IF EXISTS `subscriptionplans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptionplans` (
  `PlanId` int NOT NULL AUTO_INCREMENT,
  `Code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `MonthlyPrice` decimal(18,2) NOT NULL,
  `AnnualPrice` decimal(18,2) NOT NULL,
  `DiscountPercent` decimal(5,2) NOT NULL,
  `TrialDays` int NOT NULL,
  `GraceDays` int NOT NULL,
  `MaxStudents` int DEFAULT NULL,
  `MaxMentors` int DEFAULT NULL,
  `MaxEmployees` int DEFAULT NULL,
  `MaxBranches` int DEFAULT NULL,
  `MaxCourses` int DEFAULT NULL,
  `MaxBatches` int DEFAULT NULL,
  `MaxStorageMb` int DEFAULT NULL,
  `FeaturesJson` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `SortOrder` int NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `UpdatedAt` datetime(6) NOT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`PlanId`),
  UNIQUE KEY `IX_SubscriptionPlans_Code` (`Code`),
  KEY `IX_SubscriptionPlans_Status` (`Status`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptionplans`
--

LOCK TABLES `subscriptionplans` WRITE;
/*!40000 ALTER TABLE `subscriptionplans` DISABLE KEYS */;
INSERT INTO `subscriptionplans` VALUES (1,'BASIC','Basic','For a single-branch training institute.','INR',1999.00,19990.00,0.00,14,7,100,5,10,1,20,20,5120,'[\"Courses \\u0026 batches\",\"Live classes\",\"Student portal\",\"UPI course payments\"]','Active',1,'2026-11-25 03:18:08.415672','2026-11-25 03:18:08.443575','7a683910566742f3b35dfcf976137988'),(2,'PROFESSIONAL','Professional','For growing academies with several branches.','INR',4999.00,49990.00,0.00,14,7,500,25,50,5,100,100,25600,'[\"Everything in Basic\",\"HR \\u0026 payroll\",\"Assessments\",\"Priority support\"]','Active',2,'2026-11-25 03:18:08.675394','2026-11-25 03:18:08.679462','737378b5152a4c959f2bd8d9d99241bb'),(3,'ENTERPRISE','Enterprise','Large institutes; limits set per agreement.','INR',9999.00,99990.00,0.00,14,15,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'[\"Everything in Professional\",\"Configurable limits\",\"Dedicated onboarding\"]','Active',3,'2026-11-25 03:18:08.719487','2026-11-25 03:18:08.722429','f5995ee46c7445c98e6658997efe4aea');
/*!40000 ALTER TABLE `subscriptionplans` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptions`
--

DROP TABLE IF EXISTS `subscriptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptions` (
  `SubscriptionId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `PlanName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Price` decimal(18,2) NOT NULL,
  `DurationInMonths` int NOT NULL,
  `MaxUsers` int NOT NULL,
  `StartDate` datetime(6) NOT NULL,
  `ExpiryDate` datetime(6) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `BillingCycle` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Monthly',
  `CancelReason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CancelledAt` datetime(6) DEFAULT NULL,
  `ConcurrencyStamp` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '',
  `CreatedAt` datetime(6) NOT NULL DEFAULT '0001-01-01 00:00:00.000000',
  `Currency` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'INR',
  `GraceEndsAt` datetime(6) DEFAULT NULL,
  `PlanId` int DEFAULT NULL,
  `ScheduledChangeAt` datetime(6) DEFAULT NULL,
  `ScheduledPlanId` int DEFAULT NULL,
  `Status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'Active',
  `UpdatedAt` datetime(6) NOT NULL DEFAULT '0001-01-01 00:00:00.000000',
  `EntitledFeaturesJson` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`SubscriptionId`),
  KEY `IX_Subscriptions_OrganizationId` (`OrganizationId`),
  KEY `IX_Subscriptions_ExpiryDate` (`ExpiryDate`),
  KEY `IX_Subscriptions_OrganizationId_Status` (`OrganizationId`,`Status`),
  KEY `IX_Subscriptions_PlanId` (`PlanId`),
  KEY `IX_Subscriptions_ScheduledPlanId` (`ScheduledPlanId`),
  CONSTRAINT `FK_Subscriptions_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Subscriptions_SubscriptionPlans_PlanId` FOREIGN KEY (`PlanId`) REFERENCES `subscriptionplans` (`PlanId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Subscriptions_SubscriptionPlans_ScheduledPlanId` FOREIGN KEY (`ScheduledPlanId`) REFERENCES `subscriptionplans` (`PlanId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptions`
--

LOCK TABLES `subscriptions` WRITE;
/*!40000 ALTER TABLE `subscriptions` DISABLE KEYS */;
INSERT INTO `subscriptions` VALUES (1,4,'Professional',0.00,0,500,'2026-11-26 12:07:03.990059','2026-12-10 12:07:03.990059',1,'Trial',NULL,NULL,'d51d8edae8664c8581807dfa2ce7cab1','2026-11-26 12:07:03.758894','INR',NULL,2,NULL,NULL,'Trial','2026-11-26 12:07:03.990059','[\"academic.assessments\",\"academic.batches\",\"academic.certificates\",\"academic.class-scheduling\",\"academic.course-materials\",\"academic.courses\",\"academic.live-classes\",\"academic.mentor-chat\",\"academic.mentor-portal\",\"academic.quizzes\",\"academic.recordings\",\"academic.student-attendance\",\"academic.student-portal\",\"academic.student-progress\",\"academic.syllabus\",\"admin.admissions\",\"admin.branches\",\"admin.dashboard\",\"admin.employees\",\"admin.enrollment-approvals\",\"admin.fees-payments\",\"admin.invoices\",\"admin.operations-portal\",\"admin.payment-verification\",\"admin.revenue-reports\",\"adv.advanced-reports\",\"adv.data-export\",\"adv.upi-gateway\",\"hr.appraisals\",\"hr.assets\",\"hr.attendance\",\"hr.dashboard\",\"hr.exit\",\"hr.holidays\",\"hr.leave\",\"hr.onboarding\",\"hr.payroll\",\"hr.payslips\",\"hr.recruitment\",\"hr.reports\",\"hr.tickets\"]'),(2,3,'Basic',1999.00,1,100,'2026-11-26 12:10:20.894966','2027-01-26 12:10:20.894966',1,'Monthly',NULL,NULL,'715a29191c25410b8732c47d7d80042c','2026-11-26 12:07:46.139477','INR',NULL,1,NULL,NULL,'Active','2026-11-26 15:17:14.120445','[\"academic.assessments\",\"academic.batches\",\"academic.certificates\",\"academic.class-scheduling\",\"academic.course-materials\",\"academic.courses\",\"academic.live-classes\",\"academic.mentor-chat\",\"academic.mentor-portal\",\"academic.quizzes\",\"academic.recordings\",\"academic.student-attendance\",\"academic.student-portal\",\"academic.student-progress\",\"academic.syllabus\",\"admin.admissions\",\"admin.dashboard\",\"admin.enrollment-approvals\",\"admin.fees-payments\",\"admin.invoices\",\"admin.payment-verification\"]'),(3,5,'Basic',0.00,0,0,'2026-11-27 08:10:19.214126','2026-11-27 08:10:19.214126',0,'Monthly',NULL,NULL,'199dadbdb9264fc4ab41a10c6066722a','2026-11-27 08:10:19.214126','INR',NULL,1,NULL,NULL,'PendingPayment','2026-11-27 08:10:19.214126',NULL),(4,6,'Basic',0.00,0,100,'2026-11-27 10:04:14.661410','2026-12-11 10:04:14.661410',1,'Trial',NULL,NULL,'e20c90f842fa48778c1597a9a9f86407','2026-11-27 09:45:30.757986','INR',NULL,1,NULL,NULL,'Trial','2026-11-27 10:04:14.661410','[\"academic.assessments\",\"academic.batches\",\"academic.certificates\",\"academic.class-scheduling\",\"academic.course-materials\",\"academic.courses\",\"academic.live-classes\",\"academic.mentor-chat\",\"academic.mentor-portal\",\"academic.quizzes\",\"academic.recordings\",\"academic.student-attendance\",\"academic.student-portal\",\"academic.student-progress\",\"academic.syllabus\",\"admin.admissions\",\"admin.dashboard\",\"admin.enrollment-approvals\",\"admin.fees-payments\",\"admin.invoices\",\"admin.payment-verification\"]'),(5,7,'Professional',0.00,0,0,'2026-11-27 10:08:40.625464','2026-11-27 10:08:40.625464',0,'Monthly',NULL,NULL,'b3b7779145084312897e5e2dabf0ce84','2026-11-27 10:08:40.625464','INR',NULL,2,NULL,NULL,'PendingPayment','2026-11-27 10:08:40.625464',NULL),(6,8,'Professional',0.00,0,0,'2026-11-27 10:19:03.711449','2026-11-27 10:19:03.711449',0,'Monthly',NULL,NULL,'bfac2070dba949b49681683d5dddb1c1','2026-11-27 10:19:03.711449','INR',NULL,2,NULL,NULL,'PendingPayment','2026-11-27 10:19:03.711449',NULL),(7,9,'Professional',0.00,0,0,'2026-11-27 10:23:38.707920','2026-11-27 10:23:38.707920',0,'Monthly',NULL,NULL,'89e5e1ae948943b898de8478fb426b7a','2026-11-27 10:23:38.707920','INR',NULL,2,NULL,NULL,'PendingPayment','2026-11-27 10:23:38.707920',NULL),(8,10,'Professional',0.00,0,0,'2026-11-27 10:37:07.423752','2026-11-27 10:37:07.423752',0,'Monthly',NULL,NULL,'d257b4bbc72345ed9fa747152153412e','2026-11-27 10:37:07.423752','INR',NULL,2,NULL,NULL,'PendingPayment','2026-11-27 10:37:07.423752',NULL),(9,11,'Professional',0.00,0,0,'2026-11-27 10:42:44.334429','2026-11-27 10:42:44.334429',0,'Trial',NULL,NULL,'d53ade0eee09447882a03cdbdf4b9fb2','2026-11-27 10:42:44.334429','INR',NULL,2,NULL,NULL,'PendingVerification','2026-11-27 10:42:44.334429',NULL),(10,12,'Basic',0.00,0,0,'2026-11-28 05:43:19.252700','2026-11-28 05:43:19.252700',0,'Monthly',NULL,NULL,'d100c3f4ce114e368a919aa1b54551a7','2026-11-28 05:43:19.252700','INR',NULL,1,NULL,NULL,'PendingVerification','2026-11-28 06:08:20.816847',NULL),(11,1,'Basic',0.00,0,0,'2026-11-28 10:49:13.965828','2026-11-28 10:49:13.965828',0,'Monthly',NULL,NULL,'04bce5df834b4d9895a40949cc925ecc','2026-11-28 10:49:13.965828','INR',NULL,1,NULL,NULL,'PendingPayment','2026-11-28 10:49:13.965828',NULL),(12,13,'Professional',0.00,0,0,'2026-11-28 17:25:22.567839','2026-11-28 17:25:22.567839',0,'Monthly',NULL,NULL,'27efb99bf3aa40feac2582d4fb6f996b','2026-11-28 17:25:22.567839','INR',NULL,2,NULL,NULL,'PendingPayment','2026-11-28 17:25:22.567839',NULL),(13,14,'Professional',0.00,0,500,'2026-11-28 17:44:51.612729','2026-12-12 17:44:51.612729',1,'Trial',NULL,NULL,'7bd3b49eff034421952b84a61a025b44','2026-11-28 17:44:33.565572','INR',NULL,2,NULL,NULL,'Trial','2026-11-28 17:44:51.612729','[\"academic.assessments\",\"academic.batches\",\"academic.certificates\",\"academic.class-scheduling\",\"academic.course-materials\",\"academic.courses\",\"academic.live-classes\",\"academic.mentor-chat\",\"academic.mentor-portal\",\"academic.quizzes\",\"academic.recordings\",\"academic.student-attendance\",\"academic.student-portal\",\"academic.student-progress\",\"academic.syllabus\",\"admin.admissions\",\"admin.branches\",\"admin.dashboard\",\"admin.employees\",\"admin.enrollment-approvals\",\"admin.fees-payments\",\"admin.invoices\",\"admin.operations-portal\",\"admin.payment-verification\",\"admin.revenue-reports\",\"adv.advanced-reports\",\"adv.data-export\",\"adv.upi-gateway\",\"hr.appraisals\",\"hr.assets\",\"hr.attendance\",\"hr.dashboard\",\"hr.exit\",\"hr.holidays\",\"hr.leave\",\"hr.onboarding\",\"hr.payroll\",\"hr.payslips\",\"hr.recruitment\",\"hr.reports\",\"hr.tickets\",\"website.customization.advanced\",\"website.template.modern-academy\",\"website.template.professional-institute\",\"website.template.tech-academy\"]');
/*!40000 ALTER TABLE `subscriptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `superadmins`
--

DROP TABLE IF EXISTS `superadmins`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `superadmins` (
  `SuperAdminId` int NOT NULL AUTO_INCREMENT,
  `Email` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  `FailedLoginCount` int NOT NULL DEFAULT '0',
  `LastLoginAt` datetime(6) DEFAULT NULL,
  `LockoutUntil` datetime(6) DEFAULT NULL,
  `MfaEnabled` tinyint(1) NOT NULL DEFAULT '0',
  `MfaEnabledAt` datetime(6) DEFAULT NULL,
  `MfaLastUsedStep` bigint DEFAULT NULL,
  `MfaSecretEncrypted` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) DEFAULT NULL,
  `FullName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`SuperAdminId`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `superadmins`
--

LOCK TABLES `superadmins` WRITE;
/*!40000 ALTER TABLE `superadmins` DISABLE KEYS */;
INSERT INTO `superadmins` VALUES (1,'admin@talentsphere.com','AQAAAAIAAYagAAAAENrN86TEwHjkdaS5bLM1R29lq9SNhSQrvIPhOylO4UJISxvqbJn69mmFE8RVqJEj1w==',1,0,'2026-12-03 08:21:13.121244',NULL,1,'2026-11-24 17:06:26.069314',59876202,'v1:txYPptu9VcXSaTzbmZux6j5FAD5Q/R2whi/aGcB1xRSFWF99bLwZXD/xzmkrOtLI',NULL,NULL),(2,'sa.test@kini-test.test','AQAAAAIAAYagAAAAELFlmMPA0p2wcn4bZzfSx0bO2LYSIa3d4Y7IThzLj4N5cGistDZ5E9DbpYi0Js89TA==',1,0,'2026-12-03 08:34:11.936123',NULL,1,'2026-11-26 12:03:36.681822',59876228,'v1:KGbEV8w1UZcK6iweaOsIIkknWRi3J0I7T6pweWm9sOK27ZzfHNozL8kXWf1Pu/07','2026-11-26 11:57:47.593654','Test Super Admin'),(3,'admin.test@kini-test.test','AQAAAAIAAYagAAAAEG7lfF6st8yZ6EvarRM+8orWxqa/iI5KNkeKVMrv3Yp9FLtWlmDeGcquQqWzBJMPHA==',1,0,'2026-11-30 16:52:18.557609',NULL,1,'2026-11-26 12:06:35.595763',59868584,'v1:kOVbJVDl8OLTUKFiU9PIouU+jzjaWE/eK3HYN+WfFifXV2njkHVqxGgA/ZWsQRMr','2026-11-26 11:57:47.804644','Test Platform Admin'),(4,'finance.test@kini-test.test','AQAAAAIAAYagAAAAEEv5x7hop3z8FjDBM5e1xiUbcBk6Syr5ww+jhHInwoMo6lhLft1vEo0lRfKSQ+e4hQ==',1,0,'2026-11-30 17:30:30.373508',NULL,1,'2026-11-26 12:06:35.842367',59868661,'v1:IMxfvWHoKSCW8qwvyhyVcSltqFiFtqZx2pPUnB91qCUR6gtsCLoQq90Yqibdtsj4','2026-11-26 11:57:47.994416','Test Platform Finance'),(5,'support.test@kini-test.test','AQAAAAIAAYagAAAAECgLrR+EkCF18X5S5Yd4+msx5aO2Q9AOg2MJF/8JfJhZ7ktiOu2YBjPCbkcyukddQg==',1,0,'2026-11-28 16:38:26.379417',NULL,1,'2026-11-26 12:06:36.056818',59862796,'v1:uT/IqRDTkyOV3lhAiQn5ftIke1DBUKUvDMuBm6TG5XyxY2K6DXPdLKA+Ubw4JYjr','2026-11-26 11:57:48.164366','Test Platform Support'),(6,'auditor.test@kini-test.test','AQAAAAIAAYagAAAAEEEL4IAQXUonRelRcd2rPU3LRy7B4mI/7cL6CX71Im50CClT3n3DD4un/rlfwEzH5w==',1,0,'2026-11-28 16:38:30.050855',NULL,1,'2026-11-26 12:06:36.300206',59862797,'v1:bTgQuPp6U1zH+2p7Mhki6fBRcOrWEeyaCg6eKJyrQcJ2eFOZj73MWmYSUZJ9SucB','2026-11-26 11:57:48.336453','Test Platform Auditor'),(7,'probe.adduser@kini-test.test','$2a$11$alsXF6ykHae2VCZdskSMNOi/5pMNWgN2eta7zJapF3Sq9wVYhWUqq',1,0,NULL,NULL,0,NULL,NULL,NULL,'2026-11-29 04:47:49.346798','Probe Add User'),(8,'probe.ui@kini-test.test','$2a$11$VllF9/C7IP7NAM.0c5dH4u4bQUfqjRweiBGATCtPTYu/.AJkNF1iS',1,0,NULL,NULL,0,NULL,NULL,NULL,'2026-11-29 04:49:13.409339','Probe UI User'),(9,'naninarendra2000@gmail.com','AQAAAAIAAYagAAAAEFC4xxvdecd1WXVdM2GkFGzcE0r0nKmw/ntZzcTnM2q5j3EE+GXgbeR2e93yWuu9Lw==',1,0,'2026-11-30 02:00:13.749288',NULL,1,'2026-11-29 04:59:51.577225',59866800,'v1:96nESyNXPB917rsHNmv/QMqfislc5KSthPVpxLotAcg6FRLIhjoy//khcKsftw4F','2026-11-29 04:54:07.610334','kadiveti Narendra');
/*!40000 ALTER TABLE `superadmins` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teams`
--

DROP TABLE IF EXISTS `teams`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teams` (
  `TeamId` int NOT NULL AUTO_INCREMENT,
  `Name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DepartmentId` int NOT NULL,
  `ManagerId` int DEFAULT NULL,
  PRIMARY KEY (`TeamId`),
  KEY `IX_Teams_DepartmentId` (`DepartmentId`),
  KEY `IX_Teams_ManagerId` (`ManagerId`),
  CONSTRAINT `FK_Teams_Departments_DepartmentId` FOREIGN KEY (`DepartmentId`) REFERENCES `departments` (`DepartmentId`) ON DELETE CASCADE,
  CONSTRAINT `FK_Teams_Employees_ManagerId` FOREIGN KEY (`ManagerId`) REFERENCES `employees` (`EmployeeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teams`
--

LOCK TABLES `teams` WRITE;
/*!40000 ALTER TABLE `teams` DISABLE KEYS */;
/*!40000 ALTER TABLE `teams` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `userpermissions`
--

DROP TABLE IF EXISTS `userpermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `userpermissions` (
  `UserPermissionId` int NOT NULL AUTO_INCREMENT,
  `UserId` int NOT NULL,
  `PermissionId` int NOT NULL,
  `CanView` tinyint(1) NOT NULL,
  `CanAdd` tinyint(1) NOT NULL,
  `CanEdit` tinyint(1) NOT NULL,
  `CanDelete` tinyint(1) NOT NULL,
  `CanAccess` tinyint(1) NOT NULL,
  PRIMARY KEY (`UserPermissionId`),
  KEY `IX_UserPermissions_PermissionId` (`PermissionId`),
  KEY `IX_UserPermissions_UserId` (`UserId`),
  CONSTRAINT `FK_UserPermissions_Permissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `permissions` (`PermissionId`) ON DELETE CASCADE,
  CONSTRAINT `FK_UserPermissions_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `users` (`UserId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `userpermissions`
--

LOCK TABLES `userpermissions` WRITE;
/*!40000 ALTER TABLE `userpermissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `userpermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `UserId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int DEFAULT NULL,
  `FirstName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `LastName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Role` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Phone` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsEmailVerified` tinyint(1) NOT NULL,
  `IsPhoneVerified` tinyint(1) NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  `IsDeleted` tinyint(1) NOT NULL,
  `DeletedOn` datetime(6) DEFAULT NULL,
  `DeletedBy` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `ActiveStudentSessionId` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`UserId`),
  KEY `IX_Users_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Users_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,1,'MAHESH','MAHI','maherishi31@gmail.com','$2a$11$lsG0vvDynrRRj99QFafYceJx48tuwy2udNkrCcxDhBtXKIozDdiWW','Mentor','',1,1,'2026-11-02 06:45:42.324060',0,NULL,NULL,NULL),(2,1,'MANI TEJA','PULLIIIIII','maniteja123@gmail.com','$2a$11$hRfmup8Yq7/F2.kgYPQogeoR9wA1C2P5.GJJfDo/QwmlKRWXGIkgC','Mentor','7577638938',1,1,'2026-11-02 06:47:05.708978',0,NULL,NULL,NULL),(3,1,'nani','hari','nani12@gmail.com','$2a$11$em0r044pxZsTDXv8IcObOO1gg3qRq58EYkfJWaXhyg0lQdcVckRyq','Mentor','6474738829',1,1,'2026-11-02 06:48:23.050170',0,NULL,NULL,NULL),(4,1,'narendra','krishna','narendrakrishna@gmail.com','$2a$11$qiRbtQCbRg6H7dlwEB.4le4yh26H4rJrOgOK84dGpbvX/Xx4nOMf.','Mentor','8974774747',1,1,'2026-11-02 06:49:06.368246',0,NULL,NULL,NULL),(5,1,'Test','Student','test.student@example.com','$2a$11$SeHmADmlw8DC5ErzEtXQZuCkCFe3YSr32qJKjSOfvS24skMQNQTdK','Student','9876543210',1,1,'2026-11-02 06:52:49.600412',0,NULL,NULL,NULL),(6,1,'Test','MAHI','srinivas1234@gmail.com','$2a$11$etFZ9TgCMFHUMRadezRTS.R/eqfWxpydDzqYn0wujrPpgo4h3fmme','Student','9876543211',1,1,'2026-11-02 08:58:26.991118',0,NULL,NULL,NULL),(7,1,'maheshhhhh','DHONI','maheshdhoni@gmail.com','$2a$11$9ypPBTirOIXQEsFIQd7I8.vdlq7OzT1QN3jm21NC1aKp7Xid5RiWq','Student','7566566433',1,1,'2026-11-02 11:08:34.837674',0,NULL,NULL,NULL),(8,1,'srinivas','viajy','srinish@gmail.com','$2a$11$zvPLoY8d7CZs.QyEcH8tkOwAWkW5EzdGdJRbamaZ0SLKa6IaI48m6','Student','7476566388',1,1,'2026-11-02 11:08:53.103746',0,NULL,NULL,NULL),(9,1,'Test','Student','YOUR_PERSONAL_GMAIL@gmail.com','$2a$11$xIyBn0MNx0T83vx35ZvvIeF0n7kkjtgwywKBflVkujWBoLb5Q4ejS','Student','9876543210',1,1,'2026-11-03 10:11:55.222274',0,NULL,NULL,NULL),(10,1,'Rahul','Kumar','your_test_email@gmail.com','$2a$11$YEsDQzT.wx1cKTjnmgYjsel7e5CeLu07sAFHus3v.wq.heArgEtKm','Student','9876543210',1,1,'2026-11-03 11:51:52.313006',0,NULL,NULL,NULL),(11,1,'vishal','babu','vishalgoud664@gmail.com','$2a$11$AfATrjvEDpXe1Ut9JFDDB.R1lR3XH2eaVsLfaLBsXZb/Bm2Gg.Auu','Student','6981948102',1,1,'2026-11-03 12:05:15.209812',0,NULL,NULL,NULL),(12,1,'poorna','Bhai','srinivasarepally79@gmail.com','$2a$11$.hXhSb8CQKek7dKcWB7rY.yFH4I3rn1swsjUig6tfXEHVrp6I.Mzq','HR','8599588576',1,1,'2026-11-05 12:13:30.091394',0,NULL,NULL,NULL),(13,1,'Luna','Grace','lunagrace123@gmail.com','$2a$11$/myt2hlsG53DTddmcgwth.D5.2DmJUocrVDyVKR9ORTo8dfdSme4i','Mentor','9989225788',1,1,'2026-11-06 05:40:51.334553',0,NULL,NULL,NULL),(14,1,'Hima','Gandikota','himagandikota123@gmail.com','$2a$11$bYwHSMhRJnTMTESQh/ZgduAnppJOdfSj.CIdNhVE6rJbojsC0mIDO','Mentor','9879564731',1,1,'2026-11-06 10:10:29.023943',0,NULL,NULL,NULL),(15,1,'Luna','John','lunajohn123@gmail.com','$2a$11$wAhsahb50HMqMjLpn0S.cOfkBGedlDPMMJkInGQDdiqYis6sjRbCC','Student','9643777288',1,1,'2026-11-06 10:24:24.293454',0,NULL,NULL,NULL),(16,1,'Durvan','Dontala','durvandontala123@gmail.com','$2a$11$C4yGZV1xTtf8uvQw.0kKveohHYvA8dZk6oyoowYL/2sfJyqW93Ewe','Student','9848026571',1,1,'2026-11-06 10:28:01.533617',0,NULL,NULL,NULL),(17,1,'Bhuvan','Dontala','bhuvandontala123@gmail.com','$2a$11$V4awl8IWkKvyJvHqU9v7UuKIAn3Z7KbszQMsiaWXk84jvcxrTroT2','HR','9242678589',1,1,'2026-11-06 10:32:19.682706',0,NULL,NULL,NULL),(18,1,'Venkata','Vedansh','vedansh@gmail.com','$2a$11$4RbtBBmOgSEf0/sYWEX2mumfhwihe/uEm19CvZbiHKcAlwSH21eui','Student','6324527432',1,1,'2026-11-09 05:37:22.505875',0,NULL,NULL,NULL),(19,1,'Mukesh','yedida','mukesh@gmail.com','$2a$11$iLe4C/yP0kz5moAfdYEdxulV4V8UIDhOGOXHuSX7ZGDJ1VbeUFHfq','Student','8125336729',1,1,'2026-11-11 06:05:19.991400',0,NULL,NULL,NULL),(20,1,'Narendra','Kumar','narendra@gmail.com','$2a$11$YpuFW8NzE3ddhg2SN0kyUeMvO1ARuwnR8nw8nmpY0EtWQKc7nX2Ra','Student','7645623542',1,1,'2026-11-11 06:42:55.352154',0,NULL,NULL,NULL),(21,1,'saiiiii','rapur','sairapur@gmail.com','$2a$11$xHCYZSrOrltsC/zsVR3M8.oAgxpRynOL2OzhNiPi/wmO367As31RS','Student','8777584499',1,1,'2026-11-11 09:38:00.560264',0,NULL,NULL,NULL),(22,1,'kadiveti','Narendra','kadivetinarendra2000@gmail.com','$2a$11$8xxn3Rpd2AogkwVcWd7Y5.PmsIyNPPjUv2uwKpS2y1bY4HHCLXOFu','Student','6300044926',1,0,'2026-11-18 05:00:09.990208',0,NULL,NULL,NULL),(23,1,'kadiveti','Naren','kadivetinarendra2104@gmail.com','$2a$11$EPca/m1SeccvnXlMwiHkCeU3yeSDiWg3bAXE5tXYcUI6ovcSz1Uze','Student',NULL,1,0,'2026-11-18 05:49:53.989971',0,NULL,NULL,NULL),(24,1,'Mani','Teja','mani@gmail.com','$2a$11$ASHiIQ88ZA/ntclYyhEIBeM5F14WpVm9OURYKUCjftNEQ2PtTF1te','Mentor','9871442345',1,1,'2026-11-18 07:25:01.247068',0,NULL,NULL,NULL),(25,1,'kadiveti','narenhshd','kadivetinarendra214@gmail.com','$2a$11$UvCccAEozz4HLzvzUo62C.9p9hJGnhH9QJ9BrI.g/zLlccwOfGqfC','Mentor','7281772187',1,1,'2026-11-18 14:57:14.613880',0,NULL,NULL,NULL),(26,1,'narayana','venkat','naninarendra2000@gmail.com','$2a$11$e6SfsNKPYkf9GA/3iLq.9.DG9l3hLSlRk6GUT.Z06rXpyPpLuFnDi','Student',NULL,1,0,'2026-11-24 09:02:41.160089',0,NULL,NULL,NULL),(27,1,'venkat','kadiveti','lakshmilaharigandikota@gmail.com','$2a$11$N0fVoAeYAnbZOcFq3.rBe.BQLh.bSUnFBzuJE/Zob1eUXJDFxILl6','Mentor','6300044926',1,1,'2026-11-24 09:35:57.126712',0,NULL,NULL,NULL),(28,3,'7I Test','Student A1','7i.student.a1@kini-test.test','$2a$11$YwLae8Qqmn8m8.K3pv/Q9uYnTAkPuCL4KPwlvR5eGUNbof62xAEA6','Student',NULL,1,0,'2026-11-30 10:45:43.000000',0,NULL,NULL,'eb127da852900b844cc1f5448e485693'),(29,3,'7I Test','Student A2','7i.student.a2@kini-test.test','$2a$11$uNzPeNGaP0rOqtSUohKDkOHxhbqkMhEHOmzpIUiMCw27Ux..xHUN.','Student',NULL,1,0,'2026-11-30 10:45:43.000000',0,NULL,NULL,'c316476c40ef2a7cc8c1989c2a6d6c25'),(30,4,'7I Test','Student B1','7i.student.b1@kini-test.test','$2a$11$ZS183wkreWxQqu47jkRFgeyZMUgunIfhHbhbQD68G6EG/YqmspuEu','Student',NULL,1,0,'2026-11-30 10:45:43.000000',0,NULL,NULL,'e76efa484810a740d95e047a88384b7f'),(31,3,'Asha','(7D Test)','7d.staff.e1@kini-test.test','$2a$11$MaepEMkuBjw/fmjmiggieOMCQYPuaJ1jj9ASHzP2355LrCa9Z0yt6','Employee',NULL,1,0,'2026-11-30 12:02:52.000000',0,NULL,NULL,NULL),(32,3,'Ravi','(7D Test)','7d.staff.e2@kini-test.test','$2a$11$vz8YS.9.Rfnd4B7nVbqSC..wMxXDF0Z.kme1BZOKzgeqy5IsdqV62','Employee',NULL,1,0,'2026-11-30 12:02:52.000000',0,NULL,NULL,NULL),(33,4,'Meera','(7D Test)','7d.staff.e3@kini-test.test','$2a$11$MDSdZuX/ucQ1cbVguXhRau3nh7KoYYS9qLG6/HtjaruEL0gIIjfiK','Employee',NULL,1,0,'2026-11-30 12:02:52.000000',0,NULL,NULL,NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `website_enquiry_activities`
--

DROP TABLE IF EXISTS `website_enquiry_activities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `website_enquiry_activities` (
  `Id` bigint NOT NULL AUTO_INCREMENT,
  `EnquiryId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `Type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `FromValue` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ToValue` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Note` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `Actor` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ActorName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_website_enquiry_activities_EnquiryId_CreatedAt` (`EnquiryId`,`CreatedAt`),
  CONSTRAINT `FK_website_enquiry_activities_get_in_touches_EnquiryId` FOREIGN KEY (`EnquiryId`) REFERENCES `get_in_touches` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `website_enquiry_activities`
--

LOCK TABLES `website_enquiry_activities` WRITE;
/*!40000 ALTER TABLE `website_enquiry_activities` DISABLE KEYS */;
INSERT INTO `website_enquiry_activities` VALUES (1,2,3,'Assigned',NULL,'Asha (7D Test)',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:03:38.676272'),(2,2,3,'StatusChanged','New','In progress',NULL,'User:31','Asha (7D Test)','2026-11-30 12:03:39.213564'),(3,2,3,'FollowUpScheduled',NULL,'2026-11-30T13:03:39.0000000Z','Call back with batch timings','User:31','Asha (7D Test)','2026-11-30 12:03:39.360187'),(4,3,3,'Assigned',NULL,'Ravi (7D Test)',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:03:39.401059'),(5,2,3,'FollowUpDone',NULL,'2026-11-30T11:03:40.0000000','Called, shared timings','User:31','Asha (7D Test)','2026-11-30 12:03:40.222810'),(6,2,3,'Assigned','Asha (7D Test)','Ravi (7D Test)',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:03:40.350587'),(7,2,3,'Assigned','Ravi (7D Test)','Asha (7D Test)',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:05:32.175528'),(8,6,3,'AdmissionStarted',NULL,'Stage6 Course A','Enrollment link shared with the enquirer','OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:25:55.484540'),(9,6,3,'StatusChanged','New','In progress',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:25:55.515120'),(10,7,3,'Assigned',NULL,'Asha (7D Test)',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:25:55.750987'),(11,7,3,'AdmissionStarted',NULL,'Stage6 Course A','Enrollment link shared with the enquirer','User:31','Asha (7D Test)','2026-11-30 12:25:55.977891'),(12,7,3,'StatusChanged','New','In progress',NULL,'User:31','Asha (7D Test)','2026-11-30 12:25:55.978202'),(13,8,3,'AdmissionStarted',NULL,'Stage6 Course A','Enrollment link shared with the enquirer','OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:26:07.731818'),(14,8,3,'StatusChanged','New','In progress',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:26:07.732290'),(15,9,3,'Assigned',NULL,'Asha (7D Test)',NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:26:07.828611'),(16,9,3,'AdmissionStarted',NULL,'Stage6 Course A','Enrollment link shared with the enquirer','User:31','Asha (7D Test)','2026-11-30 12:26:07.993172'),(17,9,3,'StatusChanged','New','In progress',NULL,'User:31','Asha (7D Test)','2026-11-30 12:26:07.993671'),(18,8,3,'ApplicationLinked',NULL,'ENR7G-5B7A8FD0','Matched by email','System','Automatic','2026-11-30 12:26:08.245687'),(19,9,3,'ApplicationLinked',NULL,'ENR7G-32AA97B4','Linked by staff','User:31','Asha (7D Test)','2026-11-30 12:26:08.610722'),(20,9,3,'ApplicationUnlinked','ENR7G-32AA97B4',NULL,NULL,'OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:26:08.691072'),(21,9,3,'ApplicationLinked',NULL,'ENR7G-32AA97B4','Linked by staff','OrganizationAdmin:3','Test Institute A (admin)','2026-11-30 12:26:08.771510'),(22,8,3,'Converted',NULL,'ENR7G-5B7A8FD0','Application approved: the enquirer is now a student','System','Automatic','2026-11-30 12:26:08.844908'),(23,8,3,'StatusChanged','In progress','Resolved',NULL,'System','Automatic','2026-11-30 12:26:08.845042');
/*!40000 ALTER TABLE `website_enquiry_activities` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `website_enquiry_follow_ups`
--

DROP TABLE IF EXISTS `website_enquiry_follow_ups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `website_enquiry_follow_ups` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `EnquiryId` int NOT NULL,
  `OrganizationId` int NOT NULL,
  `DueAt` datetime(6) NOT NULL,
  `Note` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Outcome` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CreatedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ClosedAt` datetime(6) DEFAULT NULL,
  `ClosedBy` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ClosedByName` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_website_enquiry_follow_ups_EnquiryId_Status_DueAt` (`EnquiryId`,`Status`,`DueAt`),
  KEY `IX_website_enquiry_follow_ups_OrganizationId_Status_DueAt` (`OrganizationId`,`Status`,`DueAt`),
  CONSTRAINT `FK_website_enquiry_follow_ups_get_in_touches_EnquiryId` FOREIGN KEY (`EnquiryId`) REFERENCES `get_in_touches` (`Id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `website_enquiry_follow_ups`
--

LOCK TABLES `website_enquiry_follow_ups` WRITE;
/*!40000 ALTER TABLE `website_enquiry_follow_ups` DISABLE KEYS */;
INSERT INTO `website_enquiry_follow_ups` VALUES (1,2,3,'2026-11-30 11:03:40.000000','Call back with batch timings','Done','Called, shared timings','2026-11-30 12:03:39.295358','User:31','Asha (7D Test)','2026-11-30 12:03:40.209191','User:31','Asha (7D Test)');
/*!40000 ALTER TABLE `website_enquiry_follow_ups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'talentspheredb9'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-05 12:39:38
