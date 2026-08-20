const db = require("../config/db");
const bcrypt = require("bcrypt");

// ==========================================
// 📊 1. SUPER ADMIN DASHBOARD
// ==========================================
exports.getDashboard = async (req, res) => {
  try {
    const [
      [[totalAdmins]], [[totalHods]], [[totalUsers]], [[totalWorkers]], [[totalCategories]], [[totalSubCategories]], [[totalLocations]], [[totalTickets]],
      [[pendingTickets]], [[inProgressTickets]], [[resolvedTickets]], [[rejectedTickets]], [[holdTickets]],
      [[todayTickets]], [[weekTickets]], [[monthTickets]],
      [[openTickets]], [[closedToday]], [[avgResolutionOverall]], [[verificationPending]], [[activeWorkers]], [[inactiveWorkers]],
      [recentTickets], [recentUsers], [recentAdmins], [recentHods], [recentWorkers]
    ] = await Promise.all([
      db.query("SELECT COUNT(*) as count FROM users WHERE role = 'ADMIN'"),
      db.query("SELECT COUNT(*) as count FROM users WHERE role = 'HOD'"),
      db.query("SELECT COUNT(*) as count FROM users WHERE role = 'USER'"),
      db.query("SELECT COUNT(*) as count FROM workers"),
      db.query("SELECT COUNT(*) as count FROM categories WHERE is_active = 1"),
      db.query("SELECT COUNT(*) as count FROM sub_categories WHERE is_active = 1"),
      db.query("SELECT COUNT(*) as count FROM locations"),
      db.query("SELECT COUNT(*) as count FROM tickets"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Pending'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Work in Progress'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Resolved'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Rejected'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Hold'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE DATE(created_at) = CURDATE()"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE YEARWEEK(created_at, 1) = YEARWEEK(CURDATE(), 1)"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE MONTH(created_at) = MONTH(CURDATE()) AND YEAR(created_at) = YEAR(CURDATE())"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status NOT IN ('Resolved', 'Rejected')"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Resolved' AND DATE(resolved_at) = CURDATE()"),
      db.query(`SELECT AVG(TIMESTAMPDIFF(HOUR, created_at, resolved_at)) as avgHours FROM tickets WHERE resolved_at IS NOT NULL`),
      db.query("SELECT COUNT(*) as count FROM users WHERE is_verified = 0"),
      db.query("SELECT COUNT(*) as count FROM workers WHERE active_tasks > 0"),
      db.query("SELECT COUNT(*) as count FROM workers WHERE active_tasks = 0"),
      db.query(`SELECT t.id, t.ticket_code, t.description, t.status, t.created_at, u.full_name as raised_by, c.name as category_name FROM tickets t LEFT JOIN users u ON t.user_id = u.id LEFT JOIN categories c ON t.category_id = c.id ORDER BY t.created_at DESC LIMIT 10`),
      db.query(`SELECT id, full_name, email, phone, role, created_at FROM users WHERE role = 'USER' ORDER BY created_at DESC LIMIT 10`),
      db.query(`SELECT id, full_name, email, phone, role, created_at FROM users WHERE role = 'ADMIN' ORDER BY created_at DESC LIMIT 10`),
      db.query(`SELECT id, full_name, email, phone, role, created_at FROM users WHERE role = 'HOD' ORDER BY created_at DESC LIMIT 10`),
      db.query(`SELECT w.id, w.worker_id, w.name, w.phone, w.active_tasks, c.name as category_name FROM workers w LEFT JOIN categories c ON w.category_id = c.id ORDER BY w.created_at DESC LIMIT 10`)
    ]);

    res.json({
      success: true,
      message: "Dashboard fetched successfully",
      data: {
        totals: {
          admins: totalAdmins?.count || 0,
          hods: totalHods?.count || 0,
          users: totalUsers?.count || 0,
          workers: totalWorkers?.count || 0,
          categories: totalCategories?.count || 0,
          subCategories: totalSubCategories?.count || 0,
          locations: totalLocations?.count || 0,
          tickets: totalTickets?.count || 0
        },
        ticketStatus: {
          pending: pendingTickets?.count || 0,
          inProgress: inProgressTickets?.count || 0,
          resolved: resolvedTickets?.count || 0,
          rejected: rejectedTickets?.count || 0,
          hold: holdTickets?.count || 0
        },
        ticketPriority: {
          high: 0,
          medium: 0,
          low: 0
        },
        ticketTimeline: {
          today: todayTickets?.count || 0,
          thisWeek: weekTickets?.count || 0,
          thisMonth: monthTickets?.count || 0
        },
        extra: {
          openTickets: openTickets?.count || 0,
          closedToday: closedToday?.count || 0,
          avgResolutionHours: avgResolutionOverall?.avgHours ? Number(avgResolutionOverall.avgHours).toFixed(1) : 0,
          verificationPendingUsers: verificationPending?.count || 0,
          activeWorkers: activeWorkers?.count || 0,
          inactiveWorkers: inactiveWorkers?.count || 0
        },
        recent: {
          tickets: recentTickets,
          users: recentUsers,
          admins: recentAdmins,
          hods: recentHods,
          workers: recentWorkers
        }
      }
    });
  } catch (error) {
    console.error("SuperAdmin Dashboard Error:", error);
    res.status(500).json({ success: false, message: "Error fetching dashboard", error: error.sqlMessage || error.message });
  }
};

// ==========================================
// 👑 2. ADMIN MONITORING
// ==========================================

// GET /admins -> all admins with aggregated stats
exports.getAllAdmins = async (req, res) => {
  try {
    const [
      [admins],
      [[totalHods]], [[totalUsers]], [[totalWorkers]], [[totalCategories]], [[totalTickets]], [[pendingTickets]], [[resolvedTickets]], [[avgResolution]]
    ] = await Promise.all([
      db.query(
        `SELECT id, username, full_name, email, phone, department, designation,
                is_verified, created_at, profile_image
         FROM users WHERE role = 'ADMIN'
         ORDER BY created_at DESC`
      ),
      db.query("SELECT COUNT(*) as count FROM users WHERE role = 'HOD'"),
      db.query("SELECT COUNT(*) as count FROM users WHERE role = 'USER'"),
      db.query("SELECT COUNT(*) as count FROM workers"),
      db.query("SELECT COUNT(*) as count FROM categories WHERE is_active = 1"),
      db.query("SELECT COUNT(*) as count FROM tickets"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Pending'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Resolved'"),
      db.query(
        `SELECT AVG(TIMESTAMPDIFF(HOUR, created_at, resolved_at)) as avgHours
         FROM tickets WHERE resolved_at IS NOT NULL`
      )
    ]);

    // NOTE: Current schema has no organization/branch linking Admin -> HOD/Users/Tickets.
    // Until that relationship is added, these counts reflect GLOBAL system totals
    // (visible to Super Admin as one shared demo environment), not per-admin scoping.
    const data = admins.map((admin) => ({
      ...admin,
      stats: {
        totalHods: totalHods?.count || 0,
        totalUsers: totalUsers?.count || 0,
        totalWorkers: totalWorkers?.count || 0,
        totalCategories: totalCategories?.count || 0,
        totalTickets: totalTickets?.count || 0,
        pendingTickets: pendingTickets?.count || 0,
        resolvedTickets: resolvedTickets?.count || 0,
        avgResolutionHours: avgResolution?.avgHours ? Number(avgResolution.avgHours).toFixed(1) : 0
      },
      latestActivity: admin.created_at
    }));

    res.json({ success: true, message: "Admins fetched successfully", data });
  } catch (error) {
    console.error("GetAllAdmins Error:", error);
    res.status(500).json({ success: false, message: "Error fetching admins", error: error.sqlMessage || error.message });
  }
};

// GET /admin/:id -> full detail of one admin (mirrors Admin's own dashboard)
exports.getAdminDetails = async (req, res) => {
  const { id } = req.params;
  try {
    const [
      profileRows,
      [categories],
      [subCategories],
      [workers],
      [hods],
      [locations],
      [users],
      [tickets],
      [[pendingTickets]], [[resolvedTickets]], [[rejectedTickets]], [[holdTickets]]
    ] = await Promise.all([
      db.query(
        `SELECT id, username, full_name, email, phone, department, designation,
                is_verified, created_at, profile_image, role
         FROM users WHERE id = ? AND role = 'ADMIN'`,
        [id]
      ),
      db.query(
        `SELECT c.id, c.name, c.image, c.description, c.is_active, c.created_at,
                u.full_name as hod_name,
                (SELECT COUNT(*) FROM sub_categories WHERE category_id = c.id) as sub_count
         FROM categories c
         LEFT JOIN category_hod ch ON c.id = ch.category_id
         LEFT JOIN users u ON ch.user_id = u.id
         ORDER BY c.id DESC`
      ),
      db.query(
        `SELECT sc.*, c.name as category_name
         FROM sub_categories sc
         LEFT JOIN categories c ON sc.category_id = c.id
         ORDER BY sc.id DESC`
      ),
      db.query(
        `SELECT w.*, c.name as category_name
         FROM workers w
         LEFT JOIN categories c ON w.category_id = c.id
         ORDER BY w.id DESC`
      ),
      db.query(
        `SELECT u.id, u.username, u.full_name, u.email, u.phone, u.department,
                u.designation, u.profile_image, u.created_at,
                c.name as category_name, c.id as category_id
         FROM users u
         LEFT JOIN category_hod ch ON u.id = ch.user_id
         LEFT JOIN categories c ON ch.category_id = c.id
         WHERE u.role = 'HOD'
         ORDER BY u.created_at DESC`
      ),
      db.query(`SELECT * FROM locations ORDER BY id DESC`),
      db.query(
        `SELECT id, username, full_name, email, phone, department, designation,
                floor_number, cabin_number, is_verified, created_at, profile_image
         FROM users WHERE role = 'USER'
         ORDER BY created_at DESC`
      ),
      db.query(
        `SELECT t.*, u.full_name as raised_by, c.name as category_name,
                sc.name as sub_category_name, w.name as assigned_worker_name
         FROM tickets t
         LEFT JOIN users u ON t.user_id = u.id
         LEFT JOIN categories c ON t.category_id = c.id
         LEFT JOIN sub_categories sc ON t.subcategory_id = sc.id
         LEFT JOIN workers w ON t.assigned_to = w.id
         ORDER BY t.created_at DESC`
      ),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Pending'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Resolved'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Rejected'"),
      db.query("SELECT COUNT(*) as count FROM tickets WHERE status = 'Hold'")
    ]);

    if (profileRows.length === 0) {
      return res.status(404).json({ success: false, message: "Admin not found" });
    }

    const profile = profileRows[0];
    const recentTickets = tickets.slice(0, 10);

    res.json({
      success: true,
      message: "Admin details fetched successfully",
      data: {
        profile,
        categories,
        subCategories,
        workers,
        hods,
        locations,
        users,
        tickets,
        recentTickets,
        ticketStatistics: {
          total: tickets.length,
          pending: pendingTickets?.count || 0,
          resolved: resolvedTickets?.count || 0,
          rejected: rejectedTickets?.count || 0,
          hold: holdTickets?.count || 0
        }
      }
    });
  } catch (error) {
    console.error("GetAdminDetails Error:", error);
    res.status(500).json({ success: false, message: "Error fetching admin details", error: error.sqlMessage || error.message });
  }
};

// ==========================================
// 🎫 3. GLOBAL TICKETS
// ==========================================
exports.getGlobalTickets = async (req, res) => {
  try {
    const { status, category, subCategory, hod, date, search } = req.query;

    let sql = `
      SELECT
        t.*,
        u.full_name as raised_by, u.phone as user_phone, u.profile_image as user_image,
        c.name as category_name,
        sc.name as sub_category_name,
        hod.full_name as hod_name,
        w.name as assigned_worker_name
      FROM tickets t
      LEFT JOIN users u ON t.user_id = u.id
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN sub_categories sc ON t.subcategory_id = sc.id
      LEFT JOIN users hod ON t.assigned_hod = hod.id
      LEFT JOIN workers w ON t.assigned_to = w.id
      WHERE 1=1
    `;
    const params = [];

    if (status) {
      sql += " AND t.status = ?";
      params.push(status);
    }
    if (category) {
      sql += " AND t.category_id = ?";
      params.push(category);
    }
    if (subCategory) {
      sql += " AND t.subcategory_id = ?";
      params.push(subCategory);
    }
    if (hod) {
      sql += " AND t.assigned_hod = ?";
      params.push(hod);
    }
    if (date) {
      sql += " AND DATE(t.created_at) = ?";
      params.push(date);
    }
    if (search) {
      sql += " AND (t.ticket_code LIKE ? OR t.description LIKE ? OR u.full_name LIKE ?)";
      const term = `%${search}%`;
      params.push(term, term, term);
    }

    sql += " ORDER BY t.created_at DESC";

    const [rows] = await db.query(sql, params);
    res.json({ success: true, message: "Global tickets fetched successfully", data: rows });
  } catch (error) {
    console.error("GetGlobalTickets Error:", error);
    res.status(500).json({ success: false, message: "Error fetching global tickets", error: error.sqlMessage || error.message });
  }
};

// ==========================================
// 🔍 4. SEARCH APIs
// ==========================================

exports.searchAdmin = async (req, res) => {
  try {
    const q = `%${req.query.q || ""}%`;
    const [rows] = await db.query(
      `SELECT id, username, full_name, email, phone, created_at
       FROM users
       WHERE role = 'ADMIN' AND (full_name LIKE ? OR email LIKE ? OR username LIKE ? OR phone LIKE ?)
       ORDER BY created_at DESC`,
      [q, q, q, q]
    );
    res.json({ success: true, message: "Admin search results", data: rows });
  } catch (error) {
    console.error("SearchAdmin Error:", error);
    res.status(500).json({ success: false, message: "Error searching admins", error: error.sqlMessage || error.message });
  }
};

exports.searchUser = async (req, res) => {
  try {
    const q = `%${req.query.q || ""}%`;
    const [rows] = await db.query(
      `SELECT id, username, full_name, email, phone, role, department, created_at
       FROM users
       WHERE (full_name LIKE ? OR email LIKE ? OR username LIKE ? OR phone LIKE ?)
       ORDER BY created_at DESC`,
      [q, q, q, q]
    );
    res.json({ success: true, message: "User search results", data: rows });
  } catch (error) {
    console.error("SearchUser Error:", error);
    res.status(500).json({ success: false, message: "Error searching users", error: error.sqlMessage || error.message });
  }
};

exports.searchTicket = async (req, res) => {
  try {
    const q = `%${req.query.q || ""}%`;
    const [rows] = await db.query(
      `SELECT t.id, t.ticket_code, t.description, t.status, t.created_at,
              u.full_name as raised_by, c.name as category_name
       FROM tickets t
       LEFT JOIN users u ON t.user_id = u.id
       LEFT JOIN categories c ON t.category_id = c.id
       WHERE t.ticket_code LIKE ? OR t.description LIKE ? OR u.full_name LIKE ?
       ORDER BY t.created_at DESC`,
      [q, q, q]
    );
    res.json({ success: true, message: "Ticket search results", data: rows });
  } catch (error) {
    console.error("SearchTicket Error:", error);
    res.status(500).json({ success: false, message: "Error searching tickets", error: error.sqlMessage || error.message });
  }
};

exports.searchCategory = async (req, res) => {
  try {
    const q = `%${req.query.q || ""}%`;
    const [rows] = await db.query(
      `SELECT id, name, description, is_active, created_at
       FROM categories
       WHERE name LIKE ? OR description LIKE ?
       ORDER BY created_at DESC`,
      [q, q]
    );
    res.json({ success: true, message: "Category search results", data: rows });
  } catch (error) {
    console.error("SearchCategory Error:", error);
    res.status(500).json({ success: false, message: "Error searching categories", error: error.sqlMessage || error.message });
  }
};

exports.searchLocation = async (req, res) => {
  try {
    const q = `%${req.query.q || ""}%`;
    const [rows] = await db.query(
      `SELECT id, location_name, qr_code_token, created_at
       FROM locations
       WHERE location_name LIKE ? OR qr_code_token LIKE ?
       ORDER BY created_at DESC`,
      [q, q]
    );
    res.json({ success: true, message: "Location search results", data: rows });
  } catch (error) {
    console.error("SearchLocation Error:", error);
    res.status(500).json({ success: false, message: "Error searching locations", error: error.sqlMessage || error.message });
  }
};

// ==========================================
// 📈 5. ANALYTICS
// ==========================================

exports.getTicketTrend = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT DATE(created_at) as date, COUNT(*) as count
       FROM tickets
       WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
       GROUP BY DATE(created_at)
       ORDER BY date ASC`
    );
    res.json({ success: true, message: "Ticket trend fetched successfully", data: rows });
  } catch (error) {
    console.error("TicketTrend Error:", error);
    res.status(500).json({ success: false, message: "Error fetching ticket trend", error: error.sqlMessage || error.message });
  }
};

exports.getCategoryDistribution = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT c.id, c.name, COUNT(t.id) as ticket_count
       FROM categories c
       LEFT JOIN tickets t ON c.id = t.category_id
       WHERE c.is_active = 1
       GROUP BY c.id, c.name
       ORDER BY ticket_count DESC`
    );
    res.json({ success: true, message: "Category distribution fetched successfully", data: rows });
  } catch (error) {
    console.error("CategoryDistribution Error:", error);
    res.status(500).json({ success: false, message: "Error fetching category distribution", error: error.sqlMessage || error.message });
  }
};

