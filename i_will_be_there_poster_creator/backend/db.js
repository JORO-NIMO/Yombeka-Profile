const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgres://postgres:postgres@localhost:5432/posters_db',
});

module.exports = {
  query: (text, params) => pool.query(text, params),
  pool,
};
