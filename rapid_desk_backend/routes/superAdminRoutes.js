const express = require("express");
const router = express.Router();
const superAdminController = require("../controllers/superAdminController");
const authMiddleware = require("../middlewares/authMiddleware");

// Super Admin Guard logic (same pattern as adminOnly)
const superAdminOnly = (req, res, next) => {
    if (req.user && req.user.role === 'SUPER_ADMIN') {
        next();
    } else {
        return res.status(403).json({ success: false, message: 'Access Denied: Super Admin Only' });
    }
};

// --- 📊 Dashboard ---
router.get("/dashboard", authMiddleware, superAdminOnly, superAdminController.getDashboard);

// --- 👑 Admin Monitoring ---
router.get("/admins", authMiddleware, superAdminOnly, superAdminController.getAllAdmins);
router.get("/admin/:id", authMiddleware, superAdminOnly, superAdminController.getAdminDetails);

// --- 🎫 Global Tickets ---
router.get("/tickets", authMiddleware, superAdminOnly, superAdminController.getGlobalTickets);

// --- 🔍 Search APIs ---
router.get("/search-admin", authMiddleware, superAdminOnly, superAdminController.searchAdmin);
router.get("/search-user", authMiddleware, superAdminOnly, superAdminController.searchUser);
router.get("/search-ticket", authMiddleware, superAdminOnly, superAdminController.searchTicket);
router.get("/search-category", authMiddleware, superAdminOnly, superAdminController.searchCategory);
router.get("/search-location", authMiddleware, superAdminOnly, superAdminController.searchLocation);

// --- 📈 Analytics ---
router.get("/analytics/ticket-trend", authMiddleware, superAdminOnly, superAdminController.getTicketTrend);
router.get("/analytics/category-distribution", authMiddleware, superAdminOnly, superAdminController.getCategoryDistribution);
router.get("/analytics/top-categories", authMiddleware, superAdminOnly, superAdminController.getTopCategories);
router.get("/analytics/top-hod", authMiddleware, superAdminOnly, superAdminController.getTopHods);
router.get("/analytics/top-workers", authMiddleware, superAdminOnly, superAdminController.getTopWorkers);
router.get("/analytics/resolution-time", authMiddleware, superAdminOnly, superAdminController.getResolutionTime);
router.get("/analytics/monthly-statistics", authMiddleware, superAdminOnly, superAdminController.getMonthlyStatistics);

// --- 👤 Profile & Security ---
router.get("/profile", authMiddleware, superAdminOnly, superAdminController.getProfile);
router.put("/change-password", authMiddleware, superAdminOnly, superAdminController.changePassword);

// --- ⚙️ Settings ---
router.get("/settings", authMiddleware, superAdminOnly, superAdminController.getSettings);

module.exports = router;