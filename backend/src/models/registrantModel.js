const pool = require('../config/db');

const COLS = 'id, full_name, phone, created_at, updated_at';

exports.create = async ({ full_name, phone }) => {
  const [r] = await pool.execute('INSERT INTO registrants (full_name, phone) VALUES (?, ?)', [full_name, phone]);
  return exports.findById(r.insertId);
};
exports.findAll = async () => (await pool.query(`SELECT ${COLS} FROM registrants ORDER BY id DESC`))[0];
exports.findById = async (id) => (await pool.execute(`SELECT ${COLS} FROM registrants WHERE id = ?`, [id]))[0][0] || null;
exports.update = async (id, { full_name, phone }) => {
  await pool.execute('UPDATE registrants SET full_name = ?, phone = ? WHERE id = ?', [full_name, phone, id]);
  return exports.findById(id);
};
exports.remove = async (id) => (await pool.execute('DELETE FROM registrants WHERE id = ?', [id]))[0].affectedRows;
