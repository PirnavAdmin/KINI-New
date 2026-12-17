-- MySQL dump 10.13  Distrib 8.4.9, for Win64 (x86_64)
--
-- Host: 3.7.215.34    Database: TalentSphereDB
-- ------------------------------------------------------
-- Server version	8.4.13-0ubuntu0.26.04.2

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
-- Current Database: `TalentSphereDB`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `TalentSphereDB` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `TalentSphereDB`;

--
-- Table structure for table `AssessmentOptions`
--

DROP TABLE IF EXISTS `AssessmentOptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AssessmentOptions` (
  `OptionId` int NOT NULL AUTO_INCREMENT,
  `QuestionId` int NOT NULL,
  `OptionText` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsCorrect` tinyint(1) NOT NULL,
  PRIMARY KEY (`OptionId`),
  KEY `IX_AssessmentOptions_QuestionId` (`QuestionId`),
  CONSTRAINT `FK_AssessmentOptions_AssessmentQuestions_QuestionId` FOREIGN KEY (`QuestionId`) REFERENCES `AssessmentQuestions` (`QuestionId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AssessmentOptions`
--

LOCK TABLES `AssessmentOptions` WRITE;
/*!40000 ALTER TABLE `AssessmentOptions` DISABLE KEYS */;
INSERT INTO `AssessmentOptions` VALUES (41,11,'Building user interfaces',1),(42,11,'Managing relational databases',0),(43,11,'Creating operating systems',0),(44,11,'Compiling Java programs',0),(45,12,'XML',0),(46,12,'JSX',1),(47,14,'useEffect',0),(48,12,'SQL',0),(49,12,'YAML',0),(50,14,'useContext',0),(51,13,'To define CSS styles',0),(52,13,'To handle side effects in a component',1),(53,14,'useState',1),(54,13,'To create class constructors',0),(55,13,'To replace all props',0),(56,14,'useMemo',0),(57,15,'State',0),(58,15,'Props',1),(59,15,'Effect',0),(60,15,'Ref',0);
/*!40000 ALTER TABLE `AssessmentOptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AssessmentQuestions`
--

DROP TABLE IF EXISTS `AssessmentQuestions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AssessmentQuestions` (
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
  CONSTRAINT `FK_AssessmentQuestions_Assessments_AssessmentId` FOREIGN KEY (`AssessmentId`) REFERENCES `Assessments` (`AssessmentId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AssessmentQuestions`
--

LOCK TABLES `AssessmentQuestions` WRITE;
/*!40000 ALTER TABLE `AssessmentQuestions` DISABLE KEYS */;
INSERT INTO `AssessmentQuestions` VALUES (11,3,'What is React primarily used for?','MCQ',5,'Easy','Building user interfaces',1),(12,3,'Which syntax extension is commonly used to describe UI in React?','MCQ',5,'Easy','JSX',2),(13,3,'What is the purpose of the useEffect Hook?','MCQ',5,'Medium','To handle side effects in a component',5),(14,3,'Which React Hook is commonly used to manage state in a function component?','MCQ',5,'Medium','useState',4),(15,3,'Which React feature lets a component receive data from its parent?','MCQ',5,'Easy','Props',3);
/*!40000 ALTER TABLE `AssessmentQuestions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Assessments`
--

DROP TABLE IF EXISTS `Assessments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Assessments` (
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
  PRIMARY KEY (`AssessmentId`),
  KEY `IX_Assessments_BatchId` (`BatchId`),
  KEY `IX_Assessments_CourseId` (`CourseId`),
  CONSTRAINT `FK_Assessments_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Assessments_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Assessments`
--

LOCK TABLES `Assessments` WRITE;
/*!40000 ALTER TABLE `Assessments` DISABLE KEYS */;
INSERT INTO `Assessments` VALUES (3,'test2','',2,1,25,2,20,'MCQ','2026-11-02 06:40:00.000000','2026-11-02 07:00:00.000000','Published','2026-11-02 06:41:49.283346','2026-11-02 06:42:14.435978');
/*!40000 ALTER TABLE `Assessments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AttendanceSessions`
--

DROP TABLE IF EXISTS `AttendanceSessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AttendanceSessions` (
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
  CONSTRAINT `FK_AttendanceSessions_Attendances_AttendanceId` FOREIGN KEY (`AttendanceId`) REFERENCES `Attendances` (`AttendanceId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AttendanceSessions`
--

LOCK TABLES `AttendanceSessions` WRITE;
/*!40000 ALTER TABLE `AttendanceSessions` DISABLE KEYS */;
INSERT INTO `AttendanceSessions` VALUES (7,22,'2026-10-26 05:46:53.338732','2026-10-26 05:46:53.338732',0,'app:10:72ec211a2ef7486fa545edda5003e93a','padmasree123@gmail.com','padma sree',1),(8,23,'2026-10-26 14:39:01.164112','2026-10-26 14:39:01.164112',0,'app:10:05f4915fa9834e1c94e9cd9a388d7cc5','padmasree123@gmail.com','padma sree',1),(9,25,'2026-10-26 14:44:26.588053','2026-10-26 14:44:26.588053',0,'app:10:f169684283244d47921f76d59031b6b7','padmasree123@gmail.com','padma sree',1),(10,35,'2026-10-27 06:22:34.189136','2026-10-27 06:22:34.189136',0,'app:11:888a6f19ba474c5e81184add5f78a82b','srinivasarepally79@gmail.com','Arepally Srinivas',1),(11,37,'2026-10-27 06:38:05.947866','2026-10-27 06:38:05.947866',0,'app:10:e3b98f583a1d4792870a28bb18b91e2d','padmasree123@gmail.com','padma sree',1),(12,39,'2026-10-27 10:26:36.368062','2026-10-27 10:31:48.555496',2,'14','padmasree123@gmail.com','padma sree',1),(13,41,'2026-10-27 10:36:21.018646','2026-10-27 10:56:06.817631',20,'14','padmasree123@gmail.com','padma sree',1),(14,43,'2026-10-28 08:06:43.259126','2026-10-28 08:06:43.259126',0,'app:10:0642527ed8504794abb9def750d951a4','padmasree123@gmail.com','padma sree',1),(15,53,'2026-11-02 05:59:36.880804','2026-11-02 06:05:00.000000',5,'15','srinivasarepally79@gmail.com','Arepally Srinivas',1),(16,58,'2026-11-03 05:41:08.567541','2026-11-03 05:41:08.567541',0,'app:11:c117837146a14ee2b9587f3a210a944e','srinivasarepally79@gmail.com','Arepally Srinivas',1);
/*!40000 ALTER TABLE `AttendanceSessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Attendances`
--

DROP TABLE IF EXISTS `Attendances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Attendances` (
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
  CONSTRAINT `FK_Attendances_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `LiveClasses` (`LiveClassId`) ON DELETE CASCADE,
  CONSTRAINT `FK_Attendances_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Attendances`
--

LOCK TABLES `Attendances` WRITE;
/*!40000 ALTER TABLE `Attendances` DISABLE KEYS */;
INSERT INTO `Attendances` VALUES (20,8,0.00,9,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-26 14:41:02.435009',0,NULL,NULL),(21,8,0.00,13,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-26 14:41:00.577865',0,NULL,NULL),(22,10,0.00,13,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-26 14:41:00.582672',0,NULL,NULL),(23,10,0.00,9,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-26 14:41:02.443353',0,NULL,NULL),(24,8,0.00,14,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:47.613988',0,NULL,NULL),(25,10,0.00,14,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:47.618008',0,NULL,NULL),(26,1,0.00,15,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:48.948936',0,NULL,NULL),(27,3,0.00,15,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:48.951867',0,NULL,NULL),(28,6,0.00,15,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:48.954387',0,NULL,NULL),(29,9,0.00,15,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:48.957208',0,NULL,NULL),(30,11,0.00,15,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:48.959901',0,NULL,NULL),(31,1,0.00,16,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:50.484804',0,NULL,NULL),(32,3,0.00,16,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:50.489159',0,NULL,NULL),(33,6,0.00,16,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:50.493316',0,NULL,NULL),(34,9,0.00,16,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:50.496781',0,NULL,NULL),(35,11,0.00,16,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:50.502599',0,NULL,NULL),(36,8,0.00,17,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:44.916447',0,NULL,NULL),(37,10,0.00,17,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:19:44.921797',0,NULL,NULL),(38,8,0.00,18,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:31:48.559899',0,NULL,NULL),(39,10,40.00,18,'2026-10-27 10:26:36.368062','2026-10-27 10:31:48.555496',2,'Absent',0,1,1,1,'2026-10-27 10:31:48.567277',0,NULL,NULL),(40,8,0.00,19,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-27 10:56:06.823566',0,NULL,NULL),(41,10,80.00,19,'2026-10-27 10:36:21.018646','2026-10-27 10:56:06.817631',20,'Present',1,1,1,1,'2026-10-27 10:56:06.828157',0,NULL,NULL),(42,8,0.00,21,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-28 10:30:30.822344',0,NULL,NULL),(43,10,0.00,21,NULL,NULL,0,'Absent',0,0,1,1,'2026-10-28 10:30:30.826763',0,NULL,NULL),(44,1,0.00,22,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(45,3,0.00,22,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(46,6,0.00,22,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(47,9,0.00,22,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(48,11,0.00,22,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(49,1,0.00,23,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-02 06:11:11.901046',0,NULL,NULL),(50,3,0.00,23,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-02 06:11:11.904407',0,NULL,NULL),(51,6,0.00,23,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-02 06:11:11.907073',0,NULL,NULL),(52,9,0.00,23,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-02 06:11:11.909611',0,NULL,NULL),(53,11,50.00,23,'2026-11-02 05:59:36.880804','2026-11-02 06:05:00.000000',5,'Late',1,0,1,1,'2026-11-02 06:11:11.915719',0,NULL,NULL),(54,1,0.00,24,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-03 06:00:52.153456',0,NULL,NULL),(55,3,0.00,24,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-03 06:00:52.156840',0,NULL,NULL),(56,6,0.00,24,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-03 06:00:52.159897',0,NULL,NULL),(57,9,0.00,24,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-03 06:00:52.162877',0,NULL,NULL),(58,11,0.00,24,NULL,NULL,0,'Absent',0,0,1,1,'2026-11-03 06:00:52.167220',0,NULL,NULL),(59,1,0.00,25,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(60,3,0.00,25,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(61,6,0.00,25,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(62,9,0.00,25,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL),(63,11,0.00,25,NULL,NULL,0,'Pending',0,0,1,0,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `Attendances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `BatchModuleCompletions`
--

DROP TABLE IF EXISTS `BatchModuleCompletions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `BatchModuleCompletions` (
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
  CONSTRAINT `FK_BatchModuleCompletions_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_BatchModuleCompletions_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `CourseModules` (`ModuleId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_BatchModuleCompletions_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `BatchModuleCompletions`
--

LOCK TABLES `BatchModuleCompletions` WRITE;
/*!40000 ALTER TABLE `BatchModuleCompletions` DISABLE KEYS */;
/*!40000 ALTER TABLE `BatchModuleCompletions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Batches`
--

DROP TABLE IF EXISTS `Batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Batches` (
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
  CONSTRAINT `FK_Batches_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Batches_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Batches_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Batches`
--

LOCK TABLES `Batches` WRITE;
/*!40000 ALTER TABLE `Batches` DISABLE KEYS */;
INSERT INTO `Batches` VALUES (1,1,'Java Full Stack 1',1,2,0,'2026-10-22 00:00:00.000000','2027-01-22 00:00:00.000000',25,2,0,0,'',0,'2026-10-22 09:39:42.903403',NULL),(2,1,'React.JS 1',1,1,0,'2026-10-22 00:00:00.000000','2026-12-22 00:00:00.000000',25,2,0,0,'',1,'2026-10-22 10:04:51.096839','2026-10-27 09:43:40.723356'),(3,1,'RPA 1',3,3,0,'2026-10-23 00:00:00.000000','2026-12-23 00:00:00.000000',25,0,0,0,'',0,'2026-10-22 10:08:10.037136','2026-10-27 04:21:41.497712'),(4,1,'React.JS 2',1,1,0,'2026-10-22 00:00:00.000000','2026-12-22 00:00:00.000000',25,6,0,0,'',1,'2026-10-22 10:12:22.447210','2026-11-04 08:07:09.730974'),(7,1,'Java Full Stack 2',2,2,0,'2026-10-23 00:00:00.000000','2026-11-23 00:00:00.000000',25,2,0,0,'',0,'2026-10-23 12:25:04.515400','2026-11-02 07:17:52.661645'),(8,1,'Python 1',4,7,0,'2026-11-02 00:00:00.000000','2027-02-28 00:00:00.000000',25,4,0,0,'',0,'2026-10-27 07:01:11.816784','2026-11-03 12:08:43.826773');
/*!40000 ALTER TABLE `Batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Branches`
--

DROP TABLE IF EXISTS `Branches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Branches` (
  `BranchId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `BranchName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Location` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `Status` tinyint(1) NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`BranchId`),
  KEY `IX_Branches_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Branches_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Branches`
--

LOCK TABLES `Branches` WRITE;
/*!40000 ALTER TABLE `Branches` DISABLE KEYS */;
/*!40000 ALTER TABLE `Branches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ChatAttachments`
--

DROP TABLE IF EXISTS `ChatAttachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ChatAttachments` (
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
  CONSTRAINT `FK_ChatAttachments_ChatConversations_ChatConversationConversati~` FOREIGN KEY (`ChatConversationConversationId`) REFERENCES `ChatConversations` (`ConversationId`),
  CONSTRAINT `FK_ChatAttachments_ChatConversations_ConversationId` FOREIGN KEY (`ConversationId`) REFERENCES `ChatConversations` (`ConversationId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ChatAttachments`
--

LOCK TABLES `ChatAttachments` WRITE;
/*!40000 ALTER TABLE `ChatAttachments` DISABLE KEYS */;
INSERT INTO `ChatAttachments` VALUES (1,4,NULL,'Kadiveti_Narendra_1.6.pdf','bf204edc85554d028bc757991b374ea0.pdf','application/pdf',164861,'App_Data\\ChatAttachments\\bf204edc85554d028bc757991b374ea0.pdf',14,'Student','2026-10-29 11:34:45.114704',0,NULL);
/*!40000 ALTER TABLE `ChatAttachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ChatConversations`
--

DROP TABLE IF EXISTS `ChatConversations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ChatConversations` (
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
  CONSTRAINT `FK_ChatConversations_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_ChatConversations_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_ChatConversations_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ChatConversations`
--

LOCK TABLES `ChatConversations` WRITE;
/*!40000 ALTER TABLE `ChatConversations` DISABLE KEYS */;
INSERT INTO `ChatConversations` VALUES (1,1,1,6,'2026-10-23 09:44:23.110418',NULL,1),(2,1,1,8,'2026-10-27 04:47:07.076639','2026-11-02 11:44:50.599621',1),(3,1,1,10,'2026-10-27 04:47:34.857082','2026-10-27 04:47:34.932795',1),(4,1,1,14,'2026-10-29 11:34:27.903439','2026-11-02 11:47:13.798585',1),(5,1,1,11,'2026-11-03 05:36:43.868819','2026-11-03 05:36:51.486458',1),(6,1,1,16,'2026-11-11 10:30:05.343198',NULL,1);
/*!40000 ALTER TABLE `ChatConversations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ChatMessages`
--

DROP TABLE IF EXISTS `ChatMessages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ChatMessages` (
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
  CONSTRAINT `FK_ChatMessages_ChatAttachments_AttachmentId` FOREIGN KEY (`AttachmentId`) REFERENCES `ChatAttachments` (`AttachmentId`) ON DELETE SET NULL,
  CONSTRAINT `FK_ChatMessages_ChatConversations_ConversationId` FOREIGN KEY (`ConversationId`) REFERENCES `ChatConversations` (`ConversationId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ChatMessages`
--

LOCK TABLES `ChatMessages` WRITE;
/*!40000 ALTER TABLE `ChatMessages` DISABLE KEYS */;
INSERT INTO `ChatMessages` VALUES (1,3,'Mentor',1,'hii','2026-10-27 04:47:34.932795',1,'2026-10-27 04:47:41.354502',NULL),(2,4,'Student',14,'hii','2026-10-29 11:34:34.099132',1,'2026-11-02 11:47:00.882916',NULL),(3,4,'Student',14,'','2026-10-29 11:34:46.998668',1,'2026-11-02 11:47:00.882916',1),(4,2,'Mentor',1,'hiii','2026-11-02 11:43:12.115287',0,NULL,NULL),(5,2,'Mentor',1,'maniteja \\]','2026-11-02 11:43:54.878191',0,NULL,NULL),(6,2,'Mentor',1,'book chesinava','2026-11-02 11:44:50.599621',0,NULL,NULL),(7,4,'Mentor',1,'fuckoff','2026-11-02 11:47:13.798585',0,NULL,NULL),(8,5,'Student',11,'Hi','2026-11-03 05:36:51.486458',0,NULL,NULL);
/*!40000 ALTER TABLE `ChatMessages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Competencies`
--

DROP TABLE IF EXISTS `Competencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Competencies` (
  `CompetencyId` int NOT NULL AUTO_INCREMENT,
  `CompetencyName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`CompetencyId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Competencies`
--

LOCK TABLES `Competencies` WRITE;
/*!40000 ALTER TABLE `Competencies` DISABLE KEYS */;
/*!40000 ALTER TABLE `Competencies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Coupons`
--

DROP TABLE IF EXISTS `Coupons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Coupons` (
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
-- Dumping data for table `Coupons`
--

LOCK TABLES `Coupons` WRITE;
/*!40000 ALTER TABLE `Coupons` DISABLE KEYS */;
/*!40000 ALTER TABLE `Coupons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CourseLessons`
--

DROP TABLE IF EXISTS `CourseLessons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CourseLessons` (
  `LessonId` int NOT NULL AUTO_INCREMENT,
  `TopicId` int NOT NULL,
  `LessonNumber` int NOT NULL,
  `LessonName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`LessonId`),
  KEY `IX_CourseLessons_TopicId` (`TopicId`),
  CONSTRAINT `FK_CourseLessons_CourseTopics_TopicId` FOREIGN KEY (`TopicId`) REFERENCES `CourseTopics` (`TopicId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=116 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CourseLessons`
--

LOCK TABLES `CourseLessons` WRITE;
/*!40000 ALTER TABLE `CourseLessons` DISABLE KEYS */;
INSERT INTO `CourseLessons` VALUES (1,1,1,'What is Java?','Understand Java, the JVM, JRE, and JDK.'),(2,1,2,'Java Features','Explore portability, security, and object-oriented programming.'),(3,1,3,'Installing JDK and IDE','Set up Java with IntelliJ IDEA or Eclipse.'),(4,1,4,'First Java Program','Compile and run a simple Java application.'),(5,2,1,'Variables and Data Types','Use primitive types, variables, and type conversion.'),(6,2,2,'Operators and Expressions','Apply arithmetic, relational, and logical operators.'),(7,2,3,'Control Statements','Use if/else, switch, and loops.'),(8,2,4,'Arrays and Strings','Work with arrays and common String operations.'),(9,3,1,'Classes and Objects','Create classes, constructors, methods, and objects.'),(10,3,2,'Encapsulation and Inheritance','Organize and reuse code with access modifiers and inheritance.'),(11,3,3,'Polymorphism and Abstraction','Use overriding, interfaces, and abstract classes.'),(12,3,4,'Exception Handling','Handle checked and unchecked exceptions safely.'),(13,4,1,'Collections Framework','Use List, Set, Map, and iterators.'),(14,4,2,'Generics and Streams','Write type-safe collections and process data with streams.'),(15,4,3,'File Handling','Read and write files using Java I/O and NIO.'),(16,4,4,'JDBC Basics','Connect Java applications to relational databases.'),(17,5,1,'HTML5 Structure','Build semantic pages, forms, and accessible markup.'),(18,5,2,'CSS3 and Responsive Design','Style layouts using Flexbox, Grid, and media queries.'),(19,5,3,'JavaScript Fundamentals','Use functions, arrays, objects, DOM, and events.'),(20,5,4,'Modern JavaScript','Work with ES modules, promises, async/await, and fetch.'),(21,6,1,'React Components and JSX','Build reusable UI components.'),(22,6,2,'Props, State, and Hooks','Manage state and effects in React.'),(23,6,3,'Routing and Forms','Create multi-page experiences and validate user input.'),(24,6,4,'API Integration','Consume backend REST APIs and handle loading and errors.'),(25,7,1,'Spring Framework Basics','Understand dependency injection and inversion of control.'),(26,7,2,'Spring Boot Setup','Create and configure a Spring Boot application.'),(27,7,3,'Controllers and REST Endpoints','Implement GET, POST, PUT, and DELETE endpoints.'),(28,7,4,'Service Layer and Validation','Structure business logic and validate requests.'),(29,8,1,'SQL and Database Design','Write queries, joins, and relational schemas.'),(30,8,2,'Spring Data JPA and Hibernate','Map entities and implement repositories.'),(31,8,3,'Spring Security','Protect endpoints and manage authorization.'),(32,8,4,'JWT Authentication','Implement token-based login and secured API access.'),(33,9,1,'React and Spring Boot Integration','Connect UI workflows to REST endpoints and configure CORS.'),(34,9,2,'Git and Maven','Use version control, dependency management, and builds.'),(35,9,3,'Unit and API Testing','Test Java services with JUnit/Mockito and verify REST endpoints.'),(36,9,4,'Error Handling and Logging','Handle failures and collect useful application logs.'),(37,10,1,'Full Stack CRUD Project','Build a complete application with React, Spring Boot, and SQL.'),(38,10,2,'Authentication and Roles','Implement login and role-based access across the stack.'),(39,10,3,'Production Configuration','Manage environment settings and secrets.'),(40,10,4,'Deployment Basics','Build and deploy frontend, backend, and database services.'),(41,11,1,'What is React.js?','Understand React and component-based user interfaces.'),(42,11,2,'React Features','Learn declarative rendering, reusable components, and the virtual DOM.'),(43,11,3,'React Application Architecture','Understand the component tree and one-way data flow.'),(44,12,1,'Installing Node.js and Vite','Set up a React project using Node.js, npm, and Vite.'),(45,12,2,'React Project Structure','Explore the main files and folders in a React application.'),(46,12,3,'JSX Syntax','Write UI markup using JSX expressions and attributes.'),(47,13,1,'Functional Components','Create and reuse functional React components.'),(48,13,2,'Props','Pass data from parent to child components.'),(49,13,3,'Conditional Rendering','Display UI elements based on conditions.'),(50,13,4,'Rendering Lists and Keys','Render collections safely with unique keys.'),(51,14,1,'useState Hook','Manage local component state.'),(52,14,2,'Event Handling','Handle clicks, inputs, and other user interactions.'),(53,14,3,'Forms and Controlled Inputs','Build forms with controlled inputs and basic validation.'),(54,15,1,'useEffect Hook','Manage effects, subscriptions, and cleanup.'),(55,15,2,'useRef Hook','Access mutable values and DOM references.'),(56,15,3,'useMemo and useCallback','Understand memoization for selected performance needs.'),(57,15,4,'Custom Hooks','Extract reusable stateful logic into custom hooks.'),(58,16,1,'React Router','Configure routes, navigation, and route parameters.'),(59,16,2,'Context API','Share state without passing props through every level.'),(60,16,3,'State Management Basics','Understand when to use Context or a state management library.'),(61,17,1,'Fetching Data','Retrieve server data using fetch or Axios.'),(62,17,2,'Loading and Error States','Display loading indicators, empty states, and errors.'),(63,17,3,'CRUD Operations','Create, read, update, and delete records through APIs.'),(64,18,1,'CSS and Responsive Layouts','Style components using CSS and responsive design techniques.'),(65,18,2,'Tailwind CSS Basics','Build utility-first React layouts with Tailwind CSS.'),(66,18,3,'Reusable UI Components','Build forms, cards, modals, and tables with reusable patterns.'),(67,18,4,'Form Validation','Validate user input and display useful feedback.'),(68,19,1,'Lazy Loading and Suspense','Split application code and load routes on demand.'),(69,19,2,'React Performance','Identify unnecessary renders and optimize when needed.'),(70,19,3,'Component Testing','Write basic component tests with React Testing Library.'),(71,19,4,'Error Boundaries','Handle rendering failures with error boundaries.'),(72,20,1,'Authentication and Protected Routes','Understand login state and route protection in the frontend.'),(73,20,2,'Environment Variables','Configure public client-side environment values safely.'),(74,20,3,'Build and Deployment','Create production builds and deploy a React application.'),(75,20,4,'Final React Project','Develop and deploy a small React application with API integration.'),(76,21,1,'What is Python?','Understand Python, its key features, common uses, and strengths.'),(77,21,2,'Installing Python and an IDE','Install Python and set up IDLE, VS Code, or PyCharm.'),(78,21,3,'Your First Python Program','Write and run a simple Python script using print().'),(79,21,4,'Syntax and Indentation','Learn comments, keywords, identifiers, and indentation rules.'),(80,22,1,'Variables and Data Types','Use integers, floats, strings, booleans, and None.'),(81,22,2,'Input, Output, and Type Conversion','Read user input, display output, and convert between types.'),(82,22,3,'Operators and Expressions','Apply arithmetic, comparison, logical, assignment, and membership operators.'),(83,22,4,'Conditional Statements','Control program flow with if, elif, and else.'),(84,23,1,'for Loops and range()','Iterate over sequences and generate number ranges.'),(85,23,2,'while Loops','Repeat statements while a condition remains true.'),(86,23,3,'break, continue, and pass','Control loop execution with loop-control statements.'),(87,23,4,'Loop-Based Problem Solving','Practice counters, totals, patterns, and simple algorithms. Python Course Syllabus • Page 2'),(88,24,1,'Strings','Use indexing, slicing, formatting, and common string methods.'),(89,24,2,'Lists and Tuples','Create sequences, access elements, and use common list methods.'),(90,24,3,'Sets','Store unique values and perform set operations.'),(91,24,4,'Dictionaries','Store key-value pairs and use dictionary methods.'),(92,25,1,'Defining and Calling Functions','Create functions with parameters and return values.'),(93,25,2,'Function Arguments','Use positional, keyword, default, *args, and **kwargs arguments.'),(94,25,3,'Lambda and Scope','Explore lambda expressions and local/global variable scope.'),(95,25,4,'Modules and Packages','Import built-in modules and create reusable modules.'),(96,26,1,'Reading and Writing Files','Read and write files using open() and the with statement.'),(97,26,2,'CSV and JSON Files','Store and retrieve structured data in CSV and JSON formats.'),(98,26,3,'Exception Handling','Use try, except, else, and finally to handle errors.'),(99,26,4,'Debugging and Package Management','Debug common issues and install packages with pip.'),(100,27,1,'Classes and Objects','Create classes, objects, attributes, and methods.'),(101,27,2,'Constructors and self','Initialize objects and understand instance references.'),(102,27,3,'Inheritance and Polymorphism','Reuse behavior and customize methods in derived classes.'),(103,27,4,'Encapsulation and Abstraction','Organize implementation details and expose clear interfaces.'),(104,28,1,'Comprehensions','Create lists, sets, and dictionaries with concise expressions.'),(105,28,2,'Iterators and Generators','Understand iteration and generate values lazily.'),(106,28,3,'Decorators and Regular Expressions','Wrap function behavior and match text patterns.'),(107,28,4,'Virtual Environments and Code Quality','Manage project dependencies and follow readable coding practices.'),(108,29,1,'SQL and SQLite Basics','Create tables and perform basic database operations.'),(109,29,2,'CRUD Operations','Create, read, update, and delete database records using Python.'),(110,29,3,'HTTP and REST APIs','Understand endpoints, requests, responses, and status codes.'),(111,29,4,'Calling APIs and JSON','Send API requests and parse JSON responses.'),(112,30,1,'Unit Testing','Write tests using unittest or pytest and check expected behavior.'),(113,30,2,'Logging and Error Handling','Record useful diagnostic information and handle failures.'),(114,30,3,'Practical Python Project','Build a calculator, contact book, employee manager, or API client. Python Course Syllabus • Page 4'),(115,30,4,'Final Review and Documentation','Test the project, document its features, and prepare a short demonstration.');
/*!40000 ALTER TABLE `CourseLessons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CourseModules`
--

DROP TABLE IF EXISTS `CourseModules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CourseModules` (
  `ModuleId` int NOT NULL AUTO_INCREMENT,
  `CourseId` int NOT NULL,
  `ModuleNumber` int NOT NULL,
  `ModuleName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`ModuleId`),
  KEY `IX_CourseModules_CourseId` (`CourseId`),
  CONSTRAINT `FK_CourseModules_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CourseModules`
--

LOCK TABLES `CourseModules` WRITE;
/*!40000 ALTER TABLE `CourseModules` DISABLE KEYS */;
INSERT INTO `CourseModules` VALUES (1,2,1,'Java Fundamentals','Learn Java syntax, setup, core programming concepts, and object-oriented basics.'),(2,2,2,'Core Java and Object-Oriented Programming','Build reusable Java applications using OOP, collections, and exception handling.'),(3,2,3,'Frontend Development','Create responsive user interfaces using HTML, CSS, JavaScript, and React.'),(4,2,4,'Backend Development with Spring Boot','Build secure REST APIs with Spring Boot, persistence, and authentication.'),(5,2,5,'Full Stack Integration, Testing and Deployment','Connect frontend and backend, test features, and deploy a complete Java full stackproject.'),(6,1,1,'React.js Fundamentals','Introduction to React.js, modern frontend development, environment setup, and JSX.'),(7,1,2,'Components, Props and State','Build reusable components and manage interactive user interfaces.'),(8,1,3,'Hooks, Routing and State Management','Use React hooks, navigation, and shared application state.'),(9,1,4,'API Integration and UI Development','Connect React applications to backend APIs and build responsive interfaces.'),(10,1,5,'Advanced React, Testing and Deployment','Optimize, test, secure, and deploy a complete React application.'),(11,7,1,'Python Fundamentals','Learn Python syntax, setup, core programming concepts, and basic control flow.'),(12,7,2,'Loops and Python Data Structures','Use loops and built-in collections to solve common programming problems.'),(13,7,3,'Functions, Modules, and File Handling','Organize code into reusable functions and work with files and errors.'),(14,7,4,'Object-Oriented and Advanced Python','Design maintainable programs with object-oriented programming and useful languagefeatures.'),(15,7,5,'Databases, APIs, Testing, and Projects','Connect Python applications to data sources, test behavior, and build a practical project.');
/*!40000 ALTER TABLE `CourseModules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CourseTopics`
--

DROP TABLE IF EXISTS `CourseTopics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CourseTopics` (
  `TopicId` int NOT NULL AUTO_INCREMENT,
  `ModuleId` int NOT NULL,
  `TopicNumber` int NOT NULL,
  `TopicName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  PRIMARY KEY (`TopicId`),
  KEY `IX_CourseTopics_ModuleId` (`ModuleId`),
  CONSTRAINT `FK_CourseTopics_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `CourseModules` (`ModuleId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CourseTopics`
--

LOCK TABLES `CourseTopics` WRITE;
/*!40000 ALTER TABLE `CourseTopics` DISABLE KEYS */;
INSERT INTO `CourseTopics` VALUES (1,1,1,'Introduction and Setup',NULL),(2,1,2,'Java Programming Basics',NULL),(3,2,1,'Object-Oriented Java',NULL),(4,2,2,'Java Libraries and Data',NULL),(5,3,1,'Web Foundations',NULL),(6,3,2,'React Frontend',NULL),(7,4,1,'Spring Boot and REST APIs',NULL),(8,4,2,'Persistence and Security',NULL),(9,5,1,'Integration and Quality',NULL),(10,5,2,'Project and Deployment',NULL),(11,6,1,'Introduction to React.js',NULL),(12,6,2,'Environment Setup and JSX',NULL),(13,7,1,'React Components',NULL),(14,7,2,'State and Events',NULL),(15,8,1,'React Hooks',NULL),(16,8,2,'Routing and Shared State',NULL),(17,9,1,'Working with APIs',NULL),(18,9,2,'Styling and Reusable UI',NULL),(19,10,1,'Performance and Quality',NULL),(20,10,2,'Production and Project',NULL),(21,11,1,'Introduction and Setup',NULL),(22,11,2,'Programming Basics',NULL),(23,12,1,'Loops and Iteration',NULL),(24,12,2,'Collections and Strings',NULL),(25,13,1,'Functions and Modules',NULL),(26,13,2,'Files and Exceptions',NULL),(27,14,1,'Object-Oriented Programming',NULL),(28,14,2,'Advanced Python Concepts',NULL),(29,15,1,'Databases and APIs',NULL),(30,15,2,'Testing and Final Project',NULL);
/*!40000 ALTER TABLE `CourseTopics` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Courses`
--

DROP TABLE IF EXISTS `Courses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Courses` (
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
  `MentorId` int DEFAULT NULL,
  `IsArchived` tinyint(1) NOT NULL DEFAULT '0',
  `IsPublic` tinyint(1) NOT NULL DEFAULT '0',
  `PosterUrl` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`CourseId`),
  KEY `IX_Courses_MentorId` (`MentorId`),
  KEY `IX_Courses_OrganizationId_CourseName` (`OrganizationId`,`CourseName`),
  CONSTRAINT `FK_Courses_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`),
  CONSTRAINT `FK_Courses_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Courses`
--

LOCK TABLES `Courses` WRITE;
/*!40000 ALTER TABLE `Courses` DISABLE KEYS */;
INSERT INTO `Courses` VALUES (1,1,'React.JS','',NULL,'2 Months','Beginner',24998.00,'/coursepdfs/735d201a-c226-4b0f-b7ac-29d6b40977a7.pdf',1,NULL,0,1,NULL),(2,1,'Java Full Stack','',NULL,'4 Months','Advanced',29984.00,'/coursepdfs/34d387ff-5401-4050-bb2a-6f63c81437d0.pdf',1,NULL,0,1,NULL),(3,1,'RPA','',NULL,'2 Months','Beginner',25000.00,'/coursepdfs/fd68c0cc-33ff-4b7c-a6ad-271cf5db8d4c.pdf',1,NULL,0,1,NULL),(4,1,'RPA','',NULL,'2 Months','Intermediate',25000.00,NULL,0,NULL,0,1,NULL),(5,1,'Python','',NULL,'4 Months','Advanced',3000.00,'/coursepdfs/ef230828-1373-4ecc-9314-b4fcfeb07c2e.pdf',0,NULL,0,0,NULL),(6,1,'Python','',NULL,'6 Months','Advanced',30000.00,'/coursepdfs/e44ba17f-ad65-4ffb-97bc-994bf914d071.pdf',0,NULL,0,0,NULL),(7,1,'Python','',NULL,'4 Months','Intermediate',30000.00,'/coursepdfs/525e772b-e874-42d6-b1fd-37b52ca034b2.pdf',1,NULL,0,1,NULL),(8,1,'javascript','',NULL,'1 Month','Beginner',2500.00,NULL,1,NULL,0,1,NULL),(9,1,'CSS','',NULL,'2 Months','Advanced',15000.00,NULL,0,NULL,0,0,NULL),(10,1,'SQL','',NULL,'2 Months','Advanced',20000.00,NULL,1,NULL,0,0,NULL);
/*!40000 ALTER TABLE `Courses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Departments`
--

DROP TABLE IF EXISTS `Departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Departments` (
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
  CONSTRAINT `FK_Departments_Branches_BranchId` FOREIGN KEY (`BranchId`) REFERENCES `Branches` (`BranchId`),
  CONSTRAINT `FK_Departments_Employees_ManagerId` FOREIGN KEY (`ManagerId`) REFERENCES `Employees` (`EmployeeId`),
  CONSTRAINT `FK_Departments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Departments`
--

LOCK TABLES `Departments` WRITE;
/*!40000 ALTER TABLE `Departments` DISABLE KEYS */;
/*!40000 ALTER TABLE `Departments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeeAttendances`
--

DROP TABLE IF EXISTS `EmployeeAttendances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeeAttendances` (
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
  CONSTRAINT `FK_EmployeeAttendances_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_EmployeeAttendances_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeeAttendances`
--

LOCK TABLES `EmployeeAttendances` WRITE;
/*!40000 ALTER TABLE `EmployeeAttendances` DISABLE KEYS */;
INSERT INTO `EmployeeAttendances` VALUES (1,1,2,'2026-10-22','2026-10-22 15:51:00.000000','2026-10-22 18:08:00.000000',2.28,'PRESENT',0,NULL,0,NULL,NULL),(2,1,2,'2026-10-23','2026-10-23 10:07:00.000000','2026-10-23 18:00:00.000000',7.88,'PRESENT',1,'Late checkout: employee did not check out by 6:15 PM.',0,NULL,NULL),(3,1,2,'2026-10-28','2026-10-28 13:00:00.000000',NULL,0.00,'ABSENT',1,'Late checkout: employee did not check out by 6:15 PM.',0,NULL,NULL),(4,1,2,'2026-10-29','2026-10-29 11:37:00.000000',NULL,0.00,'ON_LEAVE',1,'Late checkout: employee did not check out by 6:15 PM.',0,NULL,NULL),(5,1,2,'2026-11-03','2026-11-03 15:22:35.821909',NULL,0.00,'LateCheckout',1,'Late checkout: employee did not check out by 6:15 PM.',0,NULL,NULL),(6,1,3,'2026-11-02','2026-11-02 10:00:00.000000','2026-11-02 18:00:00.000000',8.00,'PRESENT',0,NULL,0,NULL,NULL),(7,1,3,'2026-11-04','2026-11-04 10:00:00.000000','2026-11-04 18:00:00.000000',8.00,'PRESENT',0,NULL,0,NULL,NULL),(8,1,1,'2026-11-04','2026-11-04 10:00:00.000000','2026-11-04 18:00:00.000000',8.00,'PRESENT',0,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `EmployeeAttendances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeeDocuments`
--

DROP TABLE IF EXISTS `EmployeeDocuments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeeDocuments` (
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
  CONSTRAINT `FK_EmployeeDocuments_EmployeeProfiles_EmployeeProfileId` FOREIGN KEY (`EmployeeProfileId`) REFERENCES `EmployeeProfiles` (`EmployeeProfileId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeeDocuments`
--

LOCK TABLES `EmployeeDocuments` WRITE;
/*!40000 ALTER TABLE `EmployeeDocuments` DISABLE KEYS */;
/*!40000 ALTER TABLE `EmployeeDocuments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeeEducations`
--

DROP TABLE IF EXISTS `EmployeeEducations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeeEducations` (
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
  CONSTRAINT `FK_EmployeeEducations_EmployeeProfiles_EmployeeProfileId` FOREIGN KEY (`EmployeeProfileId`) REFERENCES `EmployeeProfiles` (`EmployeeProfileId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeeEducations`
--

LOCK TABLES `EmployeeEducations` WRITE;
/*!40000 ALTER TABLE `EmployeeEducations` DISABLE KEYS */;
/*!40000 ALTER TABLE `EmployeeEducations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeePerformances`
--

DROP TABLE IF EXISTS `EmployeePerformances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeePerformances` (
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
  CONSTRAINT `FK_EmployeePerformances_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_EmployeePerformances_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeePerformances`
--

LOCK TABLES `EmployeePerformances` WRITE;
/*!40000 ALTER TABLE `EmployeePerformances` DISABLE KEYS */;
INSERT INTO `EmployeePerformances` VALUES (1,1,2,'2026-10',50.00,50.00,50.00,NULL,0,NULL,NULL),(2,1,1,'2026-09',100.00,50.00,0.00,NULL,0,NULL,NULL),(3,1,3,'2026-08',80.00,30.00,0.00,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `EmployeePerformances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeePermissions`
--

DROP TABLE IF EXISTS `EmployeePermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeePermissions` (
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
  CONSTRAINT `FK_EmployeePermissions_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE CASCADE,
  CONSTRAINT `FK_EmployeePermissions_Permissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `Permissions` (`PermissionId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=81 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeePermissions`
--

LOCK TABLES `EmployeePermissions` WRITE;
/*!40000 ALTER TABLE `EmployeePermissions` DISABLE KEYS */;
INSERT INTO `EmployeePermissions` VALUES (1,2,1,1,1,1,1,1),(2,2,2,1,1,1,1,1),(3,2,3,1,1,1,1,1),(4,2,4,1,1,1,1,1),(5,2,5,1,1,1,1,1),(6,2,6,1,1,1,1,1),(7,2,7,1,1,1,1,1),(8,2,8,1,1,1,1,1),(9,2,9,1,1,1,1,1),(10,2,10,1,1,1,1,1),(11,2,11,1,1,1,1,1),(12,2,12,1,1,1,1,1),(13,2,13,1,1,1,1,1),(14,2,14,1,1,1,1,1),(15,2,15,1,1,1,1,1),(16,2,17,1,1,1,1,1),(17,1,1,1,1,1,1,1),(18,1,2,1,1,1,1,1),(19,1,3,1,1,1,1,1),(20,1,4,1,1,1,1,1),(21,1,5,1,1,1,1,1),(22,1,6,1,1,1,1,1),(23,1,7,1,1,1,1,1),(24,1,8,1,1,1,1,1),(25,1,9,1,1,1,1,1),(26,1,10,1,1,1,1,1),(27,1,11,1,1,1,1,1),(28,1,12,1,1,1,1,1),(29,1,13,1,1,1,1,1),(30,1,14,1,1,1,1,1),(31,1,15,1,1,1,1,1),(32,1,17,1,1,1,1,1),(33,3,1,1,1,1,1,1),(34,3,2,1,1,1,1,1),(35,3,3,1,1,1,1,1),(36,3,4,1,1,1,1,1),(37,3,5,1,1,1,1,1),(38,3,6,1,1,1,1,1),(39,3,7,1,1,1,1,1),(40,3,8,1,1,1,1,1),(41,3,9,1,1,1,1,1),(42,3,10,1,1,1,1,1),(43,3,11,1,1,1,1,1),(44,3,12,1,1,1,1,1),(45,3,13,1,1,1,1,1),(46,3,14,1,1,1,1,1),(47,3,15,1,1,1,1,1),(48,3,17,1,1,1,1,1),(49,4,1,1,1,1,1,1),(50,4,2,1,1,1,1,1),(51,4,3,1,1,1,1,1),(52,4,4,1,1,1,1,1),(53,4,5,1,1,1,1,1),(54,4,6,1,1,1,1,1),(55,4,7,1,1,1,1,1),(56,4,8,1,1,1,1,1),(57,4,9,1,1,1,1,1),(58,4,10,1,1,1,1,1),(59,4,11,1,1,1,1,1),(60,4,12,1,1,1,1,1),(61,4,13,1,1,1,1,1),(62,4,14,1,1,1,1,1),(63,4,15,1,1,1,1,1),(64,4,17,1,1,1,1,1),(65,5,1,1,1,1,1,1),(66,5,2,1,1,1,1,1),(67,5,3,1,1,1,1,1),(68,5,4,1,1,1,1,1),(69,5,5,1,1,1,1,1),(70,5,6,1,1,1,1,1),(71,5,7,1,1,1,1,1),(72,5,8,1,1,1,1,1),(73,5,9,1,1,1,1,1),(74,5,10,1,1,1,1,1),(75,5,11,1,1,1,1,1),(76,5,12,1,1,1,1,1),(77,5,13,1,1,1,1,1),(78,5,14,1,1,1,1,1),(79,5,15,1,1,1,1,1),(80,5,17,1,1,1,1,1);
/*!40000 ALTER TABLE `EmployeePermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeeProfiles`
--

DROP TABLE IF EXISTS `EmployeeProfiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeeProfiles` (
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
  CONSTRAINT `FK_EmployeeProfiles_Departments_DepartmentId` FOREIGN KEY (`DepartmentId`) REFERENCES `Departments` (`DepartmentId`) ON DELETE SET NULL,
  CONSTRAINT `FK_EmployeeProfiles_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE CASCADE,
  CONSTRAINT `FK_EmployeeProfiles_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeeProfiles`
--

LOCK TABLES `EmployeeProfiles` WRITE;
/*!40000 ALTER TABLE `EmployeeProfiles` DISABLE KEYS */;
INSERT INTO `EmployeeProfiles` VALUES (1,1,2,'P2',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-10-23 06:32:43.424353','2026-10-23 06:32:43.424531',0,NULL,NULL),(2,1,1,'P1',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-10-24 10:47:43.757464','2026-10-24 10:47:43.757580',0,NULL,NULL);
/*!40000 ALTER TABLE `EmployeeProfiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeeSkills`
--

DROP TABLE IF EXISTS `EmployeeSkills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeeSkills` (
  `EmployeeSkillId` int NOT NULL AUTO_INCREMENT,
  `EmployeeId` int NOT NULL,
  `SkillId` int NOT NULL,
  `Level` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Verified` tinyint(1) NOT NULL,
  PRIMARY KEY (`EmployeeSkillId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeeSkills`
--

LOCK TABLES `EmployeeSkills` WRITE;
/*!40000 ALTER TABLE `EmployeeSkills` DISABLE KEYS */;
/*!40000 ALTER TABLE `EmployeeSkills` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `EmployeeWorkExperiences`
--

DROP TABLE IF EXISTS `EmployeeWorkExperiences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `EmployeeWorkExperiences` (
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
  CONSTRAINT `FK_EmployeeWorkExperiences_EmployeeProfiles_EmployeeProfileId` FOREIGN KEY (`EmployeeProfileId`) REFERENCES `EmployeeProfiles` (`EmployeeProfileId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `EmployeeWorkExperiences`
--

LOCK TABLES `EmployeeWorkExperiences` WRITE;
/*!40000 ALTER TABLE `EmployeeWorkExperiences` DISABLE KEYS */;
/*!40000 ALTER TABLE `EmployeeWorkExperiences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Employees`
--

DROP TABLE IF EXISTS `Employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Employees` (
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
  CONSTRAINT `FK_Employees_Departments_DepartmentId` FOREIGN KEY (`DepartmentId`) REFERENCES `Departments` (`DepartmentId`),
  CONSTRAINT `FK_Employees_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Employees_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Employees`
--

LOCK TABLES `Employees` WRITE;
/*!40000 ALTER TABLE `Employees` DISABLE KEYS */;
INSERT INTO `Employees` VALUES (1,1,1,'Poorna','Sai','maherishi31@gmail.com','8938836472','HR','Active','Full-time','$2a$11$8GN6R9cYO8VxFqz20q9NDOpGrsqac/11.Hnn8d04AMgT4idxVdh0a','/uploads/profile-photos/employee/1_a73262fd6a704b2dbb3df8ab56321986.png',NULL,NULL,0,NULL,NULL),(2,1,2,'Srinivas','Poorna','srinivassree.appsec@gmail.com','6388377636','Mentor','Active','Full-time','$2a$11$ZH5jrqFZmwoyEtbE4dKm5ecIMegLIM8f5s7JeFuwizxuBwnmygqO2',NULL,NULL,NULL,0,NULL,NULL),(3,1,3,'Mahesh','s','purnasai99.ps@gmail.com','9488577577','Mentor','Active','Full-time','$2a$11$7Ex53qB0OxfJrEWUYOyUO.IRD2L/I5a4NNfR7Y7jZA/oNjLx/4W96',NULL,NULL,NULL,0,NULL,NULL),(4,1,5,'Suresh','Gandikota','suresh123@gmail.com','9441037604','Mentor','Active','Full-time','$2a$11$/s4zZiU5gqS.YnU9zc1qYuryGeDk./TZJZmpSXxOMC5/uO6RVCaju',NULL,NULL,NULL,0,NULL,NULL),(5,1,16,'Venkata','goutham','venkatagoutham222@gmail.com','7683452342','Mentor','Active','Full-time','$2a$11$zWmCT285dIqkcoLlMbg2gOlDoRZ9aien12Sq/z4xz0QcZs7hXq4ra',NULL,NULL,NULL,0,NULL,NULL),(6,1,19,'vishnu','vardan','vishnu@gmail.com','6775351231','Mentor','Active','Part-Time','$2a$11$LjFqxgTYp6/wFkuDcjOdReurcvnxAYlmDk.rYaDLbdzFWMVMRF4FO',NULL,NULL,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `Employees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Goals`
--

DROP TABLE IF EXISTS `Goals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Goals` (
  `GoalId` int NOT NULL AUTO_INCREMENT,
  `Title` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OwnerId` int NOT NULL,
  `Quarter` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`GoalId`),
  KEY `IX_Goals_OwnerId` (`OwnerId`),
  CONSTRAINT `FK_Goals_Employees_OwnerId` FOREIGN KEY (`OwnerId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Goals`
--

LOCK TABLES `Goals` WRITE;
/*!40000 ALTER TABLE `Goals` DISABLE KEYS */;
/*!40000 ALTER TABLE `Goals` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `HrAnnouncements`
--

DROP TABLE IF EXISTS `HrAnnouncements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `HrAnnouncements` (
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
  CONSTRAINT `FK_HrAnnouncements_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `HrAnnouncements`
--

LOCK TABLES `HrAnnouncements` WRITE;
/*!40000 ALTER TABLE `HrAnnouncements` DISABLE KEYS */;
INSERT INTO `HrAnnouncements` VALUES (1,1,'Potluck','Potluck 2026 – Celebrating Togetherness, Culture & Team Spirit','All','PUBLISHED','2026-11-05 23:39:00.000000','2026-11-06 23:39:00.000000',1,'POORNA SAI',1,'2026-11-04 10:46:46.083581','System'),(2,1,'fun activities','Fun friday','All','PUBLISHED','2026-10-30 11:30:00.000000','2026-11-02 03:30:00.000000',1,'POORNA SAI',0,NULL,NULL);
/*!40000 ALTER TABLE `HrAnnouncements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `HrCalendarEvents`
--

DROP TABLE IF EXISTS `HrCalendarEvents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `HrCalendarEvents` (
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
  CONSTRAINT `FK_HrCalendarEvents_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrCalendarEvents_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `HrCalendarEvents`
--

LOCK TABLES `HrCalendarEvents` WRITE;
/*!40000 ALTER TABLE `HrCalendarEvents` DISABLE KEYS */;
INSERT INTO `HrCalendarEvents` VALUES (1,1,'MEETING','Weekly team meeting','Discuss weekly project progress, completed tasks, pending activities, and upcoming deadlines.','2026-11-03 22:00:00.000000','2026-11-03 23:00:00.000000','Hyderabad','https://meet.google.com/abc-defg-hij',0,'#FF5733',NULL,NULL,NULL,NULL,NULL,'2026-11-04 10:51:56.163813','2026-11-04 10:58:20.695030',0,NULL,NULL),(2,1,'HOLIDAY','Employee birthday celebration','Celebrate the employee\'s birthday with the team.','2026-11-04 03:30:00.000000','2026-11-04 04:30:00.000000',NULL,NULL,1,NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-04 10:56:27.685832',NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `HrCalendarEvents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `HrResources`
--

DROP TABLE IF EXISTS `HrResources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `HrResources` (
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
  CONSTRAINT `FK_HrResources_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `HrResources`
--

LOCK TABLES `HrResources` WRITE;
/*!40000 ALTER TABLE `HrResources` DISABLE KEYS */;
/*!40000 ALTER TABLE `HrResources` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `HrSettings`
--

DROP TABLE IF EXISTS `HrSettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `HrSettings` (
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
  CONSTRAINT `FK_HrSettings_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_HrSettings_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `HrSettings`
--

LOCK TABLES `HrSettings` WRITE;
/*!40000 ALTER TABLE `HrSettings` DISABLE KEYS */;
INSERT INTO `HrSettings` VALUES (1,1,1,1,1,1,1,0,1,0,0,0,'#2563eb',NULL,0,'2026-11-04 10:59:20.792350','2026-11-04 11:11:27.765057',0,NULL,NULL);
/*!40000 ALTER TABLE `HrSettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Invoices`
--

DROP TABLE IF EXISTS `Invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Invoices` (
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
  CONSTRAINT `FK_Invoices_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Invoices_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Invoices_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Invoices`
--

LOCK TABLES `Invoices` WRITE;
/*!40000 ALTER TABLE `Invoices` DISABLE KEYS */;
/*!40000 ALTER TABLE `Invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `LeaveRequests`
--

DROP TABLE IF EXISTS `LeaveRequests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `LeaveRequests` (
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
  CONSTRAINT `FK_LeaveRequests_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_LeaveRequests_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `LeaveRequests`
--

LOCK TABLES `LeaveRequests` WRITE;
/*!40000 ALTER TABLE `LeaveRequests` DISABLE KEYS */;
INSERT INTO `LeaveRequests` VALUES (1,1,2,'Sick','2026-10-24','2026-10-24','Health issue','Pending',NULL,NULL,'2026-10-23 05:51:39.129277',NULL,0,NULL,NULL),(2,1,2,'Casual','2026-10-26','2026-10-26','Family function','Rejected',1,'2026-10-26 07:20:12.586192','2026-10-23 06:09:31.708245','reject',0,NULL,NULL),(3,1,2,'Casual','2026-10-27','2026-10-27','Emergency','Approved',1,'2026-10-27 11:48:29.630021','2026-10-27 11:46:43.173942',NULL,0,NULL,NULL),(4,1,2,'Casual','2026-11-04','2026-11-04','Emergency','Approved',1,'2026-11-04 05:49:27.137982','2026-11-03 09:52:15.350579',NULL,0,NULL,NULL),(5,1,3,'EARNED','2026-11-05','2026-11-05','jghdf','Approved',1,'2026-11-04 10:05:23.823258','2026-11-04 10:05:16.830667',NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `LeaveRequests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `LiveClasses`
--

DROP TABLE IF EXISTS `LiveClasses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `LiveClasses` (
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
  `ModuleId` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`LiveClassId`),
  KEY `IX_LiveClasses_BatchId` (`BatchId`),
  KEY `IX_LiveClasses_CourseId` (`CourseId`),
  KEY `IX_LiveClasses_MentorId` (`MentorId`),
  KEY `IX_LiveClasses_ModuleId` (`ModuleId`),
  CONSTRAINT `FK_LiveClasses_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE CASCADE,
  CONSTRAINT `FK_LiveClasses_CourseModules_ModuleId` FOREIGN KEY (`ModuleId`) REFERENCES `CourseModules` (`ModuleId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_LiveClasses_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE CASCADE,
  CONSTRAINT `FK_LiveClasses_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `LiveClasses`
--

LOCK TABLES `LiveClasses` WRITE;
/*!40000 ALTER TABLE `LiveClasses` DISABLE KEYS */;
INSERT INTO `LiveClasses` VALUES (9,'react js',NULL,1,4,1,'2026-10-26 00:00:00.000000','01:05:00.000000','01:09:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-9-a77a4a09','https://meet.jit.si/kiniedxhub-liveclass-9-a77a4a09','kiniedxhub-liveclass-9-a77a4a09','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-25 19:36:10.242898','2026-10-26 14:41:02.466330',0,7),(13,'react js',NULL,1,4,1,'2026-10-26 00:00:00.000000','11:08:00.000000','11:15:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-13-c98b60d2','https://meet.jit.si/kiniedxhub-liveclass-13-c98b60d2','kiniedxhub-liveclass-13-c98b60d2','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-26 05:39:01.861125','2026-10-26 14:41:00.611493',0,6),(14,'react js',NULL,1,4,1,'2026-10-26 00:00:00.000000','20:12:00.000000','20:17:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-14-35be7cda','https://meet.jit.si/kiniedxhub-liveclass-14-35be7cda','kiniedxhub-liveclass-14-35be7cda','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-26 14:42:02.689347','2026-10-27 10:19:47.631721',0,6),(15,'Java fundamentals',NULL,2,1,1,'2026-10-27 00:00:00.000000','11:45:00.000000','11:50:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-15-1786c2b6','https://meet.jit.si/kiniedxhub-liveclass-15-1786c2b6','kiniedxhub-liveclass-15-1786c2b6','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-27 06:12:58.416266','2026-10-27 10:19:48.976167',0,1),(16,'Java Demo',NULL,2,1,1,'2026-10-27 00:00:00.000000','11:50:00.000000','11:55:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-16-a4b599cf','https://meet.jit.si/kiniedxhub-liveclass-16-a4b599cf','kiniedxhub-liveclass-16-a4b599cf','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-27 06:20:16.194929','2026-10-27 10:19:50.517925',0,1),(17,'test',NULL,1,4,1,'2026-10-27 00:00:00.000000','12:05:00.000000','12:10:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-17-1cfd9fd8','https://meet.jit.si/kiniedxhub-liveclass-17-1cfd9fd8','kiniedxhub-liveclass-17-1cfd9fd8','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-27 06:36:18.560602','2026-10-27 10:19:44.947720',0,9),(18,'Testing purpose',NULL,1,4,1,'2026-10-27 00:00:00.000000','16:00:00.000000','16:05:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-18-6a64df9f','https://meet.jit.si/kiniedxhub-liveclass-18-6a64df9f','kiniedxhub-liveclass-18-6a64df9f','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-27 10:25:43.425291','2026-10-27 10:31:48.579676',0,6),(19,'TESTING 23',NULL,1,4,1,'2026-10-27 00:00:00.000000','16:05:00.000000','16:30:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-19-620edaea','https://meet.jit.si/kiniedxhub-liveclass-19-620edaea','kiniedxhub-liveclass-19-620edaea','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-27 10:34:36.921662','2026-10-27 10:56:06.842393',0,7),(20,'JAVA 24',NULL,2,7,2,'2026-10-27 00:00:00.000000','16:37:00.000000','17:00:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-20-033ff7de','https://meet.jit.si/kiniedxhub-liveclass-20-033ff7de','kiniedxhub-liveclass-20-033ff7de','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-27 11:05:22.721500','2026-10-28 10:31:33.730494',0,2),(21,'integration',NULL,1,4,1,'2026-10-28 00:00:00.000000','13:15:00.000000','13:30:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-21-e8e393d5','https://meet.jit.si/kiniedxhub-liveclass-21-e8e393d5','kiniedxhub-liveclass-21-e8e393d5','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-10-28 07:42:20.229437','2026-10-28 10:30:30.840117',0,9),(22,'ui creation',NULL,2,1,1,'2026-10-29 00:00:00.000000','10:40:00.000000','11:00:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-22-d9d3919e','https://meet.jit.si/kiniedxhub-liveclass-22-d9d3919e','kiniedxhub-liveclass-22-d9d3919e','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Scheduled','2026-10-29 04:54:57.891008',NULL,1,3),(23,'OOPs concept',NULL,2,1,1,'2026-11-02 00:00:00.000000','11:25:00.000000','11:35:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-23-45370bc1','https://meet.jit.si/kiniedxhub-liveclass-23-45370bc1','kiniedxhub-liveclass-23-45370bc1','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-11-02 05:55:07.428104','2026-11-02 06:11:11.929783',0,1),(24,'Test',NULL,2,1,1,'2026-11-03 00:00:00.000000','09:55:00.000000','10:05:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-24-32e47e45','https://meet.jit.si/kiniedxhub-liveclass-24-32e47e45','kiniedxhub-liveclass-24-32e47e45','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Completed','2026-11-03 04:22:48.497962','2026-11-03 06:00:52.180534',0,3),(25,'backend development',NULL,2,1,1,'2026-11-03 00:00:00.000000','15:25:00.000000','15:40:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-25-98e5c968','https://meet.jit.si/kiniedxhub-liveclass-25-98e5c968','kiniedxhub-liveclass-25-98e5c968','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Scheduled','2026-11-03 09:51:53.975279',NULL,0,4),(26,'Advance React',NULL,1,2,1,'2026-11-03 00:00:00.000000','15:50:00.000000','16:16:00.000000','Jitsi','https://meet.jit.si/kiniedxhub-liveclass-26-4da9bc8d','https://meet.jit.si/kiniedxhub-liveclass-26-4da9bc8d','kiniedxhub-liveclass-26-4da9bc8d','',0,NULL,NULL,NULL,NULL,NULL,NULL,'Scheduled','2026-11-03 09:59:03.473790',NULL,1,10);
/*!40000 ALTER TABLE `LiveClasses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `MeetingEvents`
--

DROP TABLE IF EXISTS `MeetingEvents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `MeetingEvents` (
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
  CONSTRAINT `FK_MeetingEvents_LiveClasses_LiveClassId` FOREIGN KEY (`LiveClassId`) REFERENCES `LiveClasses` (`LiveClassId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `MeetingEvents`
--

LOCK TABLES `MeetingEvents` WRITE;
/*!40000 ALTER TABLE `MeetingEvents` DISABLE KEYS */;
INSERT INTO `MeetingEvents` VALUES (9,13,10,'d29b0877-9140-4bfa-9bec-b4e58a445dcc','kiniedxhub-liveclass-13-c98b60d2','14','padmasree123@gmail.com','padma sree','Joined','2026-10-26 05:47:46.096768',1),(10,13,10,'6afd4518-dbaa-46d1-be93-126c8fa8b21a','kiniedxhub-liveclass-13-c98b60d2','14','padmasree123@gmail.com','padma sree','Joined','2026-10-26 06:01:03.093789',1),(11,17,10,'15f9cb9b-603c-4b9c-9f53-5ae681dd4fee','kiniedxhub-liveclass-17-1cfd9fd8','14','padmasree123@gmail.com','padma sree','Joined','2026-10-27 10:14:06.493160',1),(12,18,10,'f2eed872-19b2-4d28-9d74-bdee3c7239fc','kiniedxhub-liveclass-18-6a64df9f','14','padmasree123@gmail.com','padma sree','Joined','2026-10-27 10:26:36.368062',1),(13,19,10,'fd1ccf3b-5f6f-470c-ad1a-d611a6fbc72a','kiniedxhub-liveclass-19-620edaea','14','padmasree123@gmail.com','padma sree','Joined','2026-10-27 10:36:21.018646',1),(14,19,10,'172f986f-13ef-4ba1-9a53-bbc552366e82','kiniedxhub-liveclass-19-620edaea','14','padmasree123@gmail.com','padma sree','Joined','2026-10-27 10:41:42.989121',1),(15,19,10,'c0494cfd-1c65-48c5-927d-271879019d0f','kiniedxhub-liveclass-19-620edaea','14','padmasree123@gmail.com','padma sree','Joined','2026-10-27 10:46:59.986307',1),(16,19,10,'d946f662-ef4e-4dd9-b2e7-16283777618f','kiniedxhub-liveclass-19-620edaea','14','padmasree123@gmail.com','padma sree','Joined','2026-10-27 10:52:37.688107',1),(17,21,10,'8e5844ed-2da4-442c-a910-882757abbe17','kiniedxhub-liveclass-21-e8e393d5','14','padmasree123@gmail.com','padma sree','Joined','2026-10-28 08:07:28.834060',1),(18,23,11,'5eea428d-a476-4bef-8d24-277f0a9613c7','kiniedxhub-liveclass-23-45370bc1','15','srinivasarepally79@gmail.com','Arepally Srinivas','Joined','2026-11-02 05:59:36.880804',1),(19,23,11,'3ea29cae-d6e2-402b-bde4-ddcee5317a16','kiniedxhub-liveclass-23-45370bc1','15','srinivasarepally79@gmail.com','Arepally Srinivas','Joined','2026-11-02 06:06:03.436859',1),(20,23,11,'25bec746-1ab8-47e4-8dbf-7a0dcd3ea357','kiniedxhub-liveclass-23-45370bc1','15','srinivasarepally79@gmail.com','Arepally Srinivas','Joined','2026-11-02 06:06:04.351829',1),(21,24,11,'1c020316-0504-4c25-9ea7-d0734bc477eb','kiniedxhub-liveclass-24-32e47e45','15','srinivasarepally79@gmail.com','Arepally Srinivas','Joined','2026-11-03 05:41:49.135793',1);
/*!40000 ALTER TABLE `MeetingEvents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `MeetingPlatforms`
--

DROP TABLE IF EXISTS `MeetingPlatforms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `MeetingPlatforms` (
  `MeetingPlatformId` int NOT NULL AUTO_INCREMENT,
  `PlatformName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MeetingPlatformId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `MeetingPlatforms`
--

LOCK TABLES `MeetingPlatforms` WRITE;
/*!40000 ALTER TABLE `MeetingPlatforms` DISABLE KEYS */;
/*!40000 ALTER TABLE `MeetingPlatforms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Mentors`
--

DROP TABLE IF EXISTS `Mentors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Mentors` (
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
  PRIMARY KEY (`MentorId`),
  KEY `IX_Mentors_EmployeeId` (`EmployeeId`),
  KEY `IX_Mentors_OrganizationId_Email` (`OrganizationId`,`Email`),
  CONSTRAINT `FK_Mentors_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Mentors_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Mentors`
--

LOCK TABLES `Mentors` WRITE;
/*!40000 ALTER TABLE `Mentors` DISABLE KEYS */;
INSERT INTO `Mentors` VALUES (1,1,2,'Srinivas','Poorna','srinivassree.appsec@gmail.com','8388377636','$2a$11$ZH5jrqFZmwoyEtbE4dKm5ecIMegLIM8f5s7JeFuwizxuBwnmygqO2',1,'2026-10-22 09:35:32.751329',0,NULL,NULL),(2,1,3,'Mahesh','s','purnasai99.ps@gmail.com','9488577577','$2a$11$7Ex53qB0OxfJrEWUYOyUO.IRD2L/I5a4NNfR7Y7jZA/oNjLx/4W96',1,'2026-10-22 09:38:05.073232',0,NULL,NULL),(3,1,4,'Suresh','Gandikota','suresh123@gmail.com','9441037604','$2a$11$/s4zZiU5gqS.YnU9zc1qYuryGeDk./TZJZmpSXxOMC5/uO6RVCaju',1,'2026-10-22 09:58:42.202858',0,NULL,NULL),(4,1,5,'Venkata','goutham','venkatagoutham222@gmail.com','7683452342','$2a$11$zWmCT285dIqkcoLlMbg2gOlDoRZ9aien12Sq/z4xz0QcZs7hXq4ra',1,'2026-10-27 06:05:29.058919',0,NULL,NULL),(5,1,6,'vishnu','vardan','vishnu@gmail.com','6775351231','$2a$11$LjFqxgTYp6/wFkuDcjOdReurcvnxAYlmDk.rYaDLbdzFWMVMRF4FO',1,'2026-11-04 07:34:45.158748',0,NULL,NULL);
/*!40000 ALTER TABLE `Mentors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Notifications`
--

DROP TABLE IF EXISTS `Notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Notifications` (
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
  PRIMARY KEY (`NotificationId`),
  KEY `IX_Notifications_CreatedByMentorId` (`CreatedByMentorId`),
  KEY `IX_Notifications_EmployeeId` (`EmployeeId`),
  KEY `IX_Notifications_MentorId` (`MentorId`),
  KEY `IX_Notifications_OrganizationId_CreatedAt` (`OrganizationId`,`CreatedAt`),
  KEY `IX_Notifications_OrganizationId_IsRead` (`OrganizationId`,`IsRead`),
  KEY `IX_Notifications_StudentId` (`StudentId`),
  CONSTRAINT `FK_Notifications_Employees_EmployeeId` FOREIGN KEY (`EmployeeId`) REFERENCES `Employees` (`EmployeeId`),
  CONSTRAINT `FK_Notifications_Mentors_CreatedByMentorId` FOREIGN KEY (`CreatedByMentorId`) REFERENCES `Mentors` (`MentorId`),
  CONSTRAINT `FK_Notifications_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`),
  CONSTRAINT `FK_Notifications_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE,
  CONSTRAINT `FK_Notifications_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=354 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Notifications`
--

LOCK TABLES `Notifications` WRITE;
/*!40000 ALTER TABLE `Notifications` DISABLE KEYS */;
INSERT INTO `Notifications` VALUES (1,NULL,NULL,1,'New Course Created','Course \'React.JS\' has been created.',23,1,3,0,'2026-10-22 09:34:04.486318',NULL,NULL,NULL),(2,NULL,NULL,1,'New HR User Created','POORNA SAI has been added as an HR user.',18,1,10,0,'2026-10-22 09:34:24.204595',NULL,NULL,NULL),(3,NULL,NULL,1,'New Course Created','Course \'Java Full Stack\' has been created.',23,2,3,0,'2026-10-22 09:34:46.165615',NULL,NULL,NULL),(4,NULL,NULL,1,'New Course Created','Course \'RPA\' has been created.',23,3,3,0,'2026-10-22 09:35:32.595996',NULL,NULL,NULL),(5,NULL,NULL,1,'New Mentor Created','Srinivas Poorna has been added as a mentor.',12,2,6,0,'2026-10-22 09:35:37.668789',NULL,NULL,NULL),(6,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 2 have been updated.',38,2,9,0,'2026-10-22 09:37:06.360009',NULL,NULL,NULL),(7,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 1 have been updated.',38,1,9,0,'2026-10-22 09:37:22.555284',NULL,NULL,NULL),(8,NULL,NULL,1,'New Mentor Created','Mahesh s has been added as a mentor.',12,3,6,0,'2026-10-22 09:38:08.490522',NULL,NULL,NULL),(9,NULL,NULL,1,'New Batch Created','Batch \'Java Full Stack 1\' has been created.',25,1,4,0,'2026-10-22 09:39:43.054123',NULL,NULL,NULL),(10,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 2 have been updated.',38,2,9,0,'2026-10-22 09:43:52.128981',NULL,NULL,NULL),(11,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 3 have been updated.',38,3,9,0,'2026-10-22 09:44:15.690547',NULL,NULL,NULL),(12,1,NULL,NULL,'Live Class Scheduled','JAVA FUNDA is scheduled for 22 Oct 2026 at 03:30 PM.',1,1,1,0,'2026-10-22 09:57:11.732614',NULL,1,NULL),(13,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled JAVA FUNDA for 22 Oct 2026 at 03:30 PM.',1,1,1,1,'2026-10-22 09:57:11.732705','2026-10-23 06:14:20.221887',1,NULL),(14,NULL,NULL,1,'Student Enrollment Approved','NANI Poorna has been approved for enrollment.',9,1,5,0,'2026-10-22 09:58:32.858648',NULL,NULL,NULL),(15,NULL,NULL,1,'New Mentor Created','Suresh Gandikota has been added as a mentor.',12,4,6,0,'2026-10-22 09:58:45.898831',NULL,NULL,NULL),(16,1,NULL,NULL,'Class Started','JAVA FUNDA has started. Join now.',5,1,1,0,'2026-10-22 09:58:52.384488',NULL,1,NULL),(17,NULL,1,NULL,'Class Started','You started JAVA FUNDA.',5,1,1,1,'2026-10-22 09:58:52.384491','2026-10-23 06:14:20.212733',1,NULL),(18,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 4 have been updated.',38,4,9,0,'2026-10-22 09:58:59.313560',NULL,NULL,NULL),(19,NULL,NULL,1,'New Batch Created','Batch \'React.JS 1\' has been created.',25,2,4,0,'2026-10-22 10:04:51.117819',NULL,NULL,NULL),(20,NULL,NULL,1,'New Batch Created','Batch \'RPA 1\' has been created.',25,3,4,0,'2026-10-22 10:08:10.054349',NULL,NULL,NULL),(21,NULL,NULL,1,'New Batch Created','Batch \'React.JS 2\' has been created.',25,4,4,0,'2026-10-22 10:12:22.469101',NULL,NULL,NULL),(22,1,NULL,NULL,'Class Started','JAVA FUNDA has started. Join now.',5,1,1,0,'2026-10-22 10:17:14.253094',NULL,1,NULL),(23,NULL,1,NULL,'Class Started','You started JAVA FUNDA.',5,1,1,1,'2026-10-22 10:17:14.253097','2026-10-23 06:11:55.950035',1,NULL),(24,1,NULL,NULL,'Class Ended','JAVA FUNDA has ended.',6,1,1,0,'2026-10-22 10:44:22.196915',NULL,1,NULL),(26,NULL,NULL,1,'New Course Created','Course \'RPA\' has been created.',23,4,3,0,'2026-10-22 10:51:43.272619',NULL,NULL,NULL),(27,NULL,NULL,1,'Student Enrollment Approved','Madhu Kadiviti has been approved for enrollment.',9,2,5,0,'2026-10-22 10:55:28.162423',NULL,NULL,NULL),(28,NULL,NULL,1,'Student Enrollment Approved','Banu Sambuturu has been approved for enrollment.',9,3,5,0,'2026-10-22 10:55:41.394285',NULL,NULL,NULL),(29,NULL,NULL,1,'Student Enrollment Approved','Sindhu Patti has been approved for enrollment.',9,4,5,0,'2026-10-22 10:55:53.956151',NULL,NULL,NULL),(30,NULL,NULL,1,'Student Enrollment Approved','Harinath Patti has been approved for enrollment.',9,5,5,0,'2026-10-22 10:56:08.424118',NULL,NULL,NULL),(31,NULL,NULL,1,'Student Enrollment Approved','Aruna Narsing has been approved for enrollment.',9,6,5,0,'2026-10-22 10:56:19.587754',NULL,NULL,NULL),(32,NULL,NULL,1,'Student Enrollment Approved','Raji Patti has been approved for enrollment.',9,7,5,0,'2026-10-22 10:56:30.505717',NULL,NULL,NULL),(33,NULL,NULL,1,'New Leave Request','Srinivas Poorna has submitted a Sick leave request from 24-10-2026 to 24-10-2026.',19,1,11,0,'2026-10-23 05:51:39.288656',NULL,NULL,NULL),(34,NULL,NULL,1,'New Leave Request','Srinivas Poorna has submitted a Casual leave request from 26-10-2026 to 26-10-2026.',19,2,11,0,'2026-10-23 06:09:31.735158',NULL,NULL,NULL),(35,1,NULL,NULL,'Live Class Scheduled','Student meeting: Aruna Nursing is scheduled for 23 Oct 2026 at 03:21 PM.',1,2,1,0,'2026-10-23 09:45:43.753834',NULL,1,NULL),(36,3,NULL,NULL,'Live Class Scheduled','Student meeting: Aruna Nursing is scheduled for 23 Oct 2026 at 03:21 PM.',1,2,1,0,'2026-10-23 09:45:43.753836',NULL,1,NULL),(37,6,NULL,NULL,'Live Class Scheduled','Student meeting: Aruna Nursing is scheduled for 23 Oct 2026 at 03:21 PM.',1,2,1,0,'2026-10-23 09:45:43.753837',NULL,1,NULL),(38,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled Student meeting: Aruna Nursing for 23 Oct 2026 at 03:21 PM.',1,2,1,0,'2026-10-23 09:45:43.753842',NULL,1,NULL),(39,1,NULL,NULL,'Class Started','Student meeting: Aruna Nursing has started. Join now.',5,2,1,0,'2026-10-23 09:49:46.382068',NULL,1,NULL),(40,3,NULL,NULL,'Class Started','Student meeting: Aruna Nursing has started. Join now.',5,2,1,0,'2026-10-23 09:49:46.382070',NULL,1,NULL),(41,6,NULL,NULL,'Class Started','Student meeting: Aruna Nursing has started. Join now.',5,2,1,0,'2026-10-23 09:49:46.382070',NULL,1,NULL),(42,NULL,1,NULL,'Class Started','You started Student meeting: Aruna Nursing.',5,2,1,0,'2026-10-23 09:49:46.382168',NULL,1,NULL),(43,1,NULL,NULL,'Class Ended','Student meeting: Aruna Nursing has ended.',6,2,1,0,'2026-10-23 09:58:55.117272',NULL,1,NULL),(44,3,NULL,NULL,'Class Ended','Student meeting: Aruna Nursing has ended.',6,2,1,0,'2026-10-23 09:58:55.117275',NULL,1,NULL),(45,6,NULL,NULL,'Class Ended','Student meeting: Aruna Nursing has ended.',6,2,1,0,'2026-10-23 09:58:55.117275',NULL,1,NULL),(46,NULL,1,NULL,'Class Ended','You ended Student meeting: Aruna Nursing.',6,2,1,0,'2026-10-23 09:58:55.117277',NULL,1,NULL),(47,NULL,NULL,1,'Student Enrollment Approved','uday sai has been approved for enrollment.',9,8,5,0,'2026-10-23 11:16:03.439104',NULL,NULL,NULL),(48,NULL,NULL,1,'New Batch Created','Batch \'RPA Test (Claude)\' has been created.',25,5,4,0,'2026-10-23 11:21:15.832145',NULL,NULL,NULL),(49,NULL,NULL,1,'New Batch Created','Batch \'JFS Test (Claude)\' has been created.',25,6,4,0,'2026-10-23 12:22:24.082308',NULL,NULL,NULL),(50,NULL,NULL,1,'New Batch Created','Batch \'Java Full Stack 2\' has been created.',25,7,4,0,'2026-10-23 12:25:04.531861',NULL,NULL,NULL),(51,1,NULL,NULL,'Live Class Scheduled','java is scheduled for 23 Oct 2026 at 06:00 PM.',1,3,1,0,'2026-10-23 12:30:18.247082',NULL,1,NULL),(52,3,NULL,NULL,'Live Class Scheduled','java is scheduled for 23 Oct 2026 at 06:00 PM.',1,3,1,0,'2026-10-23 12:30:18.247085',NULL,1,NULL),(53,6,NULL,NULL,'Live Class Scheduled','java is scheduled for 23 Oct 2026 at 06:00 PM.',1,3,1,0,'2026-10-23 12:30:18.247085',NULL,1,NULL),(54,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled java for 23 Oct 2026 at 06:00 PM.',1,3,1,0,'2026-10-23 12:30:18.247176',NULL,1,NULL),(55,NULL,NULL,1,'Course Updated','Course \'React.JS\' has been updated.',24,1,3,0,'2026-10-23 12:36:28.106908',NULL,NULL,NULL),(56,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 1 have been updated.',38,1,9,0,'2026-10-24 11:24:44.712268',NULL,NULL,NULL),(57,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 1 have been updated.',38,1,9,0,'2026-10-24 11:25:56.129982',NULL,NULL,NULL),(58,8,NULL,NULL,'Live Class Scheduled','test class is scheduled for 25 Oct 2026 at 09:43 AM.',1,4,1,0,'2026-10-25 04:14:30.106130',NULL,1,NULL),(59,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled test class for 25 Oct 2026 at 09:43 AM.',1,4,1,0,'2026-10-25 04:14:30.106561',NULL,1,NULL),(60,8,NULL,NULL,'Class Started','test class has started. Join now.',5,4,1,0,'2026-10-25 04:19:24.877437',NULL,1,NULL),(61,NULL,1,NULL,'Class Started','You started test class.',5,4,1,0,'2026-10-25 04:19:24.877439',NULL,1,NULL),(62,8,NULL,NULL,'Class Ended','test class has ended.',6,4,1,0,'2026-10-25 04:32:15.116885',NULL,1,NULL),(63,NULL,1,NULL,'Class Ended','You ended test class.',6,4,1,0,'2026-10-25 04:32:15.116888',NULL,1,NULL),(64,8,NULL,NULL,'Live Class Scheduled','react js is scheduled for 25 Oct 2026 at 01:58 PM.',1,5,1,0,'2026-10-25 08:28:06.776108',NULL,1,NULL),(65,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled react js for 25 Oct 2026 at 01:58 PM.',1,5,1,0,'2026-10-25 08:28:06.776119',NULL,1,NULL),(66,8,NULL,NULL,'Class Started','react js has started. Join now.',5,5,1,0,'2026-10-25 08:31:22.251363',NULL,1,NULL),(67,NULL,1,NULL,'Class Started','You started react js.',5,5,1,0,'2026-10-25 08:31:22.251366',NULL,1,NULL),(68,8,NULL,NULL,'Class Ended','react js has ended.',6,5,1,0,'2026-10-25 08:31:31.152035',NULL,1,NULL),(69,NULL,1,NULL,'Class Ended','You ended react js.',6,5,1,0,'2026-10-25 08:31:31.152037',NULL,1,NULL),(70,NULL,NULL,1,'Student Assigned to Batch','sai sree has been assigned to batch \'React.JS 2\'.',11,9,5,0,'2026-10-25 12:02:48.825480',NULL,NULL,NULL),(71,NULL,NULL,1,'Student Enrollment Approved','sai sree has been approved for enrollment.',9,9,5,0,'2026-10-25 12:03:00.444150',NULL,NULL,NULL),(72,1,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 06:50 PM.',1,6,1,0,'2026-10-25 13:21:19.958540',NULL,1,NULL),(73,3,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 06:50 PM.',1,6,1,0,'2026-10-25 13:21:19.958545',NULL,1,NULL),(74,6,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 06:50 PM.',1,6,1,0,'2026-10-25 13:21:19.958546',NULL,1,NULL),(75,9,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 06:50 PM.',1,6,1,0,'2026-10-25 13:21:19.958546',NULL,1,NULL),(76,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled java for 25 Oct 2026 at 06:50 PM.',1,6,1,0,'2026-10-25 13:21:19.958555',NULL,1,NULL),(77,1,NULL,NULL,'Class Started','java has started. Join now.',5,6,1,0,'2026-10-25 13:21:47.135406',NULL,1,NULL),(78,3,NULL,NULL,'Class Started','java has started. Join now.',5,6,1,0,'2026-10-25 13:21:47.135408',NULL,1,NULL),(79,6,NULL,NULL,'Class Started','java has started. Join now.',5,6,1,0,'2026-10-25 13:21:47.135408',NULL,1,NULL),(80,9,NULL,NULL,'Class Started','java has started. Join now.',5,6,1,0,'2026-10-25 13:21:47.135409',NULL,1,NULL),(81,NULL,1,NULL,'Class Started','You started java.',5,6,1,0,'2026-10-25 13:21:47.135410',NULL,1,NULL),(82,1,NULL,NULL,'Class Ended','java has ended.',6,6,1,0,'2026-10-25 13:27:31.254842',NULL,1,NULL),(83,3,NULL,NULL,'Class Ended','java has ended.',6,6,1,0,'2026-10-25 13:27:31.254844',NULL,1,NULL),(84,6,NULL,NULL,'Class Ended','java has ended.',6,6,1,0,'2026-10-25 13:27:31.254844',NULL,1,NULL),(85,9,NULL,NULL,'Class Ended','java has ended.',6,6,1,0,'2026-10-25 13:27:31.254844',NULL,1,NULL),(86,NULL,1,NULL,'Class Ended','You ended java.',6,6,1,0,'2026-10-25 13:27:31.254846',NULL,1,NULL),(87,1,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 07:00 PM.',1,7,1,0,'2026-10-25 13:29:06.833359',NULL,1,NULL),(88,3,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 07:00 PM.',1,7,1,0,'2026-10-25 13:29:06.833361',NULL,1,NULL),(89,6,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 07:00 PM.',1,7,1,0,'2026-10-25 13:29:06.833362',NULL,1,NULL),(90,9,NULL,NULL,'Live Class Scheduled','java is scheduled for 25 Oct 2026 at 07:00 PM.',1,7,1,0,'2026-10-25 13:29:06.833362',NULL,1,NULL),(91,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled java for 25 Oct 2026 at 07:00 PM.',1,7,1,0,'2026-10-25 13:29:06.833368',NULL,1,NULL),(92,1,NULL,NULL,'Class Started','java has started. Join now.',5,3,1,0,'2026-10-25 13:29:20.994917',NULL,1,NULL),(93,3,NULL,NULL,'Class Started','java has started. Join now.',5,3,1,0,'2026-10-25 13:29:20.994919',NULL,1,NULL),(94,6,NULL,NULL,'Class Started','java has started. Join now.',5,3,1,0,'2026-10-25 13:29:20.994919',NULL,1,NULL),(95,9,NULL,NULL,'Class Started','java has started. Join now.',5,3,1,0,'2026-10-25 13:29:20.994920',NULL,1,NULL),(96,NULL,1,NULL,'Class Started','You started java.',5,3,1,0,'2026-10-25 13:29:20.994921',NULL,1,NULL),(97,1,NULL,NULL,'Class Started','java has started. Join now.',5,7,1,0,'2026-10-25 13:29:38.721039',NULL,1,NULL),(98,3,NULL,NULL,'Class Started','java has started. Join now.',5,7,1,0,'2026-10-25 13:29:38.721041',NULL,1,NULL),(99,6,NULL,NULL,'Class Started','java has started. Join now.',5,7,1,0,'2026-10-25 13:29:38.721041',NULL,1,NULL),(100,9,NULL,NULL,'Class Started','java has started. Join now.',5,7,1,0,'2026-10-25 13:29:38.721041',NULL,1,NULL),(101,NULL,1,NULL,'Class Started','You started java.',5,7,1,0,'2026-10-25 13:29:38.721043',NULL,1,NULL),(102,1,NULL,NULL,'Class Ended','java has ended.',6,7,1,0,'2026-10-25 13:37:58.365091',NULL,1,NULL),(103,3,NULL,NULL,'Class Ended','java has ended.',6,7,1,0,'2026-10-25 13:37:58.365093',NULL,1,NULL),(104,6,NULL,NULL,'Class Ended','java has ended.',6,7,1,0,'2026-10-25 13:37:58.365093',NULL,1,NULL),(105,9,NULL,NULL,'Class Ended','java has ended.',6,7,1,0,'2026-10-25 13:37:58.365094',NULL,1,NULL),(106,NULL,1,NULL,'Class Ended','You ended java.',6,7,1,0,'2026-10-25 13:37:58.365095',NULL,1,NULL),(107,1,NULL,NULL,'Class Ended','java has ended.',6,3,1,0,'2026-10-25 13:38:00.714488',NULL,1,NULL),(108,3,NULL,NULL,'Class Ended','java has ended.',6,3,1,0,'2026-10-25 13:38:00.714490',NULL,1,NULL),(109,6,NULL,NULL,'Class Ended','java has ended.',6,3,1,0,'2026-10-25 13:38:00.714490',NULL,1,NULL),(110,9,NULL,NULL,'Class Ended','java has ended.',6,3,1,0,'2026-10-25 13:38:00.714491',NULL,1,NULL),(111,NULL,1,NULL,'Class Ended','You ended java.',6,3,1,0,'2026-10-25 13:38:00.714492',NULL,1,NULL),(112,8,NULL,NULL,'Live Class Scheduled','react js is scheduled for 25 Oct 2026 at 07:10 PM.',1,8,1,0,'2026-10-25 13:39:32.153723',NULL,1,NULL),(113,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled react js for 25 Oct 2026 at 07:10 PM.',1,8,1,0,'2026-10-25 13:39:32.153731',NULL,1,NULL),(114,8,NULL,NULL,'Class Started','react js has started. Join now.',5,8,1,0,'2026-10-25 13:41:55.118595',NULL,1,NULL),(115,NULL,1,NULL,'Class Started','You started react js.',5,8,1,0,'2026-10-25 13:41:55.118598',NULL,1,NULL),(116,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 1 have been updated.',38,1,9,0,'2026-10-25 17:38:15.148841',NULL,NULL,NULL),(117,8,NULL,NULL,'Live Class Scheduled','react js is scheduled for 26 Oct 2026 at 01:05 AM.',1,9,1,0,'2026-10-25 19:36:11.542829',NULL,1,NULL),(118,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled react js for 26 Oct 2026 at 01:05 AM.',1,9,1,0,'2026-10-25 19:36:11.543034',NULL,1,NULL),(119,8,NULL,NULL,'Class Started','react js has started. Join now.',5,9,1,0,'2026-10-25 19:37:08.410151',NULL,1,NULL),(120,NULL,1,NULL,'Class Started','You started react js.',5,9,1,0,'2026-10-25 19:37:08.410162',NULL,1,NULL),(121,8,NULL,NULL,'Live Class Scheduled','react js is scheduled for 26 Oct 2026 at 11:08 AM.',1,13,1,0,'2026-10-26 05:39:02.290136',NULL,1,NULL),(122,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled react js for 26 Oct 2026 at 11:08 AM.',1,13,1,0,'2026-10-26 05:39:02.290230',NULL,1,NULL),(123,8,NULL,NULL,'Class Started','react js has started. Join now.',5,13,1,0,'2026-10-26 05:40:31.952294',NULL,1,NULL),(124,NULL,1,NULL,'Class Started','You started react js.',5,13,1,0,'2026-10-26 05:40:31.952296',NULL,1,NULL),(125,NULL,NULL,1,'Student Assigned to Batch','padma sree has been assigned to batch \'Java Full Stack 2\'.',11,10,5,0,'2026-10-26 05:43:35.230730',NULL,NULL,NULL),(126,NULL,NULL,1,'Student Enrollment Approved','padma sree has been approved for enrollment.',9,10,5,0,'2026-10-26 05:44:08.513058',NULL,NULL,NULL),(127,NULL,NULL,1,'Leave Request Rejected','Srinivas Poorna\'s leave request has been rejected.',21,2,11,0,'2026-10-26 07:20:12.620602',NULL,NULL,NULL),(128,NULL,NULL,NULL,'Leave Request Rejected','Your leave request has been rejected. Reason: reject',21,2,11,0,'2026-10-26 07:20:12.635313',NULL,NULL,2),(129,8,NULL,NULL,'Class Ended','react js has ended.',6,13,1,0,'2026-10-26 14:41:00.633377',NULL,1,NULL),(130,10,NULL,NULL,'Class Ended','react js has ended.',6,13,1,0,'2026-10-26 14:41:00.633394',NULL,1,NULL),(131,NULL,1,NULL,'Class Ended','You ended react js.',6,13,1,0,'2026-10-26 14:41:00.633411',NULL,1,NULL),(132,8,NULL,NULL,'Class Ended','react js has ended.',6,9,1,0,'2026-10-26 14:41:02.485707',NULL,1,NULL),(133,10,NULL,NULL,'Class Ended','react js has ended.',6,9,1,0,'2026-10-26 14:41:02.485708',NULL,1,NULL),(134,NULL,1,NULL,'Class Ended','You ended react js.',6,9,1,0,'2026-10-26 14:41:02.485728',NULL,1,NULL),(135,8,NULL,NULL,'Live Class Scheduled','react js is scheduled for 26 Oct 2026 at 08:12 PM.',1,14,1,0,'2026-10-26 14:42:02.874098',NULL,1,NULL),(136,10,NULL,NULL,'Live Class Scheduled','react js is scheduled for 26 Oct 2026 at 08:12 PM.',1,14,1,0,'2026-10-26 14:42:02.874101',NULL,1,NULL),(137,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled react js for 26 Oct 2026 at 08:12 PM.',1,14,1,0,'2026-10-26 14:42:02.874106',NULL,1,NULL),(138,8,NULL,NULL,'Class Started','react js has started. Join now.',5,14,1,0,'2026-10-26 14:42:17.688501',NULL,1,NULL),(139,10,NULL,NULL,'Class Started','react js has started. Join now.',5,14,1,0,'2026-10-26 14:42:17.688503',NULL,1,NULL),(140,NULL,1,NULL,'Class Started','You started react js.',5,14,1,0,'2026-10-26 14:42:17.688508',NULL,1,NULL),(141,NULL,NULL,1,'Student Assigned to Batch','Arepally Srinivas has been assigned to batch \'React.JS 2\'.',11,11,5,0,'2026-10-27 04:21:41.396276',NULL,NULL,NULL),(142,NULL,NULL,1,'Student Assigned to Batch','Arepally Srinivas has been assigned to batch \'RPA 1\'.',11,11,5,0,'2026-10-27 04:21:41.535498',NULL,NULL,NULL),(143,NULL,NULL,1,'Student Enrollment Approved','Arepally Srinivas has been approved for enrollment.',9,11,5,0,'2026-10-27 04:24:46.097519',NULL,NULL,NULL),(144,10,NULL,NULL,'New Chat Message','Srinivas Poorna: hii',41,3,17,0,'2026-10-27 04:47:34.993343',NULL,1,NULL),(145,NULL,NULL,1,'New Mentor Created','Venkata goutham has been added as a mentor.',12,5,6,0,'2026-10-27 06:05:32.717322',NULL,NULL,NULL),(146,1,NULL,NULL,'Live Class Scheduled','Java fundamentals is scheduled for 27 Oct 2026 at 11:45 AM.',1,15,1,0,'2026-10-27 06:12:58.471541',NULL,1,NULL),(147,3,NULL,NULL,'Live Class Scheduled','Java fundamentals is scheduled for 27 Oct 2026 at 11:45 AM.',1,15,1,0,'2026-10-27 06:12:58.471543',NULL,1,NULL),(148,6,NULL,NULL,'Live Class Scheduled','Java fundamentals is scheduled for 27 Oct 2026 at 11:45 AM.',1,15,1,0,'2026-10-27 06:12:58.471544',NULL,1,NULL),(149,9,NULL,NULL,'Live Class Scheduled','Java fundamentals is scheduled for 27 Oct 2026 at 11:45 AM.',1,15,1,0,'2026-10-27 06:12:58.471544',NULL,1,NULL),(150,11,NULL,NULL,'Live Class Scheduled','Java fundamentals is scheduled for 27 Oct 2026 at 11:45 AM.',1,15,1,0,'2026-10-27 06:12:58.471544',NULL,1,NULL),(151,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled Java fundamentals for 27 Oct 2026 at 11:45 AM.',1,15,1,0,'2026-10-27 06:12:58.471550',NULL,1,NULL),(152,1,NULL,NULL,'Live Class Scheduled','Java Demo is scheduled for 27 Oct 2026 at 11:50 AM.',1,16,1,0,'2026-10-27 06:20:16.260419',NULL,1,NULL),(153,3,NULL,NULL,'Live Class Scheduled','Java Demo is scheduled for 27 Oct 2026 at 11:50 AM.',1,16,1,0,'2026-10-27 06:20:16.260421',NULL,1,NULL),(154,6,NULL,NULL,'Live Class Scheduled','Java Demo is scheduled for 27 Oct 2026 at 11:50 AM.',1,16,1,0,'2026-10-27 06:20:16.260421',NULL,1,NULL),(155,9,NULL,NULL,'Live Class Scheduled','Java Demo is scheduled for 27 Oct 2026 at 11:50 AM.',1,16,1,0,'2026-10-27 06:20:16.260421',NULL,1,NULL),(156,11,NULL,NULL,'Live Class Scheduled','Java Demo is scheduled for 27 Oct 2026 at 11:50 AM.',1,16,1,0,'2026-10-27 06:20:16.260421',NULL,1,NULL),(157,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled Java Demo for 27 Oct 2026 at 11:50 AM.',1,16,1,0,'2026-10-27 06:20:16.260426',NULL,1,NULL),(158,1,NULL,NULL,'Class Started','Java Demo has started. Join now.',5,16,1,0,'2026-10-27 06:22:28.669044',NULL,1,NULL),(159,3,NULL,NULL,'Class Started','Java Demo has started. Join now.',5,16,1,0,'2026-10-27 06:22:28.669046',NULL,1,NULL),(160,6,NULL,NULL,'Class Started','Java Demo has started. Join now.',5,16,1,0,'2026-10-27 06:22:28.669051',NULL,1,NULL),(161,9,NULL,NULL,'Class Started','Java Demo has started. Join now.',5,16,1,0,'2026-10-27 06:22:28.669099',NULL,1,NULL),(162,11,NULL,NULL,'Class Started','Java Demo has started. Join now.',5,16,1,0,'2026-10-27 06:22:28.669100',NULL,1,NULL),(163,NULL,1,NULL,'Class Started','You started Java Demo.',5,16,1,0,'2026-10-27 06:22:28.669103',NULL,1,NULL),(164,1,NULL,NULL,'Class Started','Java fundamentals has started. Join now.',5,15,1,0,'2026-10-27 06:23:45.783205',NULL,1,NULL),(165,3,NULL,NULL,'Class Started','Java fundamentals has started. Join now.',5,15,1,0,'2026-10-27 06:23:45.783206',NULL,1,NULL),(166,6,NULL,NULL,'Class Started','Java fundamentals has started. Join now.',5,15,1,0,'2026-10-27 06:23:45.783206',NULL,1,NULL),(167,9,NULL,NULL,'Class Started','Java fundamentals has started. Join now.',5,15,1,0,'2026-10-27 06:23:45.783206',NULL,1,NULL),(168,11,NULL,NULL,'Class Started','Java fundamentals has started. Join now.',5,15,1,0,'2026-10-27 06:23:45.783207',NULL,1,NULL),(169,NULL,1,NULL,'Class Started','You started Java fundamentals.',5,15,1,0,'2026-10-27 06:23:45.783209',NULL,1,NULL),(170,NULL,NULL,1,'New Course Created','Course \'Python\' has been created.',23,5,3,0,'2026-10-27 06:30:00.066660',NULL,NULL,NULL),(171,8,NULL,NULL,'Live Class Scheduled','test is scheduled for 27 Oct 2026 at 12:05 PM.',1,17,1,0,'2026-10-27 06:36:18.600030',NULL,1,NULL),(172,10,NULL,NULL,'Live Class Scheduled','test is scheduled for 27 Oct 2026 at 12:05 PM.',1,17,1,0,'2026-10-27 06:36:18.600031',NULL,1,NULL),(173,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled test for 27 Oct 2026 at 12:05 PM.',1,17,1,0,'2026-10-27 06:36:18.600035',NULL,1,NULL),(174,8,NULL,NULL,'Class Started','test has started. Join now.',5,17,1,0,'2026-10-27 06:36:26.891874',NULL,1,NULL),(175,10,NULL,NULL,'Class Started','test has started. Join now.',5,17,1,0,'2026-10-27 06:36:26.891875',NULL,1,NULL),(176,NULL,1,NULL,'Class Started','You started test.',5,17,1,0,'2026-10-27 06:36:26.891878',NULL,1,NULL),(177,NULL,NULL,1,'New Course Created','Course \'Python\' has been created.',23,6,3,0,'2026-10-27 06:42:05.629892',NULL,NULL,NULL),(178,NULL,NULL,1,'New Course Created','Course \'Python\' has been created.',23,7,3,0,'2026-10-27 06:44:56.631750',NULL,NULL,NULL),(179,NULL,NULL,1,'New Batch Created','Batch \'Python 1\' has been created.',25,8,4,0,'2026-10-27 07:01:11.843169',NULL,NULL,NULL),(180,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 5 have been updated.',38,5,9,1,'2026-10-27 07:10:03.286122','2026-10-27 08:59:26.242820',NULL,NULL),(181,NULL,NULL,1,'Student Enrollment Approved','Shiva Kumar has been approved for enrollment.',9,12,5,0,'2026-10-27 09:10:20.086426',NULL,NULL,NULL),(182,NULL,NULL,1,'Student Assigned to Batch','Madhu Kadiviti has been assigned to batch \'React.JS 1\'.',11,2,5,0,'2026-10-27 09:43:40.667452',NULL,NULL,NULL),(183,NULL,NULL,1,'Student Assigned to Batch','Harinath Patti has been assigned to batch \'React.JS 1\'.',11,5,5,1,'2026-10-27 09:43:40.738875','2026-10-27 09:51:25.177417',NULL,NULL),(184,NULL,NULL,1,'Student Enrollment Rejected','mmmm aaaaaaa\'s enrollment has been rejected.',10,13,5,0,'2026-10-27 09:59:54.967057',NULL,NULL,NULL),(185,8,NULL,NULL,'Class Started','test has started. Join now.',5,17,1,0,'2026-10-27 10:15:41.325595',NULL,1,NULL),(186,10,NULL,NULL,'Class Started','test has started. Join now.',5,17,1,0,'2026-10-27 10:15:41.325597',NULL,1,NULL),(187,NULL,1,NULL,'Class Started','You started test.',5,17,1,0,'2026-10-27 10:15:41.325628',NULL,1,NULL),(188,8,NULL,NULL,'Class Ended','test has ended.',6,17,1,0,'2026-10-27 10:19:44.966384',NULL,1,NULL),(189,10,NULL,NULL,'Class Ended','test has ended.',6,17,1,0,'2026-10-27 10:19:44.966390',NULL,1,NULL),(190,NULL,1,NULL,'Class Ended','You ended test.',6,17,1,0,'2026-10-27 10:19:44.966392',NULL,1,NULL),(191,8,NULL,NULL,'Class Ended','react js has ended.',6,14,1,0,'2026-10-27 10:19:47.646771',NULL,1,NULL),(192,10,NULL,NULL,'Class Ended','react js has ended.',6,14,1,0,'2026-10-27 10:19:47.646772',NULL,1,NULL),(193,NULL,1,NULL,'Class Ended','You ended react js.',6,14,1,0,'2026-10-27 10:19:47.646774',NULL,1,NULL),(194,1,NULL,NULL,'Class Ended','Java fundamentals has ended.',6,15,1,0,'2026-10-27 10:19:48.986722',NULL,1,NULL),(195,3,NULL,NULL,'Class Ended','Java fundamentals has ended.',6,15,1,0,'2026-10-27 10:19:48.986724',NULL,1,NULL),(196,6,NULL,NULL,'Class Ended','Java fundamentals has ended.',6,15,1,0,'2026-10-27 10:19:48.986724',NULL,1,NULL),(197,9,NULL,NULL,'Class Ended','Java fundamentals has ended.',6,15,1,0,'2026-10-27 10:19:48.986724',NULL,1,NULL),(198,11,NULL,NULL,'Class Ended','Java fundamentals has ended.',6,15,1,1,'2026-10-27 10:19:48.986724','2026-11-03 06:57:19.572190',1,NULL),(199,NULL,1,NULL,'Class Ended','You ended Java fundamentals.',6,15,1,0,'2026-10-27 10:19:48.986727',NULL,1,NULL),(200,1,NULL,NULL,'Class Ended','Java Demo has ended.',6,16,1,0,'2026-10-27 10:19:50.528710',NULL,1,NULL),(201,3,NULL,NULL,'Class Ended','Java Demo has ended.',6,16,1,0,'2026-10-27 10:19:50.528712',NULL,1,NULL),(202,6,NULL,NULL,'Class Ended','Java Demo has ended.',6,16,1,0,'2026-10-27 10:19:50.528712',NULL,1,NULL),(203,9,NULL,NULL,'Class Ended','Java Demo has ended.',6,16,1,0,'2026-10-27 10:19:50.528712',NULL,1,NULL),(204,11,NULL,NULL,'Class Ended','Java Demo has ended.',6,16,1,1,'2026-10-27 10:19:50.528712','2026-11-03 06:57:17.875561',1,NULL),(205,NULL,1,NULL,'Class Ended','You ended Java Demo.',6,16,1,0,'2026-10-27 10:19:50.528715',NULL,1,NULL),(206,8,NULL,NULL,'Live Class Scheduled','Testing purpose is scheduled for 27 Oct 2026 at 04:00 PM.',1,18,1,0,'2026-10-27 10:25:43.479965',NULL,1,NULL),(207,10,NULL,NULL,'Live Class Scheduled','Testing purpose is scheduled for 27 Oct 2026 at 04:00 PM.',1,18,1,0,'2026-10-27 10:25:43.479967',NULL,1,NULL),(208,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled Testing purpose for 27 Oct 2026 at 04:00 PM.',1,18,1,0,'2026-10-27 10:25:43.479973',NULL,1,NULL),(209,8,NULL,NULL,'Class Started','Testing purpose has started. Join now.',5,18,1,0,'2026-10-27 10:25:52.746976',NULL,1,NULL),(210,10,NULL,NULL,'Class Started','Testing purpose has started. Join now.',5,18,1,0,'2026-10-27 10:25:52.746978',NULL,1,NULL),(211,NULL,1,NULL,'Class Started','You started Testing purpose.',5,18,1,0,'2026-10-27 10:25:52.746988',NULL,1,NULL),(212,8,NULL,NULL,'Class Ended','Testing purpose has ended.',6,18,1,0,'2026-10-27 10:31:48.591475',NULL,1,NULL),(213,10,NULL,NULL,'Class Ended','Testing purpose has ended.',6,18,1,0,'2026-10-27 10:31:48.591477',NULL,1,NULL),(214,NULL,1,NULL,'Class Ended','You ended Testing purpose.',6,18,1,0,'2026-10-27 10:31:48.591478',NULL,1,NULL),(215,8,NULL,NULL,'Live Class Scheduled','TESTING 23 is scheduled for 27 Oct 2026 at 04:05 PM.',1,19,1,0,'2026-10-27 10:34:36.962258',NULL,1,NULL),(216,10,NULL,NULL,'Live Class Scheduled','TESTING 23 is scheduled for 27 Oct 2026 at 04:05 PM.',1,19,1,0,'2026-10-27 10:34:36.962260',NULL,1,NULL),(217,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled TESTING 23 for 27 Oct 2026 at 04:05 PM.',1,19,1,0,'2026-10-27 10:34:36.962263',NULL,1,NULL),(218,8,NULL,NULL,'Class Started','TESTING 23 has started. Join now.',5,19,1,0,'2026-10-27 10:35:43.534424',NULL,1,NULL),(219,10,NULL,NULL,'Class Started','TESTING 23 has started. Join now.',5,19,1,0,'2026-10-27 10:35:43.534425',NULL,1,NULL),(220,NULL,1,NULL,'Class Started','You started TESTING 23.',5,19,1,0,'2026-10-27 10:35:43.534427',NULL,1,NULL),(221,8,NULL,NULL,'Class Ended','TESTING 23 has ended.',6,19,1,0,'2026-10-27 10:56:06.854006',NULL,1,NULL),(222,10,NULL,NULL,'Class Ended','TESTING 23 has ended.',6,19,1,0,'2026-10-27 10:56:06.854008',NULL,1,NULL),(223,NULL,1,NULL,'Class Ended','You ended TESTING 23.',6,19,1,0,'2026-10-27 10:56:06.854009',NULL,1,NULL),(224,NULL,2,NULL,'Live Class Scheduled','You successfully scheduled JAVA 24 for 27 Oct 2026 at 04:37 PM.',1,20,1,0,'2026-10-27 11:05:22.753512',NULL,2,NULL),(225,NULL,2,NULL,'Class Started','You started JAVA 24.',5,20,1,0,'2026-10-27 11:06:02.163294',NULL,2,NULL),(226,NULL,NULL,1,'New Leave Request','Srinivas Poorna has submitted a Casual leave request from 27-10-2026 to 27-10-2026.',19,3,11,0,'2026-10-27 11:46:43.211322',NULL,NULL,NULL),(227,NULL,NULL,1,'Leave Request Approved','Srinivas Poorna\'s leave request has been approved.',20,3,11,0,'2026-10-27 11:48:29.641421',NULL,NULL,NULL),(228,NULL,NULL,NULL,'Leave Request Approved','Your leave request has been approved.',20,3,11,0,'2026-10-27 11:48:29.657262',NULL,NULL,2),(229,NULL,NULL,1,'New Employee Created','Venkata goutham has been added to your organization.',14,5,9,0,'2026-10-27 11:52:59.608145',NULL,NULL,NULL),(230,NULL,NULL,1,'New Assessment Created','Assessment \'Reactjs test\' has been created for batch \'React.JS 2\'.',28,1,2,0,'2026-10-27 11:58:56.882093',NULL,NULL,NULL),(231,NULL,NULL,1,'Student Assigned to Batch','Raji Patti has been assigned to batch \'Python 1\'.',11,7,5,0,'2026-10-28 05:21:43.039938',NULL,NULL,NULL),(232,NULL,NULL,1,'Employee Deactivated','Venkata goutham has been deactivated.',16,5,9,0,'2026-10-28 07:09:38.541688',NULL,NULL,NULL),(233,NULL,NULL,1,'Employee Role Changed','Suresh Gandikota\'s role has been changed from Mentor to Employee.',37,4,9,0,'2026-10-28 07:14:29.916006',NULL,NULL,NULL),(234,NULL,NULL,1,'Employee Deactivated','Suresh Gandikota has been deactivated.',16,4,9,0,'2026-10-28 07:14:29.925900',NULL,NULL,NULL),(235,NULL,NULL,1,'Employee Role Changed','Suresh Gandikota\'s role has been changed from Employee to Mentor.',37,4,9,0,'2026-10-28 07:14:47.917298',NULL,NULL,NULL),(236,NULL,NULL,1,'Employee Deactivated','Suresh Gandikota has been deactivated.',16,4,9,0,'2026-10-28 07:14:47.927927',NULL,NULL,NULL),(237,NULL,NULL,1,'Employee Deactivated','Sureshh Gandikota has been deactivated.',16,4,9,0,'2026-10-28 07:15:31.800949',NULL,NULL,NULL),(238,NULL,NULL,1,'Employee Deactivated','Suresh Gandikota has been deactivated.',16,4,9,0,'2026-10-28 07:15:38.516144',NULL,NULL,NULL),(239,8,NULL,NULL,'Live Class Scheduled','integration is scheduled for 28 Oct 2026 at 01:15 PM.',1,21,1,0,'2026-10-28 07:42:20.271647',NULL,1,NULL),(240,10,NULL,NULL,'Live Class Scheduled','integration is scheduled for 28 Oct 2026 at 01:15 PM.',1,21,1,0,'2026-10-28 07:42:20.271649',NULL,1,NULL),(241,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled integration for 28 Oct 2026 at 01:15 PM.',1,21,1,0,'2026-10-28 07:42:20.271697',NULL,1,NULL),(242,8,NULL,NULL,'Class Started','integration has started. Join now.',5,21,1,0,'2026-10-28 07:59:09.088251',NULL,1,NULL),(243,10,NULL,NULL,'Class Started','integration has started. Join now.',5,21,1,0,'2026-10-28 07:59:09.088254',NULL,1,NULL),(244,NULL,1,NULL,'Class Started','You started integration.',5,21,1,0,'2026-10-28 07:59:09.088255',NULL,1,NULL),(245,8,NULL,NULL,'Class Started','integration has started. Join now.',5,21,1,0,'2026-10-28 07:59:36.773091',NULL,1,NULL),(246,10,NULL,NULL,'Class Started','integration has started. Join now.',5,21,1,0,'2026-10-28 07:59:36.773097',NULL,1,NULL),(247,NULL,1,NULL,'Class Started','You started integration.',5,21,1,0,'2026-10-28 07:59:36.773099',NULL,1,NULL),(248,NULL,NULL,1,'New Employee Created','Srinivas Poorna has been added to your organization.',14,2,9,0,'2026-10-28 09:28:13.616292',NULL,NULL,NULL),(249,NULL,NULL,1,'Employee Deactivated','Srinivas Poorna has been deactivated.',16,2,9,0,'2026-10-28 09:28:17.796108',NULL,NULL,NULL),(250,NULL,NULL,1,'Employee Deactivated','Srinivas Poorna has been deactivated.',16,2,9,0,'2026-10-28 09:29:19.831438',NULL,NULL,NULL),(251,NULL,NULL,1,'Course Updated','Course \'Java Full Stack\' has been updated.',24,2,3,0,'2026-10-28 09:46:12.579836',NULL,NULL,NULL),(252,NULL,NULL,1,'Course Updated','Course \'Java Full Stack\' has been updated.',24,2,3,0,'2026-10-28 09:46:26.500937',NULL,NULL,NULL),(253,NULL,NULL,1,'Course Updated','Course \'Java Full Stack\' has been updated.',24,2,3,0,'2026-10-28 09:46:45.511179',NULL,NULL,NULL),(254,NULL,NULL,1,'Course Updated','Course \'Java Full Stack\' has been updated.',24,2,3,0,'2026-10-28 09:46:54.251786',NULL,NULL,NULL),(255,NULL,NULL,1,'Batch Updated','Batch \'Python 1\' has been updated.',26,8,4,0,'2026-10-28 10:02:33.276328',NULL,NULL,NULL),(256,NULL,NULL,1,'Batch Updated','Batch \'Python 1\' has been updated.',26,8,4,0,'2026-10-28 10:02:51.828293',NULL,NULL,NULL),(257,NULL,NULL,1,'Student Assigned to Batch','Arepally Srinivas has been assigned to batch \'Python 1\'.',11,11,5,0,'2026-10-28 10:22:25.303646',NULL,NULL,NULL),(258,8,NULL,NULL,'Class Ended','integration has ended.',6,21,1,0,'2026-10-28 10:30:30.853293',NULL,1,NULL),(259,10,NULL,NULL,'Class Ended','integration has ended.',6,21,1,0,'2026-10-28 10:30:30.853294',NULL,1,NULL),(260,NULL,1,NULL,'Class Ended','You ended integration.',6,21,1,0,'2026-10-28 10:30:30.853295',NULL,1,NULL),(261,NULL,2,NULL,'Class Ended','You ended JAVA 24.',6,20,1,0,'2026-10-28 10:31:33.743170',NULL,2,NULL),(262,NULL,NULL,1,'New Course Created','Course \'javascript\' has been created.',23,8,3,0,'2026-10-28 17:59:32.393800',NULL,NULL,NULL),(263,1,NULL,NULL,'Live Class Scheduled','ui creation is scheduled for 29 Oct 2026 at 10:40 AM.',1,22,1,0,'2026-10-29 04:54:57.943556',NULL,1,NULL),(264,3,NULL,NULL,'Live Class Scheduled','ui creation is scheduled for 29 Oct 2026 at 10:40 AM.',1,22,1,0,'2026-10-29 04:54:57.943558',NULL,1,NULL),(265,6,NULL,NULL,'Live Class Scheduled','ui creation is scheduled for 29 Oct 2026 at 10:40 AM.',1,22,1,0,'2026-10-29 04:54:57.943558',NULL,1,NULL),(266,9,NULL,NULL,'Live Class Scheduled','ui creation is scheduled for 29 Oct 2026 at 10:40 AM.',1,22,1,0,'2026-10-29 04:54:57.943559',NULL,1,NULL),(267,11,NULL,NULL,'Live Class Scheduled','ui creation is scheduled for 29 Oct 2026 at 10:40 AM.',1,22,1,1,'2026-10-29 04:54:57.943559','2026-11-03 06:57:16.474982',1,NULL),(268,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled ui creation for 29 Oct 2026 at 10:40 AM.',1,22,1,0,'2026-10-29 04:54:57.943596',NULL,1,NULL),(269,1,NULL,NULL,'Class Reminder','ui creation starts in 10 minutes.',4,22,1,0,'2026-10-29 04:55:27.388910',NULL,1,NULL),(270,3,NULL,NULL,'Class Reminder','ui creation starts in 10 minutes.',4,22,1,0,'2026-10-29 04:55:27.388912',NULL,1,NULL),(271,6,NULL,NULL,'Class Reminder','ui creation starts in 10 minutes.',4,22,1,0,'2026-10-29 04:55:27.388912',NULL,1,NULL),(272,9,NULL,NULL,'Class Reminder','ui creation starts in 10 minutes.',4,22,1,0,'2026-10-29 04:55:27.388912',NULL,1,NULL),(273,11,NULL,NULL,'Class Reminder','ui creation starts in 10 minutes.',4,22,1,1,'2026-10-29 04:55:27.388913','2026-11-03 06:57:11.379620',1,NULL),(274,NULL,1,NULL,'Class Reminder','Your class ui creation starts in 10 minutes.',4,22,1,0,'2026-10-29 04:55:27.388916',NULL,1,NULL),(275,NULL,NULL,1,'Student Enrollment Approved','sai kumar has been approved for enrollment.',9,14,5,0,'2026-10-29 09:44:07.306985',NULL,NULL,NULL),(276,NULL,1,NULL,'New Chat Message','sai kumar: hii',41,4,17,0,'2026-10-29 11:34:34.736611',NULL,NULL,NULL),(277,NULL,1,NULL,'New Chat Message','sai kumar: Attachment',41,4,17,0,'2026-10-29 11:34:47.471625',NULL,NULL,NULL),(278,1,NULL,NULL,'Live Class Scheduled','OOPs concept is scheduled for 02 Nov 2026 at 11:25 AM.',1,23,1,0,'2026-11-02 05:55:07.732247',NULL,1,NULL),(279,3,NULL,NULL,'Live Class Scheduled','OOPs concept is scheduled for 02 Nov 2026 at 11:25 AM.',1,23,1,0,'2026-11-02 05:55:07.732273',NULL,1,NULL),(280,6,NULL,NULL,'Live Class Scheduled','OOPs concept is scheduled for 02 Nov 2026 at 11:25 AM.',1,23,1,0,'2026-11-02 05:55:07.732274',NULL,1,NULL),(281,9,NULL,NULL,'Live Class Scheduled','OOPs concept is scheduled for 02 Nov 2026 at 11:25 AM.',1,23,1,0,'2026-11-02 05:55:07.732274',NULL,1,NULL),(282,11,NULL,NULL,'Live Class Scheduled','OOPs concept is scheduled for 02 Nov 2026 at 11:25 AM.',1,23,1,1,'2026-11-02 05:55:07.732274','2026-11-03 06:55:22.337430',1,NULL),(283,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled OOPs concept for 02 Nov 2026 at 11:25 AM.',1,23,1,0,'2026-11-02 05:55:07.732309',NULL,1,NULL),(284,1,NULL,NULL,'Class Started','OOPs concept has started. Join now.',5,23,1,0,'2026-11-02 05:59:10.804871',NULL,1,NULL),(285,3,NULL,NULL,'Class Started','OOPs concept has started. Join now.',5,23,1,0,'2026-11-02 05:59:10.804872',NULL,1,NULL),(286,6,NULL,NULL,'Class Started','OOPs concept has started. Join now.',5,23,1,0,'2026-11-02 05:59:10.804872',NULL,1,NULL),(287,9,NULL,NULL,'Class Started','OOPs concept has started. Join now.',5,23,1,0,'2026-11-02 05:59:10.804873',NULL,1,NULL),(288,11,NULL,NULL,'Class Started','OOPs concept has started. Join now.',5,23,1,1,'2026-11-02 05:59:10.804877','2026-11-03 06:55:20.715962',1,NULL),(289,NULL,1,NULL,'Class Started','You started OOPs concept.',5,23,1,0,'2026-11-02 05:59:10.804884',NULL,1,NULL),(290,1,NULL,NULL,'Class Ended','OOPs concept has ended.',6,23,1,0,'2026-11-02 06:11:11.941574',NULL,1,NULL),(291,3,NULL,NULL,'Class Ended','OOPs concept has ended.',6,23,1,0,'2026-11-02 06:11:11.941575',NULL,1,NULL),(292,6,NULL,NULL,'Class Ended','OOPs concept has ended.',6,23,1,0,'2026-11-02 06:11:11.941575',NULL,1,NULL),(293,9,NULL,NULL,'Class Ended','OOPs concept has ended.',6,23,1,0,'2026-11-02 06:11:11.941576',NULL,1,NULL),(294,11,NULL,NULL,'Class Ended','OOPs concept has ended.',6,23,1,1,'2026-11-02 06:11:11.941576','2026-11-03 06:55:15.417395',1,NULL),(295,NULL,1,NULL,'Class Ended','You ended OOPs concept.',6,23,1,0,'2026-11-02 06:11:11.941578',NULL,1,NULL),(296,NULL,NULL,1,'Employee Permissions Changed','Permissions for employee ID 5 have been updated.',38,5,9,0,'2026-11-02 06:19:04.273532',NULL,NULL,NULL),(297,NULL,NULL,1,'New Course Created','Course \'CSS\' has been created.',23,9,3,0,'2026-11-02 06:28:26.711661',NULL,NULL,NULL),(298,NULL,NULL,1,'New Assessment Created','Assessment \'Testing\' has been created for batch \'React.JS 2\'.',28,2,2,0,'2026-11-02 06:39:28.319557',NULL,NULL,NULL),(299,NULL,NULL,1,'New Assessment Created','Assessment \'test2\' has been created for batch \'Java Full Stack 1\'.',28,3,2,0,'2026-11-02 06:41:49.298957',NULL,NULL,NULL),(300,NULL,NULL,1,'New Course Created','Course \'SQL\' has been created.',23,10,3,0,'2026-11-02 07:08:58.280405',NULL,NULL,NULL),(301,NULL,NULL,1,'Student Assigned to Batch','Madhu Kadiviti has been assigned to batch \'Java Full Stack 2\'.',11,2,5,0,'2026-11-02 07:17:52.728071',NULL,NULL,NULL),(302,NULL,NULL,1,'Employee Deactivated','Mahesh s has been deactivated.',16,3,9,0,'2026-11-02 09:24:06.737680',NULL,NULL,NULL),(303,NULL,NULL,1,'Employee Deactivated','Mahesh s has been deactivated.',16,3,9,0,'2026-11-02 09:25:15.121419',NULL,NULL,NULL),(304,NULL,NULL,1,'Batch Updated','Batch \'Python 2\' has been updated.',26,8,4,0,'2026-11-02 09:34:13.791356',NULL,NULL,NULL),(305,NULL,NULL,1,'Batch Updated','Batch \'Python 2\' has been updated.',26,8,4,0,'2026-11-02 09:36:27.271794',NULL,NULL,NULL),(306,NULL,NULL,1,'Student Assigned to Batch','uday sai has been assigned to batch \'Python 2\'.',11,8,5,0,'2026-11-02 10:16:45.793567',NULL,NULL,NULL),(307,NULL,NULL,1,'Batch Updated','Batch \'Python 2\' has been updated.',26,8,4,0,'2026-11-02 10:16:47.849442',NULL,NULL,NULL),(308,8,NULL,NULL,'New Chat Message','Srinivas Poorna: hiii',41,2,17,0,'2026-11-02 11:43:12.176392',NULL,1,NULL),(309,8,NULL,NULL,'New Chat Message','Srinivas Poorna: maniteja \\]',41,2,17,0,'2026-11-02 11:43:54.893719',NULL,1,NULL),(310,8,NULL,NULL,'New Chat Message','Srinivas Poorna: book chesinava',41,2,17,0,'2026-11-02 11:44:50.613929',NULL,1,NULL),(311,14,NULL,NULL,'New Chat Message','Srinivas Poorna: fuckoff',41,4,17,0,'2026-11-02 11:47:13.812411',NULL,1,NULL),(312,1,NULL,NULL,'Live Class Scheduled','Test is scheduled for 03 Nov 2026 at 09:55 AM.',1,24,1,0,'2026-11-03 04:22:48.600682',NULL,1,NULL),(313,3,NULL,NULL,'Live Class Scheduled','Test is scheduled for 03 Nov 2026 at 09:55 AM.',1,24,1,0,'2026-11-03 04:22:48.600697',NULL,1,NULL),(314,6,NULL,NULL,'Live Class Scheduled','Test is scheduled for 03 Nov 2026 at 09:55 AM.',1,24,1,0,'2026-11-03 04:22:48.600697',NULL,1,NULL),(315,9,NULL,NULL,'Live Class Scheduled','Test is scheduled for 03 Nov 2026 at 09:55 AM.',1,24,1,0,'2026-11-03 04:22:48.600698',NULL,1,NULL),(316,11,NULL,NULL,'Live Class Scheduled','Test is scheduled for 03 Nov 2026 at 09:55 AM.',1,24,1,1,'2026-11-03 04:22:48.600698','2026-11-03 06:55:11.522740',1,NULL),(317,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled Test for 03 Nov 2026 at 09:55 AM.',1,24,1,0,'2026-11-03 04:22:48.600711',NULL,1,NULL),(318,NULL,1,NULL,'New Chat Message','Arepally Srinivas: Hi',41,5,17,0,'2026-11-03 05:36:51.508800',NULL,NULL,NULL),(319,1,NULL,NULL,'Class Started','Test has started. Join now.',5,24,1,0,'2026-11-03 05:40:35.752769',NULL,1,NULL),(320,3,NULL,NULL,'Class Started','Test has started. Join now.',5,24,1,0,'2026-11-03 05:40:35.752771',NULL,1,NULL),(321,6,NULL,NULL,'Class Started','Test has started. Join now.',5,24,1,0,'2026-11-03 05:40:35.752771',NULL,1,NULL),(322,9,NULL,NULL,'Class Started','Test has started. Join now.',5,24,1,0,'2026-11-03 05:40:35.752771',NULL,1,NULL),(323,11,NULL,NULL,'Class Started','Test has started. Join now.',5,24,1,1,'2026-11-03 05:40:35.752771','2026-11-03 06:55:10.033882',1,NULL),(324,NULL,1,NULL,'Class Started','You started Test.',5,24,1,0,'2026-11-03 05:40:35.752778',NULL,1,NULL),(325,1,NULL,NULL,'Class Ended','Test has ended.',6,24,1,0,'2026-11-03 06:00:52.191205',NULL,1,NULL),(326,3,NULL,NULL,'Class Ended','Test has ended.',6,24,1,0,'2026-11-03 06:00:52.191227',NULL,1,NULL),(327,6,NULL,NULL,'Class Ended','Test has ended.',6,24,1,0,'2026-11-03 06:00:52.191227',NULL,1,NULL),(328,9,NULL,NULL,'Class Ended','Test has ended.',6,24,1,0,'2026-11-03 06:00:52.191227',NULL,1,NULL),(329,11,NULL,NULL,'Class Ended','Test has ended.',6,24,1,1,'2026-11-03 06:00:52.191227','2026-11-03 06:55:04.810270',1,NULL),(330,NULL,1,NULL,'Class Ended','You ended Test.',6,24,1,0,'2026-11-03 06:00:52.191229',NULL,1,NULL),(331,1,NULL,NULL,'Live Class Scheduled','backend development is scheduled for 03 Nov 2026 at 03:25 PM.',1,25,1,0,'2026-11-03 09:51:54.073274',NULL,1,NULL),(332,3,NULL,NULL,'Live Class Scheduled','backend development is scheduled for 03 Nov 2026 at 03:25 PM.',1,25,1,0,'2026-11-03 09:51:54.073276',NULL,1,NULL),(333,6,NULL,NULL,'Live Class Scheduled','backend development is scheduled for 03 Nov 2026 at 03:25 PM.',1,25,1,0,'2026-11-03 09:51:54.073277',NULL,1,NULL),(334,9,NULL,NULL,'Live Class Scheduled','backend development is scheduled for 03 Nov 2026 at 03:25 PM.',1,25,1,0,'2026-11-03 09:51:54.073277',NULL,1,NULL),(335,11,NULL,NULL,'Live Class Scheduled','backend development is scheduled for 03 Nov 2026 at 03:25 PM.',1,25,1,0,'2026-11-03 09:51:54.073277',NULL,1,NULL),(336,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled backend development for 03 Nov 2026 at 03:25 PM.',1,25,1,0,'2026-11-03 09:51:54.073283',NULL,1,NULL),(337,NULL,NULL,1,'New Leave Request','Srinivas Poorna has submitted a Casual leave request from 04-11-2026 to 04-11-2026.',19,4,11,0,'2026-11-03 09:52:15.466107',NULL,NULL,NULL),(338,NULL,1,NULL,'Live Class Scheduled','You successfully scheduled Advance React for 03 Nov 2026 at 03:50 PM.',1,26,1,0,'2026-11-03 09:59:03.504324',NULL,1,NULL),(339,NULL,1,NULL,'Class Reminder','Your class Advance React starts in 10 minutes.',4,26,1,0,'2026-11-03 10:05:49.025698',NULL,1,NULL),(340,NULL,NULL,1,'Batch Updated','Batch \'Python 1\' has been updated.',26,8,4,0,'2026-11-03 12:08:43.845786',NULL,NULL,NULL),(341,NULL,NULL,1,'Leave Request Approved','Srinivas Poorna\'s leave request has been approved.',20,4,11,0,'2026-11-04 05:49:27.151012',NULL,NULL,NULL),(342,NULL,NULL,NULL,'Leave Request Approved','Your leave request has been approved.',20,4,11,0,'2026-11-04 05:49:27.165862',NULL,NULL,2),(343,NULL,NULL,1,'New Mentor Created','vishnu vardan has been added as a mentor.',12,6,6,0,'2026-11-04 07:34:48.768332',NULL,NULL,NULL),(344,NULL,NULL,1,'Employee Created','Employee vishnu vardan was created successfully.',14,6,9,0,'2026-11-04 07:34:48.782338',NULL,NULL,NULL),(345,NULL,NULL,1,'Batch Updated','Batch \'React.JS 2\' has been updated.',26,4,4,0,'2026-11-04 08:06:33.413925',NULL,NULL,NULL),(346,NULL,NULL,1,'Batch Updated','Batch \'React.JS 2\' has been updated.',26,4,4,0,'2026-11-04 08:07:09.740121',NULL,NULL,NULL),(347,NULL,NULL,1,'New Batch Created','Batch \'javascript 1\' has been created.',25,9,4,0,'2026-11-04 08:58:59.461342',NULL,NULL,NULL),(348,NULL,NULL,1,'Batch Updated','Batch \'javascript\' has been updated.',26,9,4,0,'2026-11-04 08:59:28.581127',NULL,NULL,NULL),(349,NULL,NULL,1,'Student Enrollment Rejected','gowtham kommineni\'s enrollment has been rejected.',10,15,5,0,'2026-11-04 09:34:11.313301',NULL,NULL,NULL),(350,NULL,NULL,1,'New Leave Request','Mahesh s submitted a EARNED leave request.',19,5,11,0,'2026-11-04 10:05:16.839483',NULL,NULL,NULL),(351,NULL,NULL,1,'Leave Request Approved','Mahesh s\'s leave request has been approved.',20,5,11,0,'2026-11-04 10:05:23.831514',NULL,NULL,NULL),(352,NULL,NULL,NULL,'Leave Request Approved','Your leave request has been approved.',20,5,11,0,'2026-11-04 10:05:23.840645',NULL,NULL,3),(353,NULL,NULL,1,'Student Enrollment Approved','venkatesh pondara has been approved for enrollment.',9,16,5,0,'2026-11-11 10:22:49.283081',NULL,NULL,NULL);
/*!40000 ALTER TABLE `Notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Orders`
--

DROP TABLE IF EXISTS `Orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Orders` (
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
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Orders`
--

LOCK TABLES `Orders` WRITE;
/*!40000 ALTER TABLE `Orders` DISABLE KEYS */;
INSERT INTO `Orders` VALUES (1,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:02.262149'),(2,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:07.088080'),(3,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:08.706214'),(4,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:20.895682'),(5,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:23.323618'),(6,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:51.620544'),(7,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:52.764382'),(8,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:33:53.744642'),(9,0,30000.00,'INR','Pending',NULL,0.00,30000.00,'2026-11-01 16:34:54.819288'),(10,0,30000.00,'INR','Pending',NULL,0.00,30000.00,'2026-11-01 16:35:09.619824'),(11,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:35:36.372950'),(12,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:35:38.289031'),(13,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:36:23.694113'),(14,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-01 16:36:26.061180'),(15,0,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-01 16:37:48.094960'),(16,0,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-02 04:27:57.795331'),(17,0,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-02 04:28:00.170149'),(18,0,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-02 04:28:01.084547'),(19,0,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-02 04:28:09.794068'),(20,15,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-02 06:31:01.336187'),(21,15,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-02 09:57:20.598729'),(22,15,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-05 07:12:35.951881'),(23,0,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-11 06:15:46.555817'),(24,0,29984.00,'INR','Pending',NULL,0.00,29984.00,'2026-11-11 06:16:03.574125'),(25,0,2500.00,'INR','Pending',NULL,0.00,2500.00,'2026-11-17 10:09:33.459172');
/*!40000 ALTER TABLE `Orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Organizations`
--

DROP TABLE IF EXISTS `Organizations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Organizations` (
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
  `LogoUrl` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`OrganizationId`),
  UNIQUE KEY `IX_Organizations_GoogleSubjectId` (`GoogleSubjectId`),
  KEY `IX_Organizations_Email` (`Email`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Organizations`
--

LOCK TABLES `Organizations` WRITE;
/*!40000 ALTER TABLE `Organizations` DISABLE KEYS */;
INSERT INTO `Organizations` VALUES (1,'KINI','chinnilahari1225@gmail.com','6300092534','EDUTECH','INDIA','https://kiniedx.com/','$2a$11$goRmQ3/ezvaRYnVl6HcSRe2v66eR3xAg8lY5Bs1xxGQ4bo84uUHRe',NULL,'2026-10-22 09:31:52.462688',NULL);
/*!40000 ALTER TABLE `Organizations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `OtpVerifications`
--

DROP TABLE IF EXISTS `OtpVerifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `OtpVerifications` (
  `OtpVerificationId` int NOT NULL AUTO_INCREMENT,
  `Identifier` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Otp` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `OtpType` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsVerified` tinyint(1) NOT NULL,
  `IsUsed` tinyint(1) NOT NULL,
  `ExpiryTime` datetime(6) NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`OtpVerificationId`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `OtpVerifications`
--

LOCK TABLES `OtpVerifications` WRITE;
/*!40000 ALTER TABLE `OtpVerifications` DISABLE KEYS */;
INSERT INTO `OtpVerifications` VALUES (1,'srinivasarepally79@gmail.com','582628','email',1,0,'2026-11-17 09:49:18.571906','2026-11-17 09:44:18.768665'),(2,'nani12@gmail.com','194786','email',1,0,'2026-10-29 12:07:54.568286','2026-10-29 12:02:54.710550');
/*!40000 ALTER TABLE `OtpVerifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Payments`
--

DROP TABLE IF EXISTS `Payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Payments` (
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
-- Dumping data for table `Payments`
--

LOCK TABLES `Payments` WRITE;
/*!40000 ALTER TABLE `Payments` DISABLE KEYS */;
/*!40000 ALTER TABLE `Payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Permissions`
--

DROP TABLE IF EXISTS `Permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Permissions` (
  `PermissionId` int NOT NULL AUTO_INCREMENT,
  `Module` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  PRIMARY KEY (`PermissionId`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Permissions`
--

LOCK TABLES `Permissions` WRITE;
/*!40000 ALTER TABLE `Permissions` DISABLE KEYS */;
INSERT INTO `Permissions` VALUES (1,'Dashboard',1),(2,'Employees',1),(3,'Courses',1),(4,'Batches',1),(5,'Attendance',1),(6,'Assessments',1),(7,'Reports',1),(8,'LiveClass',1),(9,'EmployeeProfile',1),(10,'Students',1),(11,'Leave Management',1),(12,'Performance',1),(13,'Resources',1),(14,'Announcements',1),(15,'Settings',1),(17,'Calendar',1);
/*!40000 ALTER TABLE `Permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `RoleCompetencies`
--

DROP TABLE IF EXISTS `RoleCompetencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `RoleCompetencies` (
  `RoleCompetencyId` int NOT NULL AUTO_INCREMENT,
  `RoleId` int NOT NULL,
  `CompetencyId` int NOT NULL,
  `RequiredLevel` int NOT NULL,
  PRIMARY KEY (`RoleCompetencyId`),
  KEY `IX_RoleCompetencies_CompetencyId` (`CompetencyId`),
  KEY `IX_RoleCompetencies_RoleId` (`RoleId`),
  CONSTRAINT `FK_RoleCompetencies_Competencies_CompetencyId` FOREIGN KEY (`CompetencyId`) REFERENCES `Competencies` (`CompetencyId`) ON DELETE CASCADE,
  CONSTRAINT `FK_RoleCompetencies_Roles_RoleId` FOREIGN KEY (`RoleId`) REFERENCES `Roles` (`RoleId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `RoleCompetencies`
--

LOCK TABLES `RoleCompetencies` WRITE;
/*!40000 ALTER TABLE `RoleCompetencies` DISABLE KEYS */;
/*!40000 ALTER TABLE `RoleCompetencies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `RolePermissions`
--

DROP TABLE IF EXISTS `RolePermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `RolePermissions` (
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
  CONSTRAINT `FK_RolePermissions_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE CASCADE,
  CONSTRAINT `FK_RolePermissions_Permissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `Permissions` (`PermissionId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=122 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `RolePermissions`
--

LOCK TABLES `RolePermissions` WRITE;
/*!40000 ALTER TABLE `RolePermissions` DISABLE KEYS */;
INSERT INTO `RolePermissions` VALUES (1,'SuperAdmin',NULL,1,1,1,1,1,1),(2,'SuperAdmin',NULL,2,1,1,1,1,1),(3,'SuperAdmin',NULL,3,1,1,1,1,1),(4,'SuperAdmin',NULL,4,1,1,1,1,1),(5,'SuperAdmin',NULL,5,1,1,1,1,1),(6,'SuperAdmin',NULL,6,1,1,1,1,1),(7,'SuperAdmin',NULL,7,1,1,1,1,1),(8,'HR',NULL,1,1,0,0,0,1),(9,'HR',NULL,2,1,1,1,0,1),(10,'HR',NULL,3,1,1,1,0,1),(11,'HR',NULL,4,1,1,1,0,1),(12,'HR',NULL,5,1,0,1,0,1),(13,'HR',NULL,6,1,0,0,0,1),(14,'HR',NULL,7,1,0,0,0,1),(15,'HR',NULL,11,1,1,1,0,1),(22,'Mentor',NULL,1,1,0,0,0,1),(23,'Mentor',NULL,2,0,0,0,0,0),(24,'Mentor',NULL,3,1,0,1,0,1),(25,'Mentor',NULL,4,1,0,1,0,1),(26,'Mentor',NULL,5,1,1,1,0,1),(27,'Mentor',NULL,6,1,1,1,0,1),(28,'Mentor',NULL,7,1,0,0,0,1),(29,'Employee',NULL,1,1,0,0,0,1),(30,'Employee',NULL,2,0,0,0,0,0),(31,'Employee',NULL,3,1,0,0,0,1),(32,'Employee',NULL,4,1,0,0,0,1),(33,'Employee',NULL,5,1,0,0,0,1),(34,'Employee',NULL,6,1,0,0,0,1),(35,'Employee',NULL,7,0,0,0,0,0),(36,'Organization',NULL,1,1,0,0,0,1),(37,'Organization',NULL,2,1,1,1,0,1),(38,'Organization',NULL,3,1,1,1,0,1),(39,'Organization',NULL,4,1,1,1,0,1),(40,'Organization',NULL,5,1,0,0,0,1),(41,'Organization',NULL,6,1,0,0,0,1),(42,'Organization',NULL,7,1,0,0,0,1),(43,'Student',NULL,1,1,0,0,0,1),(44,'Student',NULL,2,0,0,0,0,0),(45,'Student',NULL,3,1,0,0,0,1),(46,'Student',NULL,4,1,0,0,0,1),(47,'Student',NULL,5,1,0,0,0,1),(48,'Student',NULL,6,1,0,0,0,1),(49,'Student',NULL,7,0,0,0,0,0),(57,'SuperAdmin',NULL,8,1,1,1,1,1),(58,'SuperAdmin',NULL,9,1,1,1,1,1),(59,'HR',NULL,8,1,1,1,0,1),(60,'HR',NULL,9,1,1,1,0,1),(61,'OperationAssociate',NULL,8,1,1,1,0,1),(62,'OperationAssociate',NULL,9,1,1,1,0,1),(63,'Mentor',NULL,8,1,1,1,0,1),(64,'Mentor',NULL,9,1,1,1,0,1),(65,'Employee',NULL,8,1,0,0,0,1),(66,'Employee',NULL,9,1,1,1,0,1),(67,'Organization',NULL,8,1,1,1,0,1),(68,'Organization',NULL,9,1,1,1,0,1),(69,'Student',NULL,8,1,0,0,0,1),(70,'Student',NULL,9,0,0,0,0,0),(71,'OperationAssociate',NULL,1,1,0,0,0,1),(72,'OperationAssociate',NULL,2,1,0,0,0,1),(73,'OperationAssociate',NULL,3,1,0,0,0,1),(74,'OperationAssociate',NULL,4,1,1,1,0,1),(75,'OperationAssociate',NULL,5,1,1,1,0,1),(76,'OperationAssociate',NULL,6,1,0,0,0,1),(77,'OperationAssociate',NULL,7,1,0,0,0,1),(89,'HRRecruiter',NULL,1,1,0,0,0,1),(90,'HRRecruiter',NULL,2,1,1,1,0,1),(91,'HRRecruiter',NULL,3,1,1,1,0,1),(92,'HRRecruiter',NULL,4,1,1,1,0,1),(93,'HRRecruiter',NULL,5,1,0,1,0,1),(94,'HRRecruiter',NULL,6,1,0,0,0,1),(95,'HRRecruiter',NULL,7,1,0,0,0,1),(96,'HRRecruiter',NULL,8,1,1,1,0,1),(97,'HRRecruiter',NULL,9,1,1,1,0,1),(98,'HRExecutive',NULL,1,1,0,0,0,1),(99,'HRExecutive',NULL,2,1,1,1,0,1),(100,'HRExecutive',NULL,3,1,1,1,0,1),(101,'HRExecutive',NULL,4,1,1,1,0,1),(102,'HRExecutive',NULL,5,1,0,1,0,1),(103,'HRExecutive',NULL,6,1,0,0,0,1),(104,'HRExecutive',NULL,7,1,0,0,0,1),(105,'HRExecutive',NULL,8,1,1,1,0,1),(106,'HRExecutive',NULL,9,1,1,1,0,1),(107,'SuperAdmin',NULL,10,1,1,1,1,1),(108,'Organization',NULL,10,1,1,1,1,1),(109,'HR',NULL,10,1,1,1,1,1),(110,'HRRecruiter',NULL,10,1,1,1,0,1),(111,'HRExecutive',NULL,10,1,1,1,0,1),(112,'OperationAssociate',NULL,10,1,1,1,0,1),(113,'Mentor',NULL,10,1,0,0,0,1),(114,'Employee',NULL,10,0,0,0,0,0),(115,'Student',NULL,10,0,0,0,0,0),(116,'HR',NULL,12,1,0,0,0,1),(117,'HR',NULL,13,1,1,1,1,1),(118,'HR',NULL,14,1,1,1,1,1),(119,'HR',NULL,15,1,0,1,0,1),(121,'HR',NULL,17,1,1,1,1,1);
/*!40000 ALTER TABLE `RolePermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Roles`
--

DROP TABLE IF EXISTS `Roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Roles` (
  `RoleId` int NOT NULL AUTO_INCREMENT,
  `RoleName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Description` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  PRIMARY KEY (`RoleId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Roles`
--

LOCK TABLES `Roles` WRITE;
/*!40000 ALTER TABLE `Roles` DISABLE KEYS */;
/*!40000 ALTER TABLE `Roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Skills`
--

DROP TABLE IF EXISTS `Skills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Skills` (
  `SkillId` int NOT NULL AUTO_INCREMENT,
  `Name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Category` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Type` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`SkillId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Skills`
--

LOCK TABLES `Skills` WRITE;
/*!40000 ALTER TABLE `Skills` DISABLE KEYS */;
/*!40000 ALTER TABLE `Skills` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `StudentAssessmentAnswers`
--

DROP TABLE IF EXISTS `StudentAssessmentAnswers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `StudentAssessmentAnswers` (
  `AnswerId` int NOT NULL AUTO_INCREMENT,
  `StudentAssessmentId` int NOT NULL,
  `QuestionId` int NOT NULL,
  `SelectedOptionId` int DEFAULT NULL,
  `AnswerText` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `IsCorrect` tinyint(1) NOT NULL,
  `MarksAwarded` decimal(18,2) NOT NULL,
  PRIMARY KEY (`AnswerId`),
  KEY `IX_StudentAssessmentAnswers_QuestionId` (`QuestionId`),
  KEY `IX_StudentAssessmentAnswers_StudentAssessmentId` (`StudentAssessmentId`),
  CONSTRAINT `FK_StudentAssessmentAnswers_AssessmentQuestions_QuestionId` FOREIGN KEY (`QuestionId`) REFERENCES `AssessmentQuestions` (`QuestionId`) ON DELETE CASCADE,
  CONSTRAINT `FK_StudentAssessmentAnswers_StudentAssessments_StudentAssessmen~` FOREIGN KEY (`StudentAssessmentId`) REFERENCES `StudentAssessments` (`StudentAssessmentId`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `StudentAssessmentAnswers`
--

LOCK TABLES `StudentAssessmentAnswers` WRITE;
/*!40000 ALTER TABLE `StudentAssessmentAnswers` DISABLE KEYS */;
INSERT INTO `StudentAssessmentAnswers` VALUES (1,1,11,41,NULL,1,5.00),(2,1,12,46,NULL,1,5.00),(3,1,15,58,NULL,1,5.00),(4,1,14,53,NULL,1,5.00),(5,1,13,52,NULL,1,5.00);
/*!40000 ALTER TABLE `StudentAssessmentAnswers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `StudentAssessments`
--

DROP TABLE IF EXISTS `StudentAssessments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `StudentAssessments` (
  `StudentAssessmentId` int NOT NULL AUTO_INCREMENT,
  `AssessmentId` int NOT NULL,
  `StudentId` int NOT NULL,
  `StartedAt` datetime(6) NOT NULL,
  `SubmittedAt` datetime(6) DEFAULT NULL,
  `Score` decimal(18,2) NOT NULL,
  `Percentage` decimal(5,2) NOT NULL,
  `Result` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Status` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`StudentAssessmentId`),
  KEY `IX_StudentAssessments_AssessmentId` (`AssessmentId`),
  KEY `IX_StudentAssessments_StudentId` (`StudentId`),
  CONSTRAINT `FK_StudentAssessments_Assessments_AssessmentId` FOREIGN KEY (`AssessmentId`) REFERENCES `Assessments` (`AssessmentId`) ON DELETE CASCADE,
  CONSTRAINT `FK_StudentAssessments_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `StudentAssessments`
--

LOCK TABLES `StudentAssessments` WRITE;
/*!40000 ALTER TABLE `StudentAssessments` DISABLE KEYS */;
INSERT INTO `StudentAssessments` VALUES (1,3,11,'2026-11-02 06:42:46.223698','2026-11-02 06:43:33.633824',25.00,100.00,'Pass','Submitted');
/*!40000 ALTER TABLE `StudentAssessments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `StudentEnrollments`
--

DROP TABLE IF EXISTS `StudentEnrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `StudentEnrollments` (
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
  CONSTRAINT `FK_StudentEnrollments_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_StudentEnrollments_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_StudentEnrollments_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_StudentEnrollments_Students_StudentId` FOREIGN KEY (`StudentId`) REFERENCES `Students` (`StudentId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `StudentEnrollments`
--

LOCK TABLES `StudentEnrollments` WRITE;
/*!40000 ALTER TABLE `StudentEnrollments` DISABLE KEYS */;
INSERT INTO `StudentEnrollments` (`EnrollmentId`, `OrganizationId`, `StudentId`, `CourseId`, `BatchId`, `IsActive`, `EnrolledAt`, `EndedAt`) VALUES (1,1,8,1,4,1,'2026-10-23 11:16:03.170915',NULL),(2,1,9,2,1,1,'2026-10-25 12:02:47.592726',NULL),(3,1,9,1,4,1,'2026-10-25 12:02:48.781342',NULL),(4,1,10,1,4,1,'2026-10-26 05:43:34.376769',NULL),(5,1,10,2,7,1,'2026-10-26 05:43:35.202561',NULL),(6,1,11,2,1,1,'2026-10-27 04:21:40.941650',NULL),(7,1,11,1,4,1,'2026-10-27 04:21:41.372320',NULL),(8,1,11,3,3,1,'2026-10-27 04:21:41.497712',NULL),(9,1,12,7,8,1,'2026-10-27 09:09:48.818538',NULL),(22,1,2,1,2,1,'2026-10-27 09:43:40.647583',NULL),(23,1,5,1,2,1,'2026-10-27 09:43:40.723356',NULL),(24,1,13,3,3,1,'2026-10-27 09:59:39.519546',NULL),(27,1,7,7,8,1,'2026-10-28 05:21:43.019785',NULL),(28,1,11,7,8,1,'2026-10-28 10:22:25.287044',NULL),(29,1,14,1,4,1,'2026-10-29 09:44:03.705386',NULL),(36,1,2,2,7,1,'2026-11-02 07:17:52.661645',NULL),(43,1,8,7,8,1,'2026-11-02 10:16:45.778835',NULL),(44,1,15,3,3,1,'2026-11-04 09:32:13.742659',NULL),(45,1,16,1,4,1,'2026-11-11 10:22:41.025329',NULL);
/*!40000 ALTER TABLE `StudentEnrollments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Students`
--

DROP TABLE IF EXISTS `Students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Students` (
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
  CONSTRAINT `FK_Students_Batches_BatchId` FOREIGN KEY (`BatchId`) REFERENCES `Batches` (`BatchId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Students_Courses_CourseId` FOREIGN KEY (`CourseId`) REFERENCES `Courses` (`CourseId`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Students_Mentors_MentorId` FOREIGN KEY (`MentorId`) REFERENCES `Mentors` (`MentorId`),
  CONSTRAINT `FK_Students_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Students`
--

LOCK TABLES `Students` WRITE;
/*!40000 ALTER TABLE `Students` DISABLE KEYS */;
INSERT INTO `Students` VALUES (1,1,'NANI','Poorna','naninarayana891@gmail.com','8887756567',2,1,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(2,1,'Madhu','Kadiviti','madhu123@gmail.com','9867452313',3,3,3,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(3,1,'Banu','Sambuturu','banu123@gmail.com','9347468025',2,1,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(4,1,'Sindhu','Patti','sindhu123@gmail.com','9701025076',3,3,3,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(5,1,'Harinath','Patti','harinath123@gmail.com','6300044926',3,3,3,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(6,1,'Aruna','Narsing','aruna123@gmail.com','9302561913',2,1,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(7,1,'Raji','Patti','raji123@gmail.com','9985638160',3,3,3,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(8,1,'uday','sai','nani123@gmail.com','6543134567',1,4,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(9,1,'sai','sree','saisree21@gmail.com','8976543103',2,1,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(10,1,'padma','sree','padmasree123@gmail.com','9441036040',1,4,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(11,1,'Arepally','Srinivas','srinivasarepally79@gmail.com','8125336729',2,1,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(12,1,'Shiva','Kumar','shiva@gmail.com','6779867476',7,8,4,'',0.00,0,'Active','',NULL,NULL,1,'2026-10-27 09:12:29.435847','OrganizationAdmin'),(13,1,'mmmm','aaaaaaa','mmmm@gmail.com','6743333323',3,3,3,'',0.00,0,'Rejected','',NULL,NULL,1,'2026-10-27 10:00:45.175420','OrganizationAdmin'),(14,1,'sai','kumar','nani12@gmail.com','6300044926',1,4,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL),(15,1,'gowtham','kommineni','gowtham@gmail.com','6722453223',3,3,3,'',0.00,0,'Rejected','',NULL,NULL,1,'2026-11-04 09:35:13.950679','OrganizationAdmin'),(16,1,'venkatesh','pondara','venkatpondara887@gmail.com','9618921960',1,4,1,'',0.00,0,'Active','',NULL,NULL,0,NULL,NULL);
/*!40000 ALTER TABLE `Students` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Subscriptions`
--

DROP TABLE IF EXISTS `Subscriptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Subscriptions` (
  `SubscriptionId` int NOT NULL AUTO_INCREMENT,
  `OrganizationId` int NOT NULL,
  `PlanName` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Price` decimal(18,2) NOT NULL,
  `DurationInMonths` int NOT NULL,
  `MaxUsers` int NOT NULL,
  `StartDate` datetime(6) NOT NULL,
  `ExpiryDate` datetime(6) NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  PRIMARY KEY (`SubscriptionId`),
  KEY `IX_Subscriptions_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Subscriptions_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Subscriptions`
--

LOCK TABLES `Subscriptions` WRITE;
/*!40000 ALTER TABLE `Subscriptions` DISABLE KEYS */;
/*!40000 ALTER TABLE `Subscriptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `SuperAdmins`
--

DROP TABLE IF EXISTS `SuperAdmins`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `SuperAdmins` (
  `SuperAdminId` int NOT NULL AUTO_INCREMENT,
  `Email` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL,
  PRIMARY KEY (`SuperAdminId`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `SuperAdmins`
--

LOCK TABLES `SuperAdmins` WRITE;
/*!40000 ALTER TABLE `SuperAdmins` DISABLE KEYS */;
INSERT INTO `SuperAdmins` VALUES (1,'admin@talentsphere.com','AQAAAAIAAYagAAAAEHMMSFx+hyifYbRMOyStIxfTuyhCy42yuMUYI2S57MtW0VazqOuxKXlJjiokJwsIKw==',1);
/*!40000 ALTER TABLE `SuperAdmins` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Teams`
--

DROP TABLE IF EXISTS `Teams`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Teams` (
  `TeamId` int NOT NULL AUTO_INCREMENT,
  `Name` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DepartmentId` int NOT NULL,
  `ManagerId` int DEFAULT NULL,
  PRIMARY KEY (`TeamId`),
  KEY `IX_Teams_DepartmentId` (`DepartmentId`),
  KEY `IX_Teams_ManagerId` (`ManagerId`),
  CONSTRAINT `FK_Teams_Departments_DepartmentId` FOREIGN KEY (`DepartmentId`) REFERENCES `Departments` (`DepartmentId`) ON DELETE CASCADE,
  CONSTRAINT `FK_Teams_Employees_ManagerId` FOREIGN KEY (`ManagerId`) REFERENCES `Employees` (`EmployeeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Teams`
--

LOCK TABLES `Teams` WRITE;
/*!40000 ALTER TABLE `Teams` DISABLE KEYS */;
/*!40000 ALTER TABLE `Teams` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `UserPermissions`
--

DROP TABLE IF EXISTS `UserPermissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `UserPermissions` (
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
  CONSTRAINT `FK_UserPermissions_Permissions_PermissionId` FOREIGN KEY (`PermissionId`) REFERENCES `Permissions` (`PermissionId`) ON DELETE CASCADE,
  CONSTRAINT `FK_UserPermissions_Users_UserId` FOREIGN KEY (`UserId`) REFERENCES `Users` (`UserId`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `UserPermissions`
--

LOCK TABLES `UserPermissions` WRITE;
/*!40000 ALTER TABLE `UserPermissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `UserPermissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Users`
--

DROP TABLE IF EXISTS `Users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Users` (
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
  PRIMARY KEY (`UserId`),
  KEY `IX_Users_OrganizationId` (`OrganizationId`),
  CONSTRAINT `FK_Users_Organizations_OrganizationId` FOREIGN KEY (`OrganizationId`) REFERENCES `Organizations` (`OrganizationId`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Users`
--

LOCK TABLES `Users` WRITE;
/*!40000 ALTER TABLE `Users` DISABLE KEYS */;
INSERT INTO `Users` VALUES (1,1,'Poorna','Sai','maherishi31@gmail.com','$2a$11$8GN6R9cYO8VxFqz20q9NDOpGrsqac/11.Hnn8d04AMgT4idxVdh0a','HR','8938836472',1,1,'2026-10-22 09:34:19.664710',0,NULL,NULL),(2,1,'Srinivas','Poorna','srinivassree.appsec@gmail.com','$2a$11$ZH5jrqFZmwoyEtbE4dKm5ecIMegLIM8f5s7JeFuwizxuBwnmygqO2','Mentor','6388377636',1,1,'2026-10-22 09:35:33.714715',0,NULL,NULL),(3,1,'Mahesh','s','purnasai99.ps@gmail.com','$2a$11$7Ex53qB0OxfJrEWUYOyUO.IRD2L/I5a4NNfR7Y7jZA/oNjLx/4W96','Mentor','9488577577',1,1,'2026-10-22 09:38:05.085014',0,NULL,NULL),(4,1,'NANI','Poorna','naninarayana891@gmail.com','$2a$11$Q5.IXVfd9S.QVQuD5lUQHeSbInzVMa8OjwR6p/QnBptS.kQrABKsa','Student','8887756567',1,1,'2026-10-22 09:58:32.846407',0,NULL,NULL),(5,1,'Suresh','Gandikota','suresh123@gmail.com','$2a$11$/s4zZiU5gqS.YnU9zc1qYuryGeDk./TZJZmpSXxOMC5/uO6RVCaju','Mentor','9441037604',1,1,'2026-10-22 09:58:42.214735',0,NULL,NULL),(6,1,'Madhu','Kadiviti','madhu123@gmail.com','$2a$11$.8yAsu5.aavwYI6HOn1K0O/2O033mUWaTV/gLsE3kk93iVTb.Njfa','Student','9867452313',1,1,'2026-10-22 10:55:28.149713',0,NULL,NULL),(7,1,'Banu','Sambuturu','banu123@gmail.com','$2a$11$tJyqACLau.dOwsS9kkubmeSXtftlOhm6Got111lGUYZBARFq8WO/W','Student','9347468025',1,1,'2026-10-22 10:55:41.383460',0,NULL,NULL),(8,1,'Sindhu','Patti','sindhu123@gmail.com','$2a$11$j6R6ZQlpApf62NWem.Lroe0BmC/Tz2zoSVQoutcsb9rE7c8tYi62.','Student','9701025076',1,1,'2026-10-22 10:55:53.946345',0,NULL,NULL),(9,1,'Harinath','Patti','harinath123@gmail.com','$2a$11$p6OMLn9qEqjtKQmJGr4atedvuM68RPka0ZPk4ShH7fh1cB0JztM3S','Student','6300044926',1,1,'2026-10-22 10:56:08.412129',0,NULL,NULL),(10,1,'Aruna','Narsing','aruna123@gmail.com','$2a$11$0xeGQvaZeHsgIDg6t5wMl.JPFvI3A8gUKGFL9gSoxHJbUi/SJ4WXq','Student','9302561913',1,1,'2026-10-22 10:56:19.576530',0,NULL,NULL),(11,1,'Raji','Patti','raji123@gmail.com','$2a$11$nTZ1HEGEd7GOPLWebbu0ZeNh86q37AqfkX5F9H4UYAXZnGCvLLoz2','Student','9985638160',1,1,'2026-10-22 10:56:30.496445',0,NULL,NULL),(12,1,'uday','sai','nani123@gmail.com','$2a$11$Za2mV5ZUbmsa9X57EVkj4eGO.b51bArNwCG9jKH.hkqK/dBEyGIQi','Student','6543134567',1,1,'2026-10-23 11:16:03.310613',0,NULL,NULL),(13,1,'sai','sree','saisree21@gmail.com','$2a$11$r1Gd0DUxAjQbJ8I3RYp2XeI1728fuzuj5lyN1s0wMGdEgtGyc961K','Student','8976543103',1,1,'2026-10-25 12:03:00.336730',0,NULL,NULL),(14,1,'padma','sree','padmasree123@gmail.com','$2a$11$a47lulBK8wCarh5PtxDW5ORhwSKy2IHN.XPUoxTXid7zPKRS/bApu','Student','9441036040',1,1,'2026-10-26 05:44:08.468625',0,NULL,NULL),(15,1,'Arepally','Srinivas','srinivasarepally79@gmail.com','$2a$11$U1UAh94Xl6n8pbor/s990uynVktJ1Xwzd5Gl0SzVLPA.6rybeOFUq','Student','8125336729',1,1,'2026-10-27 04:24:46.050052',0,NULL,NULL),(16,1,'Venkata','goutham','venkatagoutham222@gmail.com','$2a$11$zWmCT285dIqkcoLlMbg2gOlDoRZ9aien12Sq/z4xz0QcZs7hXq4ra','Mentor','7683452342',1,1,'2026-10-27 06:05:29.074944',0,NULL,NULL),(17,1,'Shiva','Kumar','shiva@gmail.com','$2a$11$mgyPkgYSSknCbdjbmIl8veLlc9d883Y1BTGVpFCjrFffx431F7Oc.','Student','6779867476',1,1,'2026-10-27 09:10:20.028061',0,NULL,NULL),(18,1,'sai','kumar','nani12@gmail.com','$2a$11$yiS7FD/x6rY7TABRvwxfNO3kEEkXoyQyhMlByOo4iI/1PbjlAHC.a','Student','6300044926',1,1,'2026-10-29 09:44:06.971457',0,NULL,NULL),(19,1,'vishnu','vardan','vishnu@gmail.com','$2a$11$LjFqxgTYp6/wFkuDcjOdReurcvnxAYlmDk.rYaDLbdzFWMVMRF4FO','Mentor','6775351231',1,1,'2026-11-04 07:34:45.187598',0,NULL,NULL),(20,1,'venkatesh','pondara','venkatpondara887@gmail.com','$2a$11$OmSHZVOWZ65Nw/YSm4XI/uP/sWEs3FVC55pO5et28vmn9VlE1STH6','Student','9618921960',1,1,'2026-11-11 10:22:49.253655',0,NULL,NULL);
/*!40000 ALTER TABLE `Users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `__EFMigrationsHistory`
--

DROP TABLE IF EXISTS `__EFMigrationsHistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `__EFMigrationsHistory` (
  `MigrationId` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `ProductVersion` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`MigrationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `__EFMigrationsHistory`
--

LOCK TABLES `__EFMigrationsHistory` WRITE;
/*!40000 ALTER TABLE `__EFMigrationsHistory` DISABLE KEYS */;
INSERT INTO `__EFMigrationsHistory` VALUES ('20261022092454_InitialCreate','8.0.18'),('20261025145217_AddBatchModuleCompletion','8.0.18'),('20261027123432_AddPublicCourseVisibility','8.0.18');
/*!40000 ALTER TABLE `__EFMigrationsHistory` ENABLE KEYS */;
UNLOCK TABLES;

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
INSERT INTO `__efmigrationshistory` VALUES ('20261022092454_InitialCreate','8.0.18'),('20261025145217_AddBatchModuleCompletion','8.0.18');
/*!40000 ALTER TABLE `__efmigrationshistory` ENABLE KEYS */;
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
  `MobileNumber` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Subject` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Message` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `CreatedDate` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_get_in_touches_CreatedDate` (`CreatedDate`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `get_in_touches`
--

LOCK TABLES `get_in_touches` WRITE;
/*!40000 ALTER TABLE `get_in_touches` DISABLE KEYS */;
INSERT INTO `get_in_touches` VALUES (1,'Nani','naninarayana891@gmail.com','9087654312','career','ydtrhfgrseafbderghgfgd','2026-11-02 04:19:17.764389');
/*!40000 ALTER TABLE `get_in_touches` ENABLE KEYS */;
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
-- Dumping routines for database 'TalentSphereDB'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-19 11:40:47
