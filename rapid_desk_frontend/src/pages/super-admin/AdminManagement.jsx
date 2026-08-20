import React, { useState, useEffect, useMemo } from "react";
import { motion, AnimatePresence } from "framer-motion";
import SuperAdminSidebar from "../../components/SuperAdminSidebar";
import SuperAdminService from "../../services/super_admin_service";
import {
  FiShield, FiSearch, FiX, FiRefreshCw, FiArrowRight, FiGrid,
  FiChevronLeft, FiChevronRight, FiMail, FiPhone, FiCalendar,
  FiCheckCircle, FiXCircle, FiTarget, FiClock, FiAlertCircle,
  FiEye, FiUsers, FiUserCheck, FiBriefcase, FiLayers, FiTrendingUp,
} from "react-icons/fi";

const PAGE_SIZE = 8;
const BASE_URL = "http://localhost:5000";

/* ═══════════════════════════════════════════════════════════════
   SUPER ADMIN — ADMIN MANAGEMENT
═══════════════════════════════════════════════════════════════ */
const AdminManagement = () => {
  const [admins,     setAdmins]     = useState([]);
  const [loading,    setLoading]    = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error,      setError]      = useState(null);

  const [search,       setSearch]       = useState("");
  const [statusFilter,  setStatusFilter] = useState("All");
  const [page,          setPage]         = useState(1);

  useEffect(() => { fetchAdmins(); }, []);

  const fetchAdmins = async (isRefresh = false) => {
    if (isRefresh) setRefreshing(true); else setLoading(true);
    setError(null);
    try {
      const res = await SuperAdminService.getAllAdmins();
      if (res.success) {
        setAdmins(res.data || []);
      } else {
        setError(res.message || "Failed to load admins");
      }
    } catch (e) {
      console.error(e);
      setError(e?.message || "Something went wrong while fetching admins");
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  };

  // ── Filtering ──
  const filtered = useMemo(() => {
    let list = admins;

    if (statusFilter !== "All") {
      const wantVerified = statusFilter === "Active";
      list = list.filter(a => Boolean(a.is_verified) === wantVerified);
    }

    if (search.trim()) {
      const q = search.trim().toLowerCase();
      list = list.filter(a =>
        (a.full_name || "").toLowerCase().includes(q) ||
        (a.email || "").toLowerCase().includes(q) ||
        (a.username || "").toLowerCase().includes(q) ||
        (a.phone || "").toLowerCase().includes(q) ||
        (a.department || "").toLowerCase().includes(q)
      );
    }

    return list;
  }, [admins, search, statusFilter]);

  // ── Pagination ──
  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  const paginated = filtered.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);

  useEffect(() => { setPage(1); }, [search, statusFilter]);

  // ── Summary ──
  const totalAdmins   = admins.length;
  const activeAdmins  = admins.filter(a => Boolean(a.is_verified)).length;
  const inactiveAdmins= totalAdmins - activeAdmins;
  const totalTickets  = admins.reduce((sum, a) => sum + (a.stats?.totalTickets || 0), 0);

  const performanceBadge = (a) => {
    const total = a.stats?.totalTickets || 0;
    const resolved = a.stats?.resolvedTickets || 0;
    if (total === 0) return { label: "No Data", color: "#94A3B8", bg: "#F1F5F9" };
    const rate = (resolved / total) * 100;
    if (rate >= 75) return { label: "Excellent", color: "#10B981", bg: "#ECFDF5" };
    if (rate >= 45) return { label: "Good", color: "#2563EB", bg: "#EFF6FF" };
    return { label: "Needs Attention", color: "#EF4444", bg: "#FEF2F2" };
  };

  const handleViewDetails = (id) => {
    window.location.href = `/super-admin/admin/${id}`;
  };

  return (
    <div style={s.layout}>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap');
        @keyframes spin   { to { transform: rotate(360deg); } }
        @keyframes fadeIn { from{opacity:0;transform:translateY(10px)} to{opacity:1;transform:translateY(0)} }

        .amrow:hover      { background:#F8FAFC !important; }
        .refresh-btn:hover{ background:#EFF6FF !important; color:#2563EB !important; border-color:#BFDBFE !important; }
        .srch-input:focus { border-color:#2563EB !important; outline:none; box-shadow:0 0 0 3px rgba(37,99,235,.1); }
        .filter-chip:hover{ border-color:#2563EB !important; color:#2563EB !important; }
        .view-btn:hover    { background:#1D4ED8 !important; }
        .page-btn:hover:not(:disabled) { background:#EFF6FF !important; color:#2563EB !important; border-color:#BFDBFE !important; }
        .page-btn:disabled { opacity:.4; cursor:not-allowed; }
      `}</style>

      <SuperAdminSidebar />
      <div style={s.main}>

        {/* ── HEADER ── */}
        <div style={s.header}>
          <div>
            <div style={s.breadcrumb}>
              <FiGrid size={10} />
              <span style={{ color: "#2563EB", fontWeight: 700 }}>Super Admin</span>
              <FiArrowRight size={9} style={{ color: "#CBD5E1" }} />
              <span>Admin Management</span>
            </div>
            <h1 style={s.title}>Admin Management</h1>
            <p style={s.subtitle}>Monitor and manage every hotel administrator from one place</p>
          </div>
          <button className="refresh-btn" style={s.refreshBtn}
            onClick={() => fetchAdmins(true)} disabled={refreshing}>
            <FiRefreshCw size={14} style={refreshing ? { animation: "spin .8s linear infinite" } : {}} />
            {refreshing ? "Syncing..." : "Refresh"}
          </button>
        </div>

        {/* ── ERROR STATE ── */}
        {error && !loading && (
          <div style={s.errorBanner}>
            <FiAlertCircle size={16} />
            <span>{error}</span>
            <button style={s.errorRetry} onClick={() => fetchAdmins()}>Retry</button>
          </div>
        )}

        {loading ? (
          <Loader />
        ) : (
          <>
            {/* ── SUMMARY CARDS ── */}
            <div style={s.summaryGrid}>
              <SummaryCard icon={<FiShield size={18} color="#2563EB" />} bg="#EFF6FF"
                label="Total Admins" value={totalAdmins} sub="Across all hotels" />
              <SummaryCard icon={<FiCheckCircle size={18} color="#10B981" />} bg="#ECFDF5"
                label="Active Admins" value={activeAdmins} sub="Verified accounts" />
              <SummaryCard icon={<FiXCircle size={18} color="#EF4444" />} bg="#FEF2F2"
                label="Inactive Admins" value={inactiveAdmins} sub="Unverified accounts" />
              <SummaryCard icon={<FiTarget size={18} color="#8B5CF6" />} bg="#F5F3FF"
                label="Total Tickets Managed" value={totalTickets} sub="System-wide" />
            </div>

            {/* ── SEARCH + FILTER TOOLBAR ── */}
            <div style={s.toolbar}>
              <div style={s.searchWrap}>
                <FiSearch size={14} style={{ color: "#94A3B8", flexShrink: 0 }} />
                <input
                  className="srch-input"
                  style={s.searchInput}
                  placeholder="Search by name, email, username or phone..."
                  value={search}
                  onChange={e => setSearch(e.target.value)}
                />
                {search && (
                  <button style={s.searchClear} onClick={() => setSearch("")}>
                    <FiX size={12} />
                  </button>
                )}
              </div>

              <div style={s.filterGroup}>
                {["All", "Active", "Inactive"].map(f => (
                  <button
                    key={f}
                    className="filter-chip"
                    style={{
                      ...s.filterChip,
                      ...(statusFilter === f ? s.filterChipActive : {}),
                    }}
                    onClick={() => setStatusFilter(f)}
                  >
                    {f}
                  </button>
                ))}
              </div>
            </div>

            {/* ── TABLE ── */}
            <div style={s.tableCard}>
              <div style={s.tableHeadRow}>
                <span style={{ ...s.th, flex: 2.4 }}>Admin</span>
                <span style={{ ...s.th, flex: 1.6 }}>Contact</span>
                <span style={{ ...s.th, flex: 1.2 }}>Joined</span>
                <span style={{ ...s.th, flex: 0.9, textAlign: "center" }}>Status</span>
                <span style={{ ...s.th, flex: 1, textAlign: "center" }}>Tickets</span>
                <span style={{ ...s.th, flex: 1.3, textAlign: "center" }}>Performance</span>
                <span style={{ ...s.th, flex: 1, textAlign: "right" }}>Action</span>
              </div>

              {paginated.length === 0 ? (
                <EmptyState hasFilters={search || statusFilter !== "All"} />
              ) : (
                paginated.map(a => {
                  const badge = performanceBadge(a);
                  return (
                    <motion.div
                      key={a.id}
                      className="amrow"
                      style={s.tableRow}
                      initial={{ opacity: 0, y: 6 }}
                      animate={{ opacity: 1, y: 0 }}
                      transition={{ duration: 0.2 }}
                    >
                      <div style={{ ...s.cell, flex: 2.4 }}>
                        <div style={s.avatar}>
                          {a.profile_image
                            ? <img src={`${BASE_URL}/${a.profile_image}`} alt={a.full_name} style={s.avatarImg} />
                            : (a.full_name || "?").charAt(0).toUpperCase()}
                        </div>
                        <div style={{ minWidth: 0 }}>
                          <div style={s.adminName}>{a.full_name || "Unnamed Admin"}</div>
                          <div style={s.adminSub}>{a.department || "—"} · {a.designation || "Admin"}</div>
                        </div>
                      </div>

                      <div style={{ ...s.cell, flex: 1.6, flexDirection: "column", alignItems: "flex-start", gap: 3 }}>
                        <span style={s.contactLine}><FiMail size={10} /> {a.email || "—"}</span>
                        <span style={s.contactLine}><FiPhone size={10} /> {a.phone || "—"}</span>
                      </div>

                      <div style={{ ...s.cell, flex: 1.2 }}>
                        <span style={s.contactLine}>
                          <FiCalendar size={10} />
                          {a.created_at
                            ? new Date(a.created_at).toLocaleDateString("en-IN", { day: "2-digit", month: "short", year: "numeric" })
                            : "—"}
                        </span>
                      </div>

                      <div style={{ ...s.cell, flex: 0.9, justifyContent: "center" }}>
                        {a.is_verified ? (
                          <span style={{ ...s.statusPill, color: "#10B981", background: "#ECFDF5", border: "1px solid #A7F3D0" }}>
                            <FiCheckCircle size={10} /> Active
                          </span>
                        ) : (
                          <span style={{ ...s.statusPill, color: "#EF4444", background: "#FEF2F2", border: "1px solid #FECACA" }}>
                            <FiXCircle size={10} /> Inactive
                          </span>
                        )}
                      </div>

                      <div style={{ ...s.cell, flex: 1, justifyContent: "center" }}>
                        <div style={{ textAlign: "center" }}>
                          <div style={{ fontSize: 13, fontWeight: 800, color: "#0F172A" }}>{a.stats?.totalTickets || 0}</div>
                          <div style={{ fontSize: 9, color: "#94A3B8", fontWeight: 600 }}>
                            {a.stats?.pendingTickets || 0} pending
                          </div>
                        </div>
                      </div>

                      <div style={{ ...s.cell, flex: 1.3, justifyContent: "center" }}>
                        <span style={{ ...s.badge, color: badge.color, background: badge.bg }}>
                          {badge.label}
                        </span>
                      </div>

                      <div style={{ ...s.cell, flex: 1, justifyContent: "flex-end" }}>
                        <button className="view-btn" style={s.viewBtn} onClick={() => handleViewDetails(a.id)}>
                          <FiEye size={12} /> View
                        </button>
                      </div>
                    </motion.div>
                  );
                })
              )}
            </div>

            {/* ── PAGINATION ── */}
            {filtered.length > 0 && (
              <div style={s.pagination}>
                <span style={s.pageInfo}>
                  Showing <b>{(page - 1) * PAGE_SIZE + 1}</b>–<b>{Math.min(page * PAGE_SIZE, filtered.length)}</b> of <b>{filtered.length}</b> admins
                </span>
                <div style={s.pageControls}>
                  <button className="page-btn" style={s.pageBtn} disabled={page === 1}
                    onClick={() => setPage(p => Math.max(1, p - 1))}>
                    <FiChevronLeft size={14} />
                  </button>
                  {Array.from({ length: totalPages }, (_, i) => i + 1)
                    .filter(p => p === 1 || p === totalPages || Math.abs(p - page) <= 1)
                    .reduce((acc, p, idx, arr) => {
                      if (idx > 0 && p - arr[idx - 1] > 1) acc.push("...");
                      acc.push(p);
                      return acc;
                    }, [])
                    .map((p, i) =>
                      p === "..." ? (
                        <span key={`dots-${i}`} style={s.pageDots}>…</span>
                      ) : (
                        <button
                          key={p}
                          className="page-btn"
                          style={{ ...s.pageBtn, ...(p === page ? s.pageBtnActive : {}) }}
                          onClick={() => setPage(p)}
                        >
                          {p}
                        </button>
                      )
                    )}
                  <button className="page-btn" style={s.pageBtn} disabled={page === totalPages}
                    onClick={() => setPage(p => Math.min(totalPages, p + 1))}>
                    <FiChevronRight size={14} />
                  </button>
                </div>
              </div>
            )}
          </>
        )}
      </div>
    </div>
  );
};

/* ─── SUMMARY CARD ───────────────────────────────────────────────────────── */
const SummaryCard = ({ icon, bg, label, value, sub }) => (
  <div style={s.summaryCard}>
    <div style={{ ...s.summaryIcon, background: bg }}>{icon}</div>
    <div>
      <div style={s.summaryLabel}>{label}</div>
      <div style={s.summaryVal}>{value}</div>
      <div style={s.summarySub}>{sub}</div>
    </div>
  </div>
);

/* ─── EMPTY STATE ────────────────────────────────────────────────────────── */
const EmptyState = ({ hasFilters }) => (
  <div style={s.emptyState}>
    <FiUsers size={32} style={{ color: "#CBD5E1", marginBottom: 12 }} />
    <div style={{ fontSize: 15, fontWeight: 800, color: "#334155" }}>
      {hasFilters ? "No admins match your search" : "No admins found"}
    </div>
    <div style={{ fontSize: 12, color: "#94A3B8", marginTop: 4 }}>
      {hasFilters ? "Try adjusting your search or filter" : "Admins will appear here once created"}
    </div>
  </div>
);

/* ─── LOADER ─────────────────────────────────────────────────────────────── */
const Loader = () => (
  <div style={{ display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", padding: "100px 0", gap: 14 }}>
    <div style={{ width: 48, height: 48, border: "3px solid #E2E8F0", borderTopColor: "#2563EB", borderRadius: "50%", animation: "spin 1s linear infinite" }} />
    <div style={{ fontSize: 13, color: "#94A3B8", fontWeight: 600 }}>Loading admin data...</div>
  </div>
);

/* ─── STYLES ─────────────────────────────────────────────────────────────── */
const s = {
  layout: { display: "flex", background: "#F8FAFC", minHeight: "100vh", fontFamily: "'Inter',sans-serif" },
  main:   { marginLeft: 280, padding: "32px 36px", flex: 1, minWidth: 0 },

  header:     { display: "flex", justifyContent: "space-between", alignItems: "flex-start", marginBottom: 24 },
  breadcrumb: { display: "flex", alignItems: "center", gap: 6, fontSize: 11, color: "#94A3B8", fontWeight: 600, marginBottom: 6 },
  title:      { margin: 0, fontSize: 28, fontWeight: 900, color: "#0F172A", letterSpacing: "-0.5px" },
  subtitle:   { margin: "4px 0 0", fontSize: 13, color: "#94A3B8", fontWeight: 500 },
  refreshBtn: { padding: "10px 18px", borderRadius: 12, border: "1px solid #E2E8F0", background: "#FFF", color: "#64748B", fontWeight: 700, fontSize: 12, cursor: "pointer", display: "flex", alignItems: "center", gap: 6, transition: "0.2s" },

  errorBanner: { display: "flex", alignItems: "center", gap: 10, padding: "14px 18px", background: "#FEF2F2", border: "1px solid #FECACA", borderRadius: 12, color: "#EF4444", fontSize: 13, fontWeight: 600, marginBottom: 20 },
  errorRetry:  { marginLeft: "auto", padding: "6px 14px", borderRadius: 8, border: "1px solid #FECACA", background: "#FFF", color: "#EF4444", fontWeight: 700, fontSize: 12, cursor: "pointer" },

  summaryGrid: { display: "grid", gridTemplateColumns: "repeat(4,1fr)", gap: 14, marginBottom: 22 },
  summaryCard: { background: "#FFF", borderRadius: 16, padding: "18px 20px", border: "1px solid #F0F2F5", display: "flex", alignItems: "center", gap: 14, boxShadow: "0 2px 8px rgba(15,23,42,0.03)" },
  summaryIcon: { width: 42, height: 42, borderRadius: 12, display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 },
  summaryLabel:{ fontSize: 10, color: "#94A3B8", fontWeight: 700, textTransform: "uppercase", letterSpacing: .5 },
  summaryVal:  { fontSize: 22, fontWeight: 900, color: "#0F172A", marginTop: 2 },
  summarySub:  { fontSize: 11, color: "#94A3B8", fontWeight: 500, marginTop: 2 },

  toolbar:    { display: "flex", justifyContent: "space-between", alignItems: "center", gap: 16, marginBottom: 18, flexWrap: "wrap" },
  searchWrap: { display: "flex", alignItems: "center", gap: 10, background: "#FFF", border: "1px solid #E2E8F0", borderRadius: 12, padding: "10px 14px", flex: 1, minWidth: 280 },
  searchInput:{ border: "none", outline: "none", flex: 1, fontSize: 13, fontWeight: 500, color: "#0F172A", fontFamily: "'Inter',sans-serif" },
  searchClear:{ background: "#F1F5F9", border: "none", borderRadius: "50%", width: 20, height: 20, cursor: "pointer", display: "flex", alignItems: "center", justifyContent: "center", color: "#64748B" },

  filterGroup: { display: "flex", gap: 8 },
  filterChip:  { padding: "9px 16px", borderRadius: 10, border: "1px solid #E2E8F0", background: "#FFF", color: "#64748B", fontWeight: 700, fontSize: 12, cursor: "pointer", transition: "0.15s" },
  filterChipActive: { background: "#2563EB", borderColor: "#2563EB", color: "#FFF" },

  tableCard:    { background: "#FFF", borderRadius: 18, border: "1px solid #F0F2F5", boxShadow: "0 2px 12px rgba(15,23,42,.03)", overflow: "hidden", marginBottom: 20 },
  tableHeadRow: { display: "flex", gap: 8, padding: "14px 22px", background: "#F8FAFC", borderBottom: "1px solid #F0F2F5" },
  th:           { fontSize: 10, fontWeight: 800, color: "#94A3B8", textTransform: "uppercase", letterSpacing: .5 },
  tableRow:     { display: "flex", gap: 8, alignItems: "center", padding: "16px 22px", borderBottom: "1px solid #F8FAFC", transition: "background .12s" },
  cell:         { display: "flex", alignItems: "center", gap: 10, minWidth: 0 },

  avatar:    { width: 38, height: 38, borderRadius: 10, background: "linear-gradient(135deg,#2563EB,#1D4ED8)", color: "#FFF", fontSize: 14, fontWeight: 900, display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0, overflow: "hidden" },
  avatarImg: { width: "100%", height: "100%", objectFit: "cover" },
  adminName: { fontSize: 13, fontWeight: 800, color: "#0F172A", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" },
  adminSub:  { fontSize: 11, color: "#94A3B8", fontWeight: 500, marginTop: 2, overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" },

  contactLine: { display: "flex", alignItems: "center", gap: 5, fontSize: 11, color: "#64748B", fontWeight: 600 },

  statusPill: { display: "inline-flex", alignItems: "center", gap: 4, padding: "4px 10px", borderRadius: 20, fontSize: 10, fontWeight: 700, whiteSpace: "nowrap" },
  badge:      { padding: "5px 12px", borderRadius: 20, fontSize: 10, fontWeight: 800, whiteSpace: "nowrap" },

  viewBtn: { display: "flex", alignItems: "center", gap: 6, padding: "8px 14px", borderRadius: 10, border: "none", background: "#2563EB", color: "#FFF", fontWeight: 700, fontSize: 11, cursor: "pointer", transition: "0.15s" },

  emptyState: { display: "flex", flexDirection: "column", alignItems: "center", padding: "70px 0" },

  pagination:    { display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: 12 },
  pageInfo:      { fontSize: 12, color: "#94A3B8", fontWeight: 600 },
  pageControls:  { display: "flex", alignItems: "center", gap: 6 },
  pageBtn:       { width: 32, height: 32, borderRadius: 8, border: "1px solid #E2E8F0", background: "#FFF", color: "#64748B", fontWeight: 700, fontSize: 12, cursor: "pointer", display: "flex", alignItems: "center", justifyContent: "center", transition: "0.15s" },
  pageBtnActive: { background: "#2563EB", borderColor: "#2563EB", color: "#FFF" },
  pageDots:      { color: "#CBD5E1", fontWeight: 700, padding: "0 4px" },
};

export default AdminManagement;