import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import API from "../services/api";
import {
  FiUser, FiLock, FiLogIn, FiShield, FiDownload,
  FiCheckCircle, FiArrowRight, FiSmartphone, FiCamera,
  FiZap, FiLayers,
} from "react-icons/fi";

/* ─── Light-mode design system ─────────────────────────────────────────────────
   Canvas: #F8FAFF (near-white blue tint)
   Surface: #FFFFFF
   Accent:  #6366F1 (indigo — one colour throughout)
   Text:    #0F172A / #64748B / #94A3B8
   Border:  #E8ECF4
   ─────────────────────────────────────────────────────────────────────────── */

const CSS = `
  @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap');

  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  html, body { overflow-x: hidden; }

  .rd-page {
    min-height: 100vh;
    background: #F8FAFF;
    color: #0F172A;
    font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', system-ui, sans-serif;
    -webkit-font-smoothing: antialiased;
  }

  /* ═══ NAV ═══════════════════════════════════════════════════════════════════ */
  .rd-nav {
    display: flex; align-items: center; justify-content: space-between;
    padding: 18px 48px;
    border-bottom: 1px solid #E8ECF4;
    background: rgba(255,255,255,0.92);
    backdrop-filter: blur(14px);
    position: sticky; top: 0; z-index: 50;
  }
  .rd-logo { display: flex; align-items: center; gap: 10px; }
  .rd-logo-mark {
    width: 32px; height: 32px; background: #6366F1;
    border-radius: 8px; display: flex; align-items: center; justify-content: center;
  }
  .rd-logo-mark svg { width: 16px; height: 16px; stroke: #fff; fill: none; stroke-width: 2.5; }
  .rd-logo-name { font-size: 15px; font-weight: 700; color: #0F172A; letter-spacing: -0.3px; }
  .rd-nav-links { display: flex; gap: 28px; }
  .rd-nav-links a { font-size: 14px; color: #64748B; text-decoration: none; transition: color 0.15s; }
  .rd-nav-links a:hover { color: #0F172A; }
  .rd-nav-cta {
    font-size: 13px; font-weight: 600; color: #fff;
    background: #6366F1; border: none;
    padding: 8px 18px; border-radius: 8px;
    cursor: pointer; font-family: inherit; transition: background 0.15s;
  }
  .rd-nav-cta:hover { background: #4F46E5; }

  /* ═══ HERO ═══════════════════════════════════════════════════════════════════ */
  .rd-hero {
    display: grid; grid-template-columns: 1fr 1fr;
    min-height: calc(100vh - 65px);
  }
  .rd-hero-left {
    padding: 72px 48px; display: flex; flex-direction: column; justify-content: center;
    border-right: 1px solid #E8ECF4; background: #fff;
  }
  .rd-hero-right {
    padding: 64px 48px; display: flex; flex-direction: column; justify-content: center;
    background: #F8FAFF;
  }

  .rd-badge {
    display: inline-flex; align-items: center; gap: 6px;
    font-size: 11px; font-weight: 600; color: #6366F1;
    background: #EEF2FF; border: 1px solid #C7D2FE;
    padding: 5px 12px; border-radius: 100px; letter-spacing: 0.5px;
    margin-bottom: 28px; width: fit-content;
  }
  .rd-badge-dot { width: 5px; height: 5px; background: #6366F1; border-radius: 50%; }

  .rd-h1 {
    font-size: 52px; font-weight: 900; line-height: 1.04;
    letter-spacing: -2px; color: #0F172A; margin-bottom: 20px;
  }
  .rd-h1 em { font-style: normal; color: #6366F1; }
  .rd-sub {
    font-size: 16px; color: #64748B; line-height: 1.7;
    max-width: 420px; margin-bottom: 40px;
  }

  .rd-stats-row {
    display: flex; gap: 32px; margin-bottom: 40px;
    padding-bottom: 40px; border-bottom: 1px solid #E8ECF4;
  }
  .rd-stat-val { font-size: 28px; font-weight: 800; color: #0F172A; letter-spacing: -1px; }
  .rd-stat-lbl { font-size: 12px; color: #94A3B8; margin-top: 2px; }

  .rd-features { display: flex; flex-direction: column; gap: 14px; }
  .rd-feat { display: flex; align-items: center; gap: 10px; font-size: 14px; color: #475569; }
  .rd-feat-icon {
    width: 20px; height: 20px; border-radius: 5px;
    background: #EEF2FF; display: flex; align-items: center; justify-content: center;
    flex-shrink: 0; color: #6366F1;
  }

  /* ═══ LOGIN CARD ══════════════════════════════════════════════════════════════ */
  .rd-card {
    background: #fff; border: 1px solid #E2E8F0; border-radius: 16px; padding: 32px;
    box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 16px rgba(99,102,241,0.06);
  }
  .rd-card-eyebrow {
    font-size: 11px; font-weight: 600; color: #94A3B8;
    letter-spacing: 1.5px; text-transform: uppercase; margin-bottom: 18px;
  }
  .rd-card-title { font-size: 22px; font-weight: 800; color: #0F172A; letter-spacing: -0.5px; margin-bottom: 6px; }
  .rd-card-sub { font-size: 13px; color: #64748B; margin-bottom: 28px; line-height: 1.5; }

  .rd-field { margin-bottom: 16px; }
  .rd-label { font-size: 12px; font-weight: 500; color: #475569; display: block; margin-bottom: 6px; }
  .rd-input-wrap {
    position: relative; border: 1.5px solid #E2E8F0;
    border-radius: 9px; background: #F8FAFF;
    transition: border-color 0.15s, background 0.15s, box-shadow 0.15s;
  }
  .rd-input-wrap.focused {
    border-color: #6366F1; background: #fff;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.1);
  }
  .rd-input-icon {
    position: absolute; left: 12px; top: 50%; transform: translateY(-50%);
    color: #CBD5E1; pointer-events: none; width: 15px; height: 15px;
  }
  .rd-input {
    width: 100%; padding: 11px 12px 11px 36px;
    border: none; outline: none; border-radius: 9px;
    font-size: 14px; color: #0F172A; background: transparent; font-family: inherit;
  }
  .rd-input::placeholder { color: #CBD5E1; }

  .rd-submit {
    width: 100%; background: #6366F1; border: none; border-radius: 9px;
    color: #fff; font-weight: 700; font-size: 14px; font-family: inherit;
    padding: 12px; cursor: pointer; margin-top: 6px;
    display: flex; align-items: center; justify-content: center; gap: 8px;
    transition: background 0.15s, transform 0.1s;
  }
  .rd-submit:hover:not(:disabled) { background: #4F46E5; }
  .rd-submit:active { transform: scale(0.99); }
  .rd-submit:disabled { opacity: 0.6; cursor: not-allowed; }

  .rd-spinner {
    width: 18px; height: 18px;
    border: 2px solid rgba(255,255,255,0.4); border-top-color: #fff;
    border-radius: 50%; animation: rd-spin 0.65s linear infinite;
  }
  @keyframes rd-spin { to { transform: rotate(360deg); } }

  .rd-card-foot {
    display: flex; align-items: center; gap: 6px;
    font-size: 11px; color: #94A3B8;
    margin-top: 20px; padding-top: 20px; border-top: 1px solid #F1F5F9;
  }

  /* ═══ LIVE FEED ═══════════════════════════════════════════════════════════════ */
  .rd-feed-label {
    font-size: 11px; font-weight: 600; color: #94A3B8;
    letter-spacing: 1.5px; text-transform: uppercase; margin: 28px 0 12px;
  }
  .rd-feed { display: flex; flex-direction: column; gap: 8px; }
  .rd-ticket {
    background: #fff; border: 1px solid #E8ECF4; border-radius: 10px;
    padding: 12px 14px; display: grid;
    grid-template-columns: 1fr auto; grid-template-rows: auto auto;
    gap: 3px 12px; align-items: start; transition: border-color 0.2s, box-shadow 0.2s;
  }
  .rd-ticket:hover { border-color: #C7D2FE; box-shadow: 0 2px 8px rgba(99,102,241,0.08); }
  .rd-ticket-top {
    display: flex; align-items: center; gap: 8px;
    grid-column: 1; grid-row: 1; min-width: 0;
  }
  .rd-ticket-id { font-size: 11px; font-weight: 700; color: #94A3B8; flex-shrink: 0; }
  .rd-ticket-title {
    font-size: 13px; font-weight: 500; color: #1E293B;
    white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
  }
  .rd-ticket-meta { font-size: 11px; color: #CBD5E1; grid-column: 1; grid-row: 2; }
  .rd-status {
    display: inline-flex; align-items: center; gap: 4px;
    font-size: 10px; font-weight: 600; padding: 3px 8px; border-radius: 100px;
    grid-column: 2; grid-row: 1 / 3; align-self: center; white-space: nowrap;
  }
  .rd-status-dot { width: 4px; height: 4px; border-radius: 50%; flex-shrink: 0; }
  .s-open     { background: #FEFCE8; color: #A16207; border: 1px solid #FDE68A; }
  .s-open .rd-status-dot { background: #EAB308; }
  .s-progress { background: #EEF2FF; color: #4338CA; border: 1px solid #C7D2FE; }
  .s-progress .rd-status-dot { background: #6366F1; animation: rd-pulse 1.5s ease-in-out infinite; }
  .s-done     { background: #F0FDF4; color: #15803D; border: 1px solid #BBF7D0; }
  .s-done .rd-status-dot { background: #22C55E; }
  @keyframes rd-pulse { 0%,100%{opacity:0.4} 50%{opacity:1} }

  /* ═══ SECTIONS ════════════════════════════════════════════════════════════════ */
  .rd-section { padding: 88px 48px; border-top: 1px solid #E8ECF4; }
  .rd-section-label {
    font-size: 11px; font-weight: 600; color: #6366F1;
    letter-spacing: 2px; text-transform: uppercase; margin-bottom: 14px;
  }
  .rd-section-h2 {
    font-size: 36px; font-weight: 800; letter-spacing: -1.2px;
    color: #0F172A; max-width: 560px; line-height: 1.1; margin-bottom: 14px;
  }
  .rd-section-p {
    font-size: 15px; color: #64748B; max-width: 480px; line-height: 1.7; margin-bottom: 52px;
  }

  /* ═══ STEPS ══════════════════════════════════════════════════════════════════ */
  .rd-steps {
    display: grid; grid-template-columns: repeat(4, 1fr);
    gap: 1px; background: #E8ECF4;
    border: 1px solid #E8ECF4; border-radius: 14px; overflow: hidden;
  }
  .rd-step { padding: 28px 24px; background: #FAFBFF; }
  .rd-step-num { font-size: 11px; font-weight: 700; color: #CBD5E1; letter-spacing: 1px; margin-bottom: 16px; }
  .rd-step-icon {
    width: 36px; height: 36px; background: #EEF2FF; border-radius: 9px;
    display: flex; align-items: center; justify-content: center; color: #6366F1; margin-bottom: 14px;
  }
  .rd-step-title { font-size: 14px; font-weight: 700; color: #0F172A; margin-bottom: 8px; }
  .rd-step-desc { font-size: 13px; color: #64748B; line-height: 1.6; }

  /* ═══ ROLES ══════════════════════════════════════════════════════════════════ */
  .rd-roles { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }
  .rd-role-card {
    background: #FAFBFF; border: 1px solid #E8ECF4; border-radius: 14px; padding: 28px;
    transition: border-color 0.2s, box-shadow 0.2s;
  }
  .rd-role-card:hover { border-color: #C7D2FE; box-shadow: 0 4px 20px rgba(99,102,241,0.08); }
  .rd-role-icon {
    width: 40px; height: 40px; background: #EEF2FF; border-radius: 10px;
    display: flex; align-items: center; justify-content: center; color: #6366F1; margin-bottom: 18px;
  }
  .rd-role-name { font-size: 15px; font-weight: 700; color: #0F172A; margin-bottom: 4px; }
  .rd-role-tag {
    font-size: 10px; font-weight: 600; color: #4338CA;
    background: #EEF2FF; border: 1px solid #C7D2FE;
    padding: 3px 9px; border-radius: 100px; display: inline-block; margin-bottom: 18px;
  }
  .rd-role-items { display: flex; flex-direction: column; gap: 10px; }
  .rd-role-item {
    display: flex; align-items: flex-start; gap: 8px;
    font-size: 13px; color: #64748B; line-height: 1.4;
  }
  .rd-role-check { color: #22C55E; flex-shrink: 0; margin-top: 1px; }

  /* ═══ DOWNLOAD ════════════════════════════════════════════════════════════════ */
  .rd-dl {
    padding: 64px 48px; background: #fff; border-top: 1px solid #E8ECF4;
    display: flex; align-items: center; justify-content: space-between; gap: 40px;
  }
  .rd-dl h3 { font-size: 28px; font-weight: 800; letter-spacing: -1px; color: #0F172A; margin-bottom: 10px; }
  .rd-dl p { font-size: 14px; color: #64748B; max-width: 380px; line-height: 1.6; }
  .rd-dl-right { display: flex; flex-direction: column; align-items: flex-end; gap: 16px; flex-shrink: 0; }
  .rd-dl-btn {
    display: inline-flex; align-items: center; gap: 8px;
    background: #6366F1; color: #fff; border: none; border-radius: 10px;
    font-size: 14px; font-weight: 700; font-family: inherit;
    padding: 13px 22px; cursor: pointer; transition: background 0.15s;
  }
  .rd-dl-btn:hover { background: #4F46E5; }
  .rd-dl-feats { display: flex; gap: 18px; }
  .rd-dl-feat { display: flex; align-items: center; gap: 5px; font-size: 12px; color: #94A3B8; }
  .rd-dl-feat svg { color: #22C55E; flex-shrink: 0; }

  /* ═══ FOOTER ══════════════════════════════════════════════════════════════════ */
  .rd-footer {
    padding: 22px 48px; background: #fff; border-top: 1px solid #E8ECF4;
    display: flex; align-items: center; justify-content: space-between;
  }
  .rd-footer-l { font-size: 12px; color: #94A3B8; }
  .rd-footer-r { font-size: 12px; color: #94A3B8; }
  .rd-footer-r a { color: #6366F1; text-decoration: none; }
  .rd-footer-r a:hover { text-decoration: underline; }

  /* ═══ RESPONSIVE ══════════════════════════════════════════════════════════════ */
  @media (max-width: 1100px) {
    .rd-hero { grid-template-columns: 1fr; }
    .rd-hero-left { border-right: none; border-bottom: 1px solid #E8ECF4; }
    .rd-h1 { font-size: 40px; }
    .rd-steps { grid-template-columns: repeat(2, 1fr); }
    .rd-roles { grid-template-columns: repeat(2, 1fr); }
    .rd-dl { flex-direction: column; align-items: flex-start; }
    .rd-dl-right { align-items: flex-start; }
    .rd-dl-feats { flex-wrap: wrap; }
  }

  @media (max-width: 640px) {
    .rd-nav { padding: 14px 20px; }
    .rd-nav-links { display: none; }
    .rd-hero-left, .rd-hero-right { padding: 44px 20px; }
    .rd-h1 { font-size: 32px; letter-spacing: -1.2px; }
    .rd-stats-row { gap: 20px; }
    .rd-stat-val { font-size: 22px; }
    .rd-section { padding: 60px 20px; }
    .rd-section-h2 { font-size: 26px; }
    .rd-steps { grid-template-columns: 1fr; }
    .rd-roles { grid-template-columns: 1fr; }
    .rd-dl { padding: 44px 20px; }
    .rd-dl h3 { font-size: 22px; }
    .rd-footer { padding: 20px; flex-direction: column; gap: 6px; text-align: center; }
  }
`;