exports.getTopCategories = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 5;
    const [rows] = await db.query(
      `SELECT c.id, c.name,
              COUNT(t.id) as ticket_count,
              SUM(CASE WHEN t.status = 'Resolved' THEN 1 ELSE 0 END) as resolved
       FROM categories c
       LEFT JOIN tickets t ON c.id = t.category_id
       WHERE c.is_active = 1
       GROUP BY c.id, c.name
       ORDER BY ticket_count DESC
       LIMIT ?`,
      [limit]
    );
    res.json({ success: true, message: "Top categories fetched successfully", data: rows });
  } catch (error) {
    console.error("TopCategories Error:", error);
    res.status(500).json({ success: false, message: "Error fetching top categories", error: error.sqlMessage || error.message });
  }
};

exports.getTopHods = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 5;
    const [rows] = await db.query(
      `SELECT u.id, u.full_name,
              COUNT(t.id) as assigned_tickets,
              SUM(CASE WHEN t.status = 'Resolved' THEN 1 ELSE 0 END) as resolved
       FROM users u
       LEFT JOIN tickets t ON u.id = t.assigned_hod
       WHERE u.role = 'HOD'
       GROUP BY u.id, u.full_name
       ORDER BY assigned_tickets DESC
       LIMIT ?`,
      [limit]
    );
    res.json({ success: true, message: "Top HODs fetched successfully", data: rows });
  } catch (error) {
    console.error("TopHods Error:", error);
    res.status(500).json({ success: false, message: "Error fetching top HODs", error: error.sqlMessage || error.message });
  }
};

