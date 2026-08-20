const db = require('../config/db');
const sendNotification = require('../utils/sendNotification');

// 🔥 1. CREATE TICKET
// 🔥 1. CREATE TICKET
exports.createTicket = async (req, res) => {
    const connection = await db.getConnection(); 
    try {
        await connection.beginTransaction();

        const userId = req.user.id;
        // 1. scanned_location ko body se nikaalo
        const { category_id, subcategory_id, description, scanned_location } = req.body;

        if (!category_id || !subcategory_id || !description) {
            return res.status(400).json({ success: false, message: "Required fields missing" });
        }

        const [rows] = await connection.query("SELECT COUNT(id) as total FROM tickets FOR UPDATE");
        const nextId = rows[0].total + 1;
        const ticketCode = `AJTK-${String(nextId).padStart(3, '0')}`;

        const [hodRows] = await connection.query(
            "SELECT user_id FROM category_hod WHERE category_id = ?", [category_id]
        );
        const assignedHod = hodRows.length > 0 ? hodRows[0].user_id : null;

        const image = req.files['image'] ? req.files['image'][0].filename : null;
        const video = req.files['video'] ? req.files['video'][0].filename : null;
        const audio = req.files['audio'] ? req.files['audio'][0].filename : null;

        // 2. INSERT query mein 'scanned_location' add karo
        await connection.query(
            `INSERT INTO tickets 
            (ticket_code, user_id, category_id, subcategory_id, description, image, video, audio, assigned_hod, scanned_location, status)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending')`,
            [ticketCode, userId, category_id, subcategory_id, description, image, video, audio, assignedHod, scanned_location]
        );

        // 🔥 SEND NOTIFICATION TO HOD
if (assignedHod) {

    const [hodData] = await connection.query(
        "SELECT fcm_token, full_name FROM users WHERE id = ?",
        [assignedHod]
    );

    if (hodData.length > 0 && hodData[0].fcm_token) {

        await sendNotification({
            token: hodData[0].fcm_token,

            title: "🚨 New Ticket Raised",

            body:
                `Ticket ${ticketCode} assigned to you`,

            data: {
                ticket_code: ticketCode,
                type: "new_ticket"
            }
        });
    }
}

        await connection.commit(); 
        res.status(200).json({ success: true, message: "Ticket created successfully", ticket_code: ticketCode });

    } catch (error) {
        if (connection) await connection.rollback(); 
        res.status(500).json({ success: false, message: "Server error", error: error.message });
    } finally {
        if (connection) connection.release(); 
    }
};

// 🔥 2. GET MY TICKETS (Update to show location)
exports.getMyTickets = async (req, res) => {
    try {
        const userId = req.user.id;
        
        const sql = `
            SELECT 
                t.*, 
                c.name as category_name, 
                s.name as subcategory_name,
                s.description as subcategory_desc,

                COALESCE(u.full_name, u.username, 'HOD Not Assigned') as hod_name,
                u.phone as hod_phone,
                u.profile_image as hod_image,

                w.name as worker_name,
                w.phone as worker_phone

            FROM tickets t

            LEFT JOIN categories c 
                ON t.category_id = c.id

            LEFT JOIN sub_categories s 
                ON t.subcategory_id = s.id

            LEFT JOIN category_hod ch 
                ON t.category_id = ch.category_id

            LEFT JOIN users u 
                ON ch.user_id = u.id

            LEFT JOIN workers w 
                ON t.assigned_to = w.id

            WHERE t.user_id = ? 

            ORDER BY t.created_at DESC
        `;
        
        const [rows] = await db.query(sql, [userId]);

        res.status(200).json({
            success: true,
            data: rows
        });

    } catch (error) {
        console.error("SQL Error:", error);

        res.status(500).json({
            success: false,
            message: "Server error"
        });
    }
};

// 🔥 3. Rating
// 🔥 3. GET PENDING RATING (Updated Fix)
exports.getPendingRating = async (req, res) => {
    try {
        const userId = req.user.id;

        const [rows] = await db.query(
            `SELECT id, ticket_code, description 
             FROM tickets 
             WHERE user_id = ? 
             AND status = 'Resolved'
             AND rating_status = 0
             ORDER BY id DESC
             LIMIT 1`,
            [userId]
        );

        res.status(200).json({
            success: true,
            data: rows[0] || null
        });

    } catch (error) {
        console.error("Pending Rating Error:", error);
        res.status(500).json({ success: false, message: "Server error" });
    }
};
//submit rating
// 🔥 4. SUBMIT RATING
exports.submitRating = async (req, res) => {
    try {
        const { ticketId, rating, feedback } = req.body;

        await db.query(
            `UPDATE tickets 
             SET rating = ?, feedback = ?, rating_status = 1 
             WHERE id = ?`,
            [rating, feedback, ticketId]
        );

        res.status(200).json({
            success: true,
            message: "Rating submitted successfully"
        });

    } catch (error) {
        console.error("Submit Rating Error:", error);
        res.status(500).json({ success: false, message: "Server error" });
    }
};
//get all pending ratings
exports.getAllPendingReviews = async (req, res) => {
    try {

        const userId = req.user.id;

        const [rows] = await db.query(
            `SELECT
                id,
                ticket_code,
                description,
                created_at,
                resolved_at
             FROM tickets
             WHERE user_id = ?
             AND status = 'Resolved'
             AND rating_status = 0
             ORDER BY id DESC`,
            [userId]
        );

        res.status(200).json({
            success: true,
            data: rows
        });

    } catch (error) {

        console.log(error);

        res.status(500).json({
            success: false,
            message: "Server error"
        });
    }
};