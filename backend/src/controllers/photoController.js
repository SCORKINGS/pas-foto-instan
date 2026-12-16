const service = require('../services/photoService');
const { parseId } = require('../utils/validators');
const { ok, created } = require('../utils/response');

exports.upload = async (req, res) =>
  created(res, await service.upload(parseId(req.params.id, 'ID registrant'), req.body, req.file), 'Foto berhasil diunggah');
exports.listByRegistrant = async (req, res) =>
  ok(res, await service.listByRegistrant(parseId(req.params.id, 'ID registrant')), 'Riwayat foto berhasil diambil');
exports.get = async (req, res) => ok(res, await service.get(parseId(req.params.id, 'ID foto')), 'Detail foto berhasil diambil');
exports.update = async (req, res) =>
  ok(res, await service.update(parseId(req.params.id, 'ID foto'), req.body, req.file), 'Foto berhasil diperbarui');
exports.remove = async (req, res) => {
  await service.remove(parseId(req.params.id, 'ID foto'));
  ok(res, null, 'Foto berhasil dihapus');
};