exports.getTopWorkers = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 5;
    const [rows] = await db.query(
      `SELECT w.id, w.name, w.phone, w.active_tasks,
              COUNT(t.id) as total_assigned,
              SUM(CASE WHEN t.status = 'Resolved' THEN 1 ELSE 0 END) as resolved
       FROM workers w
       LEFT JOIN tickets t ON w.id = t.assigned_to
       GROUP BY w.id, w.name, w.phone, w.active_tasks
       ORDER BY total_assigned DESC
       LIMIT ?`,
      [limit]
    );
    res.json({ success: true, message: "Top workers fetched successfully", data: rows });
  } catch (error) {
    console.error("TopWorkers Error:", error);
    res.status(500).json({ success: false, message: "Error fetching top workers", error: error.sqlMessage || error.message });
  }
};

exports.getResolutionTime = async (req, res) => {
  try {
    const [
      [[overall]],
      [byCategory]
    ] = await Promise.all([
      db.query(
        `SELECT AVG(TIMESTAMPDIFF(HOUR, created_at, resolved_at)) as avgHours
         FROM tickets WHERE resolved_at IS NOT NULL`
      ),
      db.query(
        `SELECT c.id, c.name,
                AVG(TIMESTAMPDIFF(HOUR, t.created_at, t.resolved_at)) as avgHours
         FROM tickets t
         LEFT JOIN categories c ON t.category_id = c.id
         WHERE t.resolved_at IS NOT NULL
         GROUP BY c.id, c.name
         ORDER BY avgHours ASC`
      )
    ]);

    res.json({
      success: true,
      message: "Resolution time fetched successfully",
      data: {
        overallAvgHours: overall?.avgHours ? Number(overall.avgHours).toFixed(1) : 0,
        byCategory: byCategory.map((c) => ({
          ...c,
          avgHours: c.avgHours ? Number(c.avgHours).toFixed(1) : 0
        }))
      }
    });
  } catch (error) {
    console.error("ResolutionTime Error:", error);
    res.status(500).json({ success: false, message: "Error fetching resolution time", error: error.sqlMessage || error.message });
  }
};

