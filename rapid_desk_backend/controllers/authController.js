/**
 * Auth Controller
 * Handles Forgot Password Flow (MNC Level)
 */

const db = require('../config/db');
const sendEmail = require('../config/mailer');
/**
 * Invalidate all previous active OTPs for a user
 */
async function invalidateOldOtps(email) {
  await db.query(
    `UPDATE otp_verification 
     SET is_used = 1 
     WHERE email = ? AND is_used = 0`,
    [email]
  );
}
const bcrypt = require('bcrypt');
const fs = require('fs');


// ==========================
// SEND RESET OTP (Real Email Integrated)
// ==========================
exports.sendResetOtp = async (req, res) => {
  try {
    const { email } = req.body;

    if (!email) {
      return res.status(400).json({
        success: false,
        message: "Email is required"
      });
    }

    // 1. Check if user exists
    const [user] = await db.query(
      "SELECT id FROM users WHERE email = ?",
      [email]
    );

    if (user.length === 0) {
      return res.status(404).json({
        success: false,
        message: "Email not registered"
      });
    }

    // 2. Invalidate old OTPs
    await invalidateOldOtps(email);

    // 3. Generate New OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const expiry = new Date(Date.now() + 5 * 60 * 1000); // 5 min

    // 4. Save OTP to DB
    await db.query(
      `INSERT INTO otp_verification (email, otp, expires_at)
       VALUES (?, ?, ?)`,
      [email, otp, expiry]
    );

    // 🔥 5. SEND REAL EMAIL
    // Yahan hum "Password Reset" wala subject bhej rahe hain
    const emailSent = await sendEmail(email, "Rapid Desk - Password Reset OTP", otp);

    if (!emailSent) {
      return res.status(500).json({ 
        success: false, 
        message: "OTP generated but email delivery failed." 
      });
    }

    console.log(`[RESET OTP SENT] to ${email}: ${otp}`);

    return res.json({
      success: true,
      message: "Reset OTP sent successfully to your email"
    });

  } catch (error) {
    console.error("sendResetOtp Error:", error);
    return res.status(500).json({
      success: false,
      message: "Server error"
    });
  }
};
// ==========================
// VERIFY OTP (UPDATED)
// ==========================
exports.verifyResetOtp = async (req, res) => {
  try {
    const { email, otp } = req.body;

    if (!email || !otp) {
      return res.status(400).json({
        success: false,
        message: "Email and OTP required"
      });
    }

const [rows] = await db.query(
  `SELECT * FROM otp_verification 
   WHERE email = ?
   AND otp = ?
   AND is_used = 0
   AND expires_at > NOW()
   ORDER BY id DESC LIMIT 1`,
  [email, otp]
);

if (rows.length === 0) {
  return res.status(400).json({
    success: false,
    message: "Invalid or expired OTP"
  });
}

    const record = rows[0];

    // Mark OTP as used
    await db.query(
      "UPDATE otp_verification SET is_used=1 WHERE id=?",
      [record.id]
    );

    // Future: JWT token generate kar sakte hai
    return res.json({
      success: true,
      message: "OTP verified successfully. You can now reset your password."
    });

  } catch (error) {
    console.error("verifyResetOtp Error:", error);
    return res.status(500).json({
      success: false,
      message: "Server error"
    });
  }
};

// ==========================
// RESET PASSWORD (UPDATED)
// ==========================
exports.resetPassword = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: "Missing data"
      });
    }

    /**
     * 🔥 SECURITY CHECK (VERY IMPORTANT)
     * Ensure OTP was verified before allowing password reset
     */
