import React, { useEffect, useState, useCallback, useMemo } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { motion, AnimatePresence } from "framer-motion";
import {
  LineChart, Line, BarChart, Bar, PieChart, Pie, Cell,
  AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip,
  ResponsiveContainer,
} from "recharts";
import {
  FiUsers, FiUser, FiMapPin, FiTag, FiClock,
  FiCheckCircle, FiXCircle, FiAlertCircle, FiPause,
  FiTrendingUp, FiRefreshCw,
  FiArrowLeft, FiMail, FiPhone, FiBriefcase, FiCalendar,
  FiBarChart2, FiMessageSquare,
  FiAlertTriangle, FiInfo, FiTool, FiPackage,
  FiPlusCircle, FiEdit3, FiMoreVertical, FiActivity,
  FiUserPlus, FiFolderPlus, FiCheckSquare, FiZap, FiStar,
} from "react-icons/fi";
import SuperAdminSidebar from "../../components/SuperAdminSidebar";
import SuperAdminService from "../../services/super_admin_service";

// ─── Premium Design System (Vercel / Stripe / Linear) ──────────────────────
const SIDEBAR_WIDTH = 320;

const T = {
  bg: "#F9FAFB",
  surface: "#FFFFFF",
  border: "#E5E7EB",
  text: "#111827",
  textSec: "#6B7280",
  textTri: "#9CA3AF",
  blue: "#2563EB",
  blueBg: "#EFF6FF",
  indigo: "#6366F1",
  indigoBg: "#EEF2FF",
  violet: "#8B5CF6",
  violetBg: "#F5F3FF",
  green: "#059669",
  greenBg: "#ECFDF5",
  orange: "#D97706",
  orangeBg: "#FFFBEB",
  red: "#DC2626",
  redBg: "#FEF2F2",
  pink: "#EC4899",
  pinkBg: "#FDF2F8",
  cyan: "#0891B2",
  cyanBg: "#CFFAFE",
  shadow: "0 1px 2px 0 rgba(0, 0, 0, 0.05)",
  shadowMd: "0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -2px rgba(0, 0, 0, 0.06)",
  shadowLg: "0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -4px rgba(0, 0, 0, 0.1)",
  radius: { sm: 12, md: 16, lg: 24, xl: 32 },
  glass: {
    background: "rgba(255, 255, 255, 0.7)",
    backdropFilter: "blur(12px)",
    border: "1px solid rgba(255, 255, 255, 0.5)",
    boxShadow: "0 8px 32px rgba(0, 0, 0, 0.06)",
  }
};

// ─── Animation Variants (Subtle SaaS Motion) ────────────────────────────────
const fadeUp = { hidden: { opacity: 0, y: 12 }, visible: { opacity: 1, y: 0, transition: { duration: 0.3, ease: "easeOut" } } };
const fadeIn = { hidden: { opacity: 0 }, visible: { opacity: 1, transition: { duration: 0.2 } } };
const stagger = { visible: { transition: { staggerChildren: 0.04 } } };

// ─── Helpers ──────────────────────────────────────────────────────────────────
const fmt = iso => iso ? new Date(iso).toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" }) : "—";
const s = v => (v === undefined || v === null || v === "") ? "—" : String(v);
const initials = name => name ? name.split(" ").map(w => w[0]).join("").toUpperCase().slice(0, 2) : "?";

const ticketStatusColor = st => {
  const map = { pending: T.orange, resolved: T.green, rejected: T.red, hold: T.cyan, open: T.blue, "work in progress": T.blue };
  return map[(st || "").toLowerCase()] || T.textTri;
};

// ─── Premium Sub-components ───────────────────────────────────────────────────
function Avatar({ src, name, size = 40, radius = "50%", fontSize, color }) {
  const [err, setErr] = useState(false);
  const bg = color || T.blue;
  return src && !err
    ? <img src={src} alt={name} onError={() => setErr(true)} style={{ width: size, height: size, borderRadius: radius, objectFit: "cover", display: "block" }} />
    : <div style={{ width: size, height: size, borderRadius: radius, background: bg, display: "flex", alignItems: "center", justifyContent: "center", color: "#fff", fontWeight: 600, fontSize: fontSize || size * 0.4, flexShrink: 0, letterSpacing: "0.02em" }}>{initials(name)}</div>;
}

function StatusChip({ label, color }) {
  return (
    <span style={{ display: "inline-flex", alignItems: "center", gap: 4, padding: "4px 10px", borderRadius: 999, background: `${color}15`, color: color, fontSize: 12, fontWeight: 600, whiteSpace: "nowrap" }}>
      {label}
    </span>
  );
}

function GlassCard({ children, style, p = 24, hover = false }) {
  const [hov, setHov] = useState(false);
  return (
    <div
      onMouseEnter={() => hover && setHov(true)}
      onMouseLeave={() => hover && setHov(false)}
      style={{
        ...T.glass,
        borderRadius: T.radius.lg,
        padding: p,
        transition: "all 0.2s ease",
        transform: hov ? "translateY(-2px)" : "translateY(0)",
        boxShadow: hov ? "0 20px 40px rgba(0,0,0,0.08)" : "0 8px 32px rgba(0,0,0,0.06)",
        ...style,
      }}
    >
      {children}
    </div>
  );
}

function WhiteCard({ children, style, p = 24, hover = false }) {
  const [hov, setHov] = useState(false);
  return (
    <div
      onMouseEnter={() => hover && setHov(true)}
      onMouseLeave={() => hover && setHov(false)}
      style={{
        background: T.surface,
        borderRadius: T.radius.lg,
        padding: p,
        border: `1px solid ${T.border}`,
        boxShadow: hov ? T.shadowLg : T.shadow,
        transition: "all 0.2s cubic-bezier(0.4, 0, 0.2, 1)",
        transform: hov ? "translateY(-2px)" : "translateY(0)",
        ...style,
      }}
    >
      {children}
    </div>
  );
}