if (!document.getElementById("rd-light-css")) {
  const tag = document.createElement("style");
  tag.id = "rd-light-css";
  tag.textContent = CSS;
  document.head.appendChild(tag);
}

/* ─── Data ─────────────────────────────────────────────────────────────────── */

const TICKETS = [
  { id: "#0042", title: "CNC Machine B3 — spindle noise",   dept: "Mech. Dept", ago: "4 min ago",  cls: "s-progress", label: "In progress" },
  { id: "#0041", title: "Assembly line power fluctuation",  dept: "Electrical",  ago: "18 min ago", cls: "s-open",     label: "Open"        },
  { id: "#0040", title: "Conveyor belt misalignment",        dept: "Mech. Dept", ago: "1 hr ago",   cls: "s-done",     label: "Resolved"    },
];

const STEPS = [
  { n: "01", Icon: FiSmartphone,  title: "Scan",    desc: "Staff scans the QR code at the machine or location using the mobile app."         },
  { n: "02", Icon: FiCamera,      title: "Report",  desc: "Describe the issue, attach photos, video, or voice — submit in seconds."          },
  { n: "03", Icon: FiZap,         title: "Route",   desc: "Ticket auto-routes to the right department HOD — no manual handoff."              },
  { n: "04", Icon: FiCheckCircle, title: "Resolve", desc: "HOD assigns a technician, issue closes, closure report generated automatically."  },
];

