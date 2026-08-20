const db = require('../config/db');

/**
 * Execute queries inside a transaction
 * MNC Level Utility
 */
exports.executeTransaction = async (callback) => {
  const connection = await db.getConnection();

  try {
    await connection.beginTransaction();

    const result = await callback(connection);

    await connection.commit();

    return result;

  } catch (error) {
    await connection.rollback();
    throw error;

  } finally {
    connection.release();
  }
};