function SectionTitle({ icon: Icon, title, action }) {
  return (
    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 20 }}>
      <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
        {Icon && <div style={{ width: 40, height: 40, borderRadius: T.radius.md, background: T.blueBg, display: "flex", alignItems: "center", justifyContent: "center" }}><Icon size={18} color={T.blue} /></div>}
        <div>
          <div style={{ fontSize: 16, fontWeight: 600, color: T.text, letterSpacing: "-0.01em" }}>{title}</div>
        </div>
      </div>
      {action && <div>{action}</div>}
    </div>
  );
}

function StatCard({ label, value, icon: Icon, color = T.blue, bg = T.blueBg }) {
  const [hov, setHov] = useState(false);
  return (
    <motion.div variants={fadeUp} onMouseEnter={() => setHov(true)} onMouseLeave={() => setHov(false)}
      style={{ background: T.surface, borderRadius: T.radius.md, padding: "20px", border: `1px solid ${hov ? `${color}40` : T.border}`, boxShadow: hov ? `0 4px 12px ${color}15` : T.shadow, transition: "all 0.2s ease", transform: hov ? "translateY(-2px)" : "translateY(0)", display: "flex", flexDirection: "column", gap: 12 }}>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
        <div style={{ width: 42, height: 42, borderRadius: T.radius.md, background: bg, display: "flex", alignItems: "center", justifyContent: "center" }}><Icon size={20} color={color} /></div>
      </div>
      <div>
        <div style={{ fontSize: 28, fontWeight: 700, color: T.text, lineHeight: 1.1, letterSpacing: "-0.02em" }}>{value ?? 0}</div>
        <div style={{ fontSize: 13, color: T.textSec, fontWeight: 500, marginTop: 4 }}>{label}</div>
      </div>
    </motion.div>
  );
}

function EmptyState({ title, desc, icon: Icon = FiPackage }) {
  return (
    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", padding: "48px 24px", background: T.bg, borderRadius: T.radius.lg, border: `1px dashed ${T.border}`, height: "100%", minHeight: 240 }}>
      <div style={{ width: 56, height: 56, borderRadius: "50%", background: T.surface, display: "flex", alignItems: "center", justifyContent: "center", marginBottom: 16, boxShadow: T.shadow }}><Icon size={24} color={T.textTri} /></div>
      <div style={{ fontSize: 14, fontWeight: 600, color: T.textSec, marginBottom: 4 }}>{title || "No Data"}</div>
      <div style={{ fontSize: 13, color: `#9CA3AF`, textAlign: "center", maxWidth: 240, lineHeight: 1.5 }}>{desc || "Data will populate here as it becomes available."}</div>
    </div>
  );
}

function ChartContainer({ title, sub, data, children }) {
  return (
    <WhiteCard hover={false} style={{ display: "flex", flexDirection: "column" }}>
      <div style={{ marginBottom: 16 }}>
        <div style={{ fontSize: 15, fontWeight: 600, color: T.text, marginBottom: 2 }}>{title}</div>
        {sub && <div style={{ fontSize: 12, color: T.textTri }}>{sub}</div>}
      </div>
      <div style={{ flex: 1, minHeight: 220, position: "relative" }}>
        {data && data.length > 0 ? (
          <ResponsiveContainer width="100%" height="100%">{children}</ResponsiveContainer>
        ) : (
          <EmptyState title="Waiting for data" desc="Charts will render automatically once relevant ticket data is generated." />
        )}
      </div>
    </WhiteCard>
  );
}

function ChartTooltip({ active, payload, label }) {
  if (!active || !payload?.length) return null;
  return (
    <div style={{ background: T.text, borderRadius: T.radius.md, padding: "10px 14px", boxShadow: "0 4px 12px rgba(0,0,0,0.15)", border: `1px solid ${T.border}` }}>
      <div style={{ fontSize: 11, color: T.textTri, marginBottom: 6, fontWeight: 500, textTransform: "capitalize" }}>{label}</div>
      {payload.map((p, i) => (
        <div key={i} style={{ display: "flex", alignItems: "center", gap: 8 }}>
          <div style={{ width: 8, height: 8, borderRadius: 2, background: p.color || T.blue }} />
          <span style={{ fontSize: 12, color: T.surface, fontWeight: 400 }}>{p.name}: <b style={{ color: "#fff" }}>{p.value}</b></span>
        </div>
      ))}
    </div>
  );
}

