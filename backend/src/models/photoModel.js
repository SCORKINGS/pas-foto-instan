const pool = require('../config/db');

const COLS =
  'id, file_name, file_path, photo_url, background_color, photo_size, width, height, file_size, created_at, updated_at';

exports.create = async (d) => {
  const [r] = await pool.execute(
    `INSERT INTO photos (file_name, file_path, photo_url, background_color, photo_size, width, height, file_size)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      d.file_name,
      d.file_path,
      d.photo_url,
      d.background_color,
      d.photo_size,
      d.width,
      d.height,
      d.file_size,
    ]
  );
  return exports.findById(r.insertId);
};

exports.findAll = async () =>
  (await pool.execute(`SELECT ${COLS} FROM photos ORDER BY id DESC`))[0];

exports.findById = async (id) =>
  (await pool.execute(`SELECT ${COLS} FROM photos WHERE id = ?`, [id]))[0][0] ||
  null;

exports.update = async (id, d) => {
  const keys = Object.keys(d);
  if (keys.length) {
    await pool.execute(
      `UPDATE photos SET ${keys.map((k) => `${k} = ?`).join(', ')} WHERE id = ?`,
      [...keys.map((k) => d[k]), id]
    );
  }
  return exports.findById(id);
};

exports.remove = async (id) =>
  (await pool.execute('DELETE FROM photos WHERE id = ?', [id]))[0].affectedRows;
