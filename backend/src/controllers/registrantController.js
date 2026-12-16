const registrantModel = require('../models/registrantModel');
const service = require('../services/registrantService');
const { parseId, validateRegistrant } = require('../utils/validators');
const { ok, created } = require('../utils/response');

exports.create = async (req, res) => created(res, await registrantModel.create(validateRegistrant(req.body)), 'Registrant berhasil dibuat');
exports.list = async (req, res) => ok(res, await registrantModel.findAll(), 'Daftar registrant berhasil diambil');
exports.get = async (req, res) => ok(res, await service.get(parseId(req.params.id)), 'Detail registrant berhasil diambil');
exports.update = async (req, res) => {
  const id = parseId(req.params.id);
  ok(res, await service.update(id, validateRegistrant(req.body)), 'Registrant berhasil diperbarui');
};
exports.remove = async (req, res) => {
  const result = await service.remove(parseId(req.params.id));
  ok(res, result, 'Registrant dan seluruh fotonya berhasil dihapus');
};
