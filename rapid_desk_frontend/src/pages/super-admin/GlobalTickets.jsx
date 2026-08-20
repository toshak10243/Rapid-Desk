import React, {
  useEffect, useState, useCallback, useRef, useMemo,
} from "react";
import { useNavigate } from "react-router-dom";
import { motion, AnimatePresence } from "framer-motion";
import {
  PieChart, Pie, Cell, AreaChart, Area,
  XAxis, YAxis, CartesianGrid, Tooltip,
  ResponsiveContainer,
} from "recharts";
import {
  FiMessageSquare, FiCheckCircle, FiXCircle, FiAlertCircle,
  FiPause, FiZap, FiCalendar, FiRefreshCw, FiDownload,
  FiSearch, FiFilter, FiEye, FiTrendingUp, FiBarChart2,
  FiTag, FiUser, FiUsers, FiSliders, FiArrowLeft,
  FiAlertTriangle, FiInfo, FiClock, FiList, FiStar,
  FiPercent, FiChevronLeft, FiChevronRight,
} from "react-icons/fi";
import SuperAdminSidebar from "../../components/SuperAdminSidebar";
import SuperAdminService from "../../services/super_admin_service";

// ─── Palette (identical to AdminDetails) ──────────────────────────────────────
const C = {
  primary:  "#2563EB",
  primaryL: "#DBEAFE",
  primaryD: "#1D4ED8",
  success:  "#059669",
  successL: "#D1FAE5",
  warning:  "#D97706",
  warningL: "#FEF3C7",
  danger:   "#DC2626",
  dangerL:  "#FEE2E2",
  info:     "#0891B2",
  infoL:    "#CFFAFE",
  slate50:  "#F8FAFC",
  slate100: "#F1F5F9",
  slate200: "#E2E8F0",
  slate300: "#CBD5E1",
  slate400: "#94A3B8",
  slate500: "#64748B",
  slate600: "#475569",
  slate700: "#334155",
  slate800: "#1E293B",
  slate900: "#0F172A",
  white:    "#FFFFFF",
  chartColors: ["#2563EB", "#059669", "#D97706", "#DC2626", "#0891B2", "#475569"],
};

// ─── Animation Variants (identical to AdminDetails) ────────────────────────────
const fadeUp  = { hidden: { opacity: 0, y: 24 }, visible: { opacity: 1, y: 0, transition: { duration: 0.45, ease: "easeOut" } } };
const fadeIn  = { hidden: { opacity: 0 },         visible: { opacity: 1, transition: { duration: 0.35 } } };
const scaleIn = { hidden: { opacity: 0, scale: 0.92 }, visible: { opacity: 1, scale: 1, transition: { duration: 0.4, ease: "easeOut" } } };
const stagger = { visible: { transition: { staggerChildren: 0.07 } } };

// ─── Helpers (identical to AdminDetails) ──────────────────────────────────────
const fmt = iso =>
  iso ? new Date(iso).toLocaleDateString("en-IN", { day: "2-digit", month: "short", year: "numeric" }) : "—";
const fmtDT = iso =>
  iso ? new Date(iso).toLocaleString("en-IN", { day: "2-digit", month: "short", year: "numeric", hour: "2-digit", minute: "2-digit" }) : "—";
const s = v => (v === undefined || v === null || v === "") ? "—" : String(v);

const priorityColor = p => {
  const map = { high: C.danger, medium: C.warning, low: C.success, critical: C.danger };
  return map[(p || "").toLowerCase()] || C.slate400;
};
const ticketStatusColor = st => {
  const map = { pending: C.warning, resolved: C.success, rejected: C.danger, hold: C.info, open: C.primary };
  return map[(st || "").toLowerCase()] || C.slate400;
};

// ─── Skeleton CSS (identical to AdminDetails) ──────────────────────────────────
const skeletonCss = `
@keyframes skeletonShimmer {
  0%   { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
`;

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE COMPONENTS  (same API as AdminDetails)
// ─────────────────────────────────────────────────────────────────────────────

function Skeleton({ w = "100%", h = 18, r = 8 }) {
  return (
    <div style={{
      width: w, height: h, borderRadius: r,
      background: "linear-gradient(90deg, #f1f5f9 25%, #e2e8f0 50%, #f1f5f9 75%)",
      backgroundSize: "200% 100%",
      animation: "skeletonShimmer 1.5s infinite",
    }} />
  );
}

function Badge({ label, color, bg }) {
  return (
    <span style={{
      display: "inline-flex", alignItems: "center", gap: 4,
      padding: "3px 10px", borderRadius: 999,
      background: bg || `${color}18`, color: color || C.slate600,
      fontSize: 11, fontWeight: 700, letterSpacing: "0.04em", textTransform: "uppercase",
      border: `1px solid ${color || C.slate300}30`, whiteSpace: "nowrap",
    }}>{label}</span>
  );
}

function Card({ children, style, hover = true, p = 24 }) {
  const [hov, setHov] = useState(false);
  return (
    <div
      onMouseEnter={() => hover && setHov(true)}
      onMouseLeave={() => hover && setHov(false)}
      style={{
        background: C.white, borderRadius: 16, padding: p,
        boxShadow: hov
          ? "0 12px 40px rgba(37,99,235,0.13), 0 2px 8px rgba(0,0,0,0.06)"
          : "0 2px 12px rgba(0,0,0,0.06), 0 1px 3px rgba(0,0,0,0.04)",
        border: `1px solid ${hov ? C.primaryL : C.slate200}`,
        transition: "all 0.25s ease",
        transform: hov ? "translateY(-2px)" : "translateY(0)",
        ...style,
      }}
    >{children}</div>
  );
}

