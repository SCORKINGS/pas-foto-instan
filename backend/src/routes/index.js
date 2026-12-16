const router = require('express').Router();
const pool = require('../config/db');
const photo = require('../controllers/photoController');
const { singlePhoto } = require('../middleware/upload');
const { ok } = require('../utils/response');

const h = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);

router.get(
  '/health',
  h(async (req, res) => {
    await pool.query('SELECT 1');
    ok(
      res,
      {
        status: 'ok',
        database: 'connected',
        timestamp: new Date().toISOString(),
      },
      'Backend aktif'
    );
  })
);

router.post('/photos', singlePhoto, h(photo.upload));
router.get('/photos', h(photo.list));
router.get('/photos/:id', h(photo.get));
router.put('/photos/:id', singlePhoto, h(photo.update));
router.delete('/photos/:id', h(photo.remove));

module.exports = router;
