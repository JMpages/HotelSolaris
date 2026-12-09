<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Dashboard.aspx.vb" Inherits="HotelSolaris.Web.Dashboard" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Dashboard</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');

        :root {
            --sidebar: #08233f;
            --sidebar-2: #061b32;
            --active: #1f74d8;
            --blue: #2563eb;
            --green: #22c55e;
            --orange: #f59e0b;
            --purple: #8b5cf6;
            --red: #ef4444;
            --text: #101828;
            --muted: #64748b;
            --line: #e4eaf2;
            --bg: #f4f7fb;
            --card: #ffffff;
        }

        * { box-sizing: border-box; }
        html, body { min-height: 100%; margin: 0; }

        body {
            font-family: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif;
            background: var(--bg);
            color: var(--text);
        }

        form { min-height: 100vh; }

        .app {
            min-height: 100vh;
            display: grid;
            grid-template-columns: 292px minmax(0, 1fr);
        }

        .sidebar {
            position: sticky;
            top: 0;
            height: 100vh;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            padding: 16px 16px;
            background: linear-gradient(180deg, var(--sidebar), var(--sidebar-2));
            color: #fff;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 6px 12px 16px;
            border-bottom: 1px solid rgba(255,255,255,.14);
        }

        .brand-logo {
            width: 76px;
            height: 68px;
            object-fit: contain;
            flex: 0 0 auto;
            filter: brightness(0) invert(1);
        }

        .brand-title {
            font-size: 19px;
            line-height: 1.05;
            font-weight: 800;
            letter-spacing: 0;
            color: #fff;
        }

        .nav-title {
            padding: 18px 12px 9px;
            color: #b7c8dc;
            font-size: 13px;
            font-weight: 800;
            text-transform: uppercase;
        }

        .nav-list {
            display: flex;
            flex-direction: column;
            gap: 5px;
        }

        .nav-link,
        .logout-button {
            width: 100%;
            min-height: 39px;
            display: flex;
            align-items: center;
            gap: 12px;
            border: 0;
            border-radius: 8px;
            padding: 0 14px;
            background: transparent;
            color: #e1ecf8;
            font-family: inherit;
            font-size: 14px;
            font-weight: 800;
            text-align: left;
            text-decoration: none;
            cursor: pointer;
        }

        .nav-link svg,
        .logout-button svg {
            width: 23px;
            height: 23px;
            flex: 0 0 auto;
            display: block;
            overflow: visible;
            stroke-width: 2.2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .nav-link.active,
        .nav-link:hover {
            background: var(--active);
            color: #fff;
        }

        .logout-button {
            color: #fca5a5;
        }

        .logout-button:hover {
            background: rgba(239, 68, 68, .15);
            color: #fecaca;
        }

        .sidebar-footer {
            margin-top: auto;
            padding-top: 12px;
        }

        .user-mini {
            display: grid;
            grid-template-columns: 46px 1fr;
            align-items: center;
            gap: 12px;
            padding: 10px 12px;
            border-top: 1px solid rgba(255,255,255,.14);
        }

        .avatar {
            width: 46px;
            height: 46px;
            border-radius: 50%;
            display: grid;
            place-items: center;
            background: linear-gradient(135deg, #2563eb, #0f766e);
            color: #fff;
        }

        .avatar svg {
            width: 26px;
            height: 26px;
            display: block;
            overflow: visible;
            stroke-width: 2.2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .user-name {
            display: block;
            color: #fff;
            font-size: 14px;
            font-weight: 800;
            line-height: 1.2;
        }

        .user-role {
            display: block;
            margin-top: 2px;
            color: #bfd0e2;
            font-size: 12px;
            font-weight: 700;
        }

        /* ===== MAIN CONTENT (new design) ===== */
        .main {
            min-width: 0;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        .error {
            display: block;
            margin: 16px 32px 0;
            color: #b42318;
            font-size: 14px;
            font-weight: 800;
        }

        .dashboard-container {
            flex: 1;
            padding: 24px 32px 32px;
        }

        /* Card that wraps everything */
        .dashboard-card {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 16px;
            box-shadow: 0 1px 3px rgba(15, 32, 54, .04), 0 1px 2px rgba(15, 32, 54, .02);
            display: flex;
            flex-direction: column;
            min-height: calc(100vh - 64px);
            padding: 28px 32px;
        }

        /* Integrated Header */
        .dashboard-header {
            display: flex;
            flex-direction: column;
            gap: 16px;
            padding-bottom: 24px;
            border-bottom: 1px solid #f1f5f9;
        }

        .header-top {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
        }

        .header-left h1 {
            font-size: 24px;
            font-weight: 700;
            color: #0f172a;
            letter-spacing: -0.5px;
            margin: 0;
        }

        .header-badges {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 8px;
        }

        .badge-blue {
            display: inline-flex;
            align-items: center;
            padding: 4px 12px;
            border-radius: 9999px;
            font-size: 12px;
            font-weight: 600;
            background: #eff6ff;
            color: #1d4ed8;
            border: 1px solid #dbeafe;
        }

        .badge-date {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 10px;
            font-size: 12px;
            font-weight: 500;
            color: #475569;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 9999px;
        }

        .badge-date svg {
            width: 14px;
            height: 14px;
            color: #2563eb;
        }

        .badge-date .separator {
            color: #cbd5e1;
        }

        .badge-active {
            color: #059669;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }

        .badge-active .dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: #10b981;
            display: inline-block;
        }

        .header-description {
            font-size: 14px;
            color: #64748b;
            line-height: 1.5;
            margin: 0;
        }

        .btn-nueva-reserva {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            background: #2563eb;
            color: #fff;
            font-size: 14px;
            font-weight: 600;
            border: 0;
            border-radius: 10px;
            cursor: pointer;
            text-decoration: none;
            box-shadow: 0 2px 4px rgba(37, 99, 235, .15);
            transition: background 0.15s;
        }

        .btn-nueva-reserva:hover {
            background: #1d4ed8;
        }

        .btn-nueva-reserva svg {
            width: 16px;
            height: 16px;
            stroke-width: 2.5;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* KPI Metrics Row */
        .metrics-row {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
            padding: 24px 0;
        }

        .metric-card {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 12px;
            padding: 20px;
            display: flex;
            flex-direction: column;
            gap: 12px;
            transition: box-shadow 0.2s, border-color 0.2s;
        }

        .metric-card:hover {
            box-shadow: 0 4px 12px rgba(15, 32, 54, .06);
        }

        .metric-card:nth-child(1):hover { border-color: #bfdbfe; }
        .metric-card:nth-child(2):hover { border-color: #c7d2fe; }
        .metric-card:nth-child(3):hover { border-color: #ddd6fe; }
        .metric-card:nth-child(4):hover { border-color: #fde68a; }

        .metric-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .metric-label {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #64748b;
        }

        .metric-icon {
            width: 36px;
            height: 36px;
            border-radius: 8px;
            display: grid;
            place-items: center;
            flex-shrink: 0;
        }

        .metric-icon svg {
            width: 18px;
            height: 18px;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .metric-icon.blue { background: #eff6ff; color: #2563eb; border: 1px solid #dbeafe; }
        .metric-icon.indigo { background: #eef2ff; color: #4f46e5; border: 1px solid #e0e7ff; }
        .metric-icon.purple { background: #f5f3ff; color: #7c3aed; border: 1px solid #ede9fe; }
        .metric-icon.amber { background: #fffbeb; color: #d97706; border: 1px solid #fef3c7; }

        .metric-value-row {
            display: flex;
            align-items: baseline;
            justify-content: space-between;
            gap: 8px;
        }

        .metric-value {
            font-size: 28px;
            font-weight: 800;
            color: #0f172a;
            letter-spacing: -0.5px;
            font-variant-numeric: tabular-nums;
        }

        .metric-total {
            font-size: 12px;
            color: #64748b;
            font-weight: 500;
        }

        .metric-badge {
            font-size: 11px;
            font-weight: 600;
            padding: 3px 8px;
            border-radius: 9999px;
            white-space: nowrap;
        }

        .metric-badge.green { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .metric-badge.neutral { background: #f1f5f9; color: #475569; border: 1px solid #e2e8f0; }
        .metric-badge.purple { background: #f5f3ff; color: #6d28d9; border: 1px solid #ddd6fe; }

        /* Progress Bar */
        .progress-bar {
            width: 100%;
            height: 6px;
            background: #f1f5f9;
            border-radius: 9999px;
            overflow: hidden;
        }

        .progress-bar-fill {
            height: 100%;
            border-radius: 9999px;
            transition: width 0.5s ease;
        }

        .progress-bar-fill.green { background: #10b981; }
        .progress-bar-fill.red { background: #ef4444; }

        /* Metric Card Footer */
        .metric-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-top: 12px;
            margin-top: 4px;
            border-top: 1px solid #f1f5f9;
            font-size: 12px;
        }

        .metric-link {
            color: #2563eb;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .metric-link:hover {
            color: #1d4ed8;
        }

        .metric-link svg {
            width: 14px;
            height: 14px;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .metric-note {
            color: #94a3b8;
            font-size: 11px;
        }

        .metric-subtext {
            font-size: 13px;
            color: #64748b;
            margin-top: 4px;
        }

        /* Two-column grid below KPIs */
        .dashboard-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            padding-top: 8px;
        }

        .grid-panel {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 12px;
            box-shadow: 0 1px 3px rgba(15, 32, 54, .04);
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }

        .panel-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 16px 20px;
            border-bottom: 1px solid #f1f5f9;
            background: #f8fafc80;
        }

        .panel-header-left {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .panel-icon {
            width: 30px;
            height: 30px;
            border-radius: 6px;
            display: grid;
            place-items: center;
            flex-shrink: 0;
        }

        .panel-icon svg {
            width: 16px;
            height: 16px;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .panel-icon.blue { background: #eff6ff; color: #2563eb; }
        .panel-icon.gray { background: #f1f5f9; color: #64748b; }

        .panel-header h2 {
            margin: 0;
            font-size: 14px;
            font-weight: 700;
            color: #0f172a;
        }

        .panel-action {
            font-size: 12px;
            font-weight: 600;
            color: #2563eb;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .panel-action:hover {
            color: #1d4ed8;
        }

        .panel-action svg {
            width: 14px;
            height: 14px;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* Reservations Table */
        .table-wrap {
            overflow-x: auto;
        }

        .grid-panel table {
            width: 100%;
            border-collapse: collapse;
        }

        .grid-panel thead tr {
            background: #f8fafc;
            border-bottom: 1px solid #f1f5f9;
        }

        .grid-panel th {
            padding: 10px 16px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #64748b;
            text-align: left;
        }

        .grid-panel td {
            padding: 12px 16px;
            font-size: 13px;
            font-weight: 500;
            color: #1e293b;
            border-bottom: 1px solid #f8fafc;
        }

        .grid-panel tbody tr:hover {
            background: #f8fafc80;
        }

        .grid-panel tbody tr:last-child td {
            border-bottom: 0;
        }

        .badge {
            min-width: 92px;
            display: inline-flex;
            justify-content: center;
            padding: 5px 10px;
            border-radius: 9999px;
            font-size: 11px;
            font-weight: 600;
        }

        .badge.confirmada { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .badge.pendiente { background: #fffbeb; color: #92400e; border: 1px solid #fde68a; }
        .badge.curso { background: #eff6ff; color: #1e40af; border: 1px solid #bfdbfe; }
        .badge.cancelada { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }
        .badge.finalizada { background: #f1f5f9; color: #475569; border: 1px solid #e2e8f0; }

        /* Empty State */
        .empty-state {
            padding: 48px 20px;
            text-align: center;
        }

        .empty-state .empty-icon {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: #f1f5f9;
            display: grid;
            place-items: center;
            margin: 0 auto 12px;
            color: #94a3b8;
        }

        .empty-state .empty-icon svg {
            width: 24px;
            height: 24px;
            stroke-width: 1.8;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .empty-state .empty-title {
            font-size: 14px;
            font-weight: 600;
            color: #334155;
            margin: 0;
        }

        .empty-state .empty-desc {
            font-size: 12px;
            color: #94a3b8;
            margin: 6px 0 16px;
        }

        .btn-empty-action {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 8px 14px;
            background: #2563eb;
            color: #fff;
            font-size: 12px;
            font-weight: 600;
            border: 0;
            border-radius: 6px;
            cursor: pointer;
            text-decoration: none;
        }

        .btn-empty-action:hover {
            background: #1d4ed8;
        }

        .btn-empty-action svg {
            width: 14px;
            height: 14px;
            stroke-width: 2.5;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* Donut + Legend Panel */
        .donut-legend-layout {
            display: flex;
            align-items: center;
            gap: 24px;
            padding: 20px;
        }

        .donut-container {
            position: relative;
            width: 128px;
            height: 128px;
            flex-shrink: 0;
        }

        .donut-container svg {
            width: 100%;
            height: 100%;
            transform: rotate(-90deg);
        }

        .donut-center {
            position: absolute;
            inset: 0;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            pointer-events: none;
        }

        .donut-center .donut-label {
            font-size: 10px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: #94a3b8;
        }

        .donut-center .donut-value {
            font-size: 22px;
            font-weight: 700;
            color: #0f172a;
            line-height: 1;
            margin-top: 2px;
        }

        .legend-list {
            flex: 1;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .legend-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 6px 0;
            border-bottom: 1px solid #f8fafc;
            font-size: 12px;
        }

        .legend-item:last-child {
            border-bottom: 0;
        }

        .legend-left {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .legend-dot {
            width: 10px;
            height: 10px;
            border-radius: 50%;
            flex-shrink: 0;
        }

        .legend-label {
            color: #334155;
            font-weight: 500;
        }

        .legend-right {
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .legend-value {
            font-weight: 700;
            color: #0f172a;
        }

        .legend-percent {
            color: #94a3b8;
            font-size: 11px;
        }

        .legend-total {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            font-size: 11px;
            font-weight: 600;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-top: 4px;
        }

        /* Activity Feed */
        .activity-list {
            padding: 12px 20px;
        }

        .activity-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 10px 0;
            border-bottom: 1px solid #f8fafc;
            font-size: 12px;
        }

        .activity-item:last-child {
            border-bottom: 0;
        }

        .activity-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: #2563eb;
            flex-shrink: 0;
        }

        .activity-text {
            flex: 1;
            color: #334155;
            font-weight: 500;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .activity-time {
            color: #94a3b8;
            font-size: 11px;
            font-weight: 500;
            flex-shrink: 0;
        }

        /* Responsive */
        @media (max-width: 1180px) {
            .app { grid-template-columns: 1fr; }
            .sidebar { min-height: auto; }
            .metrics-row { grid-template-columns: repeat(2, 1fr); }
            .dashboard-grid { grid-template-columns: 1fr; }
        }

        @media (max-width: 720px) {
            .dashboard-container { padding: 16px; }
            .dashboard-card { padding: 20px 16px; }
            .metrics-row { grid-template-columns: 1fr; }
            .dashboard-grid { grid-template-columns: 1fr; }
            .donut-legend-layout { flex-direction: column; gap: 16px; }
            .grid-panel table { min-width: 600px; }
        }
    </style>
    <link href="../../Content/hotel-design.css?v=20260923-2" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="app">
            <aside class="sidebar">
                <div class="brand">
                    <img class="brand-logo" src="../../Content/img/hotel-solaris-logo-login.png" alt="Hotel Solaris" />
                    <div class="brand-title">HOTEL SOLARIS</div>
                </div>

                <div class="nav-title">Menú principal</div>
                <nav class="nav-list" aria-label="Navegación principal"><a aria-current="page" class="nav-link active" href="Dashboard.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="6" height="6" rx="1.5" /><rect x="14" y="4" width="6" height="6" rx="1.5" /><rect x="4" y="14" width="6" height="6" rx="1.5" /><rect x="14" y="14" width="6" height="6" rx="1.5" /></svg>Dashboard</a>
<div class="nav-group-title">Operaciones</div>
<a class="nav-link" href="../Operaciones/CheckIn.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="16" height="16" rx="2.5" /><path d="m8 12 3 3 5-6" /></svg>Check-In / Check-Out</a>
<a class="nav-link" href="../Reservas/ConsultarReservas.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="5" width="16" height="16" rx="2" /><path d="M8 3v4" /><path d="M16 3v4" /><path d="M4 10h16" /></svg>Reservas</a>
<a class="nav-link" href="../Habitaciones/GestionHabitaciones.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 19V9" /><path d="M21 19v-6a3 3 0 0 0-3-3H9" /><path d="M3 13h18" /><path d="M7 13V9h2" /><path d="M3 19h18" /></svg>Habitaciones</a>
<div class="nav-group-title">Gestión y servicios</div>
<a class="nav-link" href="../Clientes/GestionClientes.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg>Clientes</a>
<a class="nav-link" href="../Servicios/GestionServicios.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M5 19V8l7-4 7 4v11" /><path d="M9 19v-6h6v6" /></svg>Servicios</a>
<a class="nav-link" href="../Pagos/RegistrarPago.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="6" width="18" height="12" rx="2" /><path d="M3 11h18" /><path d="M7 15h4" /></svg>Pagos</a>
<div class="nav-group-title">Administración y reportes</div>
<a class="nav-link" href="../Consultas/ConsultaDisponibilidad.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>Consultas</a>
<a class="nav-link" href="../Reportes/ReporteOcupacion.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M7 16v-5" /><path d="M12 16V7" /><path d="M17 16v-3" /></svg>Reportes</a>
<a class="nav-link" href="../Seguridad/RegistroUsuario.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="10" cy="8" r="4" /><path d="M4 21a6 6 0 0 1 12 0" /><path d="M19 8v6" /><path d="M22 11h-6" /></svg>Usuarios</a></nav>

                <div class="sidebar-footer">
                    <div class="user-mini">
                        <div class="avatar"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg></div>
                        <div>
                            <span class="user-name"><asp:Literal ID="ltlNombreUsuario" runat="server" /></span>
                            <span class="user-role"><asp:Literal ID="ltlRol" runat="server" /></span>
                        </div>
                    </div>
                    <asp:LinkButton ID="btnCerrarSesion" runat="server" CssClass="logout-button" OnClick="BtnCerrarSesion_Click"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9.5 19.5H6a2 2 0 0 1-2-2v-11a2 2 0 0 1 2-2h3.5" /><path d="M15.5 16.5 20 12l-4.5-4.5" /><path d="M20 12H9.5" /></svg>Cerrar sesión</asp:LinkButton>
                </div>
            </aside>

            <main class="main">
                <asp:Label ID="lblError" runat="server" CssClass="error" />

                <div class="dashboard-container">
                    <div class="dashboard-card">
                        <!-- Integrated Header -->
                        <div class="dashboard-header">
                            <div class="header-top">
                                <div class="header-left">
                                    <h1>Dashboard</h1>
                                    <div class="header-badges">
                                        <span class="badge-blue">Resumen Operativo</span>
                                        <span class="badge-date">
                                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="4" width="18" height="18" rx="2" /><path d="M16 2v4" /><path d="M8 2v4" /><path d="M3 10h18" /></svg>
                                            <asp:Literal ID="ltlFechaActual" runat="server" />
                                            <span class="separator">•</span>
                                            <span class="badge-active"><span class="dot"></span>Turno Activo</span>
                                        </span>
                                    </div>
                                    <p class="header-description">Gestione el estado operativo en tiempo real, reservas, disponibilidad e ingresos.</p>
                                </div>
                                <a class="btn-nueva-reserva" href="../Reservas/CrearReserva.aspx">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M12 4v16" /><path d="M4 12h16" /></svg>
                                    Nueva reserva
                                </a>
                            </div>
                        </div>

                        <!-- 4 KPI Metric Cards -->
                        <div class="metrics-row">
                            <!-- KPI 1: Habitaciones disponibles -->
                            <div class="metric-card">
                                <div class="metric-top">
                                    <span class="metric-label">Habitaciones disponibles</span>
                                    <div class="metric-icon blue">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" /></svg>
                                    </div>
                                </div>
                                <div class="metric-value-row">
                                    <div style="display:flex;align-items:baseline;gap:8px;">
                                        <span class="metric-value"><asp:Literal ID="ltlDisponibles" runat="server" /></span>
                                        <span class="metric-total">/ <asp:Literal ID="ltlTotalHabitaciones" runat="server" /> totales</span>
                                    </div>
                                    <span id="badgeDisponibles" runat="server" class="metric-badge green">80% libre</span>
                                </div>
                                <div class="progress-bar">
                                    <div id="progressDisponibles" runat="server" class="progress-bar-fill green" style="width: 80%"></div>
                                </div>
                                <div class="metric-footer">
                                    <a class="metric-link" href="../Habitaciones/GestionHabitaciones.aspx">
                                        Ver habitaciones
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 5l7 7-7 7" /></svg>
                                    </a>
                                    <span id="noteDisponibles" runat="server" class="metric-note">1 en mantenimiento</span>
                                </div>
                            </div>

                            <!-- KPI 2: Reservas hoy -->
                            <div class="metric-card">
                                <div class="metric-top">
                                    <span class="metric-label">Reservas hoy</span>
                                    <div class="metric-icon indigo">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="4" width="18" height="18" rx="2" /><path d="M16 2v4" /><path d="M8 2v4" /><path d="M3 10h18" /></svg>
                                    </div>
                                </div>
                                <div class="metric-value-row">
                                    <span class="metric-value"><asp:Literal ID="ltlReservasHoy" runat="server" /></span>
                                    <span class="metric-badge neutral">Al día</span>
                                </div>
                                <p class="metric-subtext">Sin reservas pendientes de confirmación</p>
                                <div class="metric-footer">
                                    <a class="metric-link" href="../Reservas/ConsultarReservas.aspx">
                                        Ver reservas
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 5l7 7-7 7" /></svg>
                                    </a>
                                    <span class="metric-note">Historial completo</span>
                                </div>
                            </div>

                            <!-- KPI 3: Check-In hoy -->
                            <div class="metric-card">
                                <div class="metric-top">
                                    <span class="metric-label">Check-In hoy</span>
                                    <div class="metric-icon purple">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" /></svg>
                                    </div>
                                </div>
                                <div class="metric-value-row">
                                    <span class="metric-value"><asp:Literal ID="ltlCheckInsHoy" runat="server" /></span>
                                    <span class="metric-badge purple">Sin esperas</span>
                                </div>
                                <p class="metric-subtext">No hay entradas agendadas en este turno</p>
                                <div class="metric-footer">
                                    <a class="metric-link" href="../Operaciones/CheckIn.aspx">
                                        Ver Check-In
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 5l7 7-7 7" /></svg>
                                    </a>
                                    <span class="metric-note">Recepción lista</span>
                                </div>
                            </div>

                            <!-- KPI 4: Ingresos semanales -->
                            <div class="metric-card">
                                <div class="metric-top">
                                    <span class="metric-label">Ingresos semanales</span>
                                    <div class="metric-icon amber">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z" /></svg>
                                    </div>
                                </div>
                                <div class="metric-value-row">
                                    <span class="metric-value"><asp:Literal ID="ltlIngresosHoy" runat="server" /></span>
                                </div>
                                <p id="periodoIngresos" runat="server" class="metric-subtext">Período: esta semana</p>
                                <div class="metric-footer">
                                    <a class="metric-link" href="../Pagos/RegistrarPago.aspx">
                                        Ver pagos
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 5l7 7-7 7" /></svg>
                                    </a>
                                    <span class="metric-note">Caja general</span>
                                </div>
                            </div>
                        </div>

                        <!-- Two-column grid: Reservas + Habitaciones/Actividad -->
                        <div class="dashboard-grid">
                            <!-- Left: Reservas próximas -->
                            <div class="grid-panel">
                                <div class="panel-header">
                                    <div class="panel-header-left">
                                        <div class="panel-icon blue">
                                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="4" width="18" height="18" rx="2" /><path d="M16 2v4" /><path d="M8 2v4" /><path d="M3 10h18" /></svg>
                                        </div>
                                        <h2>Reservas próximas</h2>
                                    </div>
                                    <a class="panel-action" href="../Reservas/ConsultarReservas.aspx">
                                        Ver todas
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 5l7 7-7 7" /></svg>
                                    </a>
                                </div>
                                <div class="table-wrap">
                                    <table class="upcoming-reservations">
                                        <thead>
                                            <tr>
                                                
                                                <th>Cliente</th>
                                                <th>Habitación</th>
                                                <th>Entrada</th>
                                                <th>Salida</th>
                                                <th>Estado</th>
                                            </tr>
                                        </thead>
                                        <tbody><asp:Literal ID="ltlReservas" runat="server" /></tbody>
                                    </table>
                                </div>
                            </div>

                            <!-- Right: Donut + Activity stacked -->
                            <div style="display: flex; flex-direction: column; gap: 24px;">
                                <!-- Donut Chart -->
                                <div class="grid-panel">
                                    <div class="panel-header">
                                        <div class="panel-header-left">
                                            <div class="panel-icon blue">
                                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M11 3.055A9.001 9.001 0 1020.945 13H11V3.055z" /><path d="M20.488 9H15V3.512A9.025 9.025 0 0120.488 9z" /></svg>
                                            </div>
                                            <h2>Habitaciones por estado</h2>
                                        </div>
                                        <span class="legend-total">Total: <asp:Literal ID="ltlTotalDonut" runat="server" /></span>
                                    </div>
                                    <div class="donut-legend-layout">
                                        <div class="donut-container">
                                            <svg viewBox="0 0 100 100">
                                                <circle cx="50" cy="50" r="38" fill="transparent" stroke="#f1f5f9" stroke-width="12" />
                                                <asp:Literal ID="litDonutSegments" runat="server" />
                                            </svg>
                                            <div class="donut-center">
                                                <span class="donut-label">Total</span>
                                                <span class="donut-value"><asp:Literal ID="ltlTotalDonut2" runat="server" /></span>
                                            </div>
                                        </div>
                                        <div class="legend-list">
                                            <asp:Literal ID="ltlEstadosHabitacion" runat="server" />
                                        </div>
                                    </div>
                                </div>

                                <!-- Activity Feed -->
                                <div class="grid-panel">
                                    <div class="panel-header">
                                        <div class="panel-header-left">
                                            <div class="panel-icon gray">
                                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="12" r="10" /><path d="M12 6v6l4 2" /></svg>
                                            </div>
                                            <h2>Actividad reciente</h2>
                                        </div>
                                        <a class="panel-action" href="#">
                                            Ver todo
                                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 5l7 7-7 7" /></svg>
                                        </a>
                                    </div>
                                    <div class="activity-list">
                                        <asp:Literal ID="ltlActividad" runat="server" />
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </form>
    <script src="../../Scripts/hotel-design.js"></script>
</body>
</html>