function SectionTitle({ icon: Icon, title, sub }) {
  return (
    <div style={{ display: "flex", alignItems: "center", gap: 10, marginBottom: 20 }}>
      <div style={{
        width: 38, height: 38, borderRadius: 10,
        background: C.primaryL, display: "flex", alignItems: "center", justifyContent: "center",
      }}>
        <Icon size={18} color={C.primary} />
      </div>
      <div>
        <div style={{ fontWeight: 700, fontSize: 16, color: C.slate800 }}>{title}</div>
        {sub && <div style={{ fontSize: 12, color: C.slate400, marginTop: 1 }}>{sub}</div>}
      </div>
    </div>
  );
}

function StatCard({ icon: Icon, label, value, color, sub }) {
  const [hov, setHov] = useState(false);
  return (
    <motion.div
      variants={fadeUp}
      onMouseEnter={() => setHov(true)}
      onMouseLeave={() => setHov(false)}
      style={{
        background: C.white, borderRadius: 16, padding: "20px 22px",
        boxShadow: hov
          ? `0 12px 32px ${color}22, 0 2px 8px rgba(0,0,0,0.06)`
          : "0 2px 10px rgba(0,0,0,0.05)",
        border: `1px solid ${hov ? color + "44" : C.slate200}`,
        transition: "all 0.25s ease",
        transform: hov ? "translateY(-3px) scale(1.01)" : "translateY(0) scale(1)",
        cursor: "default", display: "flex", flexDirection: "column", gap: 12,
      }}
    >
      <div style={{
        width: 44, height: 44, borderRadius: 12,
        background: `${color}15`,
        display: "flex", alignItems: "center", justifyContent: "center",
      }}>
        <Icon size={20} color={color} />
      </div>
      <div>
        <div style={{ fontSize: 28, fontWeight: 800, color: C.slate900, lineHeight: 1, letterSpacing: "-0.02em" }}>
          {value ?? "—"}
        </div>
        <div style={{ fontSize: 12, fontWeight: 600, color: C.slate500, marginTop: 4, textTransform: "uppercase", letterSpacing: "0.06em" }}>
          {label}
        </div>
        {sub && <div style={{ fontSize: 11, color: C.slate400, marginTop: 3 }}>{sub}</div>}
      </div>
    </motion.div>
  );
}

function ChartTooltip({ active, payload, label }) {
  if (!active || !payload?.length) return null;
  return (
    <div style={{ background: C.slate800, borderRadius: 10, padding: "10px 14px", boxShadow: "0 8px 24px rgba(0,0,0,0.2)" }}>
      <div style={{ fontSize: 11, color: C.slate400, marginBottom: 6, fontWeight: 600 }}>{label}</div>
      {payload.map((p, i) => (
        <div key={i} style={{ display: "flex", alignItems: "center", gap: 8, marginBottom: 3 }}>
          <div style={{ width: 8, height: 8, borderRadius: "50%", background: p.color }} />
          <span style={{ fontSize: 12, color: C.white, fontWeight: 600 }}>{p.name}: {p.value}</span>
        </div>
      ))}
    </div>
  );
}

// ─── Filter Select ─────────────────────────────────────────────────────────────
function FilterSelect({ label, value, onChange, options, width = 150 }) {
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
      <label style={{ fontSize: 10, fontWeight: 700, color: C.slate500, textTransform: "uppercase", letterSpacing: "0.06em" }}>
        {label}
      </label>
      <select
        value={value}
        onChange={e => onChange(e.target.value)}
        style={{
          width, padding: "8px 10px", borderRadius: 9,
          border: `1.5px solid ${value ? C.primary : C.slate200}`,
          background: value ? C.primaryL : C.white,
          color: value ? C.primaryD : C.slate700,
          fontSize: 13, fontWeight: value ? 700 : 500,
          cursor: "pointer", outline: "none", fontFamily: "inherit",
          transition: "all 0.18s ease",
          appearance: "none", backgroundImage: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2394A3B8' stroke-width='2'%3E%3Cpolyline points='6 9 12 15 18 9'%3E%3C/polyline%3E%3C/svg%3E")`,
          backgroundRepeat: "no-repeat", backgroundPosition: "right 8px center",
          paddingRight: 28,
        }}
      >
        <option value="">All {label}</option>
        {options.map(o => (
          <option key={o.value ?? o} value={o.value ?? o}>{o.label ?? o}</option>
        ))}
      </select>
    </div>
  );
}

// ─── DateRangeInput ────────────────────────────────────────────────────────────
function DateRangeInput({ startDate, endDate, onStartChange, onEndChange }) {
  const inputStyle = active => ({
    padding: "8px 10px", borderRadius: 9,
    border: `1.5px solid ${active ? C.primary : C.slate200}`,
    background: active ? C.primaryL : C.white,
    color: C.slate700, fontSize: 13, fontWeight: 500,
    cursor: "pointer", outline: "none", fontFamily: "inherit",
    transition: "all 0.18s ease", width: 140,
  });
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
      <label style={{ fontSize: 10, fontWeight: 700, color: C.slate500, textTransform: "uppercase", letterSpacing: "0.06em" }}>
        Date Range
      </label>
      <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
        <input type="date" value={startDate} onChange={e => onStartChange(e.target.value)} style={inputStyle(!!startDate)} />
        <span style={{ fontSize: 12, color: C.slate400, fontWeight: 600 }}>to</span>
        <input type="date" value={endDate}   onChange={e => onEndChange(e.target.value)}   style={inputStyle(!!endDate)} />
      </div>
    </div>
  );
}

// ─── Skeleton Loading Page ─────────────────────────────────────────────────────
function SkeletonPage() {
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 24 }}>
      <style>{skeletonCss}</style>
      {/* KPI row */}
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill,minmax(160px,1fr))", gap: 14 }}>
        {[...Array(8)].map((_, i) => <Skeleton key={i} h={120} r={16} />)}
      </div>
      {/* Search + filters */}
      <Skeleton h={52} r={12} />
      <div style={{ display: "flex", gap: 12 }}>
        {[...Array(5)].map((_, i) => <Skeleton key={i} w={140} h={60} r={10} />)}
      </div>
      {/* Charts + summary */}
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 280px", gap: 20 }}>
        <Skeleton h={240} r={16} />
        <Skeleton h={240} r={16} />
        <Skeleton h={240} r={16} />
      </div>
      {/* Table */}
      <Skeleton h={360} r={16} />
    </div>
  );
}

