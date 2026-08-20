// super_admin_service.js — FINAL COMPLETE VERSION
// src/services/super_admin_service.js

import API from "./api";

const SuperAdminService = {
  // ═══════════════════════════════════════════════════════════════════════
  // 📊 1. DASHBOARD
  // ═══════════════════════════════════════════════════════════════════════

  getDashboard: async () => {
    try {
      const res = await API.get("/super-admin/dashboard");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching dashboard";
    }
  },

  // ═══════════════════════════════════════════════════════════════════════
  // 👑 2. ADMIN MANAGEMENT
  // ═══════════════════════════════════════════════════════════════════════

  getAllAdmins: async () => {
    try {
      const res = await API.get("/super-admin/admins");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching admins";
    }
  },

  getAdminDetails: async (id) => {
    try {
      const res = await API.get(`/super-admin/admin/${id}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching admin details";
    }
  },

  // ═══════════════════════════════════════════════════════════════════════
  // 🎫 3. GLOBAL TICKETS
  // ═══════════════════════════════════════════════════════════════════════

  getGlobalTickets: async (filters = {}) => {
    try {
      const params = new URLSearchParams();
      if (filters.status) params.append("status", filters.status);
      if (filters.priority) params.append("priority", filters.priority);
      if (filters.category) params.append("category", filters.category);
      if (filters.subCategory) params.append("subCategory", filters.subCategory);
      if (filters.hod) params.append("hod", filters.hod);
      if (filters.date) params.append("date", filters.date);
      if (filters.search) params.append("search", filters.search);

      const res = await API.get(`/super-admin/tickets?${params.toString()}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching global tickets";
    }
  },

  // ═══════════════════════════════════════════════════════════════════════
  // 🔍 4. SEARCH APIs
  // ═══════════════════════════════════════════════════════════════════════

  searchAdmin: async (q) => {
    try {
      const res = await API.get(`/super-admin/search-admin?q=${encodeURIComponent(q)}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error searching admins";
    }
  },

  searchUser: async (q) => {
    try {
      const res = await API.get(`/super-admin/search-user?q=${encodeURIComponent(q)}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error searching users";
    }
  },

  searchTicket: async (q) => {
    try {
      const res = await API.get(`/super-admin/search-ticket?q=${encodeURIComponent(q)}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error searching tickets";
    }
  },

  searchCategory: async (q) => {
    try {
      const res = await API.get(`/super-admin/search-category?q=${encodeURIComponent(q)}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error searching categories";
    }
  },

  searchLocation: async (q) => {
    try {
      const res = await API.get(`/super-admin/search-location?q=${encodeURIComponent(q)}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error searching locations";
    }
  },

  // ═══════════════════════════════════════════════════════════════════════
  // 📈 5. ANALYTICS
  // ═══════════════════════════════════════════════════════════════════════

  getTicketTrend: async () => {
    try {
      const res = await API.get("/super-admin/analytics/ticket-trend");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching ticket trend";
    }
  },

  getCategoryDistribution: async () => {
    try {
      const res = await API.get("/super-admin/analytics/category-distribution");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching category distribution";
    }
  },

  getTopCategories: async (limit = 5) => {
    try {
      const res = await API.get(`/super-admin/analytics/top-categories?limit=${limit}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching top categories";
    }
  },

  getTopHods: async (limit = 5) => {
    try {
      const res = await API.get(`/super-admin/analytics/top-hod?limit=${limit}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching top HODs";
    }
  },

  getTopWorkers: async (limit = 5) => {
    try {
      const res = await API.get(`/super-admin/analytics/top-workers?limit=${limit}`);
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching top workers";
    }
  },

  getResolutionTime: async () => {
    try {
      const res = await API.get("/super-admin/analytics/resolution-time");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching resolution time";
    }
  },

  getMonthlyStatistics: async () => {
    try {
      const res = await API.get("/super-admin/analytics/monthly-statistics");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching monthly statistics";
    }
  },

  // ═══════════════════════════════════════════════════════════════════════
  // 👤 6. PROFILE & SECURITY
  // ═══════════════════════════════════════════════════════════════════════

  getProfile: async () => {
    try {
      const res = await API.get("/super-admin/profile");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching profile";
    }
  },

  changePassword: async ({ oldPassword, newPassword }) => {
    try {
      const res = await API.put("/super-admin/change-password", { oldPassword, newPassword });
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error changing password";
    }
  },

  // ═══════════════════════════════════════════════════════════════════════
  // ⚙️ 7. SETTINGS
  // ═══════════════════════════════════════════════════════════════════════

  getSettings: async () => {
    try {
      const res = await API.get("/super-admin/settings");
      return res.data;
    } catch (err) {
      throw err.response?.data || "Error fetching settings";
    }
  },
};

export default SuperAdminService;