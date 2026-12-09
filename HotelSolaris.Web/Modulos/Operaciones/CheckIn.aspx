<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="CheckIn.aspx.vb" Inherits="HotelSolaris.Web.CheckIn" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Check-In y Check-Out</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');

        :root {
            --sidebar: #08233f;
            --sidebar-2: #061b32;
            --active: #1f74d8;
            --blue: #2563eb;
            --green: #22c55e;
            --orange: #f59e0b;
            --red: #ef4444;
            --text: #101828;
            --muted: #64748b;
            --line: #e4eaf2;
            --bg: #f4f7fb;
            --card: #fff;
        }

        * { box-sizing: border-box; }
        html, body { min-height: 100%; margin: 0; }
        body { font-family: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif; background: var(--bg); color: var(--text); }
        form { min-height: 100vh; }

        .app { min-height: 100vh; display: grid; grid-template-columns: 292px minmax(0, 1fr); }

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
        .brand { display: flex; align-items: center; gap: 15px; padding: 6px 12px 16px; border-bottom: 1px solid rgba(255,255,255,.14); }
        .brand-logo { width: 76px; height: 68px; object-fit: contain; filter: brightness(0) invert(1); }
        .brand-title { font-size: 19px; font-weight: 800; color: #fff; }
        .nav-title { padding: 18px 12px 9px; color: #b7c8dc; font-size: 13px; font-weight: 800; text-transform: uppercase; }
        .nav-list { display: flex; flex-direction: column; gap: 5px; }
        .nav-link, .logout-button { width: 100%; min-height: 39px; display: flex; align-items: center; gap: 12px; border: 0; border-radius: 8px; padding: 0 14px; background: transparent; color: #e1ecf8; font-family: inherit; font-size: 14px; font-weight: 800; text-align: left; text-decoration: none; cursor: pointer; }
        .nav-link svg, .logout-button svg { width: 23px; height: 23px; stroke-width: 2.2; stroke-linecap: round; stroke-linejoin: round; }
        .nav-link.active, .nav-link:hover { background: var(--active); color: #fff; }
        .logout-button { color: #fca5a5; }
        .logout-button:hover { background: rgba(239,68,68,.15); color: #fecaca; }
        .sidebar-footer { margin-top: auto; padding-top: 12px; }
        .user-mini { display: grid; grid-template-columns: 46px 1fr; align-items: center; gap: 12px; padding: 10px 12px; border-top: 1px solid rgba(255,255,255,.14); }
        .avatar { width: 46px; height: 46px; border-radius: 50%; display: grid; place-items: center; background: linear-gradient(135deg, #2563eb, #0f766e); color: #fff; }
        .avatar svg { width: 26px; height: 26px; stroke-width: 2.2; stroke-linecap: round; stroke-linejoin: round; }
        .user-name { display: block; color: #fff; font-size: 14px; font-weight: 800; }
        .user-role { display: block; margin-top: 2px; color: #bfd0e2; font-size: 12px; font-weight: 700; }

        /* ===== MAIN CONTENT ===== */
        .main { min-width: 0; min-height: 100vh; display: flex; flex-direction: column; }

        .error { display: block; margin: 16px 32px 0; color: #b42318; font-size: 14px; font-weight: 800; }

        .checkin-container { flex: 1; padding: 24px 32px 32px; }

        .checkin-card {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 16px;
            box-shadow: 0 1px 3px rgba(15, 32, 54, .04), 0 1px 2px rgba(15, 32, 54, .02);
            display: flex; flex-direction: column;
            min-height: calc(100vh - 64px);
            padding: 28px 32px;
        }

        /* Header with Tabs */
        .card-header {
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 16px;
            padding-bottom: 24px; border-bottom: 1px solid #f1f5f9;
        }
        .header-left h1 { font-size: 24px; font-weight: 700; color: #0f172a; letter-spacing: -0.5px; margin: 0; }
        .tabs { display: inline-flex; padding: 4px; background: #f1f5f9; border-radius: 10px; }
        .tab {
            display: inline-flex; align-items: center; gap: 8px;
            padding: 8px 16px; border-radius: 8px;
            font-size: 13px; font-weight: 600; cursor: pointer;
            transition: all 0.15s; border: 0; background: transparent;
        }
        .tab.active { background: #2563eb; color: #fff; box-shadow: 0 2px 4px rgba(37, 99, 235, .2); }
        .tab:not(.active) { color: #64748b; }
        .tab:not(.active):hover { color: #1e293b; }
        .tab .count {
            padding: 2px 8px; border-radius: 9999px;
            font-size: 11px; font-weight: 700;
        }
        .tab.active .count { background: rgba(255,255,255,0.2); }
        .tab:not(.active) .count { background: #e2e8f0; color: #64748b; }
        .header-desc { font-size: 14px; color: #64748b; margin: 8px 0 0; }
        .header-actions { display: flex; align-items: center; gap: 12px; }
        .btn-header {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 14px; font-size: 13px; font-weight: 600;
            border: 0; border-radius: 8px; cursor: pointer;
            transition: all 0.15s;
        }
        .btn-header.secondary { background: #f1f5f9; color: #475569; }
        .btn-header.secondary:hover { background: #e2e8f0; }
        .btn-header.primary { background: #2563eb; color: #fff; }
        .btn-header.primary:hover { background: #1d4ed8; }
        .btn-header svg { width: 16px; height: 16px; }

        /* Metrics Row */
        .metrics-row {
            display: grid; grid-template-columns: repeat(3, 1fr);
            gap: 16px; padding: 24px 0;
        }
        .metric-card {
            padding: 16px; border-radius: 12px;
            display: flex; align-items: center; justify-content: space-between;
            background: #f8fafc;
        }
        .metric-info { display: flex; align-items: center; gap: 12px; }
        .metric-icon {
            width: 44px; height: 44px; border-radius: 10px;
            display: grid; place-items: center;
        }
        .metric-icon svg { width: 22px; height: 22px; }
        .metric-icon.blue { background: #dbeafe; color: #1e40af; }
        .metric-icon.amber { background: #fef3c7; color: #92400e; }
        .metric-icon.slate { background: #f1f5f9; color: #475569; }
        .metric-value { font-size: 28px; font-weight: 800; color: #0f172a; }
        .metric-label { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: #64748b; }
        .metric-sub { font-size: 12px; color: #64748b; }
        .metric-badge {
            padding: 4px 10px; border-radius: 9999px;
            font-size: 11px; font-weight: 600;
        }
        .metric-badge.blue { background: #dbeafe; color: #1e40af; }
        .metric-badge.amber { background: #fef3c7; color: #92400e; }
        .metric-badge.slate { background: #e2e8f0; color: #475569; }

        /* Search & Filters */
        .search-row {
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
            padding: 12px; background: #f8fafc; border-radius: 12px;
            margin-bottom: 20px;
        }
        .search-wrap { position: relative; flex: 1; min-width: 240px; }
        .search-wrap svg.icon {
            position: absolute; left: 14px; top: 50%; transform: translateY(-50%);
            width: 16px; height: 16px; color: #94a3b8;
        }
        .search-wrap input {
            width: 100%; padding: 10px 40px 10px 40px;
            font-size: 14px; border: 1px solid #e2e8f0;
            border-radius: 10px; background: #fff;
            transition: all 0.15s; outline: none;
        }
        .search-wrap input:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, .1);
        }
        .search-wrap .kbd {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            padding: 2px 6px; font-size: 10px; font-weight: 600;
            color: #94a3b8; background: #f1f5f9;
            border: 1px solid #e2e8f0; border-radius: 4px;
        }
        .search-actions { display: flex; align-items: center; gap: 8px; }
        .date-badge {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 12px; background: #fff;
            border: 1px solid #e2e8f0; border-radius: 8px;
            font-size: 13px; font-weight: 600; color: #1e293b;
        }
        .date-badge svg { width: 16px; height: 16px; color: #64748b; }
        .btn-filter {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 12px; background: #fff; color: #475569;
            border: 1px solid #e2e8f0; border-radius: 8px;
            font-size: 13px; font-weight: 600; cursor: pointer;
        }

        /* Table */
        .table-area { flex: 1; overflow-x: auto; }
        .table-area table { width: 100%; border-collapse: collapse; min-width: 900px; }
        .table-area thead tr { background: #f8fafc; border-bottom: 1px solid #f1f5f9; }
        .table-area th {
            padding: 12px 16px; font-size: 11px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 0.05em;
            color: #64748b; text-align: left;
        }
        .table-area td {
            padding: 14px 16px; font-size: 13px; font-weight: 500;
            color: #1e293b; border-bottom: 1px solid #f8fafc;
        }
        .table-area tbody tr:hover { background: #f8fafc80; }

        .customer-cell { display: flex; align-items: center; gap: 10px; }
        .customer-avatar {
            width: 32px; height: 32px; border-radius: 50%;
            display: grid; place-items: center;
            font-size: 11px; font-weight: 700; flex-shrink: 0;
        }
        .customer-info { display: flex; flex-direction: column; }
        .customer-name { font-weight: 600; color: #0f172a; }
        .customer-type { font-size: 11px; color: #64748b; }

        .room-info { display: flex; flex-direction: column; }
        .room-number { font-weight: 700; color: #0f172a; }
        .room-details { font-size: 11px; color: #64748b; }

        .date-info { display: flex; flex-direction: column; }
        .date-main { font-weight: 600; color: #1e293b; }
        .date-sub { font-size: 11px; color: #64748b; }
        .date-main.urgent { color: #dc2626; }

        .payment-badge {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 10px; border-radius: 9999px;
            font-size: 11px; font-weight: 600;
        }
        .payment-badge.paid { background: #dbeafe; color: #1e40af; }
        .payment-badge.paid .dot { background: #2563eb; }
        .payment-badge.pending { background: #fef3c7; color: #92400e; }
        .payment-badge.pending .dot { background: #f59e0b; }
        .payment-badge.no-payment { background: #f1f5f9; color: #475569; }
        .payment-badge.no-payment .dot { background: #94a3b8; }
        .payment-badge .dot { width: 6px; height: 6px; border-radius: 50%; }

        .action-cell { text-align: right; }
        .btn-action {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 14px; font-size: 12px; font-weight: 600;
            border: 0; border-radius: 8px; cursor: pointer;
            transition: all 0.15s;
        }
        .btn-action.primary { background: #2563eb; color: #fff; }
        .btn-action.primary:hover { background: #1d4ed8; }
        .btn-action.secondary { background: #f1f5f9; color: #475569; }
        .btn-action.secondary:hover { background: #e2e8f0; }
        .btn-action.danger { background: #ef4444; color: #fff; }
        .btn-action.danger:hover { background: #dc2626; color: #fff; }
        .btn-action svg { width: 16px; height: 16px; }
        .action-group { display: inline-flex; align-items: center; gap: 8px; }

        /* Empty State */
        .empty-state { padding: 64px 20px; text-align: center; }
        .empty-state .empty-icon {
            width: 48px; height: 48px; border-radius: 50%;
            background: #f1f5f9; display: grid; place-items: center;
            margin: 0 auto 12px; color: #94a3b8;
        }
        .empty-state .empty-title { font-size: 14px; font-weight: 600; color: #334155; margin: 0; }
        .empty-state .empty-desc { font-size: 12px; color: #94a3b8; margin: 6px 0 16px; }

        /* Footer */
        .card-footer {
            margin-top: auto; padding: 16px 0 0;
            border-top: 1px solid #f1f5f9;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
            font-size: 12px; color: #64748b;
        }
        .pagination { display: flex; align-items: center; gap: 4px; }
        .page-btn {
            width: 32px; height: 32px;
            display: grid; place-items: center;
            border: 1px solid #e2e8f0; border-radius: 8px;
            background: #fff; color: #475569; cursor: pointer;
        }
        .page-btn:disabled { color: #cbd5e1; cursor: default; }
        .page-current {
            min-width: 32px; height: 32px;
            display: grid; place-items: center;
            background: #2563eb; color: #fff;
            border-radius: 8px; font-weight: 600; font-size: 12px;
            padding: 0 8px;
        }

        .modal-choice-grid .modal-choice:disabled { opacity: 0.5; cursor: not-allowed; border-color: #e2e8f0; background: #f8fafc; color: #94a3b8; }
        .modal-choice-grid .modal-choice:disabled strong { color: #94a3b8; }
        .modal-choice-grid .modal-choice:disabled span { color: #cbd5e1; }

        /* Responsive */
        @media (max-width: 1180px) {
            .app { grid-template-columns: 1fr; }
            .sidebar { min-height: auto; }
            .metrics-row { grid-template-columns: 1fr; }
        }
        @media (max-width: 720px) {
            .checkin-container { padding: 16px; }
            .checkin-card { padding: 20px 16px; }
            .search-row { flex-direction: column; align-items: stretch; }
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
                <nav class="nav-list" aria-label="Navegación principal">
                    <a class="nav-link" href="../Dashboard/Dashboard.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="6" height="6" rx="1.5" /><rect x="14" y="4" width="6" height="6" rx="1.5" /><rect x="4" y="14" width="6" height="6" rx="1.5" /><rect x="14" y="14" width="6" height="6" rx="1.5" /></svg>Dashboard</a>
                    <div class="nav-group-title">Operaciones</div>
                    <a aria-current="page" class="nav-link active" href="CheckIn.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="16" height="16" rx="2.5" /><path d="m8 12 3 3 5-6" /></svg>Check-In / Check-Out</a>
                    <a class="nav-link" href="../Reservas/ConsultarReservas.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="5" width="16" height="16" rx="2" /><path d="M8 3v4" /><path d="M16 3v4" /><path d="M4 10h16" /></svg>Reservas</a>
                    <a class="nav-link" href="../Habitaciones/GestionHabitaciones.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 19V9" /><path d="M21 19v-6a3 3 0 0 0-3-3H9" /><path d="M3 13h18" /><path d="M7 13V9h2" /><path d="M3 19h18" /></svg>Habitaciones</a>
                    <div class="nav-group-title">Gestión y servicios</div>
                    <a class="nav-link" href="../Clientes/GestionClientes.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg>Clientes</a>
                    <a class="nav-link" href="../Servicios/GestionServicios.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M5 19V8l7-4 7 4v11" /><path d="M9 19v-6h6v6" /></svg>Servicios</a>
                    <a class="nav-link" href="../Pagos/RegistrarPago.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="6" width="18" height="12" rx="2" /><path d="M3 11h18" /><path d="M7 15h4" /></svg>Pagos</a>
                    <div class="nav-group-title">Administración y reportes</div>
                    <a class="nav-link" href="../Consultas/ConsultaDisponibilidad.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>Consultas</a>
                    <a class="nav-link" href="../Reportes/ReporteOcupacion.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M7 16v-5" /><path d="M12 16V7" /><path d="M17 16v-3" /></svg>Reportes</a>
                    <a class="nav-link" href="../Seguridad/RegistroUsuario.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="10" cy="8" r="4" /><path d="M4 21a6 6 0 0 1 12 0" /><path d="M19 8v6" /><path d="M22 11h-6" /></svg>Usuarios</a>
                </nav>
                <div class="sidebar-footer">
                    <div class="user-mini">
                        <div class="avatar"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg></div>
                        <div>
                            <span class="user-name"><asp:Literal ID="ltlNombreUsuario" runat="server" /></span>
                            <span class="user-role"><asp:Literal ID="ltlRol" runat="server" /></span>
                        </div>
                    </div>
                    <asp:LinkButton ID="btnCerrarSesion" runat="server" CssClass="logout-button" OnClick="BtnCerrarSesion_Click">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9.5 19.5H6a2 2 0 0 1-2-2v-11a2 2 0 0 1 2-2h3.5" /><path d="M15.5 16.5 20 12l-4.5-4.5" /><path d="M20 12H9.5" /></svg>Cerrar sesión
                    </asp:LinkButton>
                </div>
            </aside>

            <main class="main">
                <asp:Label ID="lblMensaje" runat="server" CssClass="error" />
                <asp:HiddenField ID="hdnReservaCheckIn" runat="server" />
                <asp:LinkButton ID="btnConfirmarCheckIn" runat="server" OnClick="BtnConfirmarCheckIn_Click" Style="display:none" />
                <asp:HiddenField ID="hdnReservaCheckOut" runat="server" />
                <asp:LinkButton ID="btnConfirmarCheckOut" runat="server" OnClick="BtnConfirmarCheckOut_Click" Style="display:none" />

                <div class="checkin-container">
                    <div class="checkin-card">
                        <!-- Header with Tabs -->
                        <div class="card-header">
                            <div class="header-left">
                                <div style="display:flex;align-items:center;gap:16px;flex-wrap:wrap;">
                                    <h1>Check-In y Check-Out</h1>
                                    <div class="tabs">
                                        <button class="tab active" type="button" onclick="switchView('checkin')" id="tab-checkin">
                                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4" /><polyline points="10 17 15 12 10 7" /><line x1="15" y1="12" x2="3" y2="12" /></svg>
                                            Check-In (Entradas)
                                            <span class="count"><asp:Literal ID="ltlCountCheckIn" runat="server" /></span>
                                        </button>
                                        <button class="tab" type="button" onclick="switchView('checkout')" id="tab-checkout">
                                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4" /><polyline points="10 17 15 12 10 7" /><line x1="15" y1="12" x2="3" y2="12" style="transform:scaleX(-1);transform-origin:center" /></svg>
                                            Check-Out (Salidas)
                                            <span class="count"><asp:Literal ID="ltlCountCheckOut" runat="server" /></span>
                                        </button>
                                    </div>
                                </div>
                                <p class="header-desc">Recepción de huéspedes, verificación de identidad, asignación de llaves y liquidación de estancias.</p>
                            </div>
                        </div>

                        <!-- Metrics Row -->
                        <div class="metrics-row">
                            <div class="metric-card">
                                <div class="metric-info">
                                    <div class="metric-icon blue">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M21 16v-2l-8-5V3.5c0-.83-.67-1.5-1.5-1.5S10 2.67 10 3.5V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5l8 2.5z" /></svg>
                                    </div>
                                    <div>
                                        <div class="metric-label">Llegadas esperadas hoy</div>
                                        <div style="display:flex;align-items:baseline;gap:6px;">
                                            <span class="metric-value"><asp:Literal ID="ltlLlegadasHoy" runat="server" /></span>
                                            <span class="metric-sub">huéspedes</span>
                                        </div>
                                    </div>
                                </div>
                                <span class="metric-badge blue">Pendientes</span>
                            </div>
                            <div class="metric-card">
                                <div class="metric-info">
                                    <div class="metric-icon amber">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M21 16v-2l-8-5V3.5c0-.83-.67-1.5-1.5-1.5S10 2.67 10 3.5V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5l8 2.5z" style="transform:rotate(180deg)" /></svg>
                                    </div>
                                    <div>
                                        <div class="metric-label">Salidas programadas hoy</div>
                                        <div style="display:flex;align-items:baseline;gap:6px;">
                                            <span class="metric-value"><asp:Literal ID="ltlSalidasHoy" runat="server" /></span>
                                            <span class="metric-sub">habitación</span>
                                        </div>
                                    </div>
                                </div>
                                <span class="metric-badge amber">Por liquidar</span>
                            </div>
                            <div class="metric-card">
                                <div class="metric-info">
                                    <div class="metric-icon slate">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="11" width="18" height="11" rx="2" ry="2" /><path d="M7 11V7a5 5 0 0 1 10 0v4" /></svg>
                                    </div>
                                    <div>
                                        <div class="metric-label">En curso / Ocupadas</div>
                                        <div style="display:flex;align-items:baseline;gap:6px;">
                                            <span class="metric-value"><asp:Literal ID="ltlOcupadas" runat="server" /></span>
                                            <span class="metric-sub">habitaciones activas</span>
                                        </div>
                                    </div>
                                </div>
                                <span class="metric-badge slate"><asp:Literal ID="ltlOcupacion" runat="server" /> Ocupación</span>
                            </div>
                        </div>

                        <!-- Search & Filters -->
                        <div class="search-row">
                            <div class="search-wrap">
                                <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>
                                <input id="txtBuscar" type="search" placeholder="Buscar reserva por cliente, habitación o código..." />
                                <span class="kbd">⌘K</span>
                            </div>
                            <div class="search-actions">
                                <div class="date-badge">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="4" width="18" height="18" rx="2" /><path d="M16 2v4" /><path d="M8 2v4" /><path d="M3 10h18" /></svg>
                                    <asp:Literal ID="ltlFechaHoy" runat="server" />
                                </div>
                                <button class="btn-filter" type="button">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 6h18M6 12h12M10 18h4" /></svg>
                                    Filtros
                                </button>
                            </div>
                        </div>

                        <!-- Table -->
                        <div class="table-area">
                            <table id="tablaOperaciones">
                                <thead>
                                    <tr>
                                        <th>Cliente / Huésped</th>
                                        <th>Habitación</th>
                                        <th>Entrada</th>
                                        <th>Salida</th>
                                        <th>Estado de Pago</th>
                                        <th style="text-align:right;">Acción Principal</th>
                                    </tr>
                                </thead>
                                <tbody id="body-checkin">
                                    <asp:Literal ID="ltlReservas" runat="server" />
                                </tbody>
                                <tbody id="body-checkout" style="display:none">
                                    <asp:Literal ID="ltlReservasCheckOut" runat="server" />
                                </tbody>
                            </table>
                        </div>

                        <!-- Footer -->
                        <div class="card-footer">
                            <div>
                                <span id="footer-checkin">
                                    <strong><asp:Literal ID="ltlTotalOperaciones" runat="server" /></strong>
                                    <span>reservas para trámite inmediato en recepción</span>
                                </span>
                                <span id="footer-checkout" style="display:none">
                                    <strong><asp:Literal ID="ltlTotalCheckOut" runat="server" /></strong>
                                    <span>reservas en curso listas para check-out</span>
                                </span>
                            </div>
                            <div style="display:flex;align-items:center;gap:12px;">
                                <span style="font-size:11px;color:#94a3b8;text-transform:uppercase;letter-spacing:0.05em;">Página 1 de 1</span>
                                <div class="pagination">
                                    <button class="page-btn" disabled>
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="m15 18-6-6 6-6" /></svg>
                                    </button>
                                    <span class="page-current">1</span>
                                    <button class="page-btn" disabled>
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="m9 18 6-6-6-6" /></svg>
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
        <div class="operation-modal-backdrop" id="checkin-modal" role="dialog" aria-modal="true" aria-labelledby="checkin-modal-title">
            <section class="operation-modal">
                <header class="modal-head"><div><h2 class="modal-title" id="checkin-modal-title">Proceso de Check-In</h2><p class="modal-subtitle">Verifique la identidad, confirme la habitación y entregue las llaves.</p></div><button class="modal-close" type="button" onclick="cerrarCheckInModal()" aria-label="Cerrar"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M6 6l12 12M18 6 6 18" /></svg></button></header>
                <div class="modal-body">
                    <section class="modal-section soft"><h3 class="modal-section-title">Ficha de estadía y perfil</h3><div class="modal-grid"><div class="modal-fact"><span>Titular</span><strong id="checkin-cliente">-</strong></div><div class="modal-fact"><span>Habitación asignada</span><strong id="checkin-habitacion">-</strong></div><div class="modal-fact"><span>Período de estadía</span><strong><span id="checkin-fechas">-</span></strong></div></div></section>
                    <section class="modal-section" id="checkin-bloqueo-section" style="display:none;background:#fef2f2;border-color:#fecaca;"><h3 class="modal-section-title" style="color:#b91c1c;">Check-in no disponible</h3><p id="checkin-bloqueo-msg" style="margin:0;color:#b91c1c;font-size:13px;font-weight:700;">El check-in antes de la 1:00 PM no está permitido. Solo se puede a la 1 con recargo del +25%.</p></section>
                    <section class="modal-section" id="checkin-recargo-section" style="display:none;background:#fffbeb;border-color:#fde68a;"><h3 class="modal-section-title" style="color:#92400e;">Aviso: check-in antes de las 3:00 PM aplica recargo +25%</h3><div id="checkin-r-nota-bloqueo" style="display:none;margin:0 0 8px;color:#b91c1c;font-size:12px;font-weight:700;">Check-in bloqueado hasta la 1:00 PM. Entre 1:00 PM y 3:00 PM se cobra +25%. Desde las 3:00 PM es horario normal.</div><div id="checkin-r-nota-recargo" style="display:none;margin:0 0 8px;color:#92400e;font-size:12px;font-weight:700;">Llegada entre 1:00 PM y 3:00 PM: se aplicará +25% al confirmar el check-in. Desde las 3:00 PM es horario normal.</div><div style="display:grid;gap:6px;font-size:13px;color:#78350f;"><div style="display:flex;justify-content:space-between;"><span>Subtotal reserva</span><strong id="checkin-r-subtotal">-</strong></div><div style="display:flex;justify-content:space-between;"><span>Recargo early check-in (25%)</span><strong id="checkin-r-recargo">-</strong></div><div style="display:flex;justify-content:space-between;border-top:1px solid #fde68a;padding-top:6px;"><span>Nuevo subtotal</span><strong id="checkin-r-nuevo-subtotal">-</strong></div><div style="display:flex;justify-content:space-between;"><span>ITBMS (7%)</span><strong id="checkin-r-impuestos">-</strong></div><div style="display:flex;justify-content:space-between;font-weight:800;color:#92400e;"><span>Total nuevo</span><strong id="checkin-r-total">-</strong></div></div></section>
                    <section class="modal-section"><h3 class="modal-section-title">Verificación de identidad y huéspedes</h3><div class="modal-choice-grid"><button class="modal-choice" type="button" onclick="toggleVerificacion(this)"><strong>Documento</strong><span>Verificación pendiente</span></button><button class="modal-choice" type="button" onclick="toggleVerificacion(this)"><strong>Huéspedes registrados</strong><span>Confirmar en recepción</span></button><button class="modal-choice" type="button" id="checkin-pago-btn" onclick="toggleVerificacion(this)"><strong>Estado financiero</strong><span>Pendiente de pago</span></button></div></section>
                    <section class="modal-section"><h3 class="modal-section-title">Asignación de llave de habitación</h3><div class="modal-choice-grid"><button class="modal-choice active" type="button" id="checkin-room-current"><strong>Llave física RFID</strong><span>Tarjeta lista para entregar</span></button><button class="modal-choice active" type="button"><strong>Llave digital móvil</strong><span>Activada para la estancia</span></button></div></section>
                </div>
                <footer class="modal-footer"><button class="modal-button primary" type="button" id="checkin-confirm-btn" onclick="accionFooterCheckIn()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M20 6 9 17l-5-5" /></svg><span id="checkin-confirm-label">Confirmar Check-In y entregar llaves</span></button></footer>
            </section>
        </div>
        <div class="operation-modal-backdrop" id="checkout-modal" role="dialog" aria-modal="true" aria-labelledby="checkout-modal-title">
            <section class="operation-modal">
                <header class="modal-head"><div><h2 class="modal-title" id="checkout-modal-title">Proceso de Check-Out</h2><p class="modal-subtitle">Verifique los consumos, confirme la entrega de llaves y libere la habitación.</p></div><button class="modal-close" type="button" onclick="cerrarCheckOutModal()" aria-label="Cerrar"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M6 6l12 12M18 6 6 18" /></svg></button></header>
                <div class="modal-body">
                    <section class="modal-section soft"><h3 class="modal-section-title">Ficha de estadía</h3><div class="modal-grid">
                        <div class="modal-fact"><span>Reserva</span><strong id="checkout-reserva">-</strong></div>
                        <div class="modal-fact"><span>Titular</span><strong id="checkout-cliente">-</strong></div>
                        <div class="modal-fact"><span>Habitación</span><strong id="checkout-habitacion">-</strong></div>
                        <div class="modal-fact"><span>Período de estadía</span><strong id="checkout-fechas">-</strong></div>
                        <div class="modal-fact"><span>Total / Pagado</span><strong id="checkout-totales">-</strong></div>
                        <div class="modal-fact"><span>Saldo</span><strong id="checkout-saldo">-</strong></div>
                    </div></section>
                    <section class="modal-section" id="checkout-dia-section" style="display:none;background:#fef2f2;border-color:#fecaca;"><h3 class="modal-section-title" style="color:#b91c1c;">Check-out no disponible</h3><p id="checkout-dia-msg" style="margin:0;color:#b91c1c;font-size:13px;font-weight:700;">El día no es el indicado en la reserva.</p></section>
                    <section class="modal-section" id="checkout-aviso-section" style="display:none;background:#fffbeb;border-color:#fde68a;"><h3 class="modal-section-title" style="color:#92400e;">Aviso</h3><div id="checkout-aviso-msg" style="margin:0;color:#78350f;font-size:13px;font-weight:600;"></div><div id="checkout-desglose" style="display:none;margin-top:10px;"></div></section>
                    <section class="modal-section"><h3 class="modal-section-title">Checklist de salida</h3><div class="modal-choice-grid">
                        <button class="modal-choice" type="button" onclick="toggleCheckOutVerificacion(this)"><strong>Llaves recibidas</strong><span>Marcar devolución de llaves</span></button>
                        <button class="modal-choice" type="button" onclick="toggleCheckOutVerificacion(this)"><strong>Habitación inspeccionada</strong><span>Verificar daños e inventario</span></button>
                        <button class="modal-choice" type="button" onclick="toggleCheckOutVerificacion(this)"><strong>Consumos verificados</strong><span>Minibar y room service</span></button>
                        <button class="modal-choice" type="button" onclick="toggleCheckOutVerificacion(this)"><strong>Estado financiero</strong><span>Verificar saldo</span></button>
                    </div></section>
                </div>
                <footer class="modal-footer">
                    <button class="modal-button secondary" type="button" onclick="cerrarCheckOutModal()">Cancelar</button>
                    <button class="modal-button primary" type="button" id="checkout-confirm-btn" onclick="confirmarCheckOutDesdeModal()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M20 6L9 17l-5-5" /></svg><span id="checkout-confirm-label">Confirmar Check-Out y liberar habitación</span></button>
                </footer>
            </section>
        </div>
    </form>
    <script>
        function switchView(type) {
            var tabIn = document.getElementById('tab-checkin');
            var tabOut = document.getElementById('tab-checkout');
            var bodyIn = document.getElementById('body-checkin');
            var bodyOut = document.getElementById('body-checkout');
            var footerIn = document.getElementById('footer-checkin');
            var footerOut = document.getElementById('footer-checkout');
            if (type === 'checkin') {
                tabIn.className = 'tab active';
                tabOut.className = 'tab';
                bodyIn.style.display = '';
                bodyOut.style.display = 'none';
                footerIn.style.display = '';
                footerOut.style.display = 'none';
            } else {
                tabOut.className = 'tab active';
                tabIn.className = 'tab';
                bodyOut.style.display = '';
                bodyIn.style.display = 'none';
                footerOut.style.display = '';
                footerIn.style.display = 'none';
            }
        }
        function filtrarTabla() {
            var texto = document.getElementById('txtBuscar').value.toLowerCase();
            var activo = document.getElementById('tab-checkout').className.indexOf('active') >= 0 ? 'body-checkout' : 'body-checkin';
            document.querySelectorAll('#' + activo + ' tr').forEach(function (fila) {
                fila.style.display = fila.textContent.toLowerCase().indexOf(texto) >= 0 ? '' : 'none';
            });
        }
        var reservaCheckInActual = null;
        function formatoDineroJS(valor) {
            return '$' + Number(valor).toFixed(2).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
        }
        function abrirCheckInModal(boton) {
            reservaCheckInActual = boton;
            document.getElementById('checkin-cliente').textContent = boton.dataset.cliente || '-';
            document.getElementById('checkin-habitacion').textContent = 'Hab. ' + (boton.dataset.habitacion || '-') + ' (' + (boton.dataset.tipo || 'Habitación') + ')';
            document.getElementById('checkin-fechas').textContent = (boton.dataset.entrada || '-') + ' - ' + (boton.dataset.salida || '-') + ' (' + (boton.dataset.noches || '0') + ' noches)';
            document.getElementById('checkin-room-current').querySelector('strong').textContent = 'Hab. ' + (boton.dataset.habitacion || '-');
            var verificacionBtns = document.querySelectorAll('#checkin-modal .modal-section:nth-child(4) .modal-choice');
            verificacionBtns.forEach(function (btn) { btn.classList.remove('active'); btn.disabled = false; });
            var pagoBtn = document.getElementById('checkin-pago-btn');
            if (boton.dataset.pago === 'pagado') {
                pagoBtn.disabled = false;
                pagoBtn.classList.add('active');
                pagoBtn.querySelector('span').textContent = 'Pagado';
            } else {
                pagoBtn.disabled = true;
                pagoBtn.classList.remove('active');
                pagoBtn.querySelector('span').textContent = 'Pendiente de pago';
            }
            var seccionBloqueo = document.getElementById('checkin-bloqueo-section');
            var seccionRecargo = document.getElementById('checkin-recargo-section');
            var btnConfirmar = document.getElementById('checkin-confirm-btn');
            var confirmLabel = document.getElementById('checkin-confirm-label');
            var notaBloqueo = document.getElementById('checkin-r-nota-bloqueo');
            var notaRecargo = document.getElementById('checkin-r-nota-recargo');
            seccionBloqueo.style.display = 'none';
            seccionRecargo.style.display = 'none';
            notaBloqueo.style.display = 'none';
            notaRecargo.style.display = 'none';
            btnConfirmar.disabled = false;
            btnConfirmar.style.opacity = '1';
            btnConfirmar.style.background = '';
            confirmLabel.textContent = 'Confirmar Check-In y entregar llaves';
            var pendientePago = boton.dataset.pago !== 'pagado';
            var bloqueadoHorario = false;
            var diaInvalido = false;
            var horarioNormal = false;
            var partes = (boton.dataset.entrada || '').split('/');
            if (partes.length === 3) {
                var fechaEntrada = new Date(Number(partes[2]), Number(partes[1]) - 1, Number(partes[0]));
                var ahora = new Date();
                var esDiaEntrada = fechaEntrada.getFullYear() === ahora.getFullYear() && fechaEntrada.getMonth() === ahora.getMonth() && fechaEntrada.getDate() === ahora.getDate();
                var limiteEarly = new Date(fechaEntrada.getFullYear(), fechaEntrada.getMonth(), fechaEntrada.getDate(), 13, 0, 0);
                var limiteNormal = new Date(fechaEntrada.getFullYear(), fechaEntrada.getMonth(), fechaEntrada.getDate(), 15, 0, 0);
                var finDia = new Date(fechaEntrada.getFullYear(), fechaEntrada.getMonth(), fechaEntrada.getDate(), 23, 59, 59, 999);
                if (!esDiaEntrada || ahora > finDia) {
                    diaInvalido = true;
                    document.getElementById('checkin-bloqueo-msg').textContent = 'El día no es el indicado en la reserva.';
                    seccionBloqueo.style.display = '';
                } else if (ahora >= limiteNormal && ahora <= finDia) {
                    horarioNormal = true;
                } else {
                    var subtotal = parseFloat(boton.dataset.subtotal || '0');
                    var descuento = parseFloat(boton.dataset.descuento || '0');
                    var recargo = Math.round(subtotal * 0.25 * 100) / 100;
                    var nuevoSubtotal = subtotal + recargo;
                    var impuestos = Math.round(nuevoSubtotal * 0.07 * 100) / 100;
                    var total = Math.max(0, nuevoSubtotal + impuestos - descuento);
                    document.getElementById('checkin-r-subtotal').textContent = formatoDineroJS(subtotal);
                    document.getElementById('checkin-r-recargo').textContent = formatoDineroJS(recargo);
                    document.getElementById('checkin-r-nuevo-subtotal').textContent = formatoDineroJS(nuevoSubtotal);
                    document.getElementById('checkin-r-impuestos').textContent = formatoDineroJS(impuestos);
                    document.getElementById('checkin-r-total').textContent = formatoDineroJS(total);
                    seccionRecargo.style.display = '';
                    if (ahora < limiteEarly) {
                        bloqueadoHorario = true;
                        document.getElementById('checkin-bloqueo-msg').textContent = 'El check-in antes de la 1:00 PM no está permitido. Solo se puede a la 1 con recargo del +25%.';
                        seccionBloqueo.style.display = '';
                        notaBloqueo.style.display = '';
                    } else {
                        notaRecargo.style.display = '';
                    }
                }
            }
            if (diaInvalido) {
                btnConfirmar.disabled = true;
                btnConfirmar.style.opacity = '0.5';
                btnConfirmar.onclick = function () { return false; };
            } else if (pendientePago) {
                btnConfirmar.disabled = false;
                btnConfirmar.style.opacity = '1';
                btnConfirmar.style.background = '#dc2626';
                confirmLabel.textContent = 'Cliente con saldo pendiente: Registrar pago';
                btnConfirmar.onclick = function () {
                    var id = boton.dataset.reserva;
                    window.location.href = '../Pagos/RegistrarPago.aspx?reserva=' + encodeURIComponent(id);
                    return false;
                };
            } else if (bloqueadoHorario) {
                btnConfirmar.disabled = true;
                btnConfirmar.style.opacity = '0.5';
                btnConfirmar.onclick = function () { return false; };
            } else {
                if (horarioNormal) {
                    confirmLabel.textContent = 'Confirmar Check-In y entregar llaves';
                }
                btnConfirmar.disabled = false;
                btnConfirmar.style.opacity = '1';
                btnConfirmar.style.background = '';
                btnConfirmar.onclick = function () { return accionFooterCheckIn(); };
            }
            document.getElementById('checkin-modal').classList.add('visible');
            return false;
        }
        function accionFooterCheckIn() {
            if (document.getElementById('checkin-confirm-btn').disabled) return false;
            if (reservaCheckInActual && reservaCheckInActual.dataset.pago !== 'pagado') {
                window.location.href = '../Pagos/RegistrarPago.aspx?reserva=' + encodeURIComponent(reservaCheckInActual.dataset.reserva);
                return false;
            }
            if (document.getElementById('checkin-confirm-btn').disabled) return false;
            if (reservaCheckInActual) {
                var partes = (reservaCheckInActual.dataset.entrada || '').split('/');
                if (partes.length === 3) {
                    var fechaEntrada = new Date(Number(partes[2]), Number(partes[1]) - 1, Number(partes[0]));
                    var ahora = new Date();
                    var esDiaEntrada = fechaEntrada.getFullYear() === ahora.getFullYear() && fechaEntrada.getMonth() === ahora.getMonth() && fechaEntrada.getDate() === ahora.getDate();
                    var finDia = new Date(fechaEntrada.getFullYear(), fechaEntrada.getMonth(), fechaEntrada.getDate(), 23, 59, 59, 999);
                    var limiteNormal = new Date(fechaEntrada.getFullYear(), fechaEntrada.getMonth(), fechaEntrada.getDate(), 15, 0, 0);
                    var limiteEarly = new Date(fechaEntrada.getFullYear(), fechaEntrada.getMonth(), fechaEntrada.getDate(), 13, 0, 0);
                    if (!esDiaEntrada || ahora > finDia) {
                        return false;
                    }
                    if (esDiaEntrada && ahora >= limiteEarly && ahora < limiteNormal) {
                        var idRes = reservaCheckInActual.dataset.reserva;
                        var ok = confirm('Check-in antes de las 3:00 PM: se aplicará recargo del 25% a la factura y será redirigido a Pagos con voucher RCCI-' + idRes + '. ¿Continuar?');
                        if (!ok) return false;
                    }
                }
            }
            return confirmarCheckInDesdeModal();
        }
        function toggleVerificacion(boton) {
            if (boton.disabled) return;
            boton.classList.toggle('active');
            var span = boton.querySelector('span');
            if (boton.classList.contains('active')) {
                span.textContent = 'Verificado';
            } else {
                var original = boton.querySelector('strong').textContent;
                if (original === 'Documento') span.textContent = 'Verificación pendiente';
                else if (original === 'Huéspedes registrados') span.textContent = 'Confirmar en recepción';
                else if (original === 'Estado financiero') span.textContent = 'Pendiente de pago';
            }
        }
        function cerrarCheckInModal() { document.getElementById('checkin-modal').classList.remove('visible'); }
        function cerrarCheckOutModal() { document.getElementById('checkout-modal').classList.remove('visible'); }
        function toggleCheckOutVerificacion(boton) {
            boton.classList.toggle('active');
            var span = boton.querySelector('span');
            var strong = boton.querySelector('strong').textContent;
            if (boton.classList.contains('active')) {
                span.textContent = 'Confirmado';
            } else {
                if (strong === 'Llaves recibidas') span.textContent = 'Marcar devolución de llaves';
                else if (strong === 'Habitación inspeccionada') span.textContent = 'Verificar daños e inventario';
                else if (strong === 'Consumos verificados') span.textContent = 'Minibar y room service';
                else if (strong === 'Estado financiero') span.textContent = 'Verificar saldo';
            }
        }
        var reservaCheckOutActual = null;
        function abrirCheckOutModal(boton) {
            reservaCheckOutActual = boton;
            document.getElementById('checkout-reserva').textContent = '#' + (boton.dataset.reserva || '-');
            document.getElementById('checkout-cliente').textContent = boton.dataset.cliente || '-';
            document.getElementById('checkout-habitacion').textContent = 'Hab. ' + (boton.dataset.habitacion || '-') + ' (' + (boton.dataset.tipo || 'Habitación') + ')';
            document.getElementById('checkout-fechas').textContent = (boton.dataset.entrada || '-') + ' - ' + (boton.dataset.salida || '-');
            document.getElementById('checkout-totales').textContent = formatoDineroJS(boton.dataset.total || '0') + ' / ' + formatoDineroJS(boton.dataset.pagado || '0');
            document.getElementById('checkout-saldo').textContent = formatoDineroJS(boton.dataset.saldo || '0');
            document.querySelectorAll('#checkout-modal .modal-choice').forEach(function (btn) { btn.classList.remove('active'); });
            var seccionDia = document.getElementById('checkout-dia-section');
            var seccionAviso = document.getElementById('checkout-aviso-section');
            var avisoMsg = document.getElementById('checkout-aviso-msg');
            var desglose = document.getElementById('checkout-desglose');
            var btnConfirmar = document.getElementById('checkout-confirm-btn');
            var confirmLabel = document.getElementById('checkout-confirm-label');
            seccionDia.style.display = 'none';
            seccionAviso.style.display = 'none';
            desglose.style.display = 'none';
            desglose.innerHTML = '';
            btnConfirmar.disabled = false;
            btnConfirmar.style.opacity = '1';
            btnConfirmar.style.background = '';
            confirmLabel.textContent = 'Confirmar Check-Out y liberar habitación';
            var partes = (boton.dataset.salida || '').split('/');
            if (partes.length === 3) {
                var fechaSalida = new Date(Number(partes[2]), Number(partes[1]) - 1, Number(partes[0]));
                var ahora = new Date();
                var esDiaSalida = fechaSalida.getFullYear() === ahora.getFullYear() && fechaSalida.getMonth() === ahora.getMonth() && fechaSalida.getDate() === ahora.getDate();
                if (!esDiaSalida) {
                    document.getElementById('checkout-dia-msg').textContent = 'El día no es el indicado en la reserva.';
                    seccionDia.style.display = '';
                    btnConfirmar.disabled = true;
                    btnConfirmar.style.opacity = '0.5';
                } else {
                    var limite12 = new Date(fechaSalida.getFullYear(), fechaSalida.getMonth(), fechaSalida.getDate(), 12, 0, 0);
                    var limite13 = new Date(fechaSalida.getFullYear(), fechaSalida.getMonth(), fechaSalida.getDate(), 13, 0, 0);
                    if (ahora >= limite13) {
                        avisoMsg.textContent = 'Desde la 1:00 PM debe pagarse una noche extra antes de liberar la habitación.';
                        seccionAviso.style.display = '';
                        seccionAviso.style.background = '#fef2f2';
                        seccionAviso.style.borderColor = '#fecaca';
                        btnConfirmar.disabled = false;
                        btnConfirmar.style.opacity = '1';
                        btnConfirmar.style.background = '#dc2626';
                        confirmLabel.textContent = 'Proceder con el pago';
                    } else if (ahora >= limite12) {
                        var total = parseFloat(boton.dataset.total || '0');
                        var recargo = Math.round(total * 0.5 * 100) / 100;
                        avisoMsg.textContent = 'Recargo por check-out tardío (+50%) entre las 12:00 y la 1:00 PM. Al confirmar será redirigido a Pagos.';
                        seccionAviso.style.display = '';
                        seccionAviso.style.background = '#fffbeb';
                        seccionAviso.style.borderColor = '#fde68a';
                        desglose.innerHTML = '<div style="display:flex;justify-content:space-between;"><span>Total reserva</span><strong>' + formatoDineroJS(total) + '</strong></div><div style="display:flex;justify-content:space-between;"><span>Recargo check-out tardío (50%)</span><strong>' + formatoDineroJS(recargo) + '</strong></div>';
                        desglose.style.display = '';
                    }
                }
            }
            document.getElementById('checkout-modal').classList.add('visible');
            return false;
        }
        function confirmarCheckOutDesdeModal() {
            var btn = document.getElementById('checkout-confirm-btn');
            if (btn.disabled) return false;
            if (reservaCheckOutActual) {
                document.getElementById('<%= hdnReservaCheckOut.ClientID %>').value = reservaCheckOutActual.dataset.reserva;
            }
            cerrarCheckOutModal();
            __doPostBack('<%= btnConfirmarCheckOut.UniqueID %>', '');
            return false;
        }
        function confirmarCheckInDesdeModal() {
            if (!reservaCheckInActual) return false;
            cerrarCheckInModal();
            confirmarCheckIn(reservaCheckInActual.dataset.reserva);
            return false;
        }
        function confirmarCheckIn(id) {
            document.getElementById('<%= hdnReservaCheckIn.ClientID %>').value = id;
            __doPostBack('<%= btnConfirmarCheckIn.UniqueID %>', '');
            return false;
        }
        document.querySelectorAll('.operation-modal-backdrop').forEach(function (modal) { modal.addEventListener('click', function (event) { if (event.target === modal) modal.classList.remove('visible'); }); });
    </script>
    <script src="../../Scripts/hotel-design.js"></script>
</body>
</html>
