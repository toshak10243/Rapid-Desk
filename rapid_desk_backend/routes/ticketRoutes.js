const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const fs = require('fs');

// 🔥 IMPORT ALL CONTROLLERS (IMPORTANT)
const { 
  createTicket, 
  getMyTickets, 
  getPendingRating, 
  submitRating,
  getAllPendingReviews
} = require('../controllers/ticketController');

const authMiddleware = require('../middlewares/authMiddleware');


// 🔥 MULTER CONFIG
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        const dir = 'uploads/tickets';
        if (!fs.existsSync(dir)) {
            fs.mkdirSync(dir, { recursive: true });
        }
        cb(null, dir);
    },
    filename: (req, file, cb) => {
        const userId = req.user ? req.user.id : '0';
        const userName = req.user && req.user.username ? req.user.username : 'user';

        const type = file.fieldname; 
        const timestamp = Date.now();
        const ext = path.extname(file.originalname);

        const finalFileName = `${userId}_${userName}_${type}_${timestamp}${ext}`;
        cb(null, finalFileName);
    }
});

const upload = multer({
    storage,
    limits: {
        fileSize: 1024 * 1024 * 1024 // 1GB
    }
});

const cpUpload = upload.fields([
    { name: 'image', maxCount: 1 },
    { name: 'video', maxCount: 1 },
    { name: 'audio', maxCount: 1 }
]);


// 🎟️ ================= ROUTES =================

// 🔹 1. CREATE TICKET
router.post('/create', authMiddleware, cpUpload, createTicket);

// 🔹 2. GET MY TICKETS
router.get('/my-tickets', authMiddleware, getMyTickets);
router.get(
    '/pending-reviews',
    authMiddleware,getAllPendingReviews
);

// 🔥 3. GET PENDING RATING (Popup ke liye)
router.get('/pending-rating', authMiddleware, getPendingRating);

// 🔥 4. SUBMIT RATING
router.post('/submit-rating', authMiddleware, submitRating);


module.exports = router;