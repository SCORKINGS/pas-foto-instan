const service = require('../services/photoService');
const { parseId } = require('../utils/validators');
const { ok, created } = require('../utils/response');

const requestBaseUrl = (req) => {
  const host = req.get('host');
  return host ? `${req.protocol}://${host}` : undefined;
};

exports.upload = async (req, res) =>
  created(
    res,
    await service.upload(req.body, req.file, requestBaseUrl(req)),
    'Foto berhasil diunggah'
  );

exports.list = async (req, res) =>
  ok(res, await service.list(), 'Riwayat foto berhasil diambil');

exports.get = async (req, res) =>
  ok(
    res,
    await service.get(parseId(req.params.id, 'ID foto')),
    'Detail foto berhasil diambil'
  );

exports.update = async (req, res) =>
  ok(
    res,
    await service.update(
      parseId(req.params.id, 'ID foto'),
      req.body,
      req.file,
      requestBaseUrl(req)
    ),
    'Foto berhasil diperbarui'
  );

exports.remove = async (req, res) => {
  await service.remove(parseId(req.params.id, 'ID foto'));
  ok(res, null, 'Foto berhasil dihapus');
};
