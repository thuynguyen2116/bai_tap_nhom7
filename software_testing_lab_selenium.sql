-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Dec 21, 2026 at 03:09 AM
-- Server version: 8.4.7
-- PHP Version: 8.3.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `software_testing_lab_selenium`
--

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
CREATE TABLE IF NOT EXISTS `audit_logs` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `actor_id` bigint UNSIGNED DEFAULT NULL,
  `action` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entity` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entity_id` bigint UNSIGNED DEFAULT NULL,
  `trace_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `metadata` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `audit_logs_actor_id_foreign` (`actor_id`),
  KEY `audit_logs_trace_id_index` (`trace_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
CREATE TABLE IF NOT EXISTS `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
CREATE TABLE IF NOT EXISTS `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `certificate_requests`
--

DROP TABLE IF EXISTS `certificate_requests`;
CREATE TABLE IF NOT EXISTS `certificate_requests` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `request_code` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `student_id` bigint UNSIGNED NOT NULL,
  `certificate_type` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `purpose` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `other_purpose` text COLLATE utf8mb4_unicode_ci,
  `quantity` tinyint UNSIGNED NOT NULL,
  `contact_email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `delivery_method` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `certificate_requests_request_code_unique` (`request_code`),
  KEY `cert_student_type_status_idx` (`student_id`,`certificate_type`,`status`),
  KEY `cert_student_history_idx` (`student_id`,`created_at`,`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `certificate_requests`
--