exports.getMonthlyStatistics = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT DATE_FORMAT(created_at, '%Y-%m') as month,
              COUNT(*) as total,
              SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) as resolved,
              SUM(CASE WHEN status = 'Pending' THEN 1 ELSE 0 END) as pending,
              SUM(CASE WHEN status = 'Rejected' THEN 1 ELSE 0 END) as rejected
       FROM tickets
       GROUP BY DATE_FORMAT(created_at, '%Y-%m')
       ORDER BY month DESC
       LIMIT 12`
    );
    res.json({ success: true, message: "Monthly statistics fetched successfully", data: rows });
  } catch (error) {
    console.error("MonthlyStatistics Error:", error);
    res.status(500).json({ success: false, message: "Error fetching monthly statistics", error: error.sqlMessage || error.message });
  }
};

// ==========================================
// 👤 6. PROFILE
// ==========================================

exports.getProfile = async (req, res) => {
  try {
    const userId = req.user.id;
    const [rows] = await db.query(
      "SELECT id, full_name, email, phone, role, profile_image, department, created_at FROM users WHERE id = ?",
      [userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: "Super Admin not found" });
    }

    res.json({ success: true, message: "Profile fetched successfully", data: rows[0] });
  } catch (error) {
    console.error("SuperAdmin Profile Error:", error);
    res.status(500).json({ success: false, message: "Error fetching profile", error: error.sqlMessage || error.message });
  }
};

exports.changePassword = async (req, res) => {
  const { oldPassword, newPassword } = req.body;
  const userId = req.user.id;

  try {
    const [rows] = await db.query("SELECT password FROM users WHERE id = ?", [userId]);
    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: "Super Admin not found" });
    }

    const isMatch = await bcrypt.compare(oldPassword, rows[0].password);
    if (!isMatch) {
      return res.status(400).json({ success: false, message: "Current password does not match" });
    }

    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(newPassword, salt);

    await db.query("UPDATE users SET password = ? WHERE id = ?", [hashedPassword, userId]);

    res.json({ success: true, message: "Password updated successfully" });
  } catch (error) {
    console.error("SuperAdmin ChangePassword Error:", error);
    res.status(500).json({ success: false, message: "Error updating password", error: error.sqlMessage || error.message });
  }
};

// ==========================================
// ⚙️ 7. SETTINGS (system information)
// ==========================================
exports.getSettings = async (req, res) => {
  try {
    const [
      [[usersCount]], [[ticketsCount]], [[categoriesCount]], [[locationsCount]], [[workersCount]]
    ] = await Promise.all([
      db.query("SELECT COUNT(*) as count FROM users"),
      db.query("SELECT COUNT(*) as count FROM tickets"),
      db.query("SELECT COUNT(*) as count FROM categories"),
      db.query("SELECT COUNT(*) as count FROM locations"),
      db.query("SELECT COUNT(*) as count FROM workers")
    ]);

    res.json({
      success: true,
      message: "System settings fetched successfully",
      data: {
        productName: "Rapid Desk",
        environment: process.env.NODE_ENV || "development",
        serverTime: new Date(),
        database: {
          totalUsers: usersCount?.count || 0,
          totalTickets: ticketsCount?.count || 0,
          totalCategories: categoriesCount?.count || 0,
          totalLocations: locationsCount?.count || 0,
          totalWorkers: workersCount?.count || 0
        }
      }
    });
  } catch (error) {
    console.error("SuperAdmin Settings Error:", error);
    res.status(500).json({ success: false, message: "Error fetching settings", error: error.sqlMessage || error.message });
  }
};