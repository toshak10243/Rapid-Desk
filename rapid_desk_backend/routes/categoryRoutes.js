const express = require('express');
const router = express.Router();

const {
  getCategories,
  getSubCategoriesByCategory,
  getHodByCategory
} = require('../controllers/categoryController');

router.get('/', getCategories);
router.get('/:id/subcategories', getSubCategoriesByCategory);
router.get('/:id/hod', getHodByCategory);

module.exports = router;