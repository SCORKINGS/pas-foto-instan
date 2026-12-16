const multer = require('multer');
const config = require('../config');
const { badRequest, tooLarge } = require('../utils/errors');

const uploader = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: config.upload.maxFileSizeBytes, files: 1, fields: 10 },
  fileFilter: (req, file, cb) => {
    if (!['image/jpeg', 'image/jpg', 'image/pjpeg'].includes(file.mimetype)) {
      return cb(badRequest('File harus berformat JPG/JPEG (Content-Type image/jpeg)'));
    }
    cb(null, true);
  },
});

// Membungkus multer agar error-nya dipetakan ke status code yang tepat.
exports.singlePhoto = (req, res, next) => {
  uploader.single('photo')(req, res, (err) => {
    if (!err) return next();
    if (err.code === 'LIMIT_FILE_SIZE') {
      return next(tooLarge(`Ukuran file melebihi batas ${config.upload.maxFileSizeBytes / 1024 / 1024} MB`));
    }
    if (err instanceof multer.MulterError) return next(badRequest('Upload tidak valid: periksa field "photo" dan format multipart/form-data'));
    next(err);
  });
};