// ─── Error State ───────────────────────────────────────────────────────────────
function ErrorState({ message, onRetry }) {
  return (
    <motion.div
      variants={scaleIn} initial="hidden" animate="visible"
      style={{ display: "flex", flexDirection: "column", alignItems: "center",
        justifyContent: "center", padding: 80, textAlign: "center" }}
    >
      <div style={{ width: 80, height: 80, borderRadius: "50%", background: C.dangerL,
        display: "flex", alignItems: "center", justifyContent: "center", marginBottom: 20 }}>
        <FiAlertTriangle size={36} color={C.danger} />
      </div>
      <div style={{ fontSize: 22, fontWeight: 800, color: C.slate800, marginBottom: 8 }}>Something went wrong</div>
      <div style={{ fontSize: 14, color: C.slate500, marginBottom: 28, maxWidth: 360 }}>
        {message || "Failed to load tickets. Please try again."}
      </div>
      <motion.button
        whileHover={{ scale: 1.04 }} whileTap={{ scale: 0.97 }}
        onClick={onRetry}
        style={{ display: "flex", alignItems: "center", gap: 8, padding: "12px 28px",
          background: C.primary, color: C.white, border: "none", borderRadius: 10,
          fontWeight: 700, fontSize: 14, cursor: "pointer",
          boxShadow: `0 4px 14px ${C.primary}40`, fontFamily: "inherit" }}
      >
        <FiRefreshCw size={16} /> Retry
      </motion.button>
    </motion.div>
  );
}

// ─── Empty State ───────────────────────────────────────────────────────────────
function EmptyTickets() {
  return (
    <motion.div
      variants={scaleIn} initial="hidden" animate="visible"
      style={{ display: "flex", flexDirection: "column", alignItems: "center",
        padding: "72px 24px", textAlign: "center" }}
    >
      {/* Illustration */}
      <div style={{ position: "relative", marginBottom: 28 }}>
        <div style={{ width: 100, height: 100, borderRadius: "50%", background: C.slate100,
          display: "flex", alignItems: "center", justifyContent: "center" }}>
          <FiMessageSquare size={44} color={C.slate300} />
        </div>
        <div style={{ position: "absolute", top: -4, right: -4, width: 28, height: 28,
          borderRadius: "50%", background: C.primaryL,
          display: "flex", alignItems: "center", justifyContent: "center" }}>
          <FiSearch size={14} color={C.primary} />
        </div>
      </div>
      <div style={{ fontSize: 20, fontWeight: 800, color: C.slate700, marginBottom: 8 }}>
        No Tickets Found
      </div>
      <div style={{ fontSize: 14, color: C.slate400, maxWidth: 380, lineHeight: 1.6 }}>
        No tickets match your current filters. Try adjusting your search or filter criteria to find what you're looking for.
      </div>
    </motion.div>
  );
}

// ─── Summary Metric Row ────────────────────────────────────────────────────────
function SummaryMetric({ icon: Icon, label, value, color }) {
  return (
    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between",
      padding: "11px 14px", background: C.slate50, borderRadius: 10,
      border: `1px solid ${C.slate200}` }}>
      <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
        <div style={{ width: 32, height: 32, borderRadius: 8, background: `${color}14`,
          display: "flex", alignItems: "center", justifyContent: "center" }}>
          <Icon size={14} color={color} />
        </div>
        <span style={{ fontSize: 13, color: C.slate600, fontWeight: 500 }}>{label}</span>
      </div>
      <span style={{ fontSize: 15, fontWeight: 800, color: color }}>{s(value)}</span>
    </div>
  );
}

// ─── Export CSV (UI-only) ──────────────────────────────────────────────────────
function exportCsv(tickets) {
  const cols = ["ticket_id", "title", "raised_by", "admin", "category", "priority", "status", "assigned_to", "created_at"];
  const header = cols.join(",");
  const rows = tickets.map(t => cols.map(c => `"${s(t[c]).replace(/"/g, '""')}"`).join(","));
  const csv = [header, ...rows].join("\n");
  const blob = new Blob([csv], { type: "text/csv" });
  const url  = URL.createObjectURL(blob);
  const a = document.createElement("a"); a.href = url;
  a.download = `tickets_${new Date().toISOString().slice(0,10)}.csv`;
  a.click(); URL.revokeObjectURL(url);
}

// ─────────────────────────────────────────────────────────────────────────────
// MAIN COMPONENT
// ─────────────────────────────────────────────────────────────────────────────
const ROWS_OPTIONS = [10, 20, 50, 100];

