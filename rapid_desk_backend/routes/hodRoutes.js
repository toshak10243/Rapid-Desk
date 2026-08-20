const express = require('express');
const router = express.Router();
const hodController = require('../controllers/hodController');
const authMiddleware = require('../middlewares/authMiddleware');

// 👷 --- WORKER MANAGEMENT ---

// 🔹 Get all workers for HOD department (With active task count)
router.get('/workers', authMiddleware, hodController.getWorkers);

// 🔹 Register a new worker
router.post('/add-worker', authMiddleware, hodController.addWorker);


// 🎫 --- TICKET MANAGEMENT ---

// 🔹 Get all tickets for HOD department (List View)
router.get('/tickets', authMiddleware, hodController.getDepartmentTickets);

// 🔹 Update Ticket (Assign Worker, Change Status, Add Remarks)
// Iska use "View Full Ticket" wale modal mein hoga
router.put('/update-ticket', authMiddleware, hodController.updateTicketAssignment);
router.get('/reviews', authMiddleware, hodController.getDepartmentReviews);

router.get('/profile', authMiddleware, hodController.getProfile);
router.put('/change-password', authMiddleware, hodController.changePassword);
router.get('/stats', authMiddleware, hodController.getDashboardStats);


module.exports = router;