function DataTable({ title, sub, data, columns, icon: Icon }) {
  return (
    <WhiteCard p={0} hover={false} style={{ display: "flex", flexDirection: "column", overflow: "hidden" }}>
      <div style={{ padding: "20px 24px", flexShrink: 0, borderBottom: `1px solid ${T.border}` }}>
        <SectionTitle icon={Icon} title={title} sub={sub} />
      </div>
      {data.length > 0 ? (
        <div style={{ overflow: "auto", maxHeight: 320, margin: "0 16px 16px" }}>
          <table style={{ width: "100%", borderCollapse: "collapse", fontSize: 13 }}>
            <thead>
              <tr style={{ background: T.bg }}>
                {columns.map(col => (
                  <th key={col.key} style={{ padding: "10px 16px", textAlign: "left", fontSize: 11, fontWeight: 600, color: T.textSec, textTransform: "uppercase", letterSpacing: "0.04em", borderBottom: `1px solid ${T.border}`, whiteSpace: "nowrap" }}>{col.header}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {data.map((row, i) => (
                <tr key={row.id || i} style={{ background: T.surface, borderBottom: `1px solid ${T.border}`, transition: "background 0.1s", ":hover": { background: T.bg } }}>
                  {columns.map(col => (
                    <td key={col.key} style={{ padding: "12px 16px", color: T.text, maxWidth: 200, overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>
                      {col.render ? col.render(row[col.key], row) : s(row[col.key])}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : (
        <div style={{ padding: "0 16px 16px", flex: 1 }}><EmptyState title={`No ${title} found`} desc={`Once ${title.toLowerCase()} are added to the system, they will appear in this table.`} /></div>
      )}
    </WhiteCard>
  );
}

function ProgressBar({ label, value, max = 100, color = T.blue, bg = T.blueBg }) {
  const pct = Math.min((value / max) * 100, 100);
  return (
    <div style={{ marginBottom: 16 }}>
      <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 8 }}>
        <span style={{ fontSize: 14, fontWeight: 500, color: T.text }}>{label}</span>
        <span style={{ fontSize: 14, fontWeight: 600, color: T.text }}>{value ?? 0}{label.includes('%') ? "" : `/${max}`}</span>
      </div>
      <div style={{ width: "100%", height: 8, background: T.bg, borderRadius: 99, overflow: "hidden" }}>
        <motion.div initial={{ width: 0 }} animate={{ width: `${pct}%` }} transition={{ duration: 1, ease: "easeOut" }} style={{ height: "100%", background: color, borderRadius: 99 }} />
      </div>
    </div>
  );
}

function TimelineItem({ icon: Icon, title, time, color = T.blue, isLast }) {
  return (
    <div style={{ display: "flex", gap: 16, position: "relative" }}>
      <div style={{ display: "flex", flexDirection: "column", alignItems: "center" }}>
        <div style={{ width: 36, height: 36, borderRadius: "50%", background: `${color}15`, display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0, border: `2px solid ${color}30` }}>
          <Icon size={16} color={color} />
        </div>
        {!isLast && <div style={{ width: 2, flex: 1, background: T.border, margin: "4px 0" }} />}
      </div>
      <div style={{ paddingBottom: isLast ? 0 : 20, flex: 1 }}>
        <div style={{ fontSize: 13, fontWeight: 600, color: T.text, marginBottom: 2 }}>{title}</div>
        <div style={{ fontSize: 12, color: T.textTri }}>{time}</div>
      </div>
    </div>
  );
}

// ─── Skeletons ────────────────────────────────────────────────────────────────
const skeletonCss = `@keyframes shimmer { 0% { background-position: -200% 0; } 100% { background-position: 200% 0; } }`;
function Skeleton({ w = "100%", h = 20, r = 8 }) {
  return <div style={{ width: w, height: h, borderRadius: r, background: `linear-gradient(90deg, ${T.border} 25%, ${T.bg} 50%, ${T.border} 75%)`, backgroundSize: "200% 100%", animation: "shimmer 1.5s infinite" }} />;
}
function SkeletonPage() {
  return (<div style={{ display: "flex", flexDirection: "column", gap: 24 }}><style>{skeletonCss}</style><GlassCard><div style={{ display: "flex", gap: 24, alignItems: "center" }}><Skeleton w={100} h={100} r="50%" /><div style={{ flex: 1, display: "flex", flexDirection: "column", gap: 12 }}><Skeleton w="40%" h={24} /><Skeleton w="25%" h={14} /><Skeleton w="60%" h={14} /></div></div></GlassCard><div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(160px, 1fr))", gap: 16 }}>{[...Array(10)].map((_,i) => <Skeleton key={i} h={90} r={T.radius.md} />)}</div></div>);
}

// ─── Main Component ───────────────────────────────────────────────────────────
export default function AdminDetails() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState("");

  const load = useCallback(async () => {
    setLoading(true); setError(null);
    try {
      const res = await SuperAdminService.getAdminDetails(id);
      setData(res?.data ?? res);
    } catch (e) {
      setError(e?.message || "Failed to load admin details.");
    } finally {
      setLoading(false);
    }
  }, [id]);

  useEffect(() => { load(); }, [load]);

  // ── Destructure ACTUAL backend response ──
  const profile = data?.profile || {};
  const ticketStatistics = data?.ticketStatistics || {};
  const categories = data?.categories || [];
  const subCategories = data?.subCategories || [];
  const workers = data?.workers || [];
  const hods = data?.hods || [];
  const locations = data?.locations || [];
  const users = data?.users || [];
  const tickets = data?.tickets || [];
  const recentTickets = data?.recentTickets || [];

  const profileImg = profile.profile_image ? `http://localhost:5000/${profile.profile_image}` : null;

  // ── Generate Charts Dynamically via useMemo ──
  const statusChartData = useMemo(() => {
    const counts = {};
    tickets.forEach(t => { counts[t.status || 'Unknown'] = (counts[t.status || 'Unknown'] || 0) + 1; });
    return Object.entries(counts).map(([name, value]) => ({ name, value }));
  }, [tickets]);

  const categoryChartData = useMemo(() => {
    const counts = {};
    tickets.forEach(t => { const name = t.category_name || 'Uncategorized'; counts[name] = (counts[name] || 0) + 1; });
    return Object.entries(counts).map(([name, value]) => ({ name, value }));
  }, [tickets]);

  const trendChartData = useMemo(() => {
    const counts = {};
    tickets.forEach(t => {
      if (t.created_at) {
        const dateStr = new Date(t.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
        counts[dateStr] = (counts[dateStr] || 0) + 1;
      }
    });
    return Object.entries(counts).map(([date, count]) => ({ date, tickets: count }));
  }, [tickets]);

  // ── Derived Metrics (Missing from API) ──
  const avgResolution = useMemo(() => {
    const resolved = tickets.filter(t => t.resolved_at);
    if (resolved.length === 0) return 0;
    const totalHrs = resolved.reduce((sum, t) => sum + (new Date(t.resolved_at) - new Date(t.created_at)) / 3600000, 0);
    return (totalHrs / resolved.length).toFixed(1);
  }, [tickets]);

  const avgRating = useMemo(() => {
    const rated = tickets.filter(t => Number(t.rating) > 0);
    if (rated.length === 0) return "0.0";
    return (rated.reduce((sum, t) => sum + Number(t.rating), 0) / rated.length).toFixed(1);
  }, [tickets]);

  const todayTickets = useMemo(() => {
    const today = new Date().toDateString();
    return tickets.filter(t => new Date(t.created_at).toDateString() === today).length;
  }, [tickets]);

  const todayResolved = useMemo(() => {
    const today = new Date().toDateString();
    return tickets.filter(t => t.status === 'Resolved' && new Date(t.resolved_at).toDateString() === today).length;
  }, [tickets]);

  const resRate = useMemo(() => {
    const total = tickets.length || 1;
    return ((ticketStatistics.resolved || 0) / total * 100).toFixed(1);
  }, [tickets, ticketStatistics]);

  const pendRate = useMemo(() => {
    const total = tickets.length || 1;
    return ((ticketStatistics.pending || 0) / total * 100).toFixed(1);
  }, [tickets, ticketStatistics]);

  // ── Pagination for Recent Tickets ──
  const ITEMS_PER_PAGE = 5;
  const filteredRecent = useMemo(() => {
    if (!search) return recentTickets;
    const q = search.toLowerCase();
    return recentTickets.filter(t => 
      (t.ticket_code || "").toLowerCase().includes(q) || 
      (t.description || "").toLowerCase().includes(q) ||
      (t.category_name || "").toLowerCase().includes(q)
    );
  }, [recentTickets, search]);

  const paginatedRecent = useMemo(() => {
    const start = (page - 1) * ITEMS_PER_PAGE;
    return filteredRecent.slice(start, start + ITEMS_PER_PAGE);
  }, [filteredRecent, page]);

  // ── Generate Activity Timeline from existing data ──
  const timeline = useMemo(() => {
    const events = [];
    if (recentTickets.length > 0) {
      const last5 = recentTickets.slice(0, 5).reverse();
      last5.forEach(t => {
        if (t.status === 'Resolved') {
          events.push({ icon: FiCheckCircle, title: `Ticket ${t.ticket_code} resolved`, time: fmt(t.resolved_at || t.created_at), color: T.green });
        } else if (t.status === 'Pending') {
          events.push({ icon: FiClock, title: `Ticket ${t.ticket_code} is pending`, time: fmt(t.created_at), color: T.orange });
        } else {
          events.push({ icon: FiPlusCircle, title: `Ticket ${t.ticket_code} created`, time: fmt(t.created_at), color: T.blue });
        }
      });
    }
    if (users.length > 0) {
      const last3 = users.slice(0, 3).reverse();
      last3.forEach(u => events.push({ icon: FiUserPlus, title: `${u.full_name} joined`, time: fmt(u.created_at), color: T.violet }));
    }
    return events;
  }, [recentTickets, users]);

  return (
    <div style={{ display: "flex", minHeight: "100vh", background: T.bg, fontFamily: "'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" }}>
      <style>{`* { box-sizing: border-box; } ${skeletonCss} ::-webkit-scrollbar { width: 6px; height: 6px; } ::-webkit-scrollbar-track { background: transparent; } ::-webkit-scrollbar-thumb { background: ${T.border}; border-radius: 3px; } ::-webkit-scrollbar-thumb:hover { background: ${T.textTri}; }`}</style>

      <SuperAdminSidebar />

      {/* Main Content Wrapper - The 320px Offset Fix */}
      <div style={{ marginLeft: SIDEBAR_WIDTH, width: `calc(100% - ${SIDEBAR_WIDTH}px)`, minHeight: "100vh", display: "flex", flexDirection: "column", overflow: "hidden" }}>
        
        {/* ── Top Navigation Bar ── */}
        <div style={{ padding: "0 32px", height: 64, display: "flex", alignItems: "center", justifyContent: "space-between", background: "rgba(255,255,255,0.8)", backdropFilter: "blur(12px)", borderBottom: `1px solid ${T.border}`, position: "sticky", top: 0, zIndex: 50 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
            <motion.button whileHover={{ scale: 1.05 }} whileTap={{ scale: 0.95 }} onClick={() => navigate("/super-admin/admin")} style={{ display: "flex", alignItems: "center", gap: 8, padding: "8px 12px", background: T.surface, border: `1px solid ${T.border}`, borderRadius: T.radius.sm, cursor: "pointer", color: T.textSec, fontSize: 13, fontWeight: 500 }}>
              <FiArrowLeft size={16} />
            </motion.button>
            <div style={{ height: 24, width: 1, background: T.border }} />
            <div style={{ fontSize: 14, color: T.textSec }}>
              <span style={{ color: T.textTri }}>Admin Management</span>
              <span style={{ margin: "0 8px", color: T.border }}>/</span>
              <span style={{ color: T.text, fontWeight: 600 }}>{profile.full_name || "Details"}</span>
            </div>
          </div>
          <motion.button whileTap={{ scale: 0.98 }} onClick={load} style={{ display: "flex", alignItems: "center", gap: 8, padding: "8px 16px", background: T.blue, color: "#fff", border: "none", borderRadius: T.radius.sm, cursor: "pointer", fontSize: 13, fontWeight: 500, boxShadow: "0 1px 2px rgba(37, 99, 235, 0.2)" }}>
            <FiRefreshCw size={14} /> Refresh
          </motion.button>
        </div>

        {/* ── Scrollable Body Content ── */}
        <div style={{ flex: 1, padding: "24px 32px", overflowY: "auto" }}>
          <AnimatePresence mode="wait">
            {loading ? (
              <motion.div key="loading" variants={fadeIn} initial="hidden" animate="visible" exit="hidden"><SkeletonPage /></motion.div>
            ) : error ? (
              <div style={{ height: "80vh", display: "flex", alignItems: "center", justifyContent: "center" }}><EmptyState icon={FiAlertTriangle} title="Connection Error" desc={error} /></div>
            ) : (
              <motion.div key="content" variants={stagger} initial="hidden" animate="visible" style={{ display: "flex", flexDirection: "column", gap: 32 }}>

                {/* ═══ 1. HERO HEADER (Glassmorphism) ══════════════════════ */}
                <motion.div variants={fadeUp}>
                  <GlassCard p={0} hover={false} style={{ overflow: "hidden", position: "relative" }}>
                    <div style={{ height: 100, background: "linear-gradient(135deg, #2563EB 0%, #7C3AED 100%)", opacity: 0.9 }} />
                    <div style={{ padding: "0 32px 32px", marginTop: -40, position: "relative", display: "flex", justifyContent: "space-between", alignItems: "flex-end", flexWrap: "wrap", gap: 20 }}>
                      {/* Left: Profile Info */}
                      <div style={{ display: "flex", alignItems: "flex-end", gap: 20, flex: 1, minWidth: 0 }}>
                        <div style={{ width: 80, height: 80, borderRadius: "50%", border: `4px solid rgba(255,255,255,0.9)`, overflow: "hidden", flexShrink: 0, boxShadow: "0 4px 6px rgba(0,0,0,0.1)" }}>
                          <Avatar src={profileImg} name={profile.full_name} size={72} radius="50%" fontSize={26} />
                        </div>
                        <div style={{ paddingBottom: 4, minWidth: 200 }}>
                          <h1 style={{ margin: 0, fontSize: 22, fontWeight: 700, color: T.text, lineHeight: 1.2, letterSpacing: "-0.02em" }}>{s(profile.full_name)}</h1>
                          <div style={{ display: "flex", alignItems: "center", gap: 10, marginTop: 8 }}>
                            <span style={{ fontSize: 14, color: T.textSec, fontWeight: 500 }}>{s(profile.designation)} {profile.department ? `· ${s(profile.department)}` : ""}</span>
                            <span style={{ padding: "4px 10px", borderRadius: 999, background: profile.is_verified ? T.greenBg : T.redBg, color: profile.is_verified ? T.green : T.red, fontSize: 11, fontWeight: 600, letterSpacing: "0.02em" }}>
                              {profile.is_verified ? "Active" : "Inactive"}
                            </span>
                          </div>
                          <div style={{ display: "flex", gap: 24, marginTop: 12 }}>
                            <span style={{ display: "flex", alignItems: "center", gap: 6, fontSize: 13, color: T.textSec }}>
                              <FiMail size={14} color={T.textTri} /> {s(profile.email)}
                            </span>
                            <span style={{ display: "flex", alignItems: "center", gap: 6, fontSize: 13, color: T.textSec }}>
                              <FiPhone size={14} color={T.textTri} /> {s(profile.phone)}
                            </span>
                            <span style={{ display: "flex", alignItems: "center", gap: 6, fontSize: 13, color: T.textTri }}>
                              <FiCalendar size={14} color={T.textTri} /> Joined {fmt(profile.created_at)}
                            </span>
                          </div>
                        </div>
                      </div>

                      {/* Right: Action Buttons */}
                      <div style={{ display: "flex", flexDirection: "column", gap: 10, paddingBottom: 4 }}>
                        <motion.button whileHover={{ scale: 1.02 }} whileTap={{ scale: 0.98 }} onClick={() => navigate(`/super-admin/admin/${id}/edit`)} style={{ display: "flex", alignItems: "center", gap: 8, padding: "10px 20px", background: "rgba(255,255,255,0.9)", border: `1px solid rgba(255,255,255,0.5)`, borderRadius: T.radius.md, cursor: "pointer", color: T.text, fontSize: 13, fontWeight: 500, backdropFilter: "blur(4px)" }}>
                          <FiEdit3 size={14} /> Edit Admin
                        </motion.button>
                        <motion.button whileHover={{ scale: 1.02 }} whileTap={{ scale: 0.98 }} style={{ display: "flex", alignItems: "center", gap: 8, padding: "10px 20px", background: "rgba(255,255,255,0.9)", border: `1px solid rgba(255,255,255,0.5)`, borderRadius: T.radius.md, cursor: "pointer", color: T.textSec, fontSize: 13, backdropFilter: "blur(4px)" }}>
                          <FiMoreVertical size={14} />
                        </motion.button>
                      </div>
                    </div>
                  </GlassCard>
                </motion.div>

                {/* ═══ 2. PREMIUM STATISTICS CARDS ════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <SectionTitle icon={FiBarChart2} title="System Overview" sub="Real-time key performance indicators" />
                  <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(180px, 1fr))", gap: 16 }}>
                    <StatCard icon={FiMessageSquare} label="Total Tickets" value={tickets.length} color={T.blue} bg={T.blueBg} />
                    <StatCard icon={FiAlertCircle} label="Pending Tickets" value={ticketStatistics.pending || 0} color={T.orange} bg={T.orangeBg} />
                    <StatCard icon={FiCheckCircle} label="Resolved Tickets" value={ticketStatistics.resolved || 0} color={T.green} bg={T.greenBg} />
                    <StatCard icon={FiXCircle} label="Rejected Tickets" value={ticketStatistics.rejected || 0} color={T.red} bg={T.redBg} />
                    <StatCard icon={FiPause} label="On Hold" value={ticketStatistics.hold || 0} color={T.cyan} bg={T.cyanBg} />
                    <StatCard icon={FiUsers} label="Total Users" value={users.length} color={T.violet} bg={T.violetBg} />
                    <StatCard icon={FiUser} label="Total HODs" value={hods.length} color={T.pink} bg={T.pinkBg} />
                    <StatCard icon={FiTool} label="Total Workers" value={workers.length} color={T.indigo} bg={T.indigoBg} />
                    <StatCard icon={FiMapPin} label="Locations / QR" value={locations.length} color={T.green} bg={T.greenBg} />
                    <StatCard icon={FiTag} label="Categories" value={categories.length} color={T.blue} bg={T.blueBg} />
                    <StatCard icon={FiFolderPlus} label="Sub Categories" value={subCategories.length} color={T.violet} bg={T.violetBg} />
                    <StatCard icon={FiClock} label="Avg Resolution" value={`${avgResolution}h`} color={T.orange} bg={T.orangeBg} />
                    <StatCard icon={FiStar} label="Avg Rating" value={`${avgRating} / 5`} color={T.yellow || T.orange} bg={T.yellow || T.orangeBg} />
                    <StatCard icon={FiZap} label="Today's Tickets" value={todayTickets} color={T.blue} bg={T.blueBg} />
                    <StatCard icon={FiCheckSquare} label="Today's Resolved" value={todayResolved} color={T.green} bg={T.greenBg} />
                    <StatCard icon={FiTrendingUp} label="Resolution Rate" value={`${resRate}%`} color={T.green} bg={T.greenBg} />
                    <StatCard icon={FiAlertCircle} label="Pending Ratio" value={`${pendRate}%`} color={T.orange} bg={T.orangeBg} />
                  </div>
                </motion.div>

                {/* ═══ 3. CHARTS SECTION ════════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <SectionTitle icon={FiTrendingUp} title="Analytics" sub="Visual insights from system data" />
                  <div style={{ display: "grid", gridTemplateColumns: "repeat(2, 1fr)", gap: 24 }}>
                    
                    <ChartContainer title="Ticket Volume Trend" sub="Creation trend over time" data={trendChartData}>
                      <AreaChart data={trendChartData} margin={{ top: 5, right: 5, bottom: 5, left: -20 }}>
                        <defs><linearGradient id="grad" x1="0" y1="0" x2="0" y2="1"><stop offset="5%" stopColor={T.blue} stopOpacity={0.15} /><stop offset="95%" stopColor={T.blue} stopOpacity={0} /></linearGradient></defs>
                        <CartesianGrid strokeDasharray="0" stroke={T.border} vertical={false} />
                        <XAxis dataKey="date" tick={{ fontSize: 11, fill: T.textTri }} axisLine={false} tickLine={false} />
                        <YAxis tick={{ fontSize: 11, fill: T.textTri }} axisLine={false} tickLine={false} />
                        <Tooltip content={<ChartTooltip />} />
                        <Area type="monotone" dataKey="tickets" name="Tickets" stroke={T.blue} strokeWidth={2} fill="url(#grad)" dot={false} />
                      </AreaChart>
                    </ChartContainer>

                    <ChartContainer title="Status Distribution" sub="Current ticket states breakdown" data={statusChartData}>
                      <div style={{ display: "flex", alignItems: "center", height: "100%", padding: "0 10px" }}>
                        <ResponsiveContainer width="50%" height="100%">
                          <PieChart>
                            <Pie data={statusChartData} dataKey="value" nameKey="name" cx="50%" cy="50%" innerRadius={60} outerRadius={85} paddingAngle={3} strokeWidth={0}>
                              {statusChartData.map((_, i) => <Cell key={i} fill={[T.blue, T.violet, T.green, T.orange, T.red, T.cyan][i % 6]} fillOpacity={0.85} />)}
                            </Pie>
                            <Tooltip content={<ChartTooltip />} />
                          </PieChart>
                        </ResponsiveContainer>
                        <div style={{ flex: 1, display: "flex", flexDirection: "column", gap: 16, paddingLeft: 24 }}>
                          {statusChartData.map((item, i) => (
                            <div key={i} style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
                              <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
                                <div style={{ width: 10, height: 10, borderRadius: 3, background: [T.blue, T.violet, T.green, T.orange, T.red, T.cyan][i % 6] }} />
                                <span style={{ fontSize: 13, color: T.text, textTransform: "capitalize" }}>{item.name}</span>
                              </div>
                              <span style={{ fontSize: 15, fontWeight: 700, color: T.text }}>{item.value}</span>
                            </div>
                          ))}
                        </div>
                      </div>
                    </ChartContainer>

                    <ChartContainer title="Category Volume" sub="Tickets by specific category" data={categoryChartData}>
                      <BarChart data={categoryChartData} layout="vertical" margin={{ top: 5, right: 5, bottom: 5, left: 5 }}>
                        <CartesianGrid strokeDasharray="0" stroke={T.border} horizontal={false} />
                        <XAxis type="number" tick={{ fontSize: 11, fill: T.textTri }} axisLine={false} tickLine={false} />
                        <YAxis dataKey="name" type="category" tick={{ fontSize: 12, fill: T.textSec }} axisLine={false} width={120} />
                        <Tooltip content={<ChartTooltip />} />
                        <Bar dataKey="value" name="Tickets" fill={T.blue} radius={[0, 4, 4, 0]} barSize={18} />
                      </BarChart>
                    </ChartContainer>

                    <ChartContainer title="Performance Overview" sub="Key resolution metrics" data={tickets.length > 0 ? [1] : []}>
                      <div style={{ display: "flex", flexDirection: "column", justifyContent: "center", height: "100%", gap: 32, padding: "20px 0" }}>
                        <div style={{ textAlign: "center" }}>
                          <div style={{ fontSize: 48, fontWeight: 700, color: T.text, lineHeight: 1, letterSpacing: "-0.02em" }}>{resRate}%</div>
                          <div style={{ fontSize: 12, color: T.textTri, marginTop: 8, textTransform: "uppercase" }}>Resolution Rate</div>
                        </div>
                        <div style={{ height: 1, width: "80%", background: T.border }} />
                        <div style={{ textAlign: "center" }}>
                          <div style={{ fontSize: 48, fontWeight: 700, color: T.text, lineHeight: 1 }}>{pendRate}%</div>
                          <div style={{ fontSize: 12, color: T.textTri, marginTop: 8, textTransform: "uppercase" }}>Pending Rate</div>
                        </div>
                        <div style={{ height: 1, width: "80%", background: T.border }} />
                        <div style={{ fontSize: 14, color: T.textSec, textAlign: "center" }}>
                          Total System Tickets: <span style={{ color: T.text, fontWeight: 600, marginLeft: 6 }}>{tickets.length}</span>
                        </div>
                      </div>
                    </ChartContainer>

                  </div>
                </motion.div>

                {/* ═══ 4. PERFORMANCE PROGRESS SECTION ════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <SectionTitle icon={FiTrendingUp} title="Performance Metrics" sub="System health at a glance" />
                  <WhiteCard>
                    <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(300px, 1fr))", gap: 32 }}>
                      <div>
                        <ProgressBar label="Resolution Rate" value={parseFloat(resRate)} color={T.green} bg={T.greenBg} />
                        <ProgressBar label="Pending Ratio" value={parseFloat(pendRate)} color={T.orange} bg={T.orangeBg} />
                      </div>
                      <div>
                        <ProgressBar label="Average Rating" value={parseFloat(avgRating)} max={5} color={T.yellow || T.orange} bg={T.yellow || T.orangeBg} />
                        <ProgressBar label="Avg Resolution Time" value={parseFloat(avgResolution)} max={48} color={T.blue} bg={T.blueBg} suffix="h" />
                      </div>
                      <div>
                        <ProgressBar label="Today's Tickets" value={todayTickets} max={20} color={T.violet} bg={T.violetBg} />
                        <ProgressBar label="Today's Resolved" value={todayResolved} max={20} color={T.green} bg={T.greenBg} />
                      </div>
                    </div>
                  </WhiteCard>
                </motion.div>

                {/* ═══ 5. RECENT TICKETS TABLE ══════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <WhiteCard p={0} style={{ display: "flex", flexDirection: "column", overflow: "hidden" }}>
                    <div style={{ padding: "20px 24px", flexShrink: 0, borderBottom: `1px solid ${T.border}`, display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                      <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
                        <div style={{ width: 40, height: 40, borderRadius: T.radius.md, background: T.blueBg, display: "flex", alignItems: "center", justifyContent: "center" }}><FiMessageSquare size={18} color={T.blue} /></div>
                        <div><span style={{ fontSize: 15, fontWeight: 600, color: T.text, letterSpacing: "-0.01em" }}>Recent Tickets</span></div>
                      </div>
                      <div style={{ position: "relative", width: "300px" }}>
                        <div style={{ position: "absolute", top: "50%", left: 0, right: 0, transform: "translateY(-50%)" }}>
                          <input
                            type="text"
                            placeholder="Search by ID, category, or description..."
                            value={search}
                            onChange={(e) => { setSearch(e.target.value); setPage(1); }}
                            style={{
                              width: "100%",
                              padding: "8px 12px 8px 36px",
                              fontSize: 13,
                              background: T.bg,
                              border: `1px solid ${T.border}`,
                              borderRadius: T.radius.md,
                              color: T.text,
                              outline: "none",
                              transition: "border-color 0.2s ease",
                            }}
                            onFocus={(e) => e.target.style.borderColor = T.blue}
                          />
                        </div>
                      </div>
                    </div>
                    {filteredRecent.length > 0 ? (
                      <div style={{ overflowX: "auto" }}>
                        <table style={{ width: "100%", borderCollapse: "collapse", fontSize: 13 }}>
                          <thead>
                            <tr style={{ background: T.bg }}>
                              {["Ticket ID", "Category", "Status", "Worker", "Created Date"].map(h => (
                                <th key={h} style={{ padding: "12px 16px", textAlign: "left", fontSize: 11, fontWeight: 600, color: T.textSec, textTransform: "uppercase", letterSpacing: "0.04em", borderBottom: `1px solid ${T.border}`, whiteSpace: "nowrap" }}>{h}</th>
                              ))}
                            </tr>
                          </thead>
                          <tbody>
                            {paginatedRecent.map((t, i) => (
                              <tr key={t.id || i} style={{ background: T.surface, borderBottom: `1px solid ${T.border}`, transition: "background 0.15s", ":hover": { background: T.bg } }}>
                                <td style={{ padding: "14px 16px", fontFamily: "monospace", fontSize: 13, color: T.blue, fontWeight: 500 }}>#{s(t.ticket_code || t.id)}</td>
                                <td style={{ padding: "14px 16px", color: T.text }}>{s(t.category_name)}</td>
                                <td style={{ padding: "14px 16px" }}><StatusChip label={s(t.status)} color={ticketStatusColor(t.status)} /></td>
                                <td style={{ padding: "14px 16px", color: T.textSec }}>{s(t.assigned_worker_name)}</td>
                                <td style={{ padding: "14px 16px", color: T.textTri, whiteSpace: "nowrap" }}>{fmt(t.created_at)}</td>
                              </tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    ) : (
                      <div style={{ padding: "0 24px 24px", flex: 1 }}><EmptyState title="No recent tickets" desc="Tickets submitted by users will appear here." icon={FiMessageSquare} /></div>
                    )}
                    
                    {/* Pagination */}
                    {filteredRecent.length > ITEMS_PER_PAGE && (
                      <div style={{ display: "flex", justifyContent: "center", gap: 8, marginTop: 16, paddingTop: 16, borderTop: `1px solid ${T.border}` }}>
                        <button disabled={page === 1} onClick={() => setPage(p => Math.max(1, p - 1))} style={{ padding: "6px 12px", background: T.surface, border: `1px solid ${T.border}`, borderRadius: T.radius.sm, cursor: page === 1 ? "not-allowed" : "pointer", color: page === 1 ? T.textTri : T.textSec }}>
                          Previous
                        </button>
                        <span style={{ fontSize: 13, color: T.textSec, fontWeight: 500 }}>
                          Showing {((page - 1) * ITEMS_PER_PAGE) + 1}-{Math.min(page * ITEMS_PER_PAGE, filteredRecent.length)} of {filteredRecent.length}
                        </span>
                        <button disabled={page >= Math.ceil(filteredRecent.length / ITEMS_PER_PAGE)} onClick={() => setPage(p => p + 1)} style={{ padding: "6px 12px", background: T.surface, border: `1px solid ${T.border}`, borderRadius: T.radius.sm, cursor: page >= Math.ceil(filteredRecent.length / ITEMS_PER_PAGE) ? "not-allowed" : "pointer", color: page >= Math.ceil(filteredRecent.length / ITEMS_PER_PAGE) ? T.textTri : T.textSec }}>
                          Next
                        </button>
                      </div>
                    )}
                  </WhiteCard>
                </motion.div>

                {/* ═══ 6. MANAGEMENT TABLES GRID ══════════════════════════ */}
                <motion.div variants={stagger} style={{ display: "grid", gridTemplateColumns: "repeat(2, 1fr)", gap: 24 }}>
                  <motion.div variants={fadeUp}><DataTable icon={FiTag} title="Categories" sub={`${categories.length} active`} data={categories} columns={[{ key: "name", header: "Category Name" }, { key: "description", header: "Description" }, { key: "sub_count", header: "Sub-Categories", render: v => v || 0 }, { key: "is_active", header: "Status", render: v => v == 1 ? <span style={{ color: T.green }}>Active</span> : <span style={{ color: T.textTri }}>Inactive</span> }]} /></motion.div>
                  <motion.div variants={fadeUp}><DataTable icon={FiUser} title="Heads of Department" sub={`${hods.length} registered`} data={hods} columns={[{ key: "full_name", header: "HOD Name" }, { key: "department", header: "Department" }, { key: "category_name", header: "Managing Category" }, { key: "phone", header: "Contact" }]} /></motion.div>
                  <motion.div variants={fadeUp}><DataTable icon={FiTool} title="Workers" sub={`${workers.length} registered`} data={workers} columns={[{ key: "name", header: "Worker Name" }, { key: "phone", header: "Phone" }, { key: "category_name", header: "Category" }, { key: "active_tasks", header: "Active Tasks", render: v => <span style={{ fontWeight: 600, color: Number(v) > 0 ? T.orange : T.textTri }}>{v || 0}</span> }, { key: "status", header: "Status", render: v => v == 1 ? <span style={{ color: T.green }}>Active</span> : <span style={{ color: T.textTri }}>Inactive</span> }]} /></motion.div>
                  <motion.div variants={fadeUp}><DataTable icon={FiUsers} title="System Users" sub={`${users.length} registered`} data={users} columns={[{ key: "full_name", header: "User Name" }, { key: "email", header: "Email" }, { key: "department", header: "Department" }, { key: "phone", header: "Phone" }, { key: "is_verified", header: "Status", render: v => v == 1 ? <span style={{ color: T.green }}>Verified</span> : <span style={{ color: T.orange }}>Pending</span> }]} /></motion.div>
                </motion.div>

                {/* ═══ 7. ACTIVITY TIMELINE ══════════════════════════ */}
                <motion.div variants={fadeUp}>
                  <SectionTitle icon={FiActivity} title="Recent Activity" sub="Latest system events" />
                  <WhiteCard hover={false}>
                    {timeline.length > 0 ? (
                      <div style={{ padding: "8px 24px" }}>
                        {timeline.map((item, i) => (
                          <TimelineItem
                            icon={item.icon}
                            title={item.title}
                            time={item.time}
                            color={item.color}
                            isLast={i === timeline.length - 1}
                          />
                        ))}
                      </div>
                    ) : (
                      <EmptyState icon={FiActivity} title="No activity yet" desc="System events will be tracked here automatically." />
                    )}
                  </WhiteCard>
                </motion.div>

              </motion.div>
            )}
          </AnimatePresence>
        </div>
      </div>
    </div>
  );
}