module.exports = {
  development: {
    username: process.env.DB_USER || 'whaticket',
    password: process.env.DB_PASS || 'whaticketdb',
    database: process.env.DB_NAME || 'whaticket',
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    dialect: process.env.DB_DIALECT || 'postgres'
  },
  test: {
    username: process.env.DB_USER || 'whaticket',
    password: process.env.DB_PASS || 'whaticketdb',
    database: process.env.DB_NAME || 'whaticket_test',
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    dialect: process.env.DB_DIALECT || 'postgres'
  },
  production: {
    username: process.env.DB_USER,
    password: process.env.DB_PASS,
    database: process.env.DB_NAME,
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    dialect: process.env.DB_DIALECT || 'postgres'
  }
};