export default function GlobalTickets() {
  const navigate = useNavigate();

  // ── Data ──
  const [data,    setData]    = useState(null);
  const [loading, setLoading] = useState(true);
  const [error,   setError]   = useState(null);

  // ── Search ──
  const [search,   setSearch]   = useState("");
  const [debSearch, setDebSearch] = useState("");
  const debRef = useRef(null);

  // ── Filters ──
  const [filters, setFilters] = useState({
    status: "", priority: "", admin: "", category: "",
    sub_category: "", hod: "", start_date: "", end_date: "", sort: "newest",
  });

  // ── Pagination ──
  const [page,     setPage]     = useState(1);
  const [rowsPerPage, setRowsPerPage] = useState(20);

  // ── Filter options from API meta ──
  const meta = data?.meta || {};
  const adminOptions       = (meta.admins       || []).map(a => ({ value: a.id ?? a, label: a.name ?? a }));
  const categoryOptions    = (meta.categories   || []).map(c => ({ value: c.id ?? c, label: c.name ?? c }));
  const subCatOptions      = (meta.sub_categories || []).map(c => ({ value: c.id ?? c, label: c.name ?? c }));
  const hodOptions         = (meta.hods          || []).map(h => ({ value: h.id ?? h, label: h.name ?? h }));

  const SORT_OPTIONS = [
    { value: "newest",   label: "Newest First"   },
    { value: "oldest",   label: "Oldest First"   },
    { value: "priority", label: "Priority"       },
    { value: "status",   label: "Status"         },
  ];
  const STATUS_OPTIONS   = ["open","pending","resolved","rejected","hold"];
  const PRIORITY_OPTIONS = ["low","medium","high","critical"];

  // ── Debounced search ──
  useEffect(() => {
    clearTimeout(debRef.current);
    debRef.current = setTimeout(() => setDebSearch(search), 400);
    return () => clearTimeout(debRef.current);
  }, [search]);

  // ── Fetch ──
  const load = useCallback(async () => {
    setLoading(true); setError(null);
    try {
      const params = {
        ...filters,
        search:   debSearch || undefined,
        page,
        per_page: rowsPerPage,
      };
      // Strip empty strings
      Object.keys(params).forEach(k => (params[k] === "" || params[k] === undefined) && delete params[k]);
      const res = await SuperAdminService.getGlobalTickets(params);
      setData(res?.data ?? res);
    } catch (e) {
      setError(e?.message || "Failed to load tickets.");
    } finally {
      setLoading(false);
    }
  }, [filters, debSearch, page, rowsPerPage]);

  useEffect(() => { load(); }, [load]);

  // Reset page when filters/search change
  useEffect(() => { setPage(1); }, [filters, debSearch, rowsPerPage]);

  // ── Derived ──
  const tickets    = data?.tickets    || data?.data  || [];
  const kpi        = data?.kpi        || data?.stats || {};
  const summary    = data?.summary    || {};
  const chartData  = data?.charts     || {};
  const pagination = data?.pagination || {};
  const totalPages = pagination.total_pages ?? (Math.ceil(((pagination.total ?? tickets.length) || 0) / rowsPerPage) || 1);

  const statusDist = useMemo(() => {
    const dist = chartData.status_distribution || [];
    if (dist.length) return dist;
    // Fallback: derive from kpi
    return [
      { name: "Open",     value: kpi.open_tickets      || 0 },
      { name: "Pending",  value: kpi.pending_tickets    || 0 },
      { name: "Resolved", value: kpi.resolved_tickets   || 0 },
      { name: "Rejected", value: kpi.rejected_tickets   || 0 },
      { name: "Hold",     value: kpi.hold_tickets       || 0 },
    ].filter(d => d.value > 0);
  }, [chartData, kpi]);

  const trendData = chartData.ticket_trend || chartData.trend || [];

  // Active filter count for badge
  const activeFilterCount = Object.values(filters).filter(v => v && v !== "newest").length;

  // ── Reset filters ──
  const resetFilters = () => {
    setFilters({ status: "", priority: "", admin: "", category: "", sub_category: "", hod: "", start_date: "", end_date: "", sort: "newest" });
    setSearch("");
  };

  const setFilter = (key, val) => setFilters(prev => ({ ...prev, [key]: val }));

  // ─────────────────────────────────────────────────────────────────────────
  // RENDER
  // ─────────────────────────────────────────────────────────────────────────
  return (
    <div style={{ display: "flex", minHeight: "100vh", background: C.slate50, fontFamily: "'Inter','Segoe UI',system-ui,sans-serif" }}>
      <style>{`
        * { box-sizing: border-box; }
        ${skeletonCss}
        ::-webkit-scrollbar { width: 6px; height: 6px; }
        ::-webkit-scrollbar-track { background: ${C.slate100}; }
        ::-webkit-scrollbar-thumb { background: ${C.slate300}; border-radius: 3px; }
        ::-webkit-scrollbar-thumb:hover { background: ${C.slate400}; }
        select option { background: ${C.white}; color: ${C.slate700}; }
      `}</style>

      {/* Sidebar */}
      <SuperAdminSidebar />

      {/* Main */}
      <div style={{ flex: 1, minWidth: 0, display: "flex", flexDirection: "column" }}>

        {/* ── Sticky Top Header ───────────────────────────────────────────── */}
        <div style={{
          position: "sticky", top: 0, zIndex: 100,
          background: "rgba(248,250,252,0.92)", backdropFilter: "blur(12px)",
          borderBottom: `1px solid ${C.slate200}`, padding: "0 32px",
        }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", height: 64 }}>
            {/* Left: breadcrumb */}
            <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <motion.button
                whileHover={{ scale: 1.07 }} whileTap={{ scale: 0.95 }}
                onClick={() => navigate("/super-admin/dashboard")}
                style={{ display: "flex", alignItems: "center", gap: 6, background: C.white,
                  border: `1px solid ${C.slate200}`, borderRadius: 8, padding: "6px 12px",
                  cursor: "pointer", color: C.slate600, fontSize: 13, fontWeight: 600, fontFamily: "inherit" }}
              >
                <FiArrowLeft size={14} /> Dashboard
              </motion.button>
              <div style={{ display: "flex", alignItems: "center", gap: 6, fontSize: 13 }}>
                <span style={{ color: C.slate400, cursor: "pointer" }}
                  onClick={() => navigate("/super-admin/dashboard")}>Super Admin</span>
                <span style={{ color: C.slate300 }}>›</span>
                <span style={{ color: C.primary, fontWeight: 700 }}>Global Tickets</span>
              </div>
            </div>

            {/* Right: actions */}
            <div style={{ display: "flex", gap: 10 }}>
              <motion.button
                whileHover={{ scale: 1.04 }} whileTap={{ scale: 0.97 }}
                onClick={load}
                style={{ display: "flex", alignItems: "center", gap: 6, padding: "8px 16px",
                  background: C.white, border: `1px solid ${C.slate200}`, borderRadius: 9,
                  cursor: "pointer", color: C.slate600, fontWeight: 600, fontSize: 13, fontFamily: "inherit" }}
              >
                <FiRefreshCw size={14} /> Refresh
              </motion.button>
              <motion.button
                whileHover={{ scale: 1.04 }} whileTap={{ scale: 0.97 }}
                onClick={() => exportCsv(tickets)}
                style={{ display: "flex", alignItems: "center", gap: 6, padding: "8px 18px",
                  background: `linear-gradient(135deg, ${C.primary}, ${C.primaryD})`, color: C.white,
                  border: "none", borderRadius: 9, cursor: "pointer", fontWeight: 700, fontSize: 13,
                  fontFamily: "inherit", boxShadow: `0 4px 14px ${C.primary}40` }}
              >
                <FiDownload size={14} /> Export CSV
              </motion.button>
            </div>
          </div>
        </div>

        {/* ── Page Body ──────────────────────────────────────────────────── */}
        <div style={{ flex: 1, padding: "28px 32px", overflowY: "auto" }}>

          {/* Page heading */}
          <motion.div variants={fadeUp} initial="hidden" animate="visible" style={{ marginBottom: 28 }}>
            <div style={{ display: "flex", alignItems: "flex-start", justifyContent: "space-between", flexWrap: "wrap", gap: 12 }}>
              <div>
                <h1 style={{ margin: 0, fontSize: 28, fontWeight: 800, color: C.slate900, letterSpacing: "-0.02em" }}>
                  Global Ticket Intelligence Center
                </h1>
                <p style={{ margin: "6px 0 0", fontSize: 15, color: C.slate500, fontWeight: 400 }}>
                  Monitor every ticket created across every admin from one centralized dashboard.
                </p>
              </div>
              {!loading && !error && (
                <div style={{ display: "flex", alignItems: "center", gap: 8, padding: "8px 16px",
                  background: C.white, border: `1px solid ${C.slate200}`, borderRadius: 10,
                  boxShadow: "0 1px 4px rgba(0,0,0,0.05)" }}>
                  <div style={{ width: 8, height: 8, borderRadius: "50%", background: C.success,
                    boxShadow: `0 0 0 3px ${C.successL}` }} />
                  <span style={{ fontSize: 12, fontWeight: 700, color: C.slate600 }}>Live Data</span>
                  <span style={{ fontSize: 12, color: C.slate400 }}>· {pagination.total ?? tickets.length} total</span>
                </div>
              )}
            </div>
          </motion.div>

          <AnimatePresence mode="wait">
            {loading ? (
              <motion.div key="loading" variants={fadeIn} initial="hidden" animate="visible" exit="hidden">
                <SkeletonPage />
              </motion.div>
            ) : error ? (
              <motion.div key="error" variants={fadeIn} initial="hidden" animate="visible" exit="hidden">
                <Card hover={false}><ErrorState message={error} onRetry={load} /></Card>
              </motion.div>
            ) : (
              <motion.div key="content" variants={stagger} initial="hidden" animate="visible"
                style={{ display: "flex", flexDirection: "column", gap: 24 }}
              >

                {/* ══ KPI CARDS ═══════════════════════════════════════════ */}
                <motion.div variants={stagger}>
                  <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill,minmax(160px,1fr))", gap: 14 }}>
                    <StatCard icon={FiList}          label="Total Tickets"    value={kpi.total_tickets}    color={C.slate600} />
                    <StatCard icon={FiMessageSquare} label="Open"             value={kpi.open_tickets}     color={C.primary}  />
                    <StatCard icon={FiAlertCircle}   label="Pending"          value={kpi.pending_tickets}  color={C.warning}  />
                    <StatCard icon={FiCheckCircle}   label="Resolved"         value={kpi.resolved_tickets} color={C.success}  />
                    <StatCard icon={FiXCircle}       label="Rejected"         value={kpi.rejected_tickets} color={C.danger}   />
                    <StatCard icon={FiPause}         label="On Hold"          value={kpi.hold_tickets}     color={C.info}     />
                    <StatCard icon={FiZap}           label="Critical"         value={kpi.critical_tickets} color={C.danger}   sub="High priority" />
                    <StatCard icon={FiCalendar}      label="Today's Tickets"  value={kpi.today_tickets}    color={C.primary}  sub="Created today" />
                  </div>
                </motion.div>

                {/* ══ SEARCH BAR ══════════════════════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <div style={{ position: "relative" }}>
                    <div style={{ position: "absolute", left: 18, top: "50%", transform: "translateY(-50%)", zIndex: 1 }}>
                      <FiSearch size={20} color={search ? C.primary : C.slate400} />
                    </div>
                    <input
                      type="text"
                      value={search}
                      onChange={e => setSearch(e.target.value)}
                      placeholder="Search Ticket ID, User, Admin, Location..."
                      style={{
                        width: "100%", padding: "15px 18px 15px 50px",
                        fontSize: 15, fontFamily: "inherit",
                        border: `2px solid ${search ? C.primary : C.slate200}`,
                        borderRadius: 14, outline: "none",
                        background: C.white, color: C.slate800,
                        boxShadow: search
                          ? `0 0 0 4px ${C.primaryL}, 0 2px 12px rgba(37,99,235,0.1)`
                          : "0 2px 8px rgba(0,0,0,0.05)",
                        transition: "all 0.2s ease",
                      }}
                    />
                    {search && (
                      <button
                        onClick={() => setSearch("")}
                        style={{ position: "absolute", right: 16, top: "50%", transform: "translateY(-50%)",
                          background: C.slate100, border: "none", borderRadius: "50%",
                          width: 28, height: 28, cursor: "pointer", display: "flex",
                          alignItems: "center", justifyContent: "center", color: C.slate500 }}
                      >×</button>
                    )}
                  </div>
                </motion.div>

                {/* ══ FILTERS ═════════════════════════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <Card hover={false} p={20}>
                    <div style={{ display: "flex", alignItems: "center", gap: 10, marginBottom: 16 }}>
                      <div style={{ width: 32, height: 32, borderRadius: 8, background: C.primaryL,
                        display: "flex", alignItems: "center", justifyContent: "center" }}>
                        <FiSliders size={15} color={C.primary} />
                      </div>
                      <span style={{ fontWeight: 700, fontSize: 14, color: C.slate700 }}>Filter &amp; Sort</span>
                      {activeFilterCount > 0 && (
                        <span style={{ fontSize: 11, fontWeight: 700, color: C.white,
                          background: C.primary, borderRadius: 999, padding: "2px 8px" }}>
                          {activeFilterCount} active
                        </span>
                      )}
                    </div>

                    <div style={{ display: "flex", flexWrap: "wrap", gap: 16, alignItems: "flex-end" }}>
                      <FilterSelect label="Status"       value={filters.status}       onChange={v => setFilter("status", v)}       options={STATUS_OPTIONS}   width={130} />
                      <FilterSelect label="Priority"     value={filters.priority}     onChange={v => setFilter("priority", v)}     options={PRIORITY_OPTIONS} width={130} />
                      <FilterSelect label="Admin"        value={filters.admin}        onChange={v => setFilter("admin", v)}        options={adminOptions}     width={160} />
                      <FilterSelect label="Category"     value={filters.category}     onChange={v => setFilter("category", v)}     options={categoryOptions}  width={160} />
                      <FilterSelect label="Sub Category" value={filters.sub_category} onChange={v => setFilter("sub_category", v)} options={subCatOptions}    width={160} />
                      <FilterSelect label="HOD"          value={filters.hod}          onChange={v => setFilter("hod", v)}          options={hodOptions}       width={150} />
                      <DateRangeInput
                        startDate={filters.start_date} endDate={filters.end_date}
                        onStartChange={v => setFilter("start_date", v)}
                        onEndChange={v => setFilter("end_date", v)}
                      />
                      <FilterSelect label="Sort By" value={filters.sort} onChange={v => setFilter("sort", v)} options={SORT_OPTIONS} width={150} />

                      {/* Reset */}
                      <div style={{ display: "flex", flexDirection: "column", gap: 4 }}>
                        <label style={{ fontSize: 10, color: "transparent", userSelect: "none" }}>Reset</label>
                        <motion.button
                          whileHover={{ scale: 1.04 }} whileTap={{ scale: 0.97 }}
                          onClick={resetFilters}
                          style={{ display: "flex", alignItems: "center", gap: 6, padding: "8px 16px",
                            background: activeFilterCount > 0 ? C.dangerL : C.slate100,
                            color: activeFilterCount > 0 ? C.danger : C.slate500,
                            border: `1.5px solid ${activeFilterCount > 0 ? C.danger + "44" : C.slate200}`,
                            borderRadius: 9, cursor: "pointer", fontWeight: 700, fontSize: 13,
                            fontFamily: "inherit", transition: "all 0.18s ease" }}
                        >
                          <FiFilter size={13} /> Reset Filters
                        </motion.button>
                      </div>
                    </div>
                  </Card>
                </motion.div>

                {/* ══ CHARTS + SUMMARY ════════════════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 280px", gap: 20 }}>

                    {/* Pie: Tickets by Status */}
                    <Card hover={false}>
                      <SectionTitle icon={FiBarChart2} title="Tickets By Status" sub="Current distribution" />
                      {statusDist.length ? (
                        <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
                          <ResponsiveContainer width={160} height={160}>
                            <PieChart>
                              <Pie data={statusDist} dataKey="value" nameKey="name" cx="50%" cy="50%"
                                outerRadius={72} innerRadius={40}>
                                {statusDist.map((_, i) => (
                                  <Cell key={i} fill={C.chartColors[i % C.chartColors.length]} />
                                ))}
                              </Pie>
                              <Tooltip content={<ChartTooltip />} />
                            </PieChart>
                          </ResponsiveContainer>
                          <div style={{ display: "flex", flexDirection: "column", gap: 8, flex: 1, minWidth: 0 }}>
                            {statusDist.map((item, i) => (
                              <div key={i} style={{ display: "flex", alignItems: "center", gap: 8 }}>
                                <div style={{ width: 10, height: 10, borderRadius: "50%", flexShrink: 0,
                                  background: C.chartColors[i % C.chartColors.length] }} />
                                <span style={{ fontSize: 12, color: C.slate600, flex: 1, fontWeight: 500 }}>{item.name}</span>
                                <span style={{ fontSize: 13, fontWeight: 800, color: C.slate800 }}>{item.value}</span>
                              </div>
                            ))}
                          </div>
                        </div>
                      ) : (
                        <div style={{ display: "flex", alignItems: "center", justifyContent: "center", height: 160, color: C.slate400, fontSize: 13 }}>
                          No distribution data
                        </div>
                      )}
                    </Card>

                    {/* Area: Ticket Trend */}
                    <Card hover={false}>
                      <SectionTitle icon={FiTrendingUp} title="Ticket Trend" sub="Volume over time" />
                      {trendData.length ? (
                        <ResponsiveContainer width="100%" height={180}>
                          <AreaChart data={trendData} margin={{ top: 4, right: 4, bottom: 0, left: -20 }}>
                            <defs>
                              <linearGradient id="gtGrad" x1="0" y1="0" x2="0" y2="1">
                                <stop offset="5%"  stopColor={C.primary} stopOpacity={0.18} />
                                <stop offset="95%" stopColor={C.primary} stopOpacity={0} />
                              </linearGradient>
                            </defs>
                            <CartesianGrid strokeDasharray="3 3" stroke={C.slate200} />
                            <XAxis dataKey="date" tick={{ fontSize: 10, fill: C.slate400 }} />
                            <YAxis tick={{ fontSize: 10, fill: C.slate400 }} />
                            <Tooltip content={<ChartTooltip />} />
                            <Area type="monotone" dataKey="tickets" name="Tickets"
                              stroke={C.primary} strokeWidth={2.5}
                              fill="url(#gtGrad)" dot={{ r: 3, fill: C.primary }} />
                          </AreaChart>
                        </ResponsiveContainer>
                      ) : (
                        <div style={{ display: "flex", alignItems: "center", justifyContent: "center", height: 180, color: C.slate400, fontSize: 13 }}>
                          No trend data available
                        </div>
                      )}
                    </Card>

                    {/* Summary Panel */}
                    <Card hover={false}>
                      <SectionTitle icon={FiZap} title="Summary" sub="Key insights" />
                      <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
                        <SummaryMetric
                          icon={FiStar}    label="Top Admin"         color={C.primary}
                          value={summary.top_admin || meta.top_admin || "—"} />
                        <SummaryMetric
                          icon={FiTag}     label="Most Active Cat."  color={C.info}
                          value={summary.most_active_category || "—"} />
                        <SummaryMetric
                          icon={FiClock}   label="Avg Resolution"    color={C.success}
                          value={summary.avg_resolution_time ? `${summary.avg_resolution_time}h` : "—"} />
                        <SummaryMetric
                          icon={FiZap}     label="Critical Tickets"  color={C.danger}
                          value={kpi.critical_tickets ?? summary.critical_tickets ?? "—"} />
                        <SummaryMetric
                          icon={FiPercent} label="Pending %"         color={C.warning}
                          value={summary.pending_percent
                            ? `${summary.pending_percent}%`
                            : (kpi.total_tickets && kpi.pending_tickets)
                              ? `${Math.round((kpi.pending_tickets / kpi.total_tickets) * 100)}%`
                              : "—"} />
                        <SummaryMetric
                          icon={FiStar}    label="Satisfaction"      color={C.success}
                          value={summary.customer_satisfaction
                            ? `${summary.customer_satisfaction}%`
                            : summary.csat ?? "—"} />
                      </div>
                    </Card>
                  </div>
                </motion.div>

                {/* ══ TICKET TABLE ════════════════════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <Card hover={false} p={0} style={{ overflow: "hidden" }}>
                    {/* Table header bar */}
                    <div style={{ padding: "20px 24px 16px", display: "flex", alignItems: "center",
                      justifyContent: "space-between", flexWrap: "wrap", gap: 12 }}>
                      <SectionTitle icon={FiList} title="Ticket Registry" sub={`${pagination.total ?? tickets.length} tickets total`} />
                      {/* Rows per page */}
                      <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
                        <span style={{ fontSize: 12, color: C.slate500, fontWeight: 500 }}>Rows:</span>
                        {ROWS_OPTIONS.map(r => (
                          <button key={r} onClick={() => setRowsPerPage(r)}
                            style={{ padding: "4px 10px", borderRadius: 7, cursor: "pointer",
                              border: `1.5px solid ${rowsPerPage === r ? C.primary : C.slate200}`,
                              background: rowsPerPage === r ? C.primaryL : C.white,
                              color: rowsPerPage === r ? C.primaryD : C.slate600,
                              fontWeight: rowsPerPage === r ? 700 : 500, fontSize: 12, fontFamily: "inherit" }}
                          >{r}</button>
                        ))}
                      </div>
                    </div>

                    {tickets.length === 0 ? (
                      <EmptyTickets />
                    ) : (
                      <>
                        {/* Sticky table */}
                        <div style={{ overflowX: "auto" }}>
                          <table style={{ width: "100%", borderCollapse: "collapse", minWidth: 900 }}>
                            <thead style={{ position: "sticky", top: 0, zIndex: 10 }}>
                              <tr style={{ background: C.slate800 }}>
                                {["Ticket ID","Title","Raised By","Admin","Category","Priority","Status","Assigned To","Created","Action"]
                                  .map(h => (
                                    <th key={h} style={{ padding: "12px 16px", textAlign: "left", fontSize: 11,
                                      fontWeight: 700, color: C.white, letterSpacing: "0.06em",
                                      textTransform: "uppercase", whiteSpace: "nowrap",
                                      borderBottom: `2px solid ${C.primaryD}` }}>{h}</th>
                                  ))}
                              </tr>
                            </thead>
                            <tbody>
                              {tickets.map((t, i) => (
                                <TicketRow key={t.id || t.ticket_id || i} ticket={t} index={i} navigate={navigate} />
                              ))}
                            </tbody>
                          </table>
                        </div>

                        {/* ── Pagination ── */}
                        <div style={{ padding: "16px 24px", borderTop: `1px solid ${C.slate100}`,
                          display: "flex", alignItems: "center", justifyContent: "space-between",
                          flexWrap: "wrap", gap: 12 }}>
                          <span style={{ fontSize: 13, color: C.slate500 }}>
                            Page <strong>{page}</strong> of <strong>{totalPages}</strong>
                            {pagination.total ? ` · ${pagination.total} total` : ""}
                          </span>
                          <div style={{ display: "flex", alignItems: "center", gap: 6 }}>
                            <motion.button
                              whileHover={{ scale: 1.08 }} whileTap={{ scale: 0.95 }}
                              onClick={() => setPage(p => Math.max(1, p - 1))}
                              disabled={page === 1}
                              style={{ display: "flex", alignItems: "center", justifyContent: "center",
                                width: 34, height: 34, borderRadius: 8, border: `1px solid ${C.slate200}`,
                                background: page === 1 ? C.slate100 : C.white,
                                color: page === 1 ? C.slate400 : C.slate700, cursor: page === 1 ? "not-allowed" : "pointer",
                                transition: "all 0.15s ease" }}
                            ><FiChevronLeft size={16} /></motion.button>

                            {/* Page numbers */}
                            {Array.from({ length: Math.min(5, totalPages) }, (_, i) => {
                              let p;
                              if (totalPages <= 5) p = i + 1;
                              else if (page <= 3) p = i + 1;
                              else if (page >= totalPages - 2) p = totalPages - 4 + i;
                              else p = page - 2 + i;
                              return (
                                <motion.button key={p}
                                  whileHover={{ scale: 1.08 }} whileTap={{ scale: 0.95 }}
                                  onClick={() => setPage(p)}
                                  style={{ width: 34, height: 34, borderRadius: 8, border: "none",
                                    background: page === p ? C.primary : C.white,
                                    color: page === p ? C.white : C.slate600,
                                    fontWeight: page === p ? 700 : 500, fontSize: 13,
                                    cursor: "pointer", boxShadow: page === p ? `0 2px 8px ${C.primary}44` : "none",
                                    transition: "all 0.15s ease", fontFamily: "inherit",
                                    border: page === p ? "none" : `1px solid ${C.slate200}` }}
                                >{p}</motion.button>
                              );
                            })}

                            <motion.button
                              whileHover={{ scale: 1.08 }} whileTap={{ scale: 0.95 }}
                              onClick={() => setPage(p => Math.min(totalPages, p + 1))}
                              disabled={page === totalPages}
                              style={{ display: "flex", alignItems: "center", justifyContent: "center",
                                width: 34, height: 34, borderRadius: 8, border: `1px solid ${C.slate200}`,
                                background: page === totalPages ? C.slate100 : C.white,
                                color: page === totalPages ? C.slate400 : C.slate700,
                                cursor: page === totalPages ? "not-allowed" : "pointer",
                                transition: "all 0.15s ease" }}
                            ><FiChevronRight size={16} /></motion.button>
                          </div>
                        </div>
                      </>
                    )}
                  </Card>
                </motion.div>

                {/* Bottom spacer */}
                <div style={{ height: 16 }} />
              </motion.div>
            )}
          </AnimatePresence>
        </div>
      </div>
    </div>
  );
}

