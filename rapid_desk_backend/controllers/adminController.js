const db = require("../config/db");
const bcrypt = require("bcrypt");
const QRCode = require('qrcode');
const crypto = require('crypto');
const PDFDocument = require('pdfkit');
const fs = require('fs');
const path = require('path');
// ==========================================
// 0. Dashboard Stats
// ==========================================
exports.getAdminStats = async (req, res) => {
  try {
    const [[totalTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets");
    const [[pendingTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Pending'");
    const [[inProgressTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Work in Progress'");
    const [[resolvedTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Resolved'");
    const [[rejectedTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Rejected'");
    const [[holdTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Hold'");
    const [[inQueueTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'In Queue'");

const [[nextWeekTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Next Week'");

const [[nextMonthTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Next Month'");

const [[nextQuarterTickets]] = await db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Next Quarter'");
 
    const [[totalHods]] = await db.query("SELECT COUNT(*) as count FROM users WHERE role = 'HOD'");
    const [[totalCategories]] = await db.query("SELECT COUNT(*) as count FROM categories WHERE is_active = 1");
    const [[totalWorkers]] = await db.query("SELECT COUNT(*) as count FROM workers");
    const [[totalUsers]] = await db.query("SELECT COUNT(*) as count FROM users WHERE role = 'USER'");
 
    res.json({
      success: true,
      data: {
tickets: {
  total:       totalTickets?.count || 0,
  pending:     pendingTickets?.count || 0,
  inProgress:  inProgressTickets?.count || 0,
  resolved:    resolvedTickets?.count || 0,
  rejected:    rejectedTickets?.count || 0,
  hold:        holdTickets?.count || 0,

  inQueue:     inQueueTickets?.count || 0,
  nextWeek:    nextWeekTickets?.count || 0,
  nextMonth:   nextMonthTickets?.count || 0,
  nextQuarter: nextQuarterTickets?.count || 0,
},
        system: {
          hods:       totalHods?.count || 0,
          categories: totalCategories?.count || 0,
          workers:    totalWorkers?.count || 0,
          users:      totalUsers?.count || 0,
        }
      }
    });
  } catch (error) {
    console.error("Dashboard Stats Error:", error);
    res.status(500).json({ success: false, message: "Error fetching statistics" });
  }
};
 
// 🎫 2. GET RECENT TICKETS (Last N tickets for timeline)
exports.getRecentTickets = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 10;
    const sql = `
      SELECT 
        t.id, t.ticket_code, t.description, t.status, t.created_at,
        u.full_name, u.email, c.name as category_name
      FROM tickets t
      LEFT JOIN users u ON t.user_id = u.id
      LEFT JOIN categories c ON t.category_id = c.id
      ORDER BY t.created_at DESC
      LIMIT ?
    `;
    const [tickets] = await db.query(sql, [limit]);
    res.json({ success: true, data: tickets });
  } catch (error) {
    console.error("Recent Tickets Error:", error);
    res.status(500).json({ success: false, message: "Error fetching recent tickets" });
  }
};
 
// 📊 3. GET TICKETS BY STATUS (For pie/bar chart)
exports.getTicketsByStatus = async (req, res) => {
  try {
    const sql = `
      SELECT 
        status, 
        COUNT(*) as count
      FROM tickets
      GROUP BY status
      ORDER BY count DESC
    `;
    const [data] = await db.query(sql);
    res.json({ success: true, data });
  } catch (error) {
    console.error("Status Breakdown Error:", error);
    res.status(500).json({ success: false, message: "Error fetching status breakdown" });
  }
};
 
// 📊 4. GET CATEGORY WORKLOAD (Tickets per category)
exports.getCategoryWorkload = async (req, res) => {
  try {
    const sql = `
      SELECT 
        c.id,
        c.name,
        COUNT(t.id) as ticket_count,
        SUM(CASE WHEN t.status = 'Resolved' THEN 1 ELSE 0 END) as resolved,
        SUM(CASE WHEN t.status = 'Pending' THEN 1 ELSE 0 END) as pending
      FROM categories c
      LEFT JOIN tickets t ON c.id = t.category_id
      WHERE c.is_active = 1
      GROUP BY c.id, c.name
      ORDER BY ticket_count DESC
    `;
    const [data] = await db.query(sql);
    res.json({ success: true, data });
  } catch (error) {
    console.error("Category Workload Error:", error);
    res.status(500).json({ success: false, message: "Error fetching category workload" });
  }
};
 
// 📊 5. GET HOD WORKLOAD (Tickets assigned to each HOD)
exports.getHodWorkload = async (req, res) => {
  try {
    const sql = `
      SELECT 
        u.id,
        u.full_name,
        COUNT(t.id) as assigned_tickets,
        SUM(CASE WHEN t.status = 'Resolved' THEN 1 ELSE 0 END) as resolved,
        SUM(CASE WHEN t.status = 'Pending' THEN 1 ELSE 0 END) as pending
      FROM users u
      LEFT JOIN tickets t ON u.id = t.assigned_hod
      WHERE u.role = 'HOD'
      GROUP BY u.id, u.full_name
      ORDER BY assigned_tickets DESC
    `;
    const [data] = await db.query(sql);
    res.json({ success: true, data });
  } catch (error) {
    console.error("HOD Workload Error:", error);
    res.status(500).json({ success: false, message: "Error fetching HOD workload" });
  }
};

// ==========================================
// 1. GET ALL HODs
// 🔥 FIX: Do NOT prepend path in backend.
//    Send raw filename only. Frontend builds the full URL.
// ==========================================
exports.getAllHods = async (req, res) => {
    try {
        const sql = `
            SELECT 
                u.id, 
                u.username, 
                u.full_name, 
                u.email, 
                u.phone, 
                u.department, 
                u.designation, 
                u.floor_number, 
                u.cabin_number, 
                u.profile_image,
                u.created_at,
                c.name as category_name, 
                c.id as category_id
            FROM users u
            LEFT JOIN category_hod ch ON u.id = ch.user_id
            LEFT JOIN categories c ON ch.category_id = c.id
            WHERE u.role = 'HOD'
            ORDER BY u.created_at DESC
        `;
        const [rows] = await db.query(sql);

        // 🔥 FIX: Send raw filename — frontend will build full URL itself
        // Do NOT do: `/uploads/profile/${row.profile_image}` here
        // That was causing double-path: /uploads/profile//uploads/profile/filename.jpg
        res.json({ success: true, data: rows });

    } catch (error) {
        console.error("Error in getAllHods:", error);
        res.status(500).json({ success: false, message: error.message });
    }
};

// ==========================================
// 3. CREATE HOD
// ==========================================
exports.createHod = async (req, res) => {
    const { 
        username, email, phone, password, full_name, 
        department, designation, floor_number, cabin_number, 
        category_id 
    } = req.body;

    // 📸 Raw filename from multer — do NOT prefix path here
    const profile_image = req.file ? req.file.filename : null;

    try {
        // Email Check
const [emailExists] = await db.query(
    "SELECT id FROM users WHERE email = ?",
    [email]
);

if (emailExists.length > 0) {
    return res.status(400).json({
        success: false,
        message: "This email is already registered."
    });
}

// Phone Check
const [phoneExists] = await db.query(
    "SELECT id FROM users WHERE phone = ?",
    [phone]
);

if (phoneExists.length > 0) {
    return res.status(400).json({
        success: false,
        message: "This mobile number is already registered."
    });
}

// Username Check
const [usernameExists] = await db.query(
    "SELECT id FROM users WHERE username = ?",
    [username]
);

if (usernameExists.length > 0) {
    return res.status(400).json({
        success: false,
        message: "This username is already taken."
    });
}

// Category Check
if (category_id) {
    const [categoryExists] = await db.query(
        "SELECT id FROM category_hod WHERE category_id = ?",
        [category_id]
    );

    if (categoryExists.length > 0) {
        return res.status(400).json({
            success: false,
            message: "A Concern Person is already assigned to this category."
        });
    }
}
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        const [userResult] = await db.query(
            `INSERT INTO users 
            (username, email, phone, password, full_name, department, designation, floor_number, cabin_number, role, is_verified, profile_image) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'HOD', 1, ?)`,
            [
                username, 
                email, 
                phone, 
                hashedPassword, 
                full_name, 
                department || null, 
                designation || null, 
                floor_number || null, 
                cabin_number || null, 
                profile_image
            ]
        );

        const userId = userResult.insertId;

        if (category_id) {
            await db.query(
                "INSERT INTO category_hod (category_id, user_id) VALUES (?, ?)",
                [category_id, userId]
            );
        }

        res.json({ success: true, message: "HOD Account Created Successfully! 🎓" });
    } catch (error) {
        console.error("Error in createHod:", error);
if (error.code === 'ER_DUP_ENTRY') {
    return res.status(400).json({
        success: false,
        message: "Duplicate record found."
    });
}
        res.status(500).json({ success: false, message: "Server Error during creation." });
    }
};

// ==========================================
// 4. DELETE HOD
// ==========================================
exports.deleteHod = async (req, res) => {
    const { id } = req.params;
    try {
        await db.query("DELETE FROM category_hod WHERE user_id = ?", [id]);
        const [result] = await db.query("DELETE FROM users WHERE id = ? AND role = 'HOD'", [id]);

        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: "HOD not found" });
        }

        res.json({ success: true, message: "HOD and mapping deleted successfully" });
    } catch (error) {
        console.error("Error in deleteHod:", error);
        res.status(500).json({ success: false, message: "Failed to delete HOD" });
    }
};
// ==========================================
// 3. CATEGORY HUB (WITH PATH FIX LOGIC)
// ==========================================

// 🔥 Create Main Category
exports.createCategory = async (req, res) => {
    try {
        const { name, description } = req.body;
        
        // Fix: DB screenshot ke hisaab se path prefix 'uploads/categories/' add kiya hai
        const imagePath = req.file ? `uploads/categories/${req.file.filename}` : null;

        if (!name) {
            return res.status(400).json({ success: false, message: "Category Name is required!" });
        }

        // 🔍 Smart Check: Duplicate check (Case Insensitive)
        const [existing] = await db.query("SELECT id FROM categories WHERE LOWER(name) = LOWER(?)", [name.trim()]);
        if (existing.length > 0) {
            return res.status(400).json({ success: false, message: `Bhai, '${name}' already exists! ❌` });
        }

        // 🔥 SQL Insert: (name, image, description, is_active)
        const sql = "INSERT INTO categories (name, image, description, is_active) VALUES (?, ?, ?, 1)";
        await db.query(sql, [name.trim(), imagePath, description || null]);

        res.json({ success: true, message: "New Category Added Successfully! 📁" });
    } catch (error) {
        console.error("SQL ERROR (CreateCategory):", error);
        res.status(500).json({ success: false, message: "Database Error: " + error.sqlMessage });
    }
};

// 🔥 Get All Categories
exports.getAllCategories = async (req, res) => {
    try {
        const sql = `
            SELECT 
                c.id, c.name, c.image, c.description, c.is_active, c.created_at,
                u.full_name as hod_name,
                (SELECT COUNT(*) FROM sub_categories WHERE category_id = c.id) as sub_count
            FROM categories c
            LEFT JOIN category_hod ch ON c.id = ch.category_id
            LEFT JOIN users u ON ch.user_id = u.id
            ORDER BY c.id DESC
        `;
        const [rows] = await db.query(sql);
        res.json({ success: true, data: rows });
    } catch (error) {
        console.error("Error GetCategories:", error);
        res.status(500).json({ success: false, message: error.message });
    }
};

// ==========================================
// 4. SUB-CATEGORY MANAGEMENT
// ==========================================

exports.createSubCategory = async (req, res) => {
    const { category_id, name, description } = req.body;
    try {
        if (!category_id || !name) {
            return res.status(400).json({ success: false, message: "Category ID and Name are required!" });
        }

        const [existing] = await db.query("SELECT id FROM sub_categories WHERE category_id = ? AND LOWER(name) = LOWER(?)", [category_id, name.trim()]);
        if (existing.length > 0) {
            return res.status(400).json({ success: false, message: "Sub-category already exists in this department!" });
        }

        await db.query(
            "INSERT INTO sub_categories (category_id, name, description, is_active) VALUES (?, ?, ?, 1)", 
            [category_id, name.trim(), description || null]
        );
        res.json({ success: true, message: "Sub-category linked! ✅" });
    } catch (error) {
        console.error("Sub-category Error:", error);
        res.status(500).json({ success: false, message: "Failed to add sub-category" });
    }
};

exports.getSubCategories = async (req, res) => {
    try {
        const [rows] = await db.query("SELECT * FROM sub_categories WHERE category_id = ? ORDER BY id DESC", [req.params.categoryId]);
        res.json({ success: true, data: rows });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// ==========================================
// 5. SECURE DELETE (CATEGORY CLEANUP)
// ==========================================

exports.deleteCategory = async (req, res) => {
    try {
        const { id } = req.params;
        // Cleanup hierarchy
        await db.query("DELETE FROM sub_categories WHERE category_id = ?", [id]);
        await db.query("DELETE FROM category_hod WHERE category_id = ?", [id]);
        const [result] = await db.query("DELETE FROM categories WHERE id = ?", [id]);

        if (result.affectedRows === 0) return res.status(404).json({ success: false, message: "Category not found" });

        res.json({ success: true, message: "Category and all its data removed! 🗑️" });
    } catch (error) {
        console.error("DeleteCategory Error:", error);
        res.status(500).json({ success: false, message: "Deletion failed" });
    }
};
// ==========================================
// 6. ADVANCED EDIT & DELETE (NEW)
// ==========================================

// 🔥 Category Update (With Name, Desc & Optional Image)
exports.updateCategory = async (req, res) => {
    try {
        const { id } = req.params;
        const { name, description } = req.body;
        let updateFields = "name = ?, description = ?";
        let queryParams = [name.trim(), description || null];

        // Agar nayi image upload hui hai
        if (req.file) {
            const imagePath = `uploads/categories/${req.file.filename}`;
            updateFields += ", image = ?";
            queryParams.push(imagePath);
        }

        queryParams.push(id);
        const sql = `UPDATE categories SET ${updateFields} WHERE id = ?`;
        
        const [result] = await db.query(sql, queryParams);
        if (result.affectedRows === 0) return res.status(404).json({ success: false, message: "Category not found" });

        res.json({ success: true, message: "Category Vault Updated! 📁" });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: "Update Failed" });
    }
};

// 🔥 Sub-category Delete
exports.deleteSubCategory = async (req, res) => {
    try {
        const { id } = req.params;
        const [result] = await db.query("DELETE FROM sub_categories WHERE id = ?", [id]);
        
        if (result.affectedRows === 0) return res.status(404).json({ success: false, message: "Sub-category not found" });
        res.json({ success: true, message: "Sub-task unlinked successfully! 🗑️" });
    } catch (error) {
        res.status(500).json({ success: false, message: "Delete Failed" });
    }
};

// 🔥 Sub-category Update
exports.updateSubCategory = async (req, res) => {
    try {
        const { id } = req.params;
        const { name, description } = req.body;
        
        await db.query(
            "UPDATE sub_categories SET name = ?, description = ? WHERE id = ?",
            [name.trim(), description || null, id]
        );
        res.json({ success: true, message: "Sub-task modified! 📝" });
    } catch (error) {
        res.status(500).json({ success: false, message: "Update Failed" });
    }
};
// ==========================================
// 🎫 GLOBAL TICKETS MONITORING (PRO VERSION)
// ==========================================
exports.getGlobalTickets = async (req, res) => {
    try {
        const sql = `
            SELECT 
                t.*, 
                u.full_name as raised_by, 
                u.phone as user_phone,
                u.profile_image as emp_image,
                c.name as category_name,
                sc.name as sub_category_name,
                w.name as assigned_worker_name
            FROM tickets t
            LEFT JOIN users u ON t.user_id = u.id
            LEFT JOIN categories c ON t.category_id = c.id
            LEFT JOIN sub_categories sc ON t.subcategory_id = sc.id
            LEFT JOIN workers w ON t.assigned_to = w.id
            ORDER BY t.created_at DESC
        `;

        const [rows] = await db.query(sql);

        // Frontend ko response bhejna
        res.json({
            success: true,
            data: rows
        });

    } catch (error) {
        console.error("Critical Backend Error (getGlobalTickets):", error);
        res.status(500).json({ 
            success: false, 
            message: "Internal Server Error: Database Sync Failed",
            error: error.sqlMessage 
        });
    }
};
// ==========================================
// 👥 USER MANAGEMENT — ADMIN BACKEND
// ==========================================
 
// 1. GET ALL USERS — with ALL fields frontend needs
exports.getAllUsers = async (req, res) => {
    try {
        const sql = `
            SELECT 
                id,
                username,
                full_name,
                email,
                phone,
                role,
                department,
                designation,
                floor_number,
                cabin_number,
                is_verified,
                created_at,
                profile_image
            FROM users
            WHERE role != 'ADMIN'
            ORDER BY created_at DESC
        `;
        const [rows] = await db.query(sql);
        console.log("Users Found:", rows.length);
        res.json({ success: true, data: rows });
    } catch (error) {
        console.error("Backend Error (getAllUsers):", error);
        res.status(500).json({ success: false, message: error.message });
    }
};
 
// 2. DELETE USER
exports.deleteUser = async (req, res) => {
    const { id } = req.params;
    try {
        const [result] = await db.query("DELETE FROM users WHERE id = ?", [id]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: "User not found" });
        }
        res.json({ success: true, message: "User deleted successfully" });
    } catch (error) {
        console.error("Backend Error (deleteUser):", error);
        res.status(500).json({ success: false, message: "User could not be deleted" });
    }
};
 

// 👤 1. GET ADMIN PROFILE (Ye missing tha, isliye crash ho raha tha!)
exports.getAdminProfile = async (req, res) => {
    try {
        const userId = req.user.id;
        const [rows] = await db.query(
            "SELECT id, full_name, email, phone, role, profile_image, department, created_at FROM users WHERE id = ?",
            [userId]
        );

        if (rows.length === 0) {
            return res.status(404).json({ success: false, message: "Admin not found" });
        }

        res.json({ success: true, data: rows[0] });
    } catch (error) {
        console.error("Profile Fetch Error:", error);
        res.status(500).json({ success: false, message: "Database Error" });
    }
};

// ⚙️ 2. UPDATE ADMIN PROFILE
exports.updateAdminProfile = async (req, res) => {
    const { full_name, phone } = req.body;
    const userId = req.user.id;
    const imagePath = req.file ? `uploads/profile/${req.file.filename}` : null;

    try {
        let sql = "UPDATE users SET full_name = ?, phone = ?";
        let params = [full_name, phone];

        if (imagePath) {
            sql += ", profile_image = ?";
            params.push(imagePath);
        }

        sql += " WHERE id = ?";
        params.push(userId);

        const [result] = await db.query(sql, params);

        res.json({ 
            success: true, 
            message: "Profile Synchronized Successfully! 💎",
            profile_image: imagePath 
        });
    } catch (error) {
        console.error("Profile Update Error:", error);
        res.status(500).json({ success: false, message: "Update Failed" });
    }
};

// 🔐 3. PASSWORD CHANGE LOGIC
exports.changeAdminPassword = async (req, res) => {
    const { oldPassword, newPassword } = req.body;
    const userId = req.user.id;

    try {
        const [rows] = await db.query("SELECT password FROM users WHERE id = ?", [userId]);
        const user = rows[0];

        const isMatch = await bcrypt.compare(oldPassword, user.password);
        if (!isMatch) {
            return res.status(400).json({ success: false, message: "Current password does not match! ❌" });
        }

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(newPassword, salt);

        await db.query("UPDATE users SET password = ? WHERE id = ?", [hashedPassword, userId]);
        
        res.json({ success: true, message: "Security Credentials Updated! 🔐" });
    } catch (error) {
        console.error("Password Update Error:", error);
        res.status(500).json({ success: false, message: "Internal Security Error" });
    }
};
//qr code generation for admin
// 📍 1. ADD NEW LOCATION & GENERATE TOKEN
exports.addLocation = async (req, res) => {
    const { location_name } = req.body;

    try {
        // Ek unique token banao jo QR code mein store hoga
        // Hum "LOC-" + random string use karenge
        const qr_code_token = `LOC-${crypto.randomBytes(4).toString('hex').toUpperCase()}`;

        const sql = "INSERT INTO locations (location_name, qr_code_token) VALUES (?, ?)";
        await db.query(sql, [location_name, qr_code_token]);

        res.json({ 
            success: true, 
            message: "Location Registered Successfully!",
            data: { location_name, qr_code_token }
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: "Error adding location" });
    }
};

// 🖼️ 2. FETCH ALL LOCATIONS WITH QR DATA
exports.getAllLocations = async (req, res) => {
    try {
        const [rows] = await db.query("SELECT * FROM locations ORDER BY id DESC");

        const locationsWithQR = await Promise.all(rows.map(async (loc) => {
            // ✅ EXACT YE STRING USE KARO
            const deepLink = `https://api.ajplservices.tech/api/admin/scan/${loc.qr_code_token}`;
            
            // Console mein check karne ke liye:
            console.log("----------------------------");
            console.log("GENERATE QR FOR:", loc.location_name);
            console.log("DATA IN QR:", deepLink);
            console.log("----------------------------");

            const qrImage = await QRCode.toDataURL(deepLink); 
            return { ...loc, qr_image: qrImage };
        }));

        res.json({ success: true, data: locationsWithQR });
    } catch (error) {
        console.error("QR Error:", error);
        res.status(500).json({ success: false, message: "Error fetching QR codes" });
    }
};
// 🗑️ 3. DELETE LOCATION
exports.deleteLocation = async (req, res) => {
    const { id } = req.params;
    try {
        await db.query("DELETE FROM locations WHERE id = ?", [id]);
        res.json({ success: true, message: "Location deleted!" });
    } catch (error) {
        res.status(500).json({ success: false, message: "Delete failed" });
    }
};
//pdf for the qr
// 📄 GENERATE QR PDF CARD
exports.generateLocationPDF = async (req, res) => {
    const { id } = req.params;

    try {
        // 1. DB se location details nikalo
        const [rows] = await db.query("SELECT * FROM locations WHERE id = ?", [id]);
        if (rows.length === 0) return res.status(404).json({ message: "Location not found" });

        const location = rows[0];
        const doc = new PDFDocument({ size: [300, 500], margin: 0 }); // Card size design

        // 2. PDF Response header set karo
        const fileName = `QR_${location.location_name.replace(/\s+/g, '_')}.pdf`;
        res.setHeader('Content-Type', 'application/pdf');
        res.setHeader('Content-Disposition', `attachment; filename=${fileName}`);

        doc.pipe(res);

        // --- 🎨 DESIGNING THE CARD (Waisa hi jaisa photo mein hai) ---

        // Background Color या Border
        doc.rect(0, 0, 300, 500).fill('#FFFFFF');
        doc.rect(10, 10, 280, 480).lineWidth(2).stroke('#D4AF37'); // Gold border

        // Logo Space (Agar tumhare paas logo file hai)
        // doc.image('path/to/logo.png', 100, 30, { width: 100 });

        doc.fillColor('#1B2559').fontSize(12).text('RAPID DESK', 0, 60, {
  align: 'center'
});
        doc.fontSize(8).text('SUPPORT ECOSYSTEM', 0, 75, { align: 'center', characterSpacing: 2 });

        // Divider
        doc.moveTo(50, 100).lineTo(250, 100).stroke('#E9EDF7');

        // Location Name (Jaisa Cabin Number image mein tha)
        doc.fillColor('#A3AED0').fontSize(10).text('LOCATION', 0, 130, { align: 'center' });
        doc.fillColor('#1B2559').fontSize(22).font('Helvetica-Bold').text(location.location_name, 0, 150, { align: 'center' });

        // Instruction
        doc.fillColor('#D4AF37').fontSize(14).font('Helvetica-Bold').text('SCAN TO RAISE TICKET', 0, 210, { align: 'center' });

        // QR Code Generation
        const qrBuffer = await QRCode.toBuffer(location.qr_code_token, {
            color: { dark: '#1B2559', light: '#FFFFFF' },
            width: 180
        });

        doc.image(qrBuffer, 60, 250, { width: 180 });

        // Footer ID
        doc.fillColor('#A3AED0').fontSize(8).font('Helvetica').text(`System ID: ${location.qr_code_token}`, 0, 460, { align: 'center' });

        doc.end();

    } catch (error) {
        console.error(error);
        res.status(500).send("Error generating PDF");
    }
};
// 🔍 SCAN LOGIC: TOKEN TO LOCATION NAME
exports.getLocationByToken = async (req, res) => {
    const { token } = req.params;
    try {
        const [rows] = await db.query("SELECT location_name FROM locations WHERE qr_code_token = ?", [token]);
        if (rows.length === 0) return res.status(404).json({ success: false, message: "Invalid QR Code" });

        res.json({ success: true, location: rows[0].location_name });
    } catch (error) {
        res.status(500).json({ success: false, message: "Server Error" });
    }
};
//  ADVANCED TICKET SEARCH WITH FILTERS & FULL DETAILS
exports.searchTickets = async (req, res) => {
  try {
    const { 
      searchTerm = "", 
      status = "", 
      category = "", 
      dateFrom = "", 
      dateTo = "",
      rating = "",
      sort = "created_at",
      order = "DESC"
    } = req.query;
 
    let sql = `
      SELECT 
        t.id,
        t.ticket_code,
        t.description,
        t.status,
        t.created_at,
        t.rating,
        t.feedback,
        t.rating_status,
        t.image,
        t.video,
        t.audio,
        t.remarks,
        
        -- User Info
        u.id as user_id,
        u.full_name as user_name,
        u.email as user_email,
        u.phone as user_phone,
        u.department as user_department,
        u.designation as user_designation,
        u.floor_number,
        u.cabin_number,
        u.profile_image as user_image,
        
        -- Category Info
        c.id as category_id,
        c.name as category_name,
        c.description as category_desc,
        
        -- Sub-Category Info
        sc.id as subcategory_id,
        sc.name as subcategory_name,
        sc.description as subcategory_desc,
        
        -- Assigned HOD Info
        hod.id as hod_id,
        hod.full_name as hod_name,
        hod.email as hod_email,
        hod.phone as hod_phone,
        hod.profile_image as hod_image,
        
        -- Assigned Worker Info
        w.id as worker_id,
        w.name as worker_name,
        w.phone as worker_phone,
        w.active_tasks
      FROM tickets t
      LEFT JOIN users u ON t.user_id = u.id
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN sub_categories sc ON t.subcategory_id = sc.id
      LEFT JOIN users hod ON t.assigned_hod = hod.id
      LEFT JOIN workers w ON t.assigned_to = w.id
      WHERE 1=1
    `;
 
    let params = [];
 
    // Search by ticket code, description, user name, or email
    if (searchTerm.trim()) {
      sql += ` AND (
        t.ticket_code LIKE ? OR 
        t.description LIKE ? OR 
        u.full_name LIKE ? OR 
        u.email LIKE ? OR
        c.name LIKE ?
      )`;
      const term = `%${searchTerm}%`;
      params.push(term, term, term, term, term);
    }
 
    // Filter by status
    if (status && status !== "All") {
      sql += ` AND t.status = ?`;
      params.push(status);
    }
 
    // Filter by category
    if (category && category !== "All") {
      sql += ` AND t.category_id = ?`;
      params.push(parseInt(category));
    }
 
    // Filter by date range
    if (dateFrom) {
      sql += ` AND DATE(t.created_at) >= ?`;
      params.push(dateFrom);
    }
    if (dateTo) {
      sql += ` AND DATE(t.created_at) <= ?`;
      params.push(dateTo);
    }
 
    // Filter by rating
    if (rating) {
      if (rating === "0") {
        sql += ` AND t.rating = 0`;
      } else if (rating === "1to3") {
        sql += ` AND t.rating BETWEEN 1 AND 3`;
      } else if (rating === "4to5") {
        sql += ` AND t.rating BETWEEN 4 AND 5`;
      }
    }
 
    // Sorting
    const allowedSortFields = ["created_at", "ticket_code", "status", "rating"];
    const sortField = allowedSortFields.includes(sort) ? sort : "created_at";
    const sortOrder = order.toUpperCase() === "ASC" ? "ASC" : "DESC";
    sql += ` ORDER BY t.${sortField} ${sortOrder}`;
 
    const [tickets] = await db.query(sql, params);
 
    res.json({
      success: true,
      count: tickets.length,
      data: tickets
    });
  } catch (error) {
    console.error("Ticket Search Error:", error);
    res.status(500).json({ success: false, message: "Error searching tickets" });
  }
};
 
// 📋 GET SINGLE TICKET WITH ALL DETAILS
exports.getTicketDetails = async (req, res) => {
  try {
    const { id } = req.params;
 
    const sql = `
      SELECT 
        t.id,
        t.ticket_code,
        t.description,
        t.status,
        t.created_at,
        t.rating,
        t.feedback,
        t.rating_status,
        t.image,
        t.video,
        t.audio,
        t.remarks,
        t.scanned_location,
        
        -- User Info
        u.id as user_id,
        u.full_name as user_name,
        u.email as user_email,
        u.phone as user_phone,
        u.department as user_department,
        u.designation as user_designation,
        u.floor_number,
        u.cabin_number,
        u.profile_image as user_image,
        u.role as user_role,
        
        -- Category Info
        c.id as category_id,
        c.name as category_name,
        c.description as category_desc,
        c.image as category_image,
        
        -- Sub-Category Info
        sc.id as subcategory_id,
        sc.name as subcategory_name,
        sc.description as subcategory_desc,
        
        -- Assigned HOD Info
        hod.id as hod_id,
        hod.full_name as hod_name,
        hod.email as hod_email,
        hod.phone as hod_phone,
        hod.profile_image as hod_image,
        
        -- Assigned Worker Info
        w.id as worker_id,
        w.name as worker_name,
        w.phone as worker_phone,
        w.worker_id as worker_code,
        w.active_tasks
      FROM tickets t
      LEFT JOIN users u ON t.user_id = u.id
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN sub_categories sc ON t.subcategory_id = sc.id
      LEFT JOIN users hod ON t.assigned_hod = hod.id
      LEFT JOIN workers w ON t.assigned_to = w.id
      WHERE t.id = ?
    `;
 
    const [rows] = await db.query(sql, [id]);
 
    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: "Ticket not found" });
    }
 
    res.json({ success: true, data: rows[0] });
  } catch (error) {
    console.error("Ticket Detail Error:", error);
    res.status(500).json({ success: false, message: "Error fetching ticket details" });
  }
};
 
// 📊 GET FILTER OPTIONS (For dropdowns)
exports.getTicketFilterOptions = async (req, res) => {
  try {
    const [statuses] = await db.query("SELECT DISTINCT status FROM tickets WHERE status IS NOT NULL ORDER BY status");
    const [categories] = await db.query("SELECT id, name FROM categories WHERE is_active = 1 ORDER BY name");
 
    res.json({
      success: true,
      data: {
        statuses: statuses.map(s => s.status),
        categories: categories
      }
    });
  } catch (error) {
    console.error("Filter Options Error:", error);
    res.status(500).json({ success: false, message: "Error fetching filter options" });
  }
};
 