const express = require("express");
const router = express.Router();
const adminController = require("../controllers/adminController");
const authMiddleware = require("../middlewares/authMiddleware");
const upload = require("../middlewares/upload"); 

// Admin Guard logic
const adminOnly = (req, res, next) => {
    if (req.user && req.user.role === 'ADMIN') {
        next();
    } else {
        return res.status(403).json({ success: false, message: 'Access Denied: Admin Only' });
    }
};

// --- 📊 Dashboard Stats ---
router.get("/stats", authMiddleware, adminOnly, adminController.getAdminStats);
router.get("/recent-tickets", authMiddleware, adminOnly, adminController.getRecentTickets);
router.get("/tickets-by-status", authMiddleware, adminOnly, adminController.getTicketsByStatus);
router.get("/category-workload", authMiddleware, adminOnly, adminController.getCategoryWorkload);
router.get("/hod-workload", authMiddleware, adminOnly, adminController.getHodWorkload);

// --- 📂 Category Management ---
router.get("/categories", authMiddleware, adminOnly, adminController.getAllCategories);

router.post(
    "/create-category", 
    authMiddleware, 
    adminOnly, 
    upload.single('image'), 
    adminController.createCategory
);

router.delete("/category/:id", authMiddleware, adminOnly, adminController.deleteCategory);
router.put("/category/:id", authMiddleware, adminOnly, upload.single('image'), adminController.updateCategory);

// --- 📂 Sub-Category Management ---
router.get("/sub-categories/:categoryId", authMiddleware, adminController.getSubCategories);
router.post("/create-sub-category", authMiddleware, adminOnly, adminController.createSubCategory);
router.put("/sub-category/:id", authMiddleware, adminOnly, adminController.updateSubCategory);
router.delete("/sub-category/:id", authMiddleware, adminOnly, adminController.deleteSubCategory);

// --- 🎓 HOD Management ---
router.get("/hods", authMiddleware, adminOnly, adminController.getAllHods);

router.post(
    "/create-hod", 
    authMiddleware, 
    adminOnly, 
    upload.single('profile_image'), 
    adminController.createHod
);

router.delete("/hod/:id", authMiddleware, adminOnly, adminController.deleteHod);

// --- 🎫 Global Tickets Monitoring & Advanced Search ---
// 1. Basic List
router.get("/all-tickets", authMiddleware, adminOnly, adminController.getGlobalTickets);

// 2. 🔥 NEW: Advanced Search with Filters (Red Badge list ke liye)
router.get("/search-tickets", authMiddleware, adminOnly, adminController.searchTickets);

// 3. 🔥 NEW: Full Ticket Detail Lookup (Kundli nikalne ke liye)
router.get("/ticket/:id", authMiddleware, adminOnly, adminController.getTicketDetails);

// 4. 🔥 NEW: Dynamic Dropdown Filters
router.get("/ticket-filters", authMiddleware, adminOnly, adminController.getTicketFilterOptions);

// --- 👥 User Management ---
router.get("/users", authMiddleware, adminOnly, adminController.getAllUsers);
router.delete("/user/:id", authMiddleware, adminOnly, adminController.deleteUser);

// --- 🔐 Profile & Security Routes ---
router.get("/profile", authMiddleware, adminOnly, adminController.getAdminProfile);
router.put("/update-profile", authMiddleware, adminOnly, upload.single('profile_image'), adminController.updateAdminProfile);
router.put("/change-password", authMiddleware, adminOnly, adminController.changeAdminPassword);

// --- 📍 Location & QR Management ---
router.get("/locations", authMiddleware, adminController.getAllLocations);
router.post("/add-location", authMiddleware, adminOnly, adminController.addLocation);
router.delete("/location/:id", authMiddleware, adminOnly, adminController.deleteLocation);

// --- 📄 PDF & Scan ---
router.get("/generate-pdf/:id", authMiddleware, adminOnly, adminController.generateLocationPDF);
router.get("/scan/:token", authMiddleware, adminController.getLocationByToken);

module.exports = router;