// ─── Ticket Row (separated for perf — avoids re-declaring inside render) ───────
function TicketRow({ ticket: t, index: i, navigate }) {
  const [hov, setHov] = useState(false);
  return (
    <motion.tr
      initial={{ opacity: 0, x: -8 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay: i * 0.03, duration: 0.3 }}
      onMouseEnter={() => setHov(true)}
      onMouseLeave={() => setHov(false)}
      style={{
        background: hov ? C.primaryL : i % 2 === 1 ? C.slate50 : C.white,
        borderBottom: `1px solid ${C.slate200}`,
        transition: "background 0.15s ease",
        cursor: "default",
      }}
    >
      <td style={{ padding: "12px 16px", fontFamily: "monospace", fontSize: 12,
        fontWeight: 700, color: C.primary, whiteSpace: "nowrap" }}>
        #{s(t.ticket_id || t.id)}
      </td>
      <td style={{ padding: "12px 16px", fontSize: 13, color: C.slate700, fontWeight: 500,
        maxWidth: 200, overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>
        {s(t.title)}
      </td>
      <td style={{ padding: "12px 16px" }}>
        <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
          <div style={{ width: 28, height: 28, borderRadius: "50%", flexShrink: 0,
            background: `linear-gradient(135deg, ${C.primary}, ${C.info})`,
            display: "flex", alignItems: "center", justifyContent: "center",
            color: C.white, fontSize: 10, fontWeight: 700 }}>
            {s(t.raised_by || t.user_name).slice(0,1).toUpperCase()}
          </div>
          <span style={{ fontSize: 13, color: C.slate700, fontWeight: 500,
            overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap", maxWidth: 120 }}>
            {s(t.raised_by || t.user_name)}
          </span>
        </div>
      </td>
      <td style={{ padding: "12px 16px", fontSize: 12, color: C.slate600, whiteSpace: "nowrap" }}>
        {s(t.admin || t.admin_name)}
      </td>
      <td style={{ padding: "12px 16px", fontSize: 12, color: C.slate600, maxWidth: 130,
        overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>
        {s(t.category || t.category_name)}
      </td>
      <td style={{ padding: "12px 16px" }}>
        <Badge label={t.priority || "—"} color={priorityColor(t.priority)} />
      </td>
      <td style={{ padding: "12px 16px" }}>
        <Badge label={t.status || "—"} color={ticketStatusColor(t.status)} />
      </td>
      <td style={{ padding: "12px 16px", fontSize: 12, color: C.slate600,
        overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap", maxWidth: 130 }}>
        {s(t.assigned_to || t.assignee_name)}
      </td>
      <td style={{ padding: "12px 16px", fontSize: 12, color: C.slate500, whiteSpace: "nowrap" }}>
        {fmt(t.created_at)}
      </td>
      <td style={{ padding: "12px 16px" }}>
        <motion.button
          whileHover={{ scale: 1.08 }} whileTap={{ scale: 0.95 }}
          onClick={() => navigate(`/super-admin/ticket/${t.id || t.ticket_id}`)}
          style={{ display: "flex", alignItems: "center", gap: 5, padding: "6px 14px",
            background: hov ? C.primary : C.primaryL,
            color: hov ? C.white : C.primary,
            border: "none", borderRadius: 8, cursor: "pointer",
            fontWeight: 700, fontSize: 12, fontFamily: "inherit",
            transition: "all 0.18s ease",
            boxShadow: hov ? `0 3px 10px ${C.primary}44` : "none" }}
        >
          <FiEye size={13} /> View Details
        </motion.button>
      </td>
    </motion.tr>
  );
}