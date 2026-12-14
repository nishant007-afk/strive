import mysql from 'mysql2/promise';

for (const key of ['DB_HOST', 'DB_USER', 'DB_PASSWORD', 'DB_NAME']) {
  if (!process.env[key]) throw new Error('Missing ' + key + ' env var (see proxy-db README/.env.example)');
}

const conn = await mysql.createConnection({
  host: process.env.DB_HOST || '',
  port: Number(process.env.DB_PORT || 0),
  user: process.env.DB_USER || '',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || '',
  ssl: { rejectUnauthorized: false },
});

await conn.query(`CREATE TABLE IF NOT EXISTS users (
  id CHAR(36) PRIMARY KEY,
  email VARCHAR(190) NOT NULL UNIQUE,
  pw_hash VARCHAR(128) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)`);
await conn.query(`CREATE TABLE IF NOT EXISTS snapshots (
  user_id CHAR(36) PRIMARY KEY,
  data MEDIUMTEXT NOT NULL,
  rev INT NOT NULL DEFAULT 1,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_snap_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
)`);
const [t] = await conn.query('SHOW TABLES');
console.log('TABLES:', JSON.stringify(t));
await conn.end();
