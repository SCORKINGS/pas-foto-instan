CREATE TABLE IF NOT EXISTS photos (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  file_name        VARCHAR(255) NOT NULL,
  file_path        VARCHAR(500) NOT NULL,
  photo_url        VARCHAR(500) NOT NULL,
  background_color VARCHAR(10)  NOT NULL,
  photo_size       VARCHAR(20)  NOT NULL,
  width            INT UNSIGNED NOT NULL,
  height           INT UNSIGNED NOT NULL,
  file_size        BIGINT UNSIGNED NOT NULL,
  created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_photos_file_name (file_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
