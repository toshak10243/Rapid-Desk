const express = require('express');
const router = express.Router();
const upload = require('../middlewares/upload');
const authMiddleware = require('../middlewares/authMiddleware');
const authController = require('../controllers/authController');
const { getProfile, changePassword } = require('../controllers/authController');

// Signup
router.post('/verify-signup-otp', upload.single('profile_image'), authController.verifySignupOtp);

// Login
router.post('/login', authController.login);

// Signup OTP
router.post('/send-signup-otp', authController.sendSignupOtp);

// Forgot Password
router.post('/send-reset-otp', authController.sendResetOtp);
router.post('/verify-reset-otp', authController.verifyResetOtp);
router.post('/reset-password', authController.resetPassword);

// Profile
router.get('/profile', authMiddleware, getProfile);

// Change Password
router.post('/change-password', authMiddleware, changePassword);

module.exports = router;