import React, { useState, useEffect } from "react";
import { motion } from "framer-motion";
import SuperAdminSidebar from "../../components/SuperAdminSidebar";
import SuperAdminService from "../../services/super_admin_service";
import {
  LineChart, Line, BarChart, Bar, PieChart, Pie, Cell,
  XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer, AreaChart, Area
} from "recharts";
import {
  FiShield, FiUsers, FiUserCheck, FiBriefcase, FiLayers, FiTarget,
  FiClock, FiCheckCircle, FiPause, FiSlash, FiZap, FiRefreshCw,
  FiArrowRight, FiGrid, FiSearch, FiX, FiTrendingUp, FiAward,
  FiActivity, FiPieChart, FiBarChart2, FiChevronRight, FiAlertCircle,
} from "react-icons/fi";

const COLORS = ["#2563EB", "#0F172A", "#10B981", "#EF4444", "#F59E0B", "#8B5CF6", "#06B6D4"];

const STATUS_STYLE = {
  "Pending":          { color: "#F59E0B", bg: "#FFFBEB", border: "#FDE68A" },
  "Resolved":         { color: "#10B981", bg: "#ECFDF5", border: "#A7F3D0" },
  "Rejected":         { color: "#EF4444", bg: "#FEF2F2", border: "#FECACA" },
  "Hold":             { color: "#8B5CF6", bg: "#F5F3FF", border: "#DDD6FE" },
  "Work in Progress": { color: "#2563EB", bg: "#EFF6FF", border: "#BFDBFE" },
};

/* ═══════════════════════════════════════════════════════════════
   SUPER ADMIN — EXECUTIVE DASHBOARD
═══════════════════════════════════════════════════════════════ */
const SuperAdminDashboard = () => {
  const [dashboard,    setDashboard]    = useState(null);
  const [admins,       setAdmins]       = useState([]);
  const [ticketTrend,  setTicketTrend]  = useState([]);
  const [categoryDist, setCategoryDist] = useState([]);
  const [resolution,   setResolution]   = useState(null);
  const [topHods,      setTopHods]      = useState([]);
  const [topWorkers,   setTopWorkers]   = useState([]);
  const [loading,      setLoading]      = useState(true);
  const [refreshing,   setRefreshing]   = useState(false);

  // Global Search
  const [searchOpen,   setSearchOpen]   = useState(false);
  const [searchQuery,  setSearchQuery]  = useState("");
  const [searchResults,setSearchResults]= useState(null);
  const [searching,    setSearching]    = useState(false);

  useEffect(() => { fetchDashboard(); }, []);

  const fetchDashboard = async (isRefresh = false) => {
    if (isRefresh) setRefreshing(true); else setLoading(true);
    try {
      const [dash, adminList, trend, catDist, res, hods, workers] = await Promise.all([
        SuperAdminService.getDashboard(),
        SuperAdminService.getAllAdmins(),
        SuperAdminService.getTicketTrend(),
        SuperAdminService.getCategoryDistribution(),
        SuperAdminService.getResolutionTime(),
        SuperAdminService.getTopHods(5),
        SuperAdminService.getTopWorkers(5),
      ]);

      if (dash.success)     setDashboard(dash.data);
      if (adminList.success) setAdmins(adminList.data);
      if (trend.success)    setTicketTrend(trend.data);
      if (catDist.success)  setCategoryDist(catDist.data);
      if (res.success)      setResolution(res.data);
      if (hods.success)     setTopHods(hods.data);
      if (workers.success)  setTopWorkers(workers.data);
    } catch (e) { console.error(e); }
    finally { setLoading(false); setRefreshing(false); }
  };

  const handleGlobalSearch = async (q) => {
    setSearchQuery(q);
    if (!q || q.trim().length < 2) { setSearchResults(null); return; }
    setSearching(true);
    try {
      const [admins, users, tickets, categories] = await Promise.all([
        SuperAdminService.searchAdmin(q),
        SuperAdminService.searchUser(q),
        SuperAdminService.searchTicket(q),
        SuperAdminService.searchCategory(q),
      ]);
      setSearchResults({
        admins: admins.success ? admins.data : [],
        users: users.success ? users.data : [],
        tickets: tickets.success ? tickets.data : [],
        categories: categories.success ? categories.data : [],
      });
    } catch (e) { console.error(e); }
    finally { setSearching(false); }
  };

  const closeSearch = () => { setSearchOpen(false); setSearchQuery(""); setSearchResults(null); };

  if (loading) return <Loader />;

  const totals = dashboard?.totals || {};
  const ticketStatus = dashboard?.ticketStatus || {};
  const recentTickets = dashboard?.recent?.tickets || [];

  const pieData = categoryDist.map(d => ({
    name: d.name,
    value: Number(d.ticket_count),
  }));

  const trendData = ticketTrend.map(d => ({
    date: new Date(d.date).toLocaleDateString("en-IN", { day: "2-digit", month: "short" }),
    count: Number(d.count),
  }));

  const resolutionByCategory = (resolution?.byCategory || []).slice(0, 6);

  return (
    <div style={s.layout}>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap');
        @keyframes spin    { to { transform: rotate(360deg); } }
        @keyframes slideUp { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:translateY(0)} }
        @keyframes fadeIn  { from{opacity:0} to{opacity:1} }

        .scard { transition: transform .18s, box-shadow .18s !important; }
        .scard:hover { transform: translateY(-4px) !important; box-shadow: 0 14px 32px rgba(15,23,42,.08) !important; }

        .row-hover:hover { background:#F8FAFC !important; }
        .refresh-btn:hover  { background:#EFF6FF !important; color:#2563EB !important; border-color:#BFDBFE !important; }
        .search-btn:hover   { background:#1D4ED8 !important; }
        .search-close:hover { background:#FEF2F2 !important; color:#EF4444 !important; }
        .srch-input:focus   { border-color:#2563EB !important; outline:none; box-shadow:0 0 0 3px rgba(37,99,235,.1); }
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
              <span>Executive Dashboard</span>
            </div>
            <h1 style={s.title}>Executive Control Center</h1>
            <p style={s.subtitle}>Global visibility across all hotel operations</p>
          </div>
          <div style={{ display: "flex", gap: 10 }}>
            <button className="search-btn" style={s.searchBtn} onClick={() => setSearchOpen(true)}>
              <FiSearch size={14} /> Global Search
            </button>
            <button className="refresh-btn" style={s.refreshBtn}
              onClick={() => fetchDashboard(true)} disabled={refreshing}>
              <FiRefreshCw size={14} style={refreshing ? { animation: "spin .8s linear infinite" } : {}} />
              {refreshing ? "Syncing..." : "Refresh"}
            </button>
          </div>
        </div>

        {/* ══ GLOBAL SEARCH OVERLAY ══ */}
        {searchOpen && (
          <div style={s.searchOverlay} onClick={closeSearch}>
            <motion.div
              initial={{ opacity: 0, y: -20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.25 }}
              style={s.searchPanel}
              onClick={e => e.stopPropagation()}
            >
              <div style={s.searchHeader}>
                <FiSearch size={16} style={{ color: "#94A3B8" }} />
                <input
                  className="srch-input"
                  autoFocus
                  style={s.searchInput}
                  placeholder="Search admins, users, tickets, categories..."
                  value={searchQuery}
                  onChange={e => handleGlobalSearch(e.target.value)}
                />
                <button className="search-close" style={s.searchCloseBtn} onClick={closeSearch}>
                  <FiX size={16} />
                </button>
              </div>
              <div style={s.searchBody}>
                {searching ? (
                  <div style={s.searchCenter}>
                    <div style={s.smallSpin} />
                    <span style={{ color: "#94A3B8", fontSize: 13, fontWeight: 600 }}>Searching...</span>
                  </div>
                ) : !searchResults ? (
                  <div style={s.searchCenter}>
                    <FiSearch size={26} style={{ color: "#CBD5E1", marginBottom: 8 }} />
                    <span style={{ color: "#94A3B8", fontSize: 13 }}>Type at least 2 characters to search</span>
                  </div>
                ) : (
                  <>
                    <SearchGroup title="Admins" icon={<FiShield size={13} />} items={searchResults.admins}
                      render={a => <><b>{a.full_name}</b> — {a.email}</>} />
                    <SearchGroup title="Users" icon={<FiUsers size={13} />} items={searchResults.users}
                      render={u => <><b>{u.full_name}</b> — {u.role} — {u.email}</>} />
                    <SearchGroup title="Tickets" icon={<FiTarget size={13} />} items={searchResults.tickets}
                      render={t => <><b>{t.ticket_code}</b> — {t.status} — {t.category_name}</>} />
                    <SearchGroup title="Categories" icon={<FiLayers size={13} />} items={searchResults.categories}
                      render={c => <><b>{c.name}</b></>} />
                    {searchResults.admins.length === 0 && searchResults.users.length === 0 &&
                      searchResults.tickets.length === 0 && searchResults.categories.length === 0 && (
                        <div style={s.searchCenter}>
                          <FiAlertCircle size={26} style={{ color: "#CBD5E1", marginBottom: 8 }} />
                          <span style={{ color: "#94A3B8", fontSize: 13 }}>No results found</span>
                        </div>
                      )}
                  </>
                )}
              </div>
            </motion.div>
          </div>
        )}

        {/* ══ TOP STAT CARDS ══ */}
        <div style={s.topGrid}>
          <StatCard icon={<FiShield size={18} color="#2563EB" />} bg="#EFF6FF"
            label="Total Admins" value={totals.admins || 0} sub="Hotel administrators" />
          <StatCard icon={<FiUserCheck size={18} color="#0F172A" />} bg="#F1F5F9"
            label="Total Concern Persons" value={totals.hods || 0} sub="HOD network" />
          <StatCard icon={<FiUsers size={18} color="#10B981" />} bg="#ECFDF5"
            label="Total Users" value={totals.users || 0} sub="Registered employees" />
          <StatCard icon={<FiBriefcase size={18} color="#F59E0B" />} bg="#FFFBEB"
            label="Total Workers" value={totals.workers || 0} sub="Field workforce" />
        </div>

        <div style={s.topGrid}>
          <StatCard icon={<FiLayers size={18} color="#8B5CF6" />} bg="#F5F3FF"
            label="Total Categories" value={totals.categories || 0} sub="Service categories" />
          <StatCard icon={<FiTarget size={18} color="#2563EB" />} bg="#EFF6FF"
            label="Total Tickets" value={totals.tickets || 0} sub="All time" />
          <StatCard icon={<FiClock size={18} color="#F59E0B" />} bg="#FFFBEB"
            label="Pending" value={ticketStatus.pending || 0} sub="Awaiting action" />
          <StatCard icon={<FiCheckCircle size={18} color="#10B981" />} bg="#ECFDF5"
            label="Resolved" value={ticketStatus.resolved || 0} sub="Completed" />
        </div>

        {/* ══ SECOND ROW — STATUS MINI CARDS ══ */}
        <div style={s.secondRow}>
          <MiniCard icon={<FiZap size={15} color="#2563EB" />} bg="#EFF6FF"
            label="In Progress" value={ticketStatus.inProgress || 0} color="#2563EB" />
          <MiniCard icon={<FiPause size={15} color="#8B5CF6" />} bg="#F5F3FF"
            label="On Hold" value={ticketStatus.hold || 0} color="#8B5CF6" />
          <MiniCard icon={<FiSlash size={15} color="#EF4444" />} bg="#FEF2F2"
            label="Rejected" value={ticketStatus.rejected || 0} color="#EF4444" />
          <MiniCard icon={<FiLayers size={15} color="#0F172A" />} bg="#F1F5F9"
            label="Sub Categories" value={totals.subCategories || 0} color="#0F172A" />
          <MiniCard icon={<FiTarget size={15} color="#06B6D4" />} bg="#ECFEFF"
            label="Locations" value={totals.locations || 0} color="#06B6D4" />
        </div>

        {/* ══ CHARTS ROW 1 ══ */}
        <div style={s.chartGrid}>
          <div style={s.chartCard}>
            <div style={s.chartTitle}><FiTrendingUp size={14} /> Ticket Trend (Last 30 Days)</div>
            <ResponsiveContainer width="100%" height={260}>
              <AreaChart data={trendData}>
                <defs>
                  <linearGradient id="trendFill" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#2563EB" stopOpacity={0.25} />
                    <stop offset="95%" stopColor="#2563EB" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="date" fontSize={11} stroke="#94A3B8" />
                <YAxis fontSize={11} stroke="#94A3B8" />
                <Tooltip contentStyle={{ background: "#FFF", border: "1px solid #E2E8F0", borderRadius: 10 }} />
                <Area type="monotone" dataKey="count" stroke="#2563EB" strokeWidth={2.5} fill="url(#trendFill)" name="Tickets" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
          <div style={s.chartCard}>
            <div style={s.chartTitle}><FiPieChart size={14} /> Category Distribution</div>
            <ResponsiveContainer width="100%" height={260}>
              <PieChart>
                <Pie data={pieData} cx="50%" cy="50%" labelLine={false}
                  label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
                  outerRadius={80} dataKey="value">
                  {pieData.map((_, i) => <Cell key={i} fill={COLORS[i % COLORS.length]} />)}
                </Pie>
                <Tooltip formatter={v => `${v} tickets`} />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* ══ CHARTS ROW 2 — RESOLUTION TIME ══ */}
        <div style={s.chartGridSingle}>
          <div style={s.chartCard}>
            <div style={s.chartTitle}><FiActivity size={14} /> Resolution Time by Category (hrs)</div>
            <ResponsiveContainer width="100%" height={240}>
              <BarChart data={resolutionByCategory}>
                <CartesianGrid strokeDasharray="3 3" stroke="#F1F5F9" />
                <XAxis dataKey="name" fontSize={11} stroke="#94A3B8" />
                <YAxis fontSize={11} stroke="#94A3B8" />
                <Tooltip contentStyle={{ background: "#FFF", border: "1px solid #E2E8F0", borderRadius: 10 }} />
                <Bar dataKey="avgHours" fill="#2563EB" name="Avg Hours" radius={[6, 6, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
            <div style={s.resolutionOverall}>
              <FiClock size={13} color="#2563EB" />
              Overall Average Resolution: <b>{resolution?.overallAvgHours || 0} hrs</b>
            </div>
          </div>
        </div>

        {/* ══ TOP PERFORMERS ══ */}
        <div style={s.performerGrid}>
          <div style={s.infoCard}>
            <div style={s.infoTitle}><FiAward size={14} /> Top Performing Admins</div>
            {admins.slice(0, 5).map(a => (
              <div key={a.id} className="row-hover" style={s.performerRow}>
                <div style={s.avatar}>{(a.full_name || "?").charAt(0).toUpperCase()}</div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={s.performerName}>{a.full_name}</div>
                  <div style={s.performerSub}>{a.email}</div>
                </div>
                <div style={s.performerStat}>
                  <span style={{ fontWeight: 800, color: "#2563EB" }}>{a.stats?.totalTickets || 0}</span>
                  <span style={s.performerStatLabel}>tickets</span>
                </div>
              </div>
            ))}
            {admins.length === 0 && <EmptyRow text="No admins found" />}
          </div>

          <div style={s.infoCard}>
            <div style={s.infoTitle}><FiUserCheck size={14} /> Top Concern Persons</div>
            {topHods.map(h => (
              <div key={h.id} className="row-hover" style={s.performerRow}>
                <div style={{ ...s.avatar, background: "linear-gradient(135deg,#0F172A,#334155)" }}>
                  {(h.full_name || "?").charAt(0).toUpperCase()}
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={s.performerName}>{h.full_name || "Unknown"}</div>
                  <div style={s.performerSub}>{h.resolved || 0} resolved</div>
                </div>
                <div style={s.performerStat}>
                  <span style={{ fontWeight: 800, color: "#0F172A" }}>{h.assigned_tickets || 0}</span>
                  <span style={s.performerStatLabel}>assigned</span>
                </div>
              </div>
            ))}
            {topHods.length === 0 && <EmptyRow text="No HODs found" />}
          </div>

          <div style={s.infoCard}>
            <div style={s.infoTitle}><FiBriefcase size={14} /> Top Workers</div>
            {topWorkers.map(w => (
              <div key={w.id} className="row-hover" style={s.performerRow}>
                <div style={{ ...s.avatar, background: "linear-gradient(135deg,#10B981,#059669)" }}>
                  {(w.name || "?").charAt(0).toUpperCase()}
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={s.performerName}>{w.name}</div>
                  <div style={s.performerSub}>{w.resolved || 0} resolved</div>
                </div>
                <div style={s.performerStat}>
                  <span style={{ fontWeight: 800, color: "#10B981" }}>{w.total_assigned || 0}</span>
                  <span style={s.performerStatLabel}>assigned</span>
                </div>
              </div>
            ))}
            {topWorkers.length === 0 && <EmptyRow text="No workers found" />}
          </div>
        </div>

        {/* ══ TABLES ══ */}
        <div style={s.bottomGrid}>
          <div style={s.infoCard}>
            <div style={s.infoTitle}><FiBarChart2 size={14} /> Admin Performance</div>
            <div style={s.tableHead}>
              <span style={{ ...s.th, flex: 2 }}>Admin</span>
              <span style={{ ...s.th, flex: 1, textAlign: "center" }}>Tickets</span>
              <span style={{ ...s.th, flex: 1, textAlign: "center" }}>Resolved</span>
              <span style={{ ...s.th, flex: 1, textAlign: "center" }}>Avg (hrs)</span>
            </div>
            {admins.slice(0, 6).map(a => (
              <div key={a.id} className="row-hover" style={s.tableRow}>
                <span style={{ flex: 2, fontSize: 12, fontWeight: 700, color: "#0F172A", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>
                  {a.full_name}
                </span>
                <span style={{ flex: 1, textAlign: "center", fontSize: 12, fontWeight: 700, color: "#2563EB" }}>
                  {a.stats?.totalTickets || 0}
                </span>
                <span style={{ flex: 1, textAlign: "center", fontSize: 12, fontWeight: 700, color: "#10B981" }}>
                  {a.stats?.resolvedTickets || 0}
                </span>
                <span style={{ flex: 1, textAlign: "center", fontSize: 12, fontWeight: 600, color: "#94A3B8" }}>
                  {a.stats?.avgResolutionHours || 0}
                </span>
              </div>
            ))}
            {admins.length === 0 && <EmptyRow text="No admin data available" />}
          </div>

          <div style={s.infoCard}>
            <div style={s.infoTitle}><FiClock size={14} /> Recent Tickets</div>
            {recentTickets.slice(0, 6).map(t => {
              const st = STATUS_STYLE[t.status] || { color: "#94A3B8", bg: "#F1F5F9", border: "#E2E8F0" };
              return (
                <div key={t.id} className="row-hover" style={s.rctRow}>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <div style={{ fontSize: 12, fontWeight: 800, color: "#0F172A", fontFamily: "monospace" }}>
                      {t.ticket_code}
                    </div>
                    <div style={{ fontSize: 11, color: "#94A3B8", marginTop: 2, overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>
                      {t.raised_by || "Unknown"} · {t.category_name || "—"}
                    </div>
                  </div>
                  <div style={{ padding: "3px 9px", borderRadius: 20, fontSize: 10, fontWeight: 700, color: st.color, background: st.bg, border: `1px solid ${st.border}`, whiteSpace: "nowrap" }}>
                    {t.status}
                  </div>
                  <div style={{ fontSize: 10, color: "#CBD5E1", fontWeight: 600, minWidth: 46, textAlign: "right" }}>
                    {new Date(t.created_at).toLocaleDateString("en-IN", { day: "2-digit", month: "short" })}
                  </div>
                </div>
              );
            })}
            {recentTickets.length === 0 && <EmptyRow text="No recent tickets" />}
          </div>
        </div>

      </div>
    </div>
  );
};

/* ─── STAT CARD ──────────────────────────────────────────────────────────── */
const StatCard = ({ icon, bg, label, value, sub }) => (
  <motion.div
    className="scard"
    style={{ ...s.card4, background: bg }}
    initial={{ opacity: 0, y: 10 }}
    animate={{ opacity: 1, y: 0 }}
  >
    <div style={s.cardIcon}>{icon}</div>
    <div style={{ flex: 1 }}>
      <div style={s.cardLabel}>{label}</div>
      <div style={s.cardVal}>{value}</div>
      <div style={s.cardSub}>{sub}</div>
    </div>
  </motion.div>
);

/* ─── MINI CARD ──────────────────────────────────────────────────────────── */
const MiniCard = ({ icon, bg, label, value, color }) => (
  <div className="scard" style={{ ...s.miniCard, background: bg }}>
    <div style={s.miniIcon}>{icon}</div>
    <div>
      <div style={s.miniLabel}>{label}</div>
      <div style={{ ...s.miniVal, color }}>{value}</div>
    </div>
  </div>
);

/* ─── SEARCH GROUP ───────────────────────────────────────────────────────── */
const SearchGroup = ({ title, icon, items, render }) => {
  if (!items || items.length === 0) return null;
  return (
    <div style={{ marginBottom: 16 }}>
      <div style={s.searchGroupTitle}>{icon} {title} ({items.length})</div>
      {items.slice(0, 5).map((item, i) => (
        <div key={i} className="row-hover" style={s.searchResultRow}>
          <FiChevronRight size={12} style={{ color: "#CBD5E1", flexShrink: 0 }} />
          <span style={{ fontSize: 12, color: "#334155" }}>{render(item)}</span>
        </div>
      ))}
    </div>
  );
};

/* ─── EMPTY ROW ──────────────────────────────────────────────────────────── */
const EmptyRow = ({ text }) => (
  <div style={{ padding: "24px 0", textAlign: "center", color: "#CBD5E1", fontSize: 12, fontWeight: 600 }}>
    {text}
  </div>
);

/* ─── LOADER ─────────────────────────────────────────────────────────────── */
const Loader = () => (
  <div style={{ height: "100vh", display: "flex", alignItems: "center", justifyContent: "center", background: "#F8FAFC", fontFamily: "'Inter',sans-serif" }}>
    <style>{`@keyframes spin{to{transform:rotate(360deg)}}`}</style>
    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 12 }}>
      <div style={{ width: 56, height: 56, border: "3px solid #E2E8F0", borderTopColor: "#2563EB", borderRadius: "50%", animation: "spin 1s linear infinite" }} />
      <div style={{ fontSize: 14, fontWeight: 900, color: "#0F172A", letterSpacing: 6 }}>RAPID DESK</div>
      <div style={{ fontSize: 12, color: "#94A3B8", fontWeight: 600 }}>Loading Executive Dashboard...</div>
    </div>
  </div>
);

/* ─── STYLES ─────────────────────────────────────────────────────────────── */
const s = {
  layout: { display: "flex", background: "#F8FAFC", minHeight: "100vh", fontFamily: "'Inter',sans-serif" },
  main:   { marginLeft: 280, padding: "32px 36px", flex: 1, minWidth: 0 },

  header:     { display: "flex", justifyContent: "space-between", alignItems: "flex-start", marginBottom: 28 },
  breadcrumb: { display: "flex", alignItems: "center", gap: 6, fontSize: 11, color: "#94A3B8", fontWeight: 600, marginBottom: 6 },
  title:      { margin: 0, fontSize: 28, fontWeight: 900, color: "#0F172A", letterSpacing: "-0.5px" },
  subtitle:   { margin: "4px 0 0", fontSize: 13, color: "#94A3B8", fontWeight: 500 },

  searchBtn:  { padding: "10px 18px", borderRadius: 12, border: "none", background: "#2563EB", color: "#FFF", fontWeight: 700, fontSize: 12, cursor: "pointer", display: "flex", alignItems: "center", gap: 6, transition: "0.2s", boxShadow: "0 6px 16px rgba(37,99,235,.25)" },
  refreshBtn: { padding: "10px 18px", borderRadius: 12, border: "1px solid #E2E8F0", background: "#FFF", color: "#64748B", fontWeight: 700, fontSize: 12, cursor: "pointer", display: "flex", alignItems: "center", gap: 6, transition: "0.2s" },

  searchOverlay: { position: "fixed", inset: 0, background: "rgba(15,23,42,.45)", backdropFilter: "blur(2px)", zIndex: 1000, display: "flex", alignItems: "flex-start", justifyContent: "center", paddingTop: "10vh" },
  searchPanel:   { width: 640, maxWidth: "90vw", background: "#FFF", borderRadius: 20, boxShadow: "0 24px 64px rgba(15,23,42,.25)", overflow: "hidden" },
  searchHeader:  { display: "flex", alignItems: "center", gap: 12, padding: "18px 22px", borderBottom: "1px solid #F1F5F9" },
  searchInput:   { flex: 1, border: "none", outline: "none", fontSize: 15, fontWeight: 500, color: "#0F172A", fontFamily: "'Inter',sans-serif" },
  searchCloseBtn:{ background: "#F1F5F9", border: "none", borderRadius: "50%", width: 28, height: 28, cursor: "pointer", display: "flex", alignItems: "center", justifyContent: "center", color: "#64748B", transition: ".15s" },
  searchBody:    { padding: "16px 22px", maxHeight: 420, overflowY: "auto" },
  searchCenter:  { display: "flex", flexDirection: "column", alignItems: "center", padding: "40px 0", gap: 8 },
  searchGroupTitle: { display: "flex", alignItems: "center", gap: 6, fontSize: 11, fontWeight: 800, color: "#2563EB", textTransform: "uppercase", letterSpacing: .5, marginBottom: 8 },
  searchResultRow:  { display: "flex", alignItems: "center", gap: 8, padding: "8px 10px", borderRadius: 8, transition: "background .12s" },
  smallSpin:  { width: 24, height: 24, border: "2px solid #E2E8F0", borderTopColor: "#2563EB", borderRadius: "50%", animation: "spin .8s linear infinite" },

  topGrid:   { display: "grid", gridTemplateColumns: "repeat(4,1fr)", gap: 14, marginBottom: 14, animation: "slideUp .4s ease" },
  card4:     { borderRadius: 16, padding: "20px", border: "1px solid #F0F2F5", display: "flex", alignItems: "center", gap: 14, boxShadow: "0 2px 8px rgba(15,23,42,0.03)" },
  cardIcon:  { width: 44, height: 44, borderRadius: 12, background: "rgba(255,255,255,.6)", display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 },
  cardLabel: { fontSize: 11, color: "#94A3B8", fontWeight: 700, textTransform: "uppercase", letterSpacing: .5 },
  cardVal:   { fontSize: 26, fontWeight: 900, color: "#0F172A", marginTop: 2 },
  cardSub:   { fontSize: 11, color: "#94A3B8", fontWeight: 500, marginTop: 2 },

  secondRow: { display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(170px, 1fr))", gap: 12, marginBottom: 20, width: "100%", alignItems: "stretch" },
  miniCard:  { borderRadius: 14, padding: "14px 16px", border: "1px solid #F0F2F5", display: "flex", alignItems: "center", gap: 10, boxShadow: "0 2px 6px rgba(15,23,42,.02)" },
  miniIcon:  { width: 34, height: 34, borderRadius: 10, background: "rgba(255,255,255,.6)", display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 },
  miniLabel: { fontSize: 10, color: "#94A3B8", fontWeight: 700, textTransform: "uppercase", letterSpacing: .3, lineHeight: 1.2 },
  miniVal:   { fontSize: 20, fontWeight: 900, marginTop: 2 },

  chartGrid:       { display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16, marginBottom: 16 },
  chartGridSingle: { display: "grid", gridTemplateColumns: "1fr", gap: 16, marginBottom: 16 },
  chartCard:  { background: "#FFF", borderRadius: 18, padding: "22px", border: "1px solid #F0F2F5", boxShadow: "0 2px 12px rgba(15,23,42,.03)" },
  chartTitle: { display: "flex", alignItems: "center", gap: 8, fontSize: 14, fontWeight: 800, color: "#0F172A", marginBottom: 18 },
  resolutionOverall: { marginTop: 14, padding: "10px 14px", background: "#EFF6FF", borderRadius: 10, fontSize: 12, color: "#334155", fontWeight: 600, display: "flex", alignItems: "center", gap: 8 },

  performerGrid: { display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 16, marginBottom: 16 },
  infoCard:   { background: "#FFF", borderRadius: 18, padding: "22px", border: "1px solid #F0F2F5", boxShadow: "0 2px 12px rgba(15,23,42,.03)" },
  infoTitle:  { display: "flex", alignItems: "center", gap: 8, fontSize: 14, fontWeight: 800, color: "#0F172A", marginBottom: 16, paddingBottom: 12, borderBottom: "1px solid #F8FAFC" },

  performerRow: { display: "flex", alignItems: "center", gap: 10, padding: "10px 10px", borderRadius: 10, marginBottom: 6, transition: "background .15s" },
  avatar:       { width: 32, height: 32, borderRadius: 9, background: "linear-gradient(135deg,#2563EB,#1D4ED8)", color: "#FFF", fontSize: 13, fontWeight: 900, display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 },
  performerName:{ fontSize: 12, fontWeight: 700, color: "#0F172A", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" },
  performerSub: { fontSize: 10, color: "#94A3B8", fontWeight: 500, marginTop: 1, overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" },
  performerStat:{ display: "flex", flexDirection: "column", alignItems: "flex-end", fontSize: 14 },
  performerStatLabel: { fontSize: 9, color: "#CBD5E1", fontWeight: 600, textTransform: "uppercase" },

  bottomGrid: { display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16, marginBottom: 8 },
  tableHead:  { display: "flex", gap: 8, padding: "8px 10px", background: "#F8FAFC", borderRadius: 8, marginBottom: 6 },
  th:         { fontSize: 9, fontWeight: 800, color: "#94A3AF", textTransform: "uppercase", letterSpacing: .5 },
  tableRow:   { display: "flex", alignItems: "center", gap: 8, padding: "10px 10px", borderRadius: 8, marginBottom: 4, transition: "background .12s" },
  rctRow:     { display: "flex", alignItems: "center", gap: 12, padding: "10px 12px", borderRadius: 10, background: "#FAFBFF", borderLeft: "3px solid #2563EB", marginBottom: 8, transition: "background .15s" },
};

export default SuperAdminDashboard;