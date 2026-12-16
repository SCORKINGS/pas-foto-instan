CREATE TABLE IF NOT EXISTS registrants (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name  VARCHAR(100) NOT NULL,
  phone      VARCHAR(20)  NULL,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS photos (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  registrant_id    INT UNSIGNED NOT NULL,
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
  UNIQUE KEY uq_photos_file_name (file_name),
  KEY idx_photos_registrant (registrant_id),
  CONSTRAINT fk_photos_registrant FOREIGN KEY (registrant_id)
    REFERENCES registrants (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