const ROLES = [
  {
    Icon: FiShield, name: "Admin", tag: "Super Admin",
    items: ["Manage categories and sub-categories", "Add or remove HODs and staff", "Monitor all active tickets live", "Generate and assign QR codes"],
  },
  {
    Icon: FiLayers, name: "HOD", tag: "Department Head",
    items: ["Instant alerts for dept. issues", "Assign tickets to technicians", "Track resolution time per ticket", "Review performance and downtime"],
  },
  {
    Icon: FiUser, name: "Staff", tag: "Floor Terminal",
    items: ["Raise issues via terminal or app", "Upload photos and voice notes", "Track their own ticket status", "Simple interface, no training needed"],
  },
];

/* ─── Component ────────────────────────────────────────────────────────────── */

const Login = () => {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [loading,  setLoading]  = useState(false);
  const [focused,  setFocused]  = useState(null);
  const navigate = useNavigate();

  useEffect(() => {
    const token = localStorage.getItem("token");
    const role  = localStorage.getItem("role");
if (token) {
  if (role === "SUPER_ADMIN") {
    navigate("/super-admin/dashboard");
  } else if (role === "ADMIN") {
    navigate("/admin/dashboard");
  } else if (role === "HOD") {
    navigate("/dashboard");
  } else if (role === "USER") {
    navigate("/user/raise-issue");
  }
}
  }, [navigate]);

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const res = await API.post("/auth/login", { username, password });
      if (res.data.success) {
        const { token, user } = res.data;
        localStorage.setItem("token",     token);
        localStorage.setItem("role",      user.role);
        localStorage.setItem("user_id",   user.id);
        localStorage.setItem("full_name", user.full_name);
if (user.role === "SUPER_ADMIN") {
  navigate("/super-admin/dashboard");
} else if (user.role === "ADMIN") {
  navigate("/admin/dashboard");
} else if (user.role === "HOD") {
  navigate("/dashboard");
} else if (user.role === "USER") {
  navigate("/user/raise-issue");
}
      }
    } catch (err) {
      alert(err.response?.data?.message || "Authentication failed. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  const downloadAPK = () =>
    window.open("http://localhost:5000/downloads/rapid-desk.apk", "_blank");

  return (
    <div className="rd-page">

      {/* ── NAV ── */}
      <nav className="rd-nav">
        <div className="rd-logo">
          <div className="rd-logo-mark">
            <svg viewBox="0 0 16 16" fill="none" stroke="#fff" strokeWidth="2.5">
              <path d="M2 8h12M8 2v12" strokeLinecap="round" />
            </svg>
          </div>
          <span className="rd-logo-name">Rapid Desk</span>
        </div>
        <div className="rd-nav-links">
          <a href="#process">How it works</a>
          <a href="#modules">Modules</a>
          <a href="#mobile">Mobile</a>
        </div>
        <button className="rd-nav-cta" onClick={() => document.querySelector(".rd-input")?.focus()}>
          Sign in
        </button>
      </nav>

      {/* ── HERO ── */}
      <section className="rd-hero">

        {/* Left — pitch */}
        <div className="rd-hero-left">
          <div className="rd-badge">
            <span className="rd-badge-dot" />
            Factory Floor to Resolution
          </div>
          <h1 className="rd-h1">
            Support operations,<br />
            <em>finally under control.</em>
          </h1>
          <p className="rd-sub">
            Rapid Desk gives your team QR-based issue reporting, smart ticket routing,
            and live resolution tracking — all in one place.
          </p>

          <div className="rd-stats-row">
            <div><div className="rd-stat-val">24/7</div><div className="rd-stat-lbl">Availability</div></div>
            <div><div className="rd-stat-val">&lt;15m</div><div className="rd-stat-lbl">Avg response</div></div>
            <div><div className="rd-stat-val">3</div><div className="rd-stat-lbl">User roles</div></div>
          </div>

          <div className="rd-features">
            {[
              "QR-based issue reporting from any machine",
              "Smart auto-routing to the right HOD",
              "Live ticket tracking with closure reports",
              "Role-based access for Admin, HOD, Staff",
            ].map(f => (
              <div key={f} className="rd-feat">
                <div className="rd-feat-icon"><FiCheckCircle size={12} /></div>
                {f}
              </div>
            ))}
          </div>
        </div>

        {/* Right — login + feed */}
        <div className="rd-hero-right">
          <div className="rd-card">
            <div className="rd-card-eyebrow">Workspace access</div>
            <div className="rd-card-title">Welcome back</div>
            <div className="rd-card-sub">Sign in to your Rapid Desk account.</div>

            <form onSubmit={handleLogin}>
              <div className="rd-field">
                <label className="rd-label">Username / Terminal ID</label>
                <div className={`rd-input-wrap${focused === "u" ? " focused" : ""}`}>
                  <FiUser className="rd-input-icon" />
                  <input
                    className="rd-input" type="text" placeholder="your.username"
                    value={username} onChange={e => setUsername(e.target.value)}
                    onFocus={() => setFocused("u")} onBlur={() => setFocused(null)} required
                  />
                </div>
              </div>

              <div className="rd-field">
                <label className="rd-label">Password</label>
                <div className={`rd-input-wrap${focused === "p" ? " focused" : ""}`}>
                  <FiLock className="rd-input-icon" />
                  <input
                    className="rd-input" type="password" placeholder="••••••••"
                    value={password} onChange={e => setPassword(e.target.value)}
                    onFocus={() => setFocused("p")} onBlur={() => setFocused(null)} required
                  />
                </div>
              </div>

              <button type="submit" className="rd-submit" disabled={loading}>
                {loading ? (
                  <span className="rd-spinner" />
                ) : (
                  <>
                    <FiLogIn size={15} />
                    Access workspace
                    <FiArrowRight size={14} />
                  </>
                )}
              </button>
            </form>

            <div className="rd-card-foot">
              <FiShield size={12} />
              Authorized access only. All sessions are logged securely.
            </div>
          </div>

          <div className="rd-feed-label">Live ticket activity</div>
          <div className="rd-feed">
            {TICKETS.map(t => (
              <div key={t.id} className="rd-ticket">
                <div className="rd-ticket-top">
                  <span className="rd-ticket-id">{t.id}</span>
                  <span className="rd-ticket-title">{t.title}</span>
                </div>
                <div className="rd-ticket-meta">{t.dept} · {t.ago}</div>
                <div className={`rd-status ${t.cls}`}>
                  <span className="rd-status-dot" /> {t.label}
                </div>
              </div>
            ))}
          </div>
        </div>

      </section>

      {/* ── HOW IT WORKS ── */}
      <section className="rd-section" id="process" style={{ background: "#fff" }}>
        <div className="rd-section-label">Process</div>
        <h2 className="rd-section-h2">Four steps from problem to fix.</h2>
        <p className="rd-section-p">
          No phone calls, no guessing who to tell. Scan, report, route, resolve —
          the whole loop in one platform.
        </p>
        <div className="rd-steps">
          {STEPS.map(({ n, Icon, title, desc }) => (
            <div key={n} className="rd-step">
              <div className="rd-step-num">{n}</div>
              <div className="rd-step-icon"><Icon size={18} /></div>
              <div className="rd-step-title">{title}</div>
              <div className="rd-step-desc">{desc}</div>
            </div>
          ))}
        </div>
      </section>

      {/* ── ROLES ── */}
      <section className="rd-section" id="modules" style={{ background: "#F8FAFF" }}>
        <div className="rd-section-label">Platform modules</div>
        <h2 className="rd-section-h2">Built for every person in the chain.</h2>
        <p className="rd-section-p">
          Each role gets exactly what they need. Nothing extra, nothing missing.
        </p>
        <div className="rd-roles">
          {ROLES.map(({ Icon, name, tag, items }) => (
            <div key={name} className="rd-role-card">
              <div className="rd-role-icon"><Icon size={20} /></div>
              <div className="rd-role-name">{name}</div>
              <div className="rd-role-tag">{tag}</div>
              <div className="rd-role-items">
                {items.map(item => (
                  <div key={item} className="rd-role-item">
                    <FiCheckCircle size={13} className="rd-role-check" />
                    {item}
                  </div>
                ))}
              </div>
            </div>
          ))}
        </div>
      </section>

      {/* ── DOWNLOAD ── */}
      <div className="rd-dl" id="mobile">
        <div>
          <h3>The app goes where your team does.</h3>
          <p>
            Scan QR codes, raise tickets, and track resolution — directly from the factory floor.
            Android app available for immediate download.
          </p>
        </div>
        <div className="rd-dl-right">
          <button className="rd-dl-btn" onClick={downloadAPK}>
            <FiDownload size={16} />
            Download Android APK
          </button>
          <div className="rd-dl-feats">
            <div className="rd-dl-feat"><FiCheckCircle size={12} /> Works offline</div>
            <div className="rd-dl-feat"><FiCheckCircle size={12} /> Push notifications</div>
            <div className="rd-dl-feat"><FiCheckCircle size={12} /> Built-in QR scanner</div>
          </div>
        </div>
      </div>

      {/* ── FOOTER ── */}
      <footer className="rd-footer">
        <span className="rd-footer-l">© 2026 Rapid Desk</span>
        <span className="rd-footer-r">
          A product of{" "}
          <a href="https://digiinksolutions.com" target="_blank" rel="noopener noreferrer">
            Digiink Solutions LLP
          </a>
        </span>
      </footer>

    </div>
  );
};

export default Login;