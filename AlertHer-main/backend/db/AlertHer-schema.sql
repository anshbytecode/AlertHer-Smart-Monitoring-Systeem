-- AlertHer MySQL initialization script

CREATE DATABASE IF NOT EXISTS `AlertHer`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `AlertHer`;

CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(150) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(50) NOT NULL UNIQUE,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `locations` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `user_id` BIGINT NOT NULL,
  `latitude` DOUBLE NOT NULL,
  `longitude` DOUBLE NOT NULL,
  `timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `sos_alerts` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `user_id` BIGINT NOT NULL,
  `message` TEXT,
  `latitude` DOUBLE NOT NULL,
  `longitude` DOUBLE NOT NULL,
  `status` VARCHAR(50) NOT NULL DEFAULT 'TRIGGERED',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `danger_zones` (
  `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100),
  `latitude` DOUBLE,
  `longitude` DOUBLE,
  `radius` DOUBLE,
  `risk_level` VARCHAR(10)
) ENGINE=InnoDB;

INSERT INTO `users` (`name`, `email`, `password`, `phone`)
VALUES ('Sidhhi', 'siddhi@gmail.com', 'password123', '+911234567890')
ON DUPLICATE KEY UPDATE `email` = `email`;

INSERT INTO `locations` (`user_id`, `latitude`, `longitude`)
VALUES (1, 18.5204, 73.8567);

INSERT INTO `danger_zones` (`name`, `latitude`, `longitude`, `radius`, `risk_level`)
VALUES ('Dark Area Pune', 18.5204, 73.8567, 500, 'HIGH');

INSERT INTO `sos_alerts` (`user_id`, `message`, `latitude`, `longitude`, `status`)
VALUES (1, 'I feel unsafe', 18.52, 73.85, 'TRIGGERED');

-- Example queries
SELECT *
FROM `locations`
WHERE `user_id` = 1
ORDER BY `timestamp` DESC
LIMIT 1;

SELECT u.`name`, s.`message`, s.`status`, s.`created_at`
FROM `sos_alerts` s
JOIN `users` u ON s.`user_id` = u.`id`;

SELECT * FROM `danger_zones`;

SELECT `latitude`, `longitude`, `timestamp`
FROM `locations`
WHERE `user_id` = 1
ORDER BY `timestamp` DESC;

SELECT dz.`name`, dz.`risk_level`
FROM `danger_zones` dz
WHERE (
    6371000 * acos(
        cos(radians(18.5204)) * cos(radians(dz.`latitude`)) *
        cos(radians(dz.`longitude`) - radians(73.8567)) +
        sin(radians(18.5204)) * sin(radians(dz.`latitude`))
    )
) <= dz.`radius`;

SELECT 
    u.`name`,
    CASE 
        WHEN dz.`id` IS NOT NULL THEN 'HIGH RISK'
        ELSE 'SAFE'
    END AS `status`
FROM `users` u
LEFT JOIN `danger_zones` dz
ON (
    6371000 * acos(
        cos(radians(18.5204)) * cos(radians(dz.`latitude`)) *
        cos(radians(dz.`longitude`) - radians(73.8567)) +
        sin(radians(18.5204)) * sin(radians(dz.`latitude`))
    )
) <= dz.`radius`
WHERE u.`id` = 1;

SELECT 
    u.`name`,
    l.`latitude`,
    l.`longitude`,
    CASE 
        WHEN dz.`id` IS NOT NULL THEN '⚠️ DANGER ZONE'
        ELSE 'SAFE'
    END AS `safety_status`
FROM `users` u
JOIN `locations` l ON u.`id` = l.`user_id`
LEFT JOIN `danger_zones` dz
ON (
    6371000 * acos(
        cos(radians(l.`latitude`)) * cos(radians(dz.`latitude`)) *
        cos(radians(dz.`longitude`) - radians(l.`longitude`)) +
        sin(radians(l.`latitude`)) * sin(radians(dz.`latitude`))
    )
) <= dz.`radius`
WHERE u.`id` = 1
ORDER BY l.`timestamp` DESC
LIMIT 1;

SELECT `user_id`, COUNT(*) AS `total_alerts`
FROM `sos_alerts`
GROUP BY `user_id`;