INSERT INTO `certificate_requests` (`id`, `request_code`, `student_id`, `certificate_type`, `purpose`, `other_purpose`, `quantity`, `contact_email`, `delivery_method`, `status`, `cancelled_at`, `created_at`, `updated_at`) VALUES
(1, 'CERT-TEST-001', 1, 'enrollment', 'personal_file', NULL, 2, 'sv001@stl.test', 'office', 'completed', NULL, '2026-12-16 05:14:10', '2026-12-20 05:14:10'),
(2, 'CERT-TEST-002', 2, 'transcript', 'employment', NULL, 1, 'sv002@stl.test', 'email', 'pending', NULL, '2026-12-17 05:14:10', '2026-12-20 05:14:10'),
(3, 'CERT-TEST-003', 3, 'tuition', 'student_loan', NULL, 1, 'sv003@stl.test', 'office', 'rejected', NULL, '2026-12-18 05:14:10', '2026-12-20 05:14:10'),
(4, 'CERT-TEST-004', 4, 'enrollment', 'personal_file', NULL, 3, 'sv004@stl.test', 'email', 'cancelled', '2026-12-19 05:14:10', '2026-12-19 05:14:10', '2026-12-20 05:14:10'),
(5, 'CERT-01MA9P0B76GC17EBXX7SZXJDK2', 5, 'tuition', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:17:43', '2026-12-20 05:14:43', '2026-12-20 05:17:43'),
(6, 'CERT-01MA9P0GG3QKVBF5T8VM1P2HYM', 5, 'enrollment', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:17:48', '2026-12-20 05:14:48', '2026-12-20 05:17:48'),
(7, 'CERT-01MA9P0P7AC9CXD2K9C6AJVMEM', 5, 'transcript', 'personal_file', NULL, 4, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:17:54', '2026-12-20 05:14:54', '2026-12-20 05:17:54'),
(8, 'CERT-01MA9P5VMR32WMWZX1W70XZR1W', 5, 'tuition', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:17:44', '2026-12-20 05:17:44', '2026-12-20 05:17:44'),
(9, 'CERT-01MA9P60XWA0SCEVPWG46058SX', 5, 'enrollment', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:17:49', '2026-12-20 05:17:49', '2026-12-20 05:17:49'),
(10, 'CERT-01MA9P66GXR876D2JHDM2VAEJS', 5, 'transcript', 'personal_file', NULL, 4, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:17:55', '2026-12-20 05:17:55', '2026-12-20 05:17:55'),
(11, 'CERT-01MA9P712C84G84X5Z6TBPX7X1', 5, 'tuition', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:18:22', '2026-12-20 05:18:22', '2026-12-20 05:18:22'),
(12, 'CERT-01MA9P760KF4MMGWBKHQEHV1CK', 5, 'enrollment', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:18:27', '2026-12-20 05:18:27', '2026-12-20 05:18:27'),
(13, 'CERT-01MA9P7ATXEPKH7NPS6BJP8FMF', 5, 'transcript', 'personal_file', NULL, 4, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:18:32', '2026-12-20 05:18:32', '2026-12-20 05:18:32'),
(14, 'CERT-01MA9P84XMRK5Z0N56T8EZAANE', 5, 'tuition', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:18:59', '2026-12-20 05:18:59', '2026-12-20 05:18:59'),
(15, 'CERT-01MA9P89HDXXWZTJF7BVQYRGJG', 5, 'enrollment', 'personal_file', NULL, 2, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:19:04', '2026-12-20 05:19:03', '2026-12-20 05:19:04'),
(16, 'CERT-01MA9P8F5GFVCCGPHEDSKRD445', 5, 'transcript', 'personal_file', NULL, 4, 'selenium@example.test', 'office', 'cancelled', '2026-12-20 05:19:09', '2026-12-20 05:19:09', '2026-12-20 05:19:09'),
(17, 'CERT-01MA9PEQ9RJJ1QSN49Z5GJ1Y0W', 6, 'enrollment', 'personal_file', NULL, 2, 'concurrent@example.test', 'office', 'pending', NULL, '2026-12-20 05:22:34', '2026-12-20 05:22:34'),
(18, 'CERT-01MAABQ9R42AM12BSEPRDQEA7Q', 5, 'enrollment', 'personal_file', NULL, 2, 'demo-selenium@example.test', 'office', 'cancelled', '2026-12-20 11:34:21', '2026-12-20 11:34:15', '2026-12-20 11:34:21');

-- --------------------------------------------------------

--
-- Table structure for table `courses`
--

DROP TABLE IF EXISTS `courses`;
CREATE TABLE IF NOT EXISTS `courses` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `credits` tinyint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `courses_code_unique` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `courses`
--

INSERT INTO `courses` (`id`, `code`, `name`, `credits`, `created_at`, `updated_at`) VALUES
(1, 'BG101', 'Nền tảng máy tính', 6, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(2, 'BG102', 'Lập trình ứng dụng', 6, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(3, 'BG103', 'Kỹ năng học thuật', 3, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(4, 'BG104', 'Dự án cơ sở', 4, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(5, 'BG105', 'Chuyên đề công nghệ', 6, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(6, 'PRE101', 'Cơ sở dữ liệu', 3, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(7, 'HP101', 'Kiểm thử phần mềm', 3, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(8, 'HP102', 'Đảm bảo chất lượng', 3, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(9, 'HP201', 'Kiểm thử tự động', 3, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(10, 'HP301', 'Kiểm thử hiệu năng', 3, '2026-12-20 05:13:48', '2026-12-20 05:13:48');

-- --------------------------------------------------------

--
-- Table structure for table `course_results`
--

DROP TABLE IF EXISTS `course_results`;
CREATE TABLE IF NOT EXISTS `course_results` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `student_id` bigint UNSIGNED NOT NULL,
  `course_id` bigint UNSIGNED NOT NULL,
  `result` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `course_results_student_id_course_id_unique` (`student_id`,`course_id`),
  KEY `course_results_course_id_foreign` (`course_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `course_results`
--

INSERT INTO `course_results` (`id`, `student_id`, `course_id`, `result`) VALUES
(1, 1, 6, 'Passed'),
(2, 2, 6, 'Passed'),
(3, 4, 6, 'Passed'),
(4, 5, 6, 'Passed'),
(5, 3, 6, 'Failed');

-- --------------------------------------------------------

--
-- Table structure for table `course_sections`
--

DROP TABLE IF EXISTS `course_sections`;
CREATE TABLE IF NOT EXISTS `course_sections` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `section_code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `course_id` bigint UNSIGNED NOT NULL,
  `term_id` bigint UNSIGNED NOT NULL,
  `capacity` int UNSIGNED NOT NULL,
  `weekday` tinyint UNSIGNED NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `room` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'published',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `course_sections_section_code_unique` (`section_code`),
  KEY `course_sections_course_id_foreign` (`course_id`),
  KEY `course_sections_term_id_status_index` (`term_id`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `course_sections`
--

INSERT INTO `course_sections` (`id`, `section_code`, `course_id`, `term_id`, `capacity`, `weekday`, `start_time`, `end_time`, `room`, `status`, `created_at`, `updated_at`) VALUES
(1, 'BG101-01', 1, 1, 99, 1, '08:00:00', '10:00:00', 'A101', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(2, 'BG102-01', 2, 1, 99, 3, '08:00:00', '10:00:00', 'A102', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(3, 'BG103-01', 3, 1, 99, 5, '08:00:00', '10:00:00', 'A103', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(4, 'BG104-01', 4, 1, 99, 6, '08:00:00', '10:00:00', 'A104', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(5, 'BG105-01', 5, 1, 99, 6, '10:00:00', '12:00:00', 'A105', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(6, 'HP101', 7, 1, 2, 2, '08:00:00', '10:00:00', 'LAB-01', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(7, 'HP102', 8, 1, 2, 4, '13:00:00', '15:00:00', 'LAB-02', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(8, 'HP201', 9, 1, 2, 5, '13:00:00', '15:00:00', 'LAB-03', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(9, 'HP301', 10, 1, 2, 1, '09:00:00', '11:00:00', 'LAB-04', 'published', '2026-12-20 05:13:48', '2026-12-20 05:13:48');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
CREATE TABLE IF NOT EXISTS `failed_jobs` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
CREATE TABLE IF NOT EXISTS `invoices` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `invoice_code` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `student_id` bigint UNSIGNED NOT NULL,
  `term_id` bigint UNSIGNED NOT NULL,
  `base_amount` bigint UNSIGNED NOT NULL DEFAULT '0',
  `credit_balance` bigint UNSIGNED NOT NULL DEFAULT '0',
  `total_amount` bigint UNSIGNED NOT NULL DEFAULT '0',
  `paid_amount` bigint UNSIGNED NOT NULL DEFAULT '0',
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'unpaid',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoices_student_id_term_id_unique` (`student_id`,`term_id`),
  UNIQUE KEY `invoices_invoice_code_unique` (`invoice_code`),
  KEY `invoices_term_id_foreign` (`term_id`),
  KEY `invoices_student_id_status_index` (`student_id`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=70 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `invoices`
--

INSERT INTO `invoices` (`id`, `invoice_code`, `student_id`, `term_id`, `base_amount`, `credit_balance`, `total_amount`, `paid_amount`, `status`, `created_at`, `updated_at`) VALUES
(1, 'INV-HK1-2026-SV001', 1, 1, 6750000, 0, 6750000, 0, 'unpaid', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(2, 'INV-HK1-2026-SV002', 2, 1, 7200000, 100000, 7100000, 0, 'unpaid', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(3, 'INV-HK1-2026-SV003', 3, 1, 6750000, 0, 6750000, 0, 'unpaid', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(4, 'INV-HK1-2026-SV004', 4, 1, 8100000, 0, 8100000, 0, 'unpaid', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(5, 'INV-HK1-2026-SV005', 5, 1, 5400000, 0, 5400000, 0, 'unpaid', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(6, 'INV-HK1-2026-SV006', 6, 1, 1350000, 0, 1350000, 0, 'unpaid', '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(7, 'INV-HK1-2026-030240240021', 7, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(8, 'INV-HK1-2026-030240240026', 8, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(9, 'INV-HK1-2026-030240240028', 9, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(10, 'INV-HK1-2026-030240240029', 10, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(11, 'INV-HK1-2026-030240240034', 11, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(12, 'INV-HK1-2026-030240240199', 12, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(13, 'INV-HK1-2026-030240240036', 13, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(14, 'INV-HK1-2026-030240240200', 14, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(15, 'INV-HK1-2026-030240240049', 15, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(16, 'INV-HK1-2026-030240240057', 16, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(17, 'INV-HK1-2026-030240240058', 17, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(18, 'INV-HK1-2026-030240240059', 18, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(19, 'INV-HK1-2026-030240240061', 19, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(20, 'INV-HK1-2026-030240240075', 20, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(21, 'INV-HK1-2026-030240240077', 21, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(22, 'INV-HK1-2026-030240240084', 22, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(23, 'INV-HK1-2026-030241250088', 23, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(24, 'INV-HK1-2026-030240240093', 24, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(25, 'INV-HK1-2026-030240240094', 25, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(26, 'INV-HK1-2026-030240240097', 26, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(27, 'INV-HK1-2026-030240240099', 27, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(28, 'INV-HK1-2026-030239230159', 28, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(29, 'INV-HK1-2026-030240240204', 29, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(30, 'INV-HK1-2026-030240240103', 30, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(31, 'INV-HK1-2026-030240240105', 31, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(32, 'INV-HK1-2026-030240240106', 32, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(33, 'INV-HK1-2026-030241250110', 33, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(34, 'INV-HK1-2026-030240240112', 34, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(35, 'INV-HK1-2026-030240240209', 35, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(36, 'INV-HK1-2026-030240240114', 36, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(37, 'INV-HK1-2026-030240240116', 37, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(38, 'INV-HK1-2026-030240240117', 38, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(39, 'INV-HK1-2026-030240240118', 39, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(40, 'INV-HK1-2026-030240240125', 40, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(41, 'INV-HK1-2026-030240240126', 41, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(42, 'INV-HK1-2026-030240240127', 42, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(43, 'INV-HK1-2026-030240240128', 43, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(44, 'INV-HK1-2026-030240240129', 44, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(45, 'INV-HK1-2026-030240240130', 45, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(46, 'INV-HK1-2026-030240240132', 46, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(47, 'INV-HK1-2026-030240240139', 47, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(48, 'INV-HK1-2026-030240240140', 48, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(49, 'INV-HK1-2026-030240240144', 49, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(50, 'INV-HK1-2026-030240240216', 50, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(51, 'INV-HK1-2026-030240240145', 51, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(52, 'INV-HK1-2026-030240240149', 52, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(53, 'INV-HK1-2026-030240240150', 53, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(54, 'INV-HK1-2026-030240240152', 54, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(55, 'INV-HK1-2026-030240240154', 55, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(56, 'INV-HK1-2026-030240240155', 56, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(57, 'INV-HK1-2026-030240240156', 57, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(58, 'INV-HK1-2026-030240240159', 58, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(59, 'INV-HK1-2026-030240240165', 59, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(60, 'INV-HK1-2026-030241250184', 60, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(61, 'INV-HK1-2026-030240240166', 61, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(62, 'INV-HK1-2026-030240240168', 62, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(63, 'INV-HK1-2026-030240240169', 63, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(64, 'INV-HK1-2026-030240240172', 64, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(65, 'INV-HK1-2026-030240240173', 65, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(66, 'INV-HK1-2026-030240240183', 66, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(67, 'INV-HK1-2026-030240240185', 67, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(68, 'INV-HK1-2026-030240240190', 68, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(69, 'INV-HK1-2026-030240240187', 69, 1, 0, 0, 0, 0, 'paid', '2026-12-20 05:14:03', '2026-12-20 05:14:03');

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
CREATE TABLE IF NOT EXISTS `jobs` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint UNSIGNED NOT NULL,
  `reserved_at` int UNSIGNED DEFAULT NULL,
  `available_at` int UNSIGNED NOT NULL,
  `created_at` int UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
CREATE TABLE IF NOT EXISTS `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
CREATE TABLE IF NOT EXISTS `migrations` (
  `id` int UNSIGNED NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_11_13_000100_create_software_testing_lab_tables', 1),
(5, '2026_11_13_000400_create_certificate_requests_table', 1),
(6, '2026_11_29_000200_rename_old_debt_to_credit_balance', 1),
(7, '2026_12_14_000300_add_contact_preferences_to_students', 1),
(8, '2026_12_20_000500_add_gender_to_students_table', 2);

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
CREATE TABLE IF NOT EXISTS `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
CREATE TABLE IF NOT EXISTS `payments` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `transaction_code` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `invoice_id` bigint UNSIGNED NOT NULL,
  `request_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` bigint UNSIGNED NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `simulated_result` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'success',
  `completed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `payments_transaction_code_unique` (`transaction_code`),
  UNIQUE KEY `payments_request_id_unique` (`request_id`),
  KEY `payments_invoice_id_status_index` (`invoice_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `prerequisites`
--

DROP TABLE IF EXISTS `prerequisites`;
CREATE TABLE IF NOT EXISTS `prerequisites` (
  `course_id` bigint UNSIGNED NOT NULL,
  `required_course_id` bigint UNSIGNED NOT NULL,
  PRIMARY KEY (`course_id`,`required_course_id`),
  KEY `prerequisites_required_course_id_foreign` (`required_course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `prerequisites`
--

INSERT INTO `prerequisites` (`course_id`, `required_course_id`) VALUES
(9, 6);

-- --------------------------------------------------------

--
-- Table structure for table `refunds`
--

DROP TABLE IF EXISTS `refunds`;
CREATE TABLE IF NOT EXISTS `refunds` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `payment_id` bigint UNSIGNED NOT NULL,
  `amount` bigint UNSIGNED NOT NULL,
  `reason` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `refunds_payment_id_unique` (`payment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `registrations`
--

DROP TABLE IF EXISTS `registrations`;
CREATE TABLE IF NOT EXISTS `registrations` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `student_id` bigint UNSIGNED NOT NULL,
  `section_id` bigint UNSIGNED NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `request_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `registrations_request_id_unique` (`request_id`),
  KEY `registrations_section_id_foreign` (`section_id`),
  KEY `registrations_student_id_status_index` (`student_id`,`status`),
  KEY `registrations_student_id_section_id_status_index` (`student_id`,`section_id`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `registrations`
--

INSERT INTO `registrations` (`id`, `student_id`, `section_id`, `status`, `request_id`, `cancelled_at`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(2, 1, 2, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(3, 1, 3, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(4, 2, 1, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(5, 2, 2, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(6, 2, 4, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(7, 3, 1, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(8, 3, 2, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(9, 3, 3, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(10, 4, 1, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(11, 4, 2, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(12, 4, 5, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(13, 5, 6, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(14, 5, 7, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(15, 6, 7, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(16, 5, 8, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(17, 5, 9, 'active', NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(18, 8, 1, 'active', 'reg-10-1', NULL, '2026-12-20 11:02:51', '2026-12-20 11:02:51');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
CREATE TABLE IF NOT EXISTS `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('1w7DY4wSBMBa4HqcbGrDZoolfJsWQs8yKVaRvTZZ', 5, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiI5VTdLNUkzVnFFeXllN3kzNzd3bHdRb29qdmJHNzVGYnV5UDBZUklwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAxXC9jZXJ0aWZpY2F0ZXMiLCJyb3V0ZSI6ImNlcnRpZmljYXRlcy5pbmRleCJ9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX0sImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjo1LCJwYXNzd29yZF9oYXNoX3dlYiI6ImI5ZDhjMjQ2NzVmODBhMDliMWQ3NTg4NWNhNDAxYmQ3ODMwZDAxNWU1MWNhNTQ4NmRkZTUxZWE4ZWQ2YzUzNzcifQ==', 1797791661),
('tKOnxI8K8hJbTdq5AQdi26fMzjenI0JrT7tEl9dG', 5, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJndXdiUGF5akY3S2pUT2Z0UjRRMWRlU0dpdjJMZjdJTFJNY3BxNU40IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAxXC9jZXJ0aWZpY2F0ZXMiLCJyb3V0ZSI6ImNlcnRpZmljYXRlcy5pbmRleCJ9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX0sImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjo1LCJwYXNzd29yZF9oYXNoX3dlYiI6ImI5ZDhjMjQ2NzVmODBhMDliMWQ3NTg4NWNhNDAxYmQ3ODMwZDAxNWU1MWNhNTQ4NmRkZTUxZWE4ZWQ2YzUzNzcifQ==', 1797791231),
('wek8nwodPUiX7MgYgGaS7OLMgVMtX9I1RA39DaQ3', 10, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:162.0) Gecko/20100101 Firefox/162.0', 'eyJfdG9rZW4iOiJGekY5Q0FFaHVoTWRxdm1aU0RHZTcwamxQd0d6S0tUSEdBWXBNUkIyIiwidXJsIjpbXSwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cL2xvY2FsaG9zdDo4MDAwXC9yZWdpc3RyYXRpb25zXC9leHBvcnRcLzEiLCJyb3V0ZSI6InJlZ2lzdHJhdGlvbnMuZXhwb3J0In0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfSwibG9naW5fd2ViXzU5YmEzNmFkZGMyYjJmOTQwMTU4MGYwMTRjN2Y1OGVhNGUzMDk4OWQiOjEwLCJwYXNzd29yZF9oYXNoX3dlYiI6ImU4NTBmOGQxMzY3ZjgzMTI1Nzk5NzdiMTg4ZWIxMzRmMDM5YzUzMDVlZWYwMTI0OWQ1OTMyYTdlZmUwNzVmZGQifQ==', 1797789776);

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

DROP TABLE IF EXISTS `students`;
CREATE TABLE IF NOT EXISTS `students` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint UNSIGNED NOT NULL,
  `student_code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `full_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dob` date DEFAULT NULL,
  `gender` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `department` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cohort` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(254) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `phone` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `credit_balance` bigint UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `preferred_contact_method` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'email',
  `emergency_contact_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `emergency_contact_phone` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `students_user_id_unique` (`user_id`),
  UNIQUE KEY `students_student_code_unique` (`student_code`),
  UNIQUE KEY `students_email_unique` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=71 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`id`, `user_id`, `student_code`, `full_name`, `dob`, `gender`, `department`, `cohort`, `email`, `phone`, `address`, `credit_balance`, `created_at`, `updated_at`, `preferred_contact_method`, `emergency_contact_name`, `emergency_contact_phone`) VALUES
(1, 1, 'SV001', 'Nguyễn Minh An', '2005-05-15', NULL, 'Công nghệ thông tin', 'K2023', 'sv001@stl.test', '0991234567', 'Thành phố Hồ Chí Minh', 0, '2026-12-20 05:13:47', '2026-12-20 05:13:47', 'email', NULL, NULL),
(2, 2, 'SV002', 'Trần Thu Bình', '2005-05-15', NULL, 'Công nghệ thông tin', 'K2023', 'sv002@stl.test', '0982345678', 'Thành phố Hồ Chí Minh', 100000, '2026-12-20 05:13:47', '2026-12-20 05:13:47', 'email', NULL, NULL),
(3, 3, 'SV003', 'Lê Hoàng Chi', '2005-05-15', NULL, 'Công nghệ thông tin', 'K2023', 'sv003@stl.test', '0973456789', 'Thành phố Hồ Chí Minh', 0, '2026-12-20 05:13:47', '2026-12-20 05:13:47', 'email', NULL, NULL),
(4, 4, 'SV004', 'Phạm Gia Dũng', '2005-05-15', NULL, 'Công nghệ thông tin', 'K2023', 'sv004@stl.test', '0964567890', 'Thành phố Hồ Chí Minh', 0, '2026-12-20 05:13:47', '2026-12-20 05:13:47', 'email', NULL, NULL),
(5, 5, 'SV005', 'Vũ Ngọc Hà', '2005-05-15', NULL, 'Công nghệ thông tin', 'K2023', 'sv005@stl.test', '0955678901', 'Thành phố Hồ Chí Minh', 0, '2026-12-20 05:13:47', '2026-12-20 05:13:47', 'email', NULL, NULL),
(6, 6, 'SV006', 'Đỗ Quang Huy', '2005-05-15', NULL, 'Công nghệ thông tin', 'K2023', 'sv006@stl.test', '0946789012', 'Thành phố Hồ Chí Minh', 0, '2026-12-20 05:13:48', '2026-12-20 05:13:48', 'email', NULL, NULL),
(7, 9, '030240240021', 'Phạm Thành Đạt', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240021@stl.test', NULL, NULL, 0, '2026-12-20 05:13:49', '2026-12-20 05:13:49', 'email', NULL, NULL),
(8, 10, '030240240026', 'Nguyễn Vũ Anh Đức', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240026@stl.test', NULL, NULL, 0, '2026-12-20 05:13:49', '2026-12-20 05:13:49', 'email', NULL, NULL),
(9, 11, '030240240028', 'Trần Thị Phương Giang', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240028@stl.test', NULL, NULL, 0, '2026-12-20 05:13:49', '2026-12-20 05:13:49', 'email', NULL, NULL),
(10, 12, '030240240029', 'Lê Thị Ngọc Giàu', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240029@stl.test', NULL, NULL, 0, '2026-12-20 05:13:49', '2026-12-20 05:13:49', 'email', NULL, NULL),
(11, 13, '030240240034', 'Hồ Thị Thanh Hằng', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240034@stl.test', NULL, NULL, 0, '2026-12-20 05:13:49', '2026-12-20 05:13:49', 'email', NULL, NULL),
(12, 14, '030240240199', 'Trương Thị Minh Hằng', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240199@stl.test', NULL, NULL, 0, '2026-12-20 05:13:50', '2026-12-20 05:13:50', 'email', NULL, NULL),
(13, 15, '030240240036', 'Châu Khã Hân', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240036@stl.test', NULL, NULL, 0, '2026-12-20 05:13:50', '2026-12-20 05:13:50', 'email', NULL, NULL),
(14, 16, '030240240200', 'Nguyễn Thị Ngọc Hân', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240200@stl.test', NULL, NULL, 0, '2026-12-20 05:13:50', '2026-12-20 05:13:50', 'email', NULL, NULL),
(15, 17, '030240240049', 'Huỳnh Thị Kim Hoàng', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240049@stl.test', NULL, NULL, 0, '2026-12-20 05:13:50', '2026-12-20 05:13:50', 'email', NULL, NULL),
(16, 18, '030240240057', 'Phan Thị Bích Kha', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240057@stl.test', NULL, NULL, 0, '2026-12-20 05:13:51', '2026-12-20 05:13:51', 'email', NULL, NULL),
(17, 19, '030240240058', 'Nguyễn Nguyên Khang', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240058@stl.test', NULL, NULL, 0, '2026-12-20 05:13:51', '2026-12-20 05:13:51', 'email', NULL, NULL),
(18, 20, '030240240059', 'Võ Duy Khang', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240059@stl.test', NULL, NULL, 0, '2026-12-20 05:13:51', '2026-12-20 05:13:51', 'email', NULL, NULL),
(19, 21, '030240240061', 'Bạch Thị Hải Khánh', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240061@stl.test', NULL, NULL, 0, '2026-12-20 05:13:51', '2026-12-20 05:13:51', 'email', NULL, NULL),
(20, 22, '030240240075', 'Đỗ Hiếu Lộc', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240075@stl.test', NULL, NULL, 0, '2026-12-20 05:13:52', '2026-12-20 05:13:52', 'email', NULL, NULL),
(21, 23, '030240240077', 'Nguyễn Thị Trúc Ly', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240077@stl.test', NULL, NULL, 0, '2026-12-20 05:13:52', '2026-12-20 05:13:52', 'email', NULL, NULL),
(22, 24, '030240240084', 'Đinh Hoàn Mỹ', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240084@stl.test', NULL, NULL, 0, '2026-12-20 05:13:52', '2026-12-20 05:13:52', 'email', NULL, NULL),
(23, 25, '030241250088', 'Đỗ Thị Hồng Ngân', NULL, NULL, 'Công nghệ thông tin', 'DH41HT04', '030241250088@stl.test', NULL, NULL, 0, '2026-12-20 05:13:52', '2026-12-20 05:13:52', 'email', NULL, NULL),
(24, 26, '030240240093', 'Lê Khánh Ngọc', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240093@stl.test', NULL, NULL, 0, '2026-12-20 05:13:52', '2026-12-20 05:13:52', 'email', NULL, NULL),
(25, 27, '030240240094', 'Lê Phan Khánh Ngọc', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240094@stl.test', NULL, NULL, 0, '2026-12-20 05:13:53', '2026-12-20 05:13:53', 'email', NULL, NULL),
(26, 28, '030240240097', 'Lê Bá Bảo Nguyên', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240097@stl.test', NULL, NULL, 0, '2026-12-20 05:13:53', '2026-12-20 05:13:53', 'email', NULL, NULL),
(27, 29, '030240240099', 'Hồ Thị Thanh Nhàn', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240099@stl.test', NULL, NULL, 0, '2026-12-20 05:13:53', '2026-12-20 05:13:53', 'email', NULL, NULL),
(28, 30, '030239230159', 'Đinh Ngọc Yến Nhi', NULL, NULL, 'Công nghệ thông tin', 'DH39CDS02', '030239230159@stl.test', NULL, NULL, 0, '2026-12-20 05:13:53', '2026-12-20 05:13:53', 'email', NULL, NULL),
(29, 31, '030240240204', 'Hoàng Thị Yến Nhi', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240204@stl.test', NULL, NULL, 0, '2026-12-20 05:13:54', '2026-12-20 05:13:54', 'email', NULL, NULL),
(30, 32, '030240240103', 'Lê Thị Nhi', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240103@stl.test', NULL, NULL, 0, '2026-12-20 05:13:54', '2026-12-20 05:13:54', 'email', NULL, NULL),
(31, 33, '030240240105', 'Trần Uyên Nhi', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240105@stl.test', NULL, NULL, 0, '2026-12-20 05:13:54', '2026-12-20 05:13:54', 'email', NULL, NULL),
(32, 34, '030240240106', 'Lê Thị Hồng Nhung', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240106@stl.test', NULL, NULL, 0, '2026-12-20 05:13:54', '2026-12-20 05:13:54', 'email', NULL, NULL),
(33, 35, '030241250110', 'Hồ Quỳnh Như', NULL, NULL, 'Công nghệ thông tin', 'DH41HT03', '030241250110@stl.test', NULL, NULL, 0, '2026-12-20 05:13:55', '2026-12-20 05:13:55', 'email', NULL, NULL),
(34, 36, '030240240112', 'Huỳnh Thị Công Nương', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240112@stl.test', NULL, NULL, 0, '2026-12-20 05:13:55', '2026-12-20 05:13:55', 'email', NULL, NULL),
(35, 37, '030240240209', 'Huỳnh Ngọc Như Phúc', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240209@stl.test', NULL, NULL, 0, '2026-12-20 05:13:55', '2026-12-20 05:13:55', 'email', NULL, NULL),
(36, 38, '030240240114', 'Phạm Nguyễn Thu Quế', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240114@stl.test', NULL, NULL, 0, '2026-12-20 05:13:55', '2026-12-20 05:13:55', 'email', NULL, NULL),
(37, 39, '030240240116', 'Nguyễn Huỳnh Quyên', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240116@stl.test', NULL, NULL, 0, '2026-12-20 05:13:55', '2026-12-20 05:13:55', 'email', NULL, NULL),
(38, 40, '030240240117', 'Phạm Thảo Quyên', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240117@stl.test', NULL, NULL, 0, '2026-12-20 05:13:56', '2026-12-20 05:13:56', 'email', NULL, NULL),
(39, 41, '030240240118', 'Nguyễn Văn Quyết', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240118@stl.test', NULL, NULL, 0, '2026-12-20 05:13:56', '2026-12-20 05:13:56', 'email', NULL, NULL),
(40, 42, '030240240125', 'Phạm Minh Tài', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240125@stl.test', NULL, NULL, 0, '2026-12-20 05:13:56', '2026-12-20 05:13:56', 'email', NULL, NULL),
(41, 43, '030240240126', 'Nguyễn Thị Minh Tâm', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240126@stl.test', NULL, NULL, 0, '2026-12-20 05:13:56', '2026-12-20 05:13:56', 'email', NULL, NULL),
(42, 44, '030240240127', 'Nguyễn Hữu Thành', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240127@stl.test', NULL, NULL, 0, '2026-12-20 05:13:57', '2026-12-20 05:13:57', 'email', NULL, NULL),
(43, 45, '030240240128', 'Nguyễn Tấn Thành', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240128@stl.test', NULL, NULL, 0, '2026-12-20 05:13:57', '2026-12-20 05:13:57', 'email', NULL, NULL),
(44, 46, '030240240129', 'Hoàng Thị Phương Thảo', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240129@stl.test', NULL, NULL, 0, '2026-12-20 05:13:57', '2026-12-20 05:13:57', 'email', NULL, NULL),
(45, 47, '030240240130', 'Lư Thanh Thảo', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240130@stl.test', NULL, NULL, 0, '2026-12-20 05:13:57', '2026-12-20 05:13:57', 'email', NULL, NULL),
(46, 48, '030240240132', 'Thái Thanh Thảo', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240132@stl.test', NULL, NULL, 0, '2026-12-20 05:13:57', '2026-12-20 05:13:57', 'email', NULL, NULL),
(47, 49, '030240240139', 'Nguyễn Phương Thùy', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240139@stl.test', NULL, NULL, 0, '2026-12-20 05:13:58', '2026-12-20 05:13:58', 'email', NULL, NULL),
(48, 50, '030240240140', 'Nguyễn Thị Thanh Thùy', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240140@stl.test', NULL, NULL, 0, '2026-12-20 05:13:58', '2026-12-20 05:13:58', 'email', NULL, NULL),
(49, 51, '030240240144', 'Diệp Hải Minh Thư', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240144@stl.test', NULL, NULL, 0, '2026-12-20 05:13:58', '2026-12-20 05:13:58', 'email', NULL, NULL),
(50, 52, '030240240216', 'Hoàng Lê Anh Thư', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240216@stl.test', NULL, NULL, 0, '2026-12-20 05:13:58', '2026-12-20 05:13:58', 'email', NULL, NULL),
(51, 53, '030240240145', 'Lê Anh Thư', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240145@stl.test', NULL, NULL, 0, '2026-12-20 05:13:59', '2026-12-20 05:13:59', 'email', NULL, NULL),
(52, 54, '030240240149', 'Nguyễn Thị Minh Thư', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240149@stl.test', NULL, NULL, 0, '2026-12-20 05:13:59', '2026-12-20 05:13:59', 'email', NULL, NULL),
(53, 55, '030240240150', 'Phạm Anh Thư', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240150@stl.test', NULL, NULL, 0, '2026-12-20 05:13:59', '2026-12-20 05:13:59', 'email', NULL, NULL),
(54, 56, '030240240152', 'Trần Anh Thư', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240152@stl.test', NULL, NULL, 0, '2026-12-20 05:13:59', '2026-12-20 05:13:59', 'email', NULL, NULL),
(55, 57, '030240240154', 'Trần Thị Minh Thư', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240154@stl.test', NULL, NULL, 0, '2026-12-20 05:13:59', '2026-12-20 05:13:59', 'email', NULL, NULL),
(56, 58, '030240240155', 'Huỳnh Thị Bích Thương', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240155@stl.test', NULL, NULL, 0, '2026-12-20 05:14:00', '2026-12-20 05:14:00', 'email', NULL, NULL),
(57, 59, '030240240156', 'Nguyễn Hoài Thương', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240156@stl.test', NULL, NULL, 0, '2026-12-20 05:14:00', '2026-12-20 05:14:00', 'email', NULL, NULL),
(58, 60, '030240240159', 'Đặng Thị Thu Tình', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240159@stl.test', NULL, NULL, 0, '2026-12-20 05:14:00', '2026-12-20 05:14:00', 'email', NULL, NULL),
(59, 61, '030240240165', 'Trần Thị Bích Trâm', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240165@stl.test', NULL, NULL, 0, '2026-12-20 05:14:00', '2026-12-20 05:14:00', 'email', NULL, NULL),
(60, 62, '030241250184', 'Trần Thị Thùy Trâm', NULL, NULL, 'Công nghệ thông tin', 'DH41HT01', '030241250184@stl.test', NULL, NULL, 0, '2026-12-20 05:14:01', '2026-12-20 05:14:01', 'email', NULL, NULL),
(61, 63, '030240240166', 'Lê Huyền Trân', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240166@stl.test', NULL, NULL, 0, '2026-12-20 05:14:01', '2026-12-20 05:14:01', 'email', NULL, NULL),
(62, 64, '030240240168', 'Trương Ngọc Trân', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240168@stl.test', NULL, NULL, 0, '2026-12-20 05:14:01', '2026-12-20 05:14:01', 'email', NULL, NULL),
(63, 65, '030240240169', 'Nguyễn Thị Phương Trinh', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240169@stl.test', NULL, NULL, 0, '2026-12-20 05:14:01', '2026-12-20 05:14:01', 'email', NULL, NULL),
(64, 66, '030240240172', 'Võ Thị Thanh Tuyền', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240172@stl.test', NULL, NULL, 0, '2026-12-20 05:14:02', '2026-12-20 05:14:02', 'email', NULL, NULL),
(65, 67, '030240240173', 'Nguyễn Thị Thanh Tuyến', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS02', '030240240173@stl.test', NULL, NULL, 0, '2026-12-20 05:14:02', '2026-12-20 05:14:02', 'email', NULL, NULL),
(66, 68, '030240240183', 'Nguyễn Thị Thanh Vy', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240183@stl.test', NULL, NULL, 0, '2026-12-20 05:14:02', '2026-12-20 05:14:02', 'email', NULL, NULL),
(67, 69, '030240240185', 'Nguyễn Thị Kim Xuyến', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240185@stl.test', NULL, NULL, 0, '2026-12-20 05:14:02', '2026-12-20 05:14:02', 'email', NULL, NULL),
(68, 70, '030240240190', 'Ngô Thị Hải Yến', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240190@stl.test', NULL, NULL, 0, '2026-12-20 05:14:02', '2026-12-20 05:14:02', 'email', NULL, NULL),
(69, 71, '030240240187', 'Phạm Thị Kim Ý', NULL, NULL, 'Công nghệ thông tin', 'DH40CDS01', '030240240187@stl.test', NULL, NULL, 0, '2026-12-20 05:14:03', '2026-12-20 05:14:03', 'email', NULL, NULL),
(70, 72, 'WEB00000072', 'Nguyễn Lan', '2005-05-15', 'female', 'Chưa cập nhật', 'Chưa phân lớp', 'qa1220194228@example.test', '0912345678', 'Hà Nội', 0, '2026-12-20 05:42:29', '2026-12-20 05:42:29', 'email', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `terms`
--

DROP TABLE IF EXISTS `terms`;
CREATE TABLE IF NOT EXISTS `terms` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `open_at` timestamp NOT NULL,
  `close_at` timestamp NOT NULL,
  `cancel_deadline` timestamp NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `terms_code_unique` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `terms`
--

INSERT INTO `terms` (`id`, `code`, `name`, `open_at`, `close_at`, `cancel_deadline`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'HK1-2026', 'Học kỳ 1 năm học 2026–2027', '2026-09-30 17:00:00', '2027-01-31 17:00:00', '2027-01-14 17:00:00', 1, '2026-12-20 05:13:48', '2026-12-20 05:13:48');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
CREATE TABLE IF NOT EXISTS `users` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'student',
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `failed_login_count` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `locked_until` timestamp NULL DEFAULT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_username_unique` (`username`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=74 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `username`, `email`, `email_verified_at`, `password`, `role`, `status`, `failed_login_count`, `locked_until`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Nguyễn Minh An', 'sv001', 'sv001@stl.test', NULL, '$2y$12$uSY3WJKQAnJ0TDxUJHE14u/Te7fZvINTjA.YhWeO1lTeIiC69qvW2', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:47', '2026-12-20 05:13:47'),
(2, 'Trần Thu Bình', 'sv002', 'sv002@stl.test', NULL, '$2y$12$bx6RYQIdswQC7Jr5YUbHDO2Esyfldf0YIXyChN5ZmCyA56wggXLYi', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:47', '2026-12-20 05:13:47'),
(3, 'Lê Hoàng Chi', 'sv003', 'sv003@stl.test', NULL, '$2y$12$4xoDG3jIkNUU.7dFtjWNaeGozMFUG1pMHfc7Z1eewmj4QHH3LLzim', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:47', '2026-12-20 05:13:47'),
(4, 'Phạm Gia Dũng', 'sv004', 'sv004@stl.test', NULL, '$2y$12$k8QkYT3bqQfESswOyHfzYuBztdvsc5L6eEAafGN7L6MvRdkpIfrnq', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:47', '2026-12-20 05:13:47'),
(5, 'Vũ Ngọc Hà', 'sv005', 'sv005@stl.test', NULL, '$2y$12$uRRPUboHRHOKv7etzegDjuc2Qc7qPGba3lr0VV4e15ECKrFlSPezW', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:47', '2026-12-20 05:13:47'),
(6, 'Đỗ Quang Huy', 'sv006', 'sv006@stl.test', NULL, '$2y$12$F0iWXGs2NZwNs7fplzLpeuFfFVfYwBNhXGJjpjLryGDIv2wbb7Syi', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(7, 'Quản trị viên', 'admin', 'admin@stl.test', NULL, '$2y$12$rmx5GdG1pEr3antm5KsnTeiLxNkkFMu0hnNa2kxa7BASch.q5fIOm', 'admin', 'active', 0, NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(8, 'Giảng viên QA', 'qa', 'qa@stl.test', NULL, '$2y$12$LONEAucHKdyTQOLsNB/sC.mQGPAUBWnozm9GQDHNqKw8aAYWDumPy', 'qa', 'active', 0, NULL, NULL, '2026-12-20 05:13:48', '2026-12-20 05:13:48'),
(9, 'Phạm Thành Đạt', '030240240021', '030240240021@stl.test', NULL, '$2y$12$bFUt1z7cMjQHnIkr9vZ0A.ZPVmHdGiH22dngHqFnwjmbpKULex1DW', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(10, 'Nguyễn Vũ Anh Đức', '030240240026', '030240240026@stl.test', NULL, '$2y$12$enVO9w4Wb82PbIBgsMwvEeAzSPeh82wLXK527H7ORFS9hV9xztoYy', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(11, 'Trần Thị Phương Giang', '030240240028', '030240240028@stl.test', NULL, '$2y$12$MbNyCScZLu500hEvKvPP5OpzUfQ.C8RywOyk6Pq.aVddCq1hUrWH.', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(12, 'Lê Thị Ngọc Giàu', '030240240029', '030240240029@stl.test', NULL, '$2y$12$3cF4Ja6zqY2To0c5qbbxaOOyr7TK9FSTpDVORpRKrrFWc3bvULmfG', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(13, 'Hồ Thị Thanh Hằng', '030240240034', '030240240034@stl.test', NULL, '$2y$12$istZQ3RX/PPuexYZ.URhgO/tgsxvrbkV/MoZUgQVQz/lqvdc00oa6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:49', '2026-12-20 05:13:49'),
(14, 'Trương Thị Minh Hằng', '030240240199', '030240240199@stl.test', NULL, '$2y$12$siRRhGxR3j5z7x9Q2zVYhexMo0E5dwy1U8huJlQwA53BU0/mij0Va', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(15, 'Châu Khã Hân', '030240240036', '030240240036@stl.test', NULL, '$2y$12$65bRKXTMYaKbSQNwF.X/CeBSRSOCYsxWUu8kK7osYlxF51TqOJ3Le', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(16, 'Nguyễn Thị Ngọc Hân', '030240240200', '030240240200@stl.test', NULL, '$2y$12$MYJ1HAhKSptFM8FBJFRRMuJWtDwJSeGrinmYXguiwgA/VCRRp2Ipy', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(17, 'Huỳnh Thị Kim Hoàng', '030240240049', '030240240049@stl.test', NULL, '$2y$12$Wey7nYgtEJGJ77vXxCdxSuDogXtEqjup4WEasIskcQYV1wyAQL2v.', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:50', '2026-12-20 05:13:50'),
(18, 'Phan Thị Bích Kha', '030240240057', '030240240057@stl.test', NULL, '$2y$12$OBIcX4mYKD81PXIhdl2iDub0gEZvS9C/ZbF3NvGYThTId4aUC78KK', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(19, 'Nguyễn Nguyên Khang', '030240240058', '030240240058@stl.test', NULL, '$2y$12$P78zafAuUT41ubhsqPv7R.dy/Ux0vT4KvqWsxFJ7q5VDAUPDDYhOK', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(20, 'Võ Duy Khang', '030240240059', '030240240059@stl.test', NULL, '$2y$12$w.9PE4T5RkebWvmIU68YbeaP55je/ikYrYunm6ZwNQUTBfbq4rOmG', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(21, 'Bạch Thị Hải Khánh', '030240240061', '030240240061@stl.test', NULL, '$2y$12$eD33rqtJO.OIBjmJ36WC8./CQcWCD/JpYeij7/xP5tQ2mJPasn/sC', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:51', '2026-12-20 05:13:51'),
(22, 'Đỗ Hiếu Lộc', '030240240075', '030240240075@stl.test', NULL, '$2y$12$8gXd/oI8Dge3rAHyshCg7e.aHTp8XnwDnYUT4e4Ht35S32WVxOoX6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(23, 'Nguyễn Thị Trúc Ly', '030240240077', '030240240077@stl.test', NULL, '$2y$12$PtFXILQzZdLdNBMDqQmmHOpg1mMuSGkSEjYZV7ZdLAXVvx7.6eYjq', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(24, 'Đinh Hoàn Mỹ', '030240240084', '030240240084@stl.test', NULL, '$2y$12$nVeRyGrErHl0EvG5pYRdpe9oHdBHZkLHVY.sjCVCooILkunHuWxiS', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(25, 'Đỗ Thị Hồng Ngân', '030241250088', '030241250088@stl.test', NULL, '$2y$12$pT97P.56KtoZjebZe14P8.D5w551dyTzpOwaN8y2PmnNf7TCsqCYK', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(26, 'Lê Khánh Ngọc', '030240240093', '030240240093@stl.test', NULL, '$2y$12$IHpo6ZGvMcCH34cmwELdlubrfgAN3OTBJONboflyHNufZ/Rb.mYl2', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:52', '2026-12-20 05:13:52'),
(27, 'Lê Phan Khánh Ngọc', '030240240094', '030240240094@stl.test', NULL, '$2y$12$d0C3VlraqzBZIvRBtzn0rugCbciy.sL3YqJ.rKTkmjEzHhrGVbbEm', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(28, 'Lê Bá Bảo Nguyên', '030240240097', '030240240097@stl.test', NULL, '$2y$12$CYeJf6o/HxxMYxWF4oElOuuj.FQz1GN38yBU57PfCNjqopWyisOi2', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(29, 'Hồ Thị Thanh Nhàn', '030240240099', '030240240099@stl.test', NULL, '$2y$12$P5.kK4/nQJJ284XurAp7NuF2CLjBFDGBmbgwQXNGHDd19Crrzisey', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(30, 'Đinh Ngọc Yến Nhi', '030239230159', '030239230159@stl.test', NULL, '$2y$12$V3aH6dJwxdLYu88AsXAJ7OeRgDZbgMHMs5isRVbnPQZdo05F1KONG', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:53', '2026-12-20 05:13:53'),
(31, 'Hoàng Thị Yến Nhi', '030240240204', '030240240204@stl.test', NULL, '$2y$12$pTEAUQrAzAZq25wHl/yujOe6h2wziEEngTlMSXl.M/PLoFvloLMVq', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(32, 'Lê Thị Nhi', '030240240103', '030240240103@stl.test', NULL, '$2y$12$.pMKPCN0z6yAO1I1YcKBoOlwr/.RbtZXCFTKTIcKvxeFi5n1s5lY6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(33, 'Trần Uyên Nhi', '030240240105', '030240240105@stl.test', NULL, '$2y$12$BH.xaZc8NZbUCB2oiK6loOcdlS4wunfTopjT7KcuD0nWTtsWoELvu', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(34, 'Lê Thị Hồng Nhung', '030240240106', '030240240106@stl.test', NULL, '$2y$12$10zCHiIyNGBfhmoqJQxI8.hRbZZ.gX8rHLZtWrvOH28uQClIepB7m', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(35, 'Hồ Quỳnh Như', '030241250110', '030241250110@stl.test', NULL, '$2y$12$rqyZTOnG8Q40Qpk3Z.WHJ.RO3Vlgea0AIguVd2DLYHoW2Ac/IGIiO', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:54', '2026-12-20 05:13:54'),
(36, 'Huỳnh Thị Công Nương', '030240240112', '030240240112@stl.test', NULL, '$2y$12$62.67CwINSVrz.CwaSTXFe6ztIk8IS47.xPGxzwwn3S2Oz2.HiCK6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(37, 'Huỳnh Ngọc Như Phúc', '030240240209', '030240240209@stl.test', NULL, '$2y$12$x2dO4BI1b1E9DQqJcTJDh.xXCkh/4iIwhWxopIUZ2yaDiJ6srkwVq', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(38, 'Phạm Nguyễn Thu Quế', '030240240114', '030240240114@stl.test', NULL, '$2y$12$AlL8sfK1BoGWhlnNoXp7HuvGKzMaVG7qNRf.nPi6MPU0t6T0OgNYi', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(39, 'Nguyễn Huỳnh Quyên', '030240240116', '030240240116@stl.test', NULL, '$2y$12$hUGMXWH9KYaE636XiFOVgeh5DFQemrrNjJAj2znBkhfVZpr9ZsJQG', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:55', '2026-12-20 05:13:55'),
(40, 'Phạm Thảo Quyên', '030240240117', '030240240117@stl.test', NULL, '$2y$12$jwOkFG6S3By0H3AEMpsXVeWDnembSVRwyJlBfREdkxWn4S/xYxyAe', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(41, 'Nguyễn Văn Quyết', '030240240118', '030240240118@stl.test', NULL, '$2y$12$5sIwmE1gwQM9TjCrAZwrd.rlBeOAgB.hip5BXKdCv46uCsYb9Hx82', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(42, 'Phạm Minh Tài', '030240240125', '030240240125@stl.test', NULL, '$2y$12$jKwQm.b6vA/a5wm/9I7bJuG9FkWoVu68WBJ3EK/Wb9fLa/X.nc66.', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(43, 'Nguyễn Thị Minh Tâm', '030240240126', '030240240126@stl.test', NULL, '$2y$12$lrtu8ET4CbbPfuu5l7h49OZEfgVUzc8k.qaJvv1MTvpOM0hXb3dNW', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(44, 'Nguyễn Hữu Thành', '030240240127', '030240240127@stl.test', NULL, '$2y$12$.Ho5EIRmU2xgMBhZs66R3.sLdsc5yhib9DSNOh2DCFoEEXwlPKciW', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:56', '2026-12-20 05:13:56'),
(45, 'Nguyễn Tấn Thành', '030240240128', '030240240128@stl.test', NULL, '$2y$12$syKuJPS5RJLdL7BCBbLfM.62AoZFSnPhIhMVqwODzyL4sck3L1Bia', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(46, 'Hoàng Thị Phương Thảo', '030240240129', '030240240129@stl.test', NULL, '$2y$12$zcdol/LG5mhSffbcburZVeFexIV4jqwdC07lEs56/BXEShqloGlEK', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(47, 'Lư Thanh Thảo', '030240240130', '030240240130@stl.test', NULL, '$2y$12$38wTi0DYR9c5p/REsMrv/ewuvET43QCn9e/D4TRik7CjIY.Mf6Az6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(48, 'Thái Thanh Thảo', '030240240132', '030240240132@stl.test', NULL, '$2y$12$Z8TyiYWQtS6fgoqGV7ebQeLmMw1NhVjY7uyRRgFxmRy7QVum3P0ry', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:57', '2026-12-20 05:13:57'),
(49, 'Nguyễn Phương Thùy', '030240240139', '030240240139@stl.test', NULL, '$2y$12$K/27tx0l30fLqLfhgjPm...6jZ.4m5PdhNvfAGwH0g.UG7L5mipvu', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(50, 'Nguyễn Thị Thanh Thùy', '030240240140', '030240240140@stl.test', NULL, '$2y$12$5U4Rr0b.85pMwCLU4BvSI.cO4AGgir4fBPq8HjMSSyfUivk5ziVYa', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(51, 'Diệp Hải Minh Thư', '030240240144', '030240240144@stl.test', NULL, '$2y$12$eJ5BqjXU.QlqEI0cHc8NDeO/IrA0cd9QagUNlactmadIYEEPq761G', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(52, 'Hoàng Lê Anh Thư', '030240240216', '030240240216@stl.test', NULL, '$2y$12$bvIIPms04RA//j42jk57xuN3N9pk2o0Y6r72R5Xi7F.lYcXc5C.bO', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:58', '2026-12-20 05:13:58'),
(53, 'Lê Anh Thư', '030240240145', '030240240145@stl.test', NULL, '$2y$12$8ZhYesbZp8HO2FqszghXEeYtCmreVTlFiuuRvAfQ0U4f9rSnc1xk6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(54, 'Nguyễn Thị Minh Thư', '030240240149', '030240240149@stl.test', NULL, '$2y$12$ENiGzpMlcgklmOjaUNFIuuJ7g.mrCN3iNpaVWKDDhx4N/WVPFZJrG', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(55, 'Phạm Anh Thư', '030240240150', '030240240150@stl.test', NULL, '$2y$12$9/ym69BeeNDRaRTN4i8MoO6aYNGt/nReuEJQn3DdFZM2aWAVwQJZi', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(56, 'Trần Anh Thư', '030240240152', '030240240152@stl.test', NULL, '$2y$12$WuHnhYRu8NFo6TY2T7YNzO3LwC0wF1PSYxln/Fpvtc/7PJF7qmjoK', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(57, 'Trần Thị Minh Thư', '030240240154', '030240240154@stl.test', NULL, '$2y$12$cJtJmEzktWgvwmVr8JzR4.QrWQzdExLW4hEn.kF.NVwh2MQ/o78b6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:13:59', '2026-12-20 05:13:59'),
(58, 'Huỳnh Thị Bích Thương', '030240240155', '030240240155@stl.test', NULL, '$2y$12$gT1AaR4qg7bz0E4oisPF2OFtE6ffr8ehvVbQ2cS9CUtESwX0VzfH.', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(59, 'Nguyễn Hoài Thương', '030240240156', '030240240156@stl.test', NULL, '$2y$12$WChAuye57dAmFX.3DyUHvu7XrP9XyZ7lueGExkCDvpzZWhtMcv3xq', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(60, 'Đặng Thị Thu Tình', '030240240159', '030240240159@stl.test', NULL, '$2y$12$AQGCGRFoLylrASOcxJUjke4VZT7ZTlkGmPh2rqOQPkqvFBnQBD71y', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(61, 'Trần Thị Bích Trâm', '030240240165', '030240240165@stl.test', NULL, '$2y$12$KRbOqsXIBfreT8lWeaCJvunBuvWd4BlFDMt42Qky2SGoDLHLrGgN2', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:00', '2026-12-20 05:14:00'),
(62, 'Trần Thị Thùy Trâm', '030241250184', '030241250184@stl.test', NULL, '$2y$12$lQtPzDVjm50vIA6JtgxCMOdt1OzAltI2cxk9zspSKZfNhrrG9icJa', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(63, 'Lê Huyền Trân', '030240240166', '030240240166@stl.test', NULL, '$2y$12$vka8LB7BNXAvg9WD87BVje2.ZdH3QlNW8/PNt3BpNhZU8hqkbPKWi', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(64, 'Trương Ngọc Trân', '030240240168', '030240240168@stl.test', NULL, '$2y$12$JTcHy5cV9KTprn4VIaQ6zOMKPHTciPQLV4mJ2nngGfEEsWeITrrlW', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(65, 'Nguyễn Thị Phương Trinh', '030240240169', '030240240169@stl.test', NULL, '$2y$12$tEOEVKZvygy47mXicBP55O0jvxtUGlyEsBzOCKg9AS5shGN24HpSO', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:01', '2026-12-20 05:14:01'),
(66, 'Võ Thị Thanh Tuyền', '030240240172', '030240240172@stl.test', NULL, '$2y$12$9qLLDFo2cNsFg0tJxL6lTu16rI/Df8joISpKHb6DLC7/DeimlhPHy', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(67, 'Nguyễn Thị Thanh Tuyến', '030240240173', '030240240173@stl.test', NULL, '$2y$12$xe2slD5n9nfPgjjIavAmD.Hs5Cs58SIbtNtAR5bsvmowE6kyOHG0.', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(68, 'Nguyễn Thị Thanh Vy', '030240240183', '030240240183@stl.test', NULL, '$2y$12$L/ggUqEoYrzKsL1DNOdIo./EFVwjEuwL4hTCGi5LWHXF9aCGqhmL6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(69, 'Nguyễn Thị Kim Xuyến', '030240240185', '030240240185@stl.test', NULL, '$2y$12$OB1fLH66y0Yyp09Btbo8o.tFjjD7.oO/JGxI1oVyognVbrNNw1WUy', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(70, 'Ngô Thị Hải Yến', '030240240190', '030240240190@stl.test', NULL, '$2y$12$0z1I7uaYP6ShZ.iYzDGk8.QZg1j1HlwkVStUtD4k6HO6rthsVjkPK', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:02', '2026-12-20 05:14:02'),
(71, 'Phạm Thị Kim Ý', '030240240187', '030240240187@stl.test', NULL, '$2y$12$oeuHFX.DuPnsBDWS/ACDUe.gmzbBqNNI6nT0wMXI5FElNx7VOotZ6', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:14:03', '2026-12-20 05:14:03'),
(72, 'Nguyễn Lan', 'qa1220194228', 'qa1220194228@example.test', NULL, '$2y$12$GdsNhwb8DB502uDe4KwTIuAoXVwnaiuF1A9cpgINTK7DJO9yqU7BC', 'student', 'active', 0, NULL, NULL, '2026-12-20 05:42:29', '2026-12-20 05:42:29');

--
-- Constraints for dumped tables
--

--
-- Constraints for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD CONSTRAINT `audit_logs_actor_id_foreign` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `certificate_requests`
--
ALTER TABLE `certificate_requests`
  ADD CONSTRAINT `certificate_requests_student_id_foreign` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `course_results`
--
ALTER TABLE `course_results`
  ADD CONSTRAINT `course_results_course_id_foreign` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_results_student_id_foreign` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `course_sections`
--
ALTER TABLE `course_sections`
  ADD CONSTRAINT `course_sections_course_id_foreign` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_sections_term_id_foreign` FOREIGN KEY (`term_id`) REFERENCES `terms` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `invoices`
--
ALTER TABLE `invoices`
  ADD CONSTRAINT `invoices_student_id_foreign` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `invoices_term_id_foreign` FOREIGN KEY (`term_id`) REFERENCES `terms` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_invoice_id_foreign` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `prerequisites`
--
ALTER TABLE `prerequisites`
  ADD CONSTRAINT `prerequisites_course_id_foreign` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `prerequisites_required_course_id_foreign` FOREIGN KEY (`required_course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `refunds`
--
ALTER TABLE `refunds`
  ADD CONSTRAINT `refunds_payment_id_foreign` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `registrations`
--
ALTER TABLE `registrations`
  ADD CONSTRAINT `registrations_section_id_foreign` FOREIGN KEY (`section_id`) REFERENCES `course_sections` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `registrations_student_id_foreign` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `students`
--
ALTER TABLE `students`
  ADD CONSTRAINT `students_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