const [otpCheck] = await db.query(
  `SELECT id FROM otp_verification 
   WHERE email = ?
   AND is_used = 1
   AND expires_at > NOW()
   ORDER BY id DESC LIMIT 1`,
  [email]
);
    if (otpCheck.length === 0) {
      return res.status(403).json({
        success: false,
        message: "Unauthorized! Please verify your OTP first."
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Update password
    await db.query(
      "UPDATE users SET password=? WHERE email=?",
      [hashedPassword, email]
    );

    return res.json({
      success: true,
      message: "Password updated successfully"
    });

  } catch (error) {
    console.error("resetPassword Error:", error);
    return res.status(500).json({
      success: false,
      message: "Server error"
    });
  }
};
/**
 * ==========================
 * SIGNUP API
 * ==========================
 */
exports.signup = async (req, res) => {
  try {
    const {
      username,
      email,
      phone,
      password,
      full_name,
      department,
      designation,
      floor_number,
      cabin_number
    } = req.body;

    if (!username || !email || !phone || !password) {
      return res.status(400).json({
        success: false,
        message: "Required fields missing"
      });
    }

    // 🔍 CHECK DUPLICATES
    const [existingUser] = await db.query(
      `SELECT username, email, phone FROM users 
       WHERE username=? OR email=? OR phone=?`,
      [username, email, phone]
    );

    if (existingUser.length > 0) {
      const user = existingUser[0];

      if (user.username === username) {
        return res.status(409).json({
          success: false,
          message: "Username already taken"
        });
      }

      if (user.email === email) {
        return res.status(409).json({
          success: false,
          message: "Email already registered"
        });
      }

      if (user.phone === phone) {
        return res.status(409).json({
          success: false,
          message: "Phone already in use"
        });
      }
    }
     // Invalidate old OTPs
await invalidateOldOtps(email);
    // 🔢 GENERATE OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();

    const expiresAt = new Date(Date.now() + 5 * 60 * 1000); // 5 min

    // 💾 SAVE OTP
    await db.query(
      `INSERT INTO otp_verification (email, otp, expires_at) VALUES (?, ?, ?)`,
      [email, otp, expiresAt]
    );

    // 📧 TODO: EMAIL SEND (abhi console)
    console.log(`OTP for ${email}: ${otp}`);

    return res.json({
      success: true,
      message: "OTP sent to your email",
    });

  } catch (error) {
    console.error("Signup Error:", error);
    return res.status(500).json({
      success: false,
      message: "Server error"
    });
  }
};

exports.verifySignupOtp = async (req, res) => {
  try {
    const profileImage = req.file ? req.file.filename : null;

    const {
      email, otp, username, phone, password, full_name,
      department, designation, floor_number, cabin_number
    } = req.body;

    // 🔥 Helper: Agar koi step fail ho toh image turant delete karo
    const deleteUploadedFile = () => {
      if (req.file) {
        fs.unlink(req.file.path, (err) => {
          if (err) console.error("Extra image delete failed:", err);
        });
      }
    };

    // 1. DUPLICATE CHECK BEFORE INSERT (Kyunki multer pehle hi image save kar chuka hai)
    const [existingUser] = await db.query(
      `SELECT username, phone FROM users WHERE username=? OR phone=?`,
      [username, phone]
    );

    if (existingUser.length > 0) {
      deleteUploadedFile(); // 🔥 Image delete
      if (existingUser[0].username === username) return res.status(409).json({ success: false, message: "Username already taken" });
      if (existingUser[0].phone === phone) return res.status(409).json({ success: false, message: "Phone already in use" });
    }

    // 2. VERIFY OTP
    const [rows] = await db.query(
      `SELECT * FROM otp_verification 
       WHERE email = ? AND otp = ? AND is_used = 0 AND expires_at > NOW()
       ORDER BY id DESC LIMIT 1`,
      [email, otp]
    );

    if (rows.length === 0) {
      deleteUploadedFile(); // 🔥 Image delete (Kyunki OTP galat tha)
      return res.status(400).json({ success: false, message: "Invalid or expired OTP" });
    }

    const record = rows[0];

    // 3. HASH PASSWORD
    const hashedPassword = await bcrypt.hash(password, 10);

    // 4. INSERT USER
    await db.query(
      `INSERT INTO users 
      (username, email, phone, password, full_name, department, designation, floor_number, cabin_number, is_verified, profile_image)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?)`,
      [username, email, phone, hashedPassword, full_name, department, designation, floor_number, cabin_number, profileImage]
    );

    // 5. MARK OTP USED
    await db.query("UPDATE otp_verification SET is_used=1 WHERE id=?", [record.id]);

    return res.json({ success: true, message: "Account created successfully" });

  } catch (error) {
    // 🔥 Agar code phata (server error), tab bhi image delete karo
    if (req.file) {
      fs.unlink(req.file.path, () => {}); 
    }
    console.error("Verify Signup OTP Error:", error);
    return res.status(500).json({ success: false, message: "Server error" });
  }
};

/**
 * ==========================
 * LOGIN API
 * ==========================
 */
const jwt = require('jsonwebtoken');

exports.login = async (req, res) => {
  try {
    const { username, password, fcm_token } = req.body;

    // 🔥 VALIDATION
    if (!username || !password) {
      return res.status(400).json({
        success: false,
        message: "Username and password required"
      });
    }

    // 🔍 FIND USER
    const [users] = await db.query(
      "SELECT * FROM users WHERE username=?",
      [username]
    );

    if (users.length === 0) {
      return res.status(401).json({
        success: false,
        message: "Invalid username or password"
      });
    }

    const user = users[0];
    if (fcm_token) {
  await db.query(
    "UPDATE users SET fcm_token=? WHERE id=?",
    [fcm_token, user.id]
  );
}

    // 🔐 PASSWORD CHECK
    const isMatch = await bcrypt.compare(password, user.password);

    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: "Invalid username or password"
      });
    }

    // 🔥 GENERATE JWT TOKEN
    const token = jwt.sign(
      {
        id: user.id,
        username: user.username,
        role: user.role
      },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    // ✅ SUCCESS RESPONSE
    return res.json({
      success: true,
      message: "Login successful",
      token,
      user: {
        id: user.id,
        username: user.username,
        full_name: user.full_name,
        role: user.role
      }
    });

  } catch (error) {
    console.error("Login Error:", error);

    return res.status(500).json({
      success: false,
      message: "Server error"
    });
  }
};
// ==========================
// SEND SIGNUP OTP
// ==========================
exports.sendSignupOtp = async (req, res) => {
  try {
    const { email } = req.body;
    if (!email) return res.status(400).json({ success: false, message: "Email is required" });

    // 1. Check Duplicate User
    const [existingUser] = await db.query("SELECT id FROM users WHERE email = ?", [email]);
    if (existingUser.length > 0) return res.status(409).json({ success: false, message: "Already registered" });

    // 2. ANTI-SPAM / DOUBLE HIT CHECK
    const [recentOtp] = await db.query(
      `SELECT * FROM otp_verification 
       WHERE email = ? AND is_used = 0 
       AND created_at > DATE_SUB(NOW(), INTERVAL 30 SECOND) 
       ORDER BY id DESC LIMIT 1`, 
      [email]
    );

    if (recentOtp.length > 0) {
      // 🔥 Yahan bhi mail bhej sakte ho agar user ko pehle nahi mila
      await sendEmail(email, "Rapid Desk - Verification Code", recentOtp[0].otp);
      return res.json({ success: true, message: "OTP resent, please check mail." });
    }

    // 3. Normal Flow: Invalidate old and Send New
    await invalidateOldOtps(email);
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);

    // Pehle DB mein save karo
    await db.query(
      `INSERT INTO otp_verification (email, otp, expires_at, is_used) VALUES (?, ?, ?, 0)`,
      [email, otp, expiresAt]
    );

    // 🔥 LINE: Yahan call karna hai DB insert ke baad
    const emailSent = await sendEmail(email, "Welcome to Rapid Desk - OTP", otp);

    if (!emailSent) {
      return res.status(500).json({ 
        success: false, 
        message: "OTP generated but email failed. Check your configuration." 
      });
    }

    console.log(`[REAL MAIL SENT] Signup OTP for ${email}: ${otp}`);
    
    return res.json({ 
      success: true, 
      message: "OTP sent successfully to your email" 
    });

  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: "Server error" });
  }
};
// ==========================
// GET PROFILE
// ==========================
exports.getProfile = async (req, res) => {
  try {
    const userId = req.user.id;

    const [rows] = await db.query(
      `SELECT id, full_name, email, phone, department, designation, profile_image 
       FROM users WHERE id = ?`,
      [userId]
    );

    res.json({
      success: true,
      data: rows[0]
    });

  } catch (error) {
    res.status(500).json({ success: false, message: "Server error" });
  }
};

// 🔥 CHANGE PASSWORD
exports.changePassword = async (req, res) => {
  try {
    const userId = req.user.id;
    const { newPassword } = req.body;

    if (!newPassword) {
      return res.status(400).json({
        success: false,
        message: "Password required",
      });
    }

    // 🔒 HASH PASSWORD
    const hashedPassword = await bcrypt.hash(newPassword, 10);

    await db.query(
      `UPDATE users SET password = ? WHERE id = ?`,
      [hashedPassword, userId]
    );

    res.json({
      success: true,
      message: "Password updated successfully",
    });

  } catch (error) {
    console.error("Change Password Error:", error);
    res.status(500).json({ success: false, message: "Server error" });
  }
};