const db = require('../config/db');

// GET ALL CATEGORIES
exports.getCategories = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT id, name, image, icon, description
       FROM categories
       WHERE is_active = 1
       ORDER BY name ASC`
    );

    return res.status(200).json({
      success: true,
      message: "Categories fetched successfully",
      data: rows
    });
  } catch (error) {
    console.error("getCategories Error:", error);
    return res.status(500).json({
      success: false,
      message: "Failed to fetch categories"
    });
  }
};

// GET SUBCATEGORIES BY CATEGORY ID
exports.getSubCategoriesByCategory = async (req, res) => {
  try {
    const { id } = req.params;

    if (!id) {
      return res.status(400).json({
        success: false,
        message: "Category id is required"
      });
    }

    const [category] = await db.query(
      `SELECT id, name
       FROM categories
       WHERE id = ? AND is_active = 1`,
      [id]
    );

    if (category.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Category not found"
      });
    }

    const [rows] = await db.query(
      `SELECT id, category_id, name, description
       FROM sub_categories
       WHERE category_id = ? AND is_active = 1
       ORDER BY name ASC`,
      [id]
    );

    return res.status(200).json({
      success: true,
      message: "Sub categories fetched successfully",
      data: rows
    });
  } catch (error) {
    console.error("getSubCategoriesByCategory Error:", error);
    return res.status(500).json({
      success: false,
      message: "Failed to fetch sub categories"
    });
  }
};

// GET HOD BY CATEGORY ID
exports.getHodByCategory = async (req, res) => {
  try {
    const { id } = req.params;

    if (!id) {
      return res.status(400).json({
        success: false,
        message: "Category id is required"
      });
    }

    const [rows] = await db.query(
      `SELECT 
          u.id,
          u.username,
          u.email,
          u.phone,
          u.role
       FROM category_hod ch
       INNER JOIN users u ON ch.user_id = u.id
       INNER JOIN categories c ON ch.category_id = c.id
       WHERE ch.category_id = ? AND c.is_active = 1
       LIMIT 1`,
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "HOD not found for this category"
      });
    }

    return res.status(200).json({
      success: true,
      message: "HOD fetched successfully",
      data: rows[0]
    });
  } catch (error) {
    console.error("getHodByCategory Error:", error);
    return res.status(500).json({
      success: false,
      message: "Failed to fetch HOD"
    });
  }
};