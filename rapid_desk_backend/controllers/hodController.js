const db = require('../config/db');
const bcrypt = require('bcrypt');
const sendNotification = require('../utils/sendNotification');

// 🔥 ADD WORKER
exports.addWorker = async (req, res) => {
    try {
        const { worker_id, name, phone } = req.body;
        const hod_id = req.user.id; // Logged-in HOD ID

        // 1. Check HOD's category
        const [hodData] = await db.query(
            "SELECT category_id FROM category_hod WHERE user_id = ?",
            [hod_id]
        );

        if (hodData.length === 0) {
            return res.status(403).json({ success: false, message: "HOD not assigned to any category" });
        }

        const category_id = hodData[0].category_id;

        // 2. Insert into workers table (As per your DB schema)
        const query = `
            INSERT INTO workers (worker_id, name, phone, category_id, active_tasks) 
            VALUES (?, ?, ?, ?, 0)
        `;

        await db.query(query, [worker_id, name, phone, category_id]);

        res.json({ success: true, message: "Worker registered successfully!" });

    } catch (error) {
        if (error.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({ success: false, message: "Worker ID already exists!" });
        }
        console.error(error);
        res.status(500).json({ success: false, message: "Internal Server Error" });
    }
};
// 🔥 GET ALL WORKERS FOR HOD DEPARTMENT
exports.getWorkers = async (req, res) => {
    try {
        const hod_id = req.user.id;
        console.log("Logged in HOD ID:", hod_id); // 👈 Check 1

        const [hodData] = await db.query(
            "SELECT category_id FROM category_hod WHERE user_id = ?",
            [hod_id]
        );

        console.log("HOD Data from DB:", hodData); // 👈 Check 2

        if (hodData.length === 0) {
            console.log("No category assigned to this HOD!");
            return res.status(403).json({ success: false, message: "HOD not assigned" });
        }

        const category_id = hodData[0].category_id;
        console.log("Fetching workers for Category:", category_id);

        const [workers] = await db.query(
            "SELECT * FROM workers WHERE category_id = ?",
            [category_id]
        );

        console.log("Workers Found:", workers.length);
        res.json({ success: true, data: workers });
    } catch (e) { console.log(e); res.status(500).send("Error"); }
};

// 🔥 GET TICKETS FOR HOD (With Full Employee & Sub-Category Details)
exports.getDepartmentTickets = async (req, res) => {
    try {
        const hod_id = req.user.id;

        // 1. Pehle HOD ki category confirm karo
        const [hodData] = await db.query(
            "SELECT category_id FROM category_hod WHERE user_id = ?",
            [hod_id]
        );

        if (hodData.length === 0) {
            return res.status(403).json({ success: false, message: "HOD Category Mapping Missing" });
        }

        const category_id = hodData[0].category_id;

        // 2. Heavy Join Query (Exactly like your Flutter logic but for HOD)
        const sql = `
            SELECT 
                t.*, 
                -- Employee Details (Jisne complaint ki)
                COALESCE(u.full_name, u.username) as emp_name, 
                u.phone as emp_phone, 
                u.floor_number, 
                u.cabin_number, 
                u.profile_image as emp_image,
                
                -- Category & Sub-Category Details
                c.name as category_name, 
                s.name as subcategory_name,
                s.description as subcategory_info,
                
                -- Assigned Worker Details (If already assigned)
                w.name as worker_name
            FROM tickets t
            LEFT JOIN users u ON t.user_id = u.id
            LEFT JOIN categories c ON t.category_id = c.id
            LEFT JOIN sub_categories s ON t.subcategory_id = s.id
            LEFT JOIN workers w ON t.assigned_to = w.id
            WHERE t.category_id = ? 
            ORDER BY t.created_at DESC
        `;

        const [rows] = await db.query(sql, [category_id]);
        
        console.log(`Success: Found ${rows.length} tickets for Category ID ${category_id}`);
        res.status(200).json({ success: true, data: rows });

    } catch (error) {
        console.error("HOD SQL Error:", error);
        res.status(500).json({ success: false, message: "Server error" });
    }
};
// 🔥 UPDATE TICKET STATUS & ASSIGN WORKER
exports.updateTicketAssignment = async (req, res) => {
    try {
        const { ticketId, workerId, status, remarks } = req.body;

        // 1. Pehle current ticket ki state nikalo
        const [oldTicket] = await db.query("SELECT assigned_to, status FROM tickets WHERE id = ?", [ticketId]);
        if (oldTicket.length === 0) return res.status(404).json({ success: false, message: "Ticket not found" });

        const prevWorkerId = oldTicket[0].assigned_to;
        const prevStatus = oldTicket[0].status; // e.g., 'Pending'
        const newStatus = status; // Jo frontend se aaya

        // 2. Ticket Update Transaction (SQL update)
if (newStatus === 'Resolved') {

    await db.query(
        `UPDATE tickets 
         SET assigned_to = ?, 
             status = ?, 
             remarks = ?, 
             resolved_at = NOW()
         WHERE id = ?`,
        [workerId || null, newStatus, remarks, ticketId]
    );

} else {

    await db.query(
        `UPDATE tickets 
         SET assigned_to = ?, 
             status = ?, 
             remarks = ?
         WHERE id = ?`,
        [workerId || null, newStatus, remarks, ticketId]
    );

}

        // 🔥 3. LOAD MANAGEMENT LOGIC 🔥

        // Case A: Ticket Resolve/Reject ho gayi (Worker free karo)
        if ((newStatus === 'Resolved' || newStatus === 'Rejected') && prevWorkerId) {
            // Sirf tab kam karo agar wo pehle se resolved nahi thi (duplicate call prevention)
            if (prevStatus !== 'Resolved' && prevStatus !== 'Rejected') {
                await db.query("UPDATE workers SET active_tasks = GREATEST(0, active_tasks - 1) WHERE id = ?", [prevWorkerId]);
            }
        } 
        
        // Case B: Naya Worker Assign hua (Load badhao)
        // Jab ticket resolve na ho rahi ho aur worker assign/change ho raha ho
        else if (newStatus !== 'Resolved' && newStatus !== 'Rejected') {
            
            // Agar worker change hua hai
            if (workerId && workerId != prevWorkerId) {
                // Naye worker ka +1 karo
                await db.query("UPDATE workers SET active_tasks = active_tasks + 1 WHERE id = ?", [workerId]);
                
                // Purane worker ka -1 karo (agar koi tha)
                if (prevWorkerId) {
                    await db.query("UPDATE workers SET active_tasks = GREATEST(0, active_tasks - 1) WHERE id = ?", [prevWorkerId]);
                }
            }
        }

        // 🔥 GET USER DETAILS FOR NOTIFICATION
const [ticketData] = await db.query(
    `SELECT 
        t.ticket_code,
        t.status,
        u.fcm_token,
        u.full_name
     FROM tickets t
     LEFT JOIN users u ON t.user_id = u.id
     WHERE t.id = ?`,
    [ticketId]
);

// 🔥 SEND STATUS NOTIFICATION TO USER
if (ticketData.length > 0 && ticketData[0].fcm_token) {

    await sendNotification({
        token: ticketData[0].fcm_token,

        title: "📌 Ticket Status Updated",

        body:
            `Ticket ${ticketData[0].ticket_code} moved to ${newStatus}`,

        data: {
            ticket_code: ticketData[0].ticket_code,
            status: newStatus,
            type: "status_update"
        }
    });
}

// 🔥 ONLY RESOLVED → ADMIN NOTIFICATION
if (newStatus === "Resolved") {

    const [admins] = await db.query(
        "SELECT fcm_token FROM users WHERE role = 'admin'"
    );

    for (const adminUser of admins) {

        if (adminUser.fcm_token) {

            await sendNotification({
                token: adminUser.fcm_token,

                title: "✅ Ticket Resolved",

                body:
                    `Ticket ${ticketData[0].ticket_code} resolved successfully`,

                data: {
                    ticket_code: ticketData[0].ticket_code,
                    type: "ticket_resolved"
                }
            });
        }
    }
}

        res.json({ success: true, message: "Sync Successful! Worker load adjusted. 🚀" });
    } catch (error) {
        console.error("HOD Update Error:", error);
        res.status(500).json({ success: false, message: "Server Error" });
    }
};
// 🔥 GET RESOLVED REVIEWS FOR HOD
exports.getDepartmentReviews = async (req, res) => {
    try {
        const hod_id = req.user.id;
        console.log("HOD ID from Token:", hod_id);

        // 1. HOD ki category lo
        const [hodData] = await db.query("SELECT category_id FROM category_hod WHERE user_id = ?", [hod_id]);
        
        if (hodData.length === 0) {
            console.log("Error: No category assigned to this HOD in category_hod table");
            return res.status(200).json({ success: true, data: [], message: "No category assigned" });
        }

        const category_id = hodData[0].category_id;
        console.log("HOD Category ID:", category_id);

        // 2. Query with Logging (Removed rating_status filter temporarily for testing)
        const sql = `
            SELECT 
                t.*, 
                COALESCE(u.full_name, u.username) as emp_name, 
                u.phone as emp_phone,
                c.name as category_name, 
                s.name as subcategory_name,
                w.name as worker_name
            FROM tickets t
            LEFT JOIN users u ON t.user_id = u.id
            LEFT JOIN categories c ON t.category_id = c.id
            LEFT JOIN sub_categories s ON t.subcategory_id = s.id
            LEFT JOIN workers w ON t.assigned_to = w.id
            WHERE t.category_id = ? 
              AND t.status = 'Resolved'
            ORDER BY t.created_at DESC
        `;

        const [rows] = await db.query(sql, [category_id]);
        console.log("Tickets found in DB:", rows.length);
        
        res.status(200).json({ success: true, data: rows });
    } catch (error) {
        console.error("SQL Error in Reviews:", error);
        res.status(500).json({ success: false, message: "Server Error" });
    }
};
// GET HOD PROFILE DETAILS (DB se sari info nikalne ke liye)
exports.getProfile = async (req, res) => {
    try {
        const hod_id = req.user.id;

        const sql = `
            SELECT 
                id, username, email, phone, full_name, 
                department, designation, floor_number, cabin_number, 
                role, is_verified, profile_image, created_at
            FROM users 
            WHERE id = ?
        `;

        const [rows] = await db.query(sql, [hod_id]);
        if (rows.length === 0) return res.status(404).json({ success: false, message: "HOD not found" });

        res.status(200).json({ success: true, data: rows[0] });
    } catch (error) {
        console.error("Profile Error:", error);
        res.status(500).json({ success: false, message: "Server error" });
    }
};

//CHANGE PASSWORD (Sirf naya password update karne ke liye)
exports.changePassword = async (req, res) => {
    try {
        const hod_id = req.user.id;
        const { newPassword } = req.body;

        if (!newPassword || newPassword.length < 6) {
            return res.status(400).json({ 
                success: false, 
                message: "Password must be at least 6 characters long" 
            });
        }

        // Password ko hash karo security ke liye
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(newPassword, salt);

        // Update Query
        const [result] = await db.query(
            "UPDATE users SET password = ? WHERE id = ?",
            [hashedPassword, hod_id]
        );

        if (result.affectedRows > 0) {
            res.status(200).json({ success: true, message: "Password updated successfully! 🔐" });
        } else {
            res.status(400).json({ success: false, message: "Failed to update password" });
        }
    } catch (error) {
        console.error("Password Update Error:", error);
        res.status(500).json({ success: false, message: "Server error" });
    }
};
// 🔥 REAL-TIME DASHBOARD STATS
exports.getDashboardStats = async (req, res) => {
    try {
        const hod_id = req.user.id;

        // 1. Pehle HOD ki category pakdo
        const [hodData] = await db.query("SELECT category_id FROM category_hod WHERE user_id = ?", [hod_id]);
        if (hodData.length === 0) return res.status(403).json({ success: false, message: "No category assigned" });
        const category_id = hodData[0].category_id;

        // 2. Heavy Counting Query
        const statsQuery = `
            SELECT 
                (SELECT COUNT(*) FROM tickets WHERE category_id = ?) as total_tickets,
                (SELECT COUNT(*) FROM tickets WHERE category_id = ? AND status = 'Pending') as pending,
                (SELECT COUNT(*) FROM tickets WHERE category_id = ? AND status = 'Work in Progress') as wip,
                (SELECT COUNT(*) FROM tickets WHERE category_id = ? AND status = 'Resolved') as resolved,
                (SELECT COUNT(*) FROM workers WHERE category_id = ?) as total_workers,
                (SELECT COUNT(*) FROM sub_categories WHERE category_id = ?) as total_subcats
        `;
        
        const [counts] = await db.query(statsQuery, [category_id, category_id, category_id, category_id, category_id, category_id]);

        // 3. Worker Workload (Graph ke liye)
        const [workerLoad] = await db.query(
            "SELECT name, active_tasks FROM workers WHERE category_id = ? ORDER BY active_tasks DESC LIMIT 5",
            [category_id]
        );

        res.json({
            success: true,
            data: {
                counts: counts[0],
                workerLoad: workerLoad
            }
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ success: false, message: "Stats fetch failed" });
    }
};