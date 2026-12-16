const router = require('express').Router();
const pool = require('../config/db');
const reg = require('../controllers/registrantController');
const photo = require('../controllers/photoController');
const { singlePhoto } = require('../middleware/upload');
const { ok } = require('../utils/response');

const h = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

router.get('/health', h(async (req, res) => {
  await pool.query('SELECT 1');
  ok(res, { status: 'ok', database: 'connected', timestamp: new Date().toISOString() }, 'Backend aktif');
}));

router.post('/registrants', h(reg.create));
router.get('/registrants', h(reg.list));
router.get('/registrants/:id', h(reg.get));
router.put('/registrants/:id', h(reg.update));
router.delete('/registrants/:id', h(reg.remove));

router.post('/registrants/:id/photos', singlePhoto, h(photo.upload));
router.get('/registrants/:id/photos', h(photo.listByRegistrant));
router.get('/photos/:id', h(photo.get));
router.put('/photos/:id', singlePhoto, h(photo.update));
router.delete('/photos/:id', h(photo.remove));

module.exports = router;
