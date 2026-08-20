import React from "react";
import { NavLink } from "react-router-dom";
import { motion } from "framer-motion";
import {
  FiGrid,
  FiShield,
  FiUserCheck,
  FiUsers,
  FiLayers,
  FiClipboard,
  FiPieChart,
  FiSettings,
  FiLogOut,
} from "react-icons/fi";
import logo from "../assets/images/rapid_logo.png";

const SuperAdminSidebar = () => {
  const menu = [
    { name: "Executive Dashboard", icon: <FiGrid />, path: "/super-admin/dashboard" },
    { name: "Admin Management", icon: <FiShield />, path: "/super-admin/admins" },
    { name: "Concern Persons", icon: <FiUserCheck />, path: "/super-admin/hods" },
    { name: "Users", icon: <FiUsers />, path: "/super-admin/users" },
    { name: "Categories", icon: <FiLayers />, path: "/super-admin/categories" },
    { name: "Global Tickets", icon: <FiClipboard />, path: "/super-admin/tickets" },
    { name: "Analytics", icon: <FiPieChart />, path: "/super-admin/analytics" },
    { name: "Settings", icon: <FiSettings />, path: "/super-admin/settings" },
  ];

  const handleLogout = () => {
    if (window.confirm("Are you sure you want to sign out?")) {
      localStorage.clear();
      window.location.href = "/";
    }
  };

  return (
    <>
      <style>{`
        .sidebar-menu::-webkit-scrollbar {
          width: 4px;
        }
        .sidebar-menu::-webkit-scrollbar-thumb {
          background: #CBD5E1;
          border-radius: 20px;
        }
        .sidebar-menu::-webkit-scrollbar-track {
          background: transparent;
        }
      `}</style>
      <div style={styles.sidebar}>
        {/* 🏛️ BRANDING */}
        <div style={styles.logoSection}>
          <img src={logo} alt="Rapid Desk" style={styles.mainLogo} />
          <div style={styles.logoDivider}></div>
          <p style={styles.subLogo}>Executive Control Center</p>
        </div>

        {/* NAVIGATION MENU */}
        <div style={styles.menu} className="sidebar-menu">
          {menu.map((item, index) => (
            <NavLink
              key={index}
              to={item.path}
              style={({ isActive }) => ({
                ...styles.item,
                ...(isActive ? styles.active : styles.nonActive),
              })}
            >
              {({ isActive }) => (
                <motion.div
                  whileHover={{ x: isActive ? 0 : 4 }}
                  transition={{ type: "spring", stiffness: 400, damping: 25 }}
                  style={styles.itemInner}
                >
                  <span
                    style={{
                      ...styles.icon,
                      color: isActive ? "#FFFFFF" : "#2563EB",
                    }}
                  >
                    {item.icon}
                  </span>
                  <span>{item.name}</span>
                  {isActive && <span style={styles.activeDot} />}
                </motion.div>
              )}
            </NavLink>
          ))}
        </div>

        {/* LOGOUT SECTION */}
        <div style={styles.bottomSection}>
          <motion.div
            whileHover={{ scale: 1.02 }}
            whileTap={{ scale: 0.98 }}
            style={styles.logoutBtn}
            onClick={handleLogout}
          >
            <FiLogOut style={styles.logoutIcon} />
            <span>Secure Sign Out</span>
          </motion.div>
        </div>
      </div>
    </>
  );
};

const styles = {
  sidebar: {
    width: "280px",
    height: "100vh",
    background: "#FFFFFF",
    padding: "40px 20px",
    position: "fixed",
    display: "flex",
    flexDirection: "column",
    boxShadow: "10px 0 40px rgba(15,23,42,0.04)",
    borderRight: "1px solid #E2E8F0",
    zIndex: 100,
    top: 0,
    left: 0,
    boxSizing: "border-box",
    overflow: "hidden",
  },
  logoSection: {
    marginBottom: "36px",
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    flexShrink: 0,
  },
  mainLogo: {
    height: "75px",
    width: "auto",
    objectFit: "contain",
  },
  logoDivider: {
    width: "40px",
    height: "2px",
    background: "#2563EB",
    margin: "15px 0 10px 0",
    borderRadius: "2px",
    opacity: 0.7,
  },
  subLogo: {
    fontSize: "10px",
    color: "#0F172A",
    fontWeight: "800",
    textTransform: "uppercase",
    letterSpacing: "3px",
  },
  menu: {
    display: "flex",
    flexDirection: "column",
    gap: "8px",
    flex: 1,
    minHeight: "0",
    overflowY: "auto",
    overflowX: "hidden",
    paddingRight: "6px",
    paddingBottom: "12px",
  },
  item: {
    display: "block",
    borderRadius: "18px",
    cursor: "pointer",
    transition: "0.35s cubic-bezier(0.4, 0, 0.2, 1)",
    fontSize: "14px",
    fontWeight: "600",
    textDecoration: "none",
    overflow: "hidden",
    flexShrink: 0,
  },
  itemInner: {
    display: "flex",
    alignItems: "center",
    gap: "14px",
    padding: "0 20px",
    position: "relative",
    height: "54px",
    boxSizing: "border-box",
  },
  active: {
    background: "linear-gradient(135deg, #2563EB 0%, #1D4ED8 100%)",
    color: "#FFFFFF",
    boxShadow: "0 10px 24px rgba(37, 99, 235, 0.28)",
  },
  nonActive: {
    color: "#334155",
    background: "transparent",
  },
  activeDot: {
    position: "absolute",
    right: "16px",
    width: "6px",
    height: "6px",
    borderRadius: "50%",
    background: "#FFFFFF",
  },
  icon: {
    fontSize: "20px",
    flexShrink: 0,
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
  },
  bottomSection: {
    marginTop: "auto",
    paddingTop: "24px",
    borderTop: "1px solid #F1F5F9",
    flexShrink: 0,
  },
  logoutBtn: {
    display: "flex",
    alignItems: "center",
    gap: "14px",
    padding: "0 20px",
    borderRadius: "18px",
    cursor: "pointer",
    color: "#EF4444",
    background: "#FEF2F2",
    transition: "0.3s",
    fontWeight: "700",
    fontSize: "13px",
    height: "54px",
    boxSizing: "border-box",
  },
  logoutIcon: {
    fontSize: "20px",
    flexShrink: 0,
  },
};

export default SuperAdminSidebar;