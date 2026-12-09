<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="ReporteOcupacion.aspx.vb" Inherits="HotelSolaris.Web.ReporteOcupacion" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Reportes y Analítica</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
    <style>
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

        * { box-sizing: border-box; margin: 0; padding: 0; }
        html, body { min-height: 100%; }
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
        }

        .user-role {
            display: block;
            margin-top: 2px;
            color: #bfd0e2;
            font-size: 12px;
            font-weight: 700;
        }
        .main{min-width:0;min-height:100vh;display:flex;flex-direction:column}
        .error{display:block;margin:16px 32px 0;color:#b42318;font-size:14px;font-weight:800}
        .reportes-container{flex:1;padding:24px 32px 32px}
        .reportes-card{background:#fff;border:1px solid var(--line);border-radius:16px;box-shadow:0 1px 3px rgba(15,32,54,.04),0 1px 2px rgba(15,32,54,.02);display:flex;flex-direction:column;min-height:calc(100vh - 64px)}
        .card-header{padding:24px 32px;border-bottom:1px solid #f1f5f9;display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:16px}
        .header-left h1{font-size:24px;font-weight:700;color:#0f172a;letter-spacing:-0.5px;margin:0}
        .badge-periodo{display:inline-flex;align-items:center;gap:6px;padding:4px 12px;border-radius:9999px;font-size:12px;font-weight:600;background:#eff6ff;color:#1d4ed8;border:1px solid #dbeafe;margin-left:12px}
        .header-desc{font-size:14px;color:#64748b;margin:0}
        .header-actions{display:flex;align-items:center;gap:10px}
        .btn-header{display:inline-flex;align-items:center;gap:6px;padding:10px 18px;font-size:14px;font-weight:600;border:0;border-radius:8px;cursor:pointer;transition:all 0.15s}
        .btn-header.secondary{background:#f1f5f9;color:#475569}
        .btn-header.secondary:hover{background:#e2e8f0}
        .btn-header.primary{background:#2563eb;color:#fff}
        .btn-header.primary:hover{background:#1d4ed8}
        .btn-header svg{width:16px;height:16px;display:block;flex:0 0 auto}
        .report-layout{display:grid;grid-template-columns:380px 1fr;gap:24px;padding:24px 32px 32px}
        .filters-panel{background:#f8fafc;border:1px solid #e2e8f0;border-radius:12px;padding:24px;display:flex;flex-direction:column;gap:16px;height:fit-content}
        .filters-title{font-size:14px;font-weight:700;color:#0f172a;text-transform:uppercase;letter-spacing:0.05em;display:flex;align-items:center;justify-content:space-between;margin-bottom:8px}
        .filters-title .reset{font-size:12px;color:#2563eb;cursor:pointer;font-weight:600;text-transform:none;letter-spacing:0}
        .field{display:flex;flex-direction:column;gap:6px}
        .field label{font-size:12px;font-weight:700;color:#374151}
        .field input,.field select{width:100%;padding:10px 14px;border:1px solid #d1d5db;border-radius:8px;font-size:13px;color:#1f2937;background:#fff;transition:all 0.15s;outline:none}
        .field input:focus,.field select:focus{border-color:#2563eb;box-shadow:0 0 0 3px rgba(37,99,235,.1)}
        .date-range-picker{position:relative}
        .date-range-btn{width:100%;padding:10px 14px;background:#fff;border:1px solid #d1d5db;border-radius:8px;cursor:pointer;display:flex;align-items:center;justify-content:space-between;transition:all 0.15s}
        .date-range-btn:hover{border-color:#2563eb}
        .date-range-content{display:flex;align-items:center;gap:8px;font-size:13px;color:#1f2937}
        .date-range-content svg{width:16px;height:16px;display:block;flex:0 0 auto;color:#2563eb}
        .date-badge{font-size:10px;font-weight:600;color:#2563eb;background:#eff6ff;padding:2px 8px;border-radius:4px;border:1px solid #dbeafe}
        .calendar-popover{position:absolute;top:100%;left:0;right:0;margin-top:8px;background:#fff;border:1px solid #e2e8f0;border-radius:12px;box-shadow:0 10px 40px rgba(0,0,0,.15);z-index:100;display:none}
        .calendar-popover.show{display:block}
        .calendar-header{padding:12px 16px;border-bottom:1px solid #f1f5f9;display:flex;align-items:center;justify-content:space-between;font-weight:600;font-size:14px;color:#0f172a}
        .calendar-nav{display:flex;align-items:center;gap:8px}
        .calendar-nav button{width:28px;height:28px;border:1px solid #e2e8f0;border-radius:6px;background:#fff;cursor:pointer;display:grid;place-items:center;color:#64748b}
        .calendar-nav button:hover{background:#f1f5f9}
        .calendar-body{padding:16px}
        .calendar-month{display:grid;grid-template-columns:repeat(7,1fr);gap:2px}
        .calendar-weekday{text-align:center;font-size:11px;font-weight:600;color:#94a3b8;padding:8px 0}
        .calendar-day{display:flex;align-items:center;justify-content:center;height:36px;width:36px;font-size:13px;border-radius:8px;cursor:pointer;color:#1f2937;transition:all 0.15s;margin:0 auto}
        .calendar-day:hover{background:#f1f5f9}
        .calendar-day.other-month{color:#cbd5e1}
        .calendar-day.in-range{background:#dbeafe;color:#1d4ed8;border-radius:0}
        .calendar-day.start-date{background:#2563eb;color:#fff;font-weight:600;border-radius:8px 0 0 8px}
        .calendar-day.end-date{background:#2563eb;color:#fff;font-weight:600;border-radius:0 8px 8px 0}
        .calendar-day.today{border:2px solid #2563eb;font-weight:600}
        .calendar-footer{padding:12px 16px;border-top:1px solid #f1f5f9;display:flex;justify-content:flex-end;gap:8px}
        .calendar-btn{padding:8px 16px;border-radius:6px;font-size:13px;font-weight:600;cursor:pointer;border:0;transition:all 0.15s}
        .calendar-btn.cancel{background:#f1f5f9;color:#475569}
        .calendar-btn.apply{background:#2563eb;color:#fff}

        /* Selectable Input */
        .selectable-input{position:relative}
        .selectable-input .selectable-input-field{width:100%;padding:10px 14px 10px 42px;background:#fff;border:1px solid #d1d5db;border-radius:8px;font-size:13px;color:#1f2937;outline:none;transition:all 0.15s;line-height:1.4}
        .selectable-input .selectable-input-field:focus{border-color:#2563eb;box-shadow:0 0 0 3px rgba(37,99,235,.1)}
        .selectable-input-icon{position:absolute;left:12px;top:50%;transform:translateY(-50%);display:block;width:16px;height:16px;color:#2563eb;pointer-events:none;overflow:visible}
        .selectable-input-dropdown{position:absolute;top:100%;left:0;right:0;margin-top:4px;background:#fff;border:1px solid #e2e8f0;border-radius:8px;box-shadow:0 10px 40px rgba(0,0,0,.15);z-index:100;display:none;max-height:200px;overflow-y:auto}
        .selectable-input-dropdown.show{display:block}
        .selectable-input-option{padding:10px 14px;cursor:pointer;font-size:13px;color:#1f2937;display:flex;align-items:center;justify-content:space-between}
        .selectable-input-option:hover{background:#f1f5f9}
        .selectable-input-option.selected{background:#eff6ff;color:#1d4ed8}
        .selectable-input-option .id-badge{font-size:10px;font-weight:600;color:#64748b;background:#f1f5f9;padding:2px 6px;border-radius:4px}

        .btn-generate{width:100%;padding:12px;background:#2563eb;color:#fff;border:0;border-radius:8px;font-size:14px;font-weight:600;cursor:pointer;transition:all 0.15s;display:inline-flex;align-items:center;justify-content:center;gap:8px}
        .btn-generate:hover{background:#1d4ed8}
        .btn-generate svg{width:16px;height:16px;display:block;flex:0 0 auto}
        .filter-tip{display:flex;align-items:flex-start;gap:8px;background:#eff6ff;border:1px solid #dbeafe;border-radius:8px;padding:12px;font-size:12px;color:#1e40af;line-height:1.5}
        .filter-tip svg{flex:0 0 auto;width:14px;height:14px;margin-top:2px;color:#2563eb;stroke-width:2.2;stroke-linecap:round;stroke-linejoin:round}
        .results-panel{display:flex;flex-direction:column;gap:24px}
        .kpis-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:16px}
        .kpi-card{background:#fff;border:1px solid #e2e8f0;border-radius:12px;padding:20px;display:flex;flex-direction:column;gap:8px}
        .kpi-label{font-size:12px;font-weight:500;color:#64748b}
        .kpi-value{font-size:28px;font-weight:800;color:#0f172a;font-variant-numeric:tabular-nums}
        .kpi-sub{font-size:12px;font-weight:600;display:inline-flex;align-items:center;gap:4px;padding:2px 8px;border-radius:4px}
        .kpi-sub.positive{background:#ecfdf5;color:#047857}
        .kpi-sub.info{background:#eff6ff;color:#1d4ed8}
        .kpi-sub.warning{background:#fffbeb;color:#92400e}
        .chart-card{background:#fff;border:1px solid #e2e8f0;border-radius:12px;padding:24px}
        .chart-header{display:flex;align-items:center;justify-content:space-between;margin-bottom:16px}
        .chart-title{font-size:16px;font-weight:700;color:#0f172a}
        .chart-subtitle{font-size:12px;color:#64748b}
        .chart-legend{display:flex;align-items:center;gap:16px;font-size:12px;color:#64748b}
        .chart-legend-item{display:flex;align-items:center;gap:6px}
        .chart-legend-dot{width:10px;height:10px;border-radius:50%}
        .chart-area{position:relative;height:280px;margin-top:16px}
        .chart-y-axis{position:absolute;left:0;top:0;bottom:40px;width:50px;display:flex;flex-direction:column;justify-content:space-between;font-size:11px;color:#94a3b8}
        .chart-svg-container{position:absolute;left:50px;right:0;top:0;bottom:40px}
        .chart-x-axis{position:absolute;left:50px;right:0;bottom:0;height:30px;display:flex;justify-content:space-between;font-size:11px;color:#94a3b8}
        .table-card{background:#fff;border:1px solid #e2e8f0;border-radius:12px;overflow:hidden}
        .table-header{padding:16px 20px;border-bottom:1px solid #f1f5f9;display:flex;align-items:center;justify-content:space-between}
        .table-title{font-size:14px;font-weight:700;color:#0f172a;text-transform:uppercase;letter-spacing:0.05em}
        .table-count{font-size:12px;color:#64748b}
        .table-area{overflow-x:auto}
        .table-area table{width:100%;border-collapse:collapse;min-width:700px}
        .table-area thead tr{background:#f8fafc;border-bottom:1px solid #e2e8f0}
        .table-area th{padding:12px 16px;font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:0.05em;color:#64748b;text-align:left}
        .table-area td{padding:12px 16px;font-size:13px;color:#1e293b;border-bottom:1px solid #f8fafc}
        .table-area tbody tr:hover{background:#f8fafc80}
        .table-footer{padding:12px 20px;border-top:1px solid #f1f5f9;display:flex;align-items:center;justify-content:space-between;font-size:12px;color:#64748b}
        .pagination{display:flex;align-items:center;gap:4px}
        .page-btn{padding:6px 12px;border:1px solid #e2e8f0;border-radius:6px;background:#fff;color:#475569;font-size:12px;font-weight:600;cursor:pointer}
        .page-btn:hover{background:#f1f5f9}
        .page-btn.active{background:#2563eb;color:#fff;border-color:#2563eb}
        .page-btn:disabled{opacity:0.5;cursor:default}
        .table-total-row{background:#f8fafc!important;font-weight:700;border-top:2px solid #e2e8f0}
        .amount-positive{color:#059669;font-weight:600}
        .empty-state{display:flex;flex-direction:column;align-items:center;justify-content:center;padding:60px 20px;text-align:center}
        .empty-icon{width:64px;height:64px;border-radius:50%;background:#f1f5f9;display:grid;place-items:center;margin-bottom:16px;color:#94a3b8}
        .empty-icon svg{width:32px;height:32px}
        .empty-title{font-size:16px;font-weight:700;color:#0f172a;margin-bottom:4px}
        .empty-desc{font-size:13px;color:#64748b}
        @media(max-width:1180px){.app{grid-template-columns:1fr}.sidebar{min-height:auto}.report-layout{grid-template-columns:1fr}.kpis-grid{grid-template-columns:repeat(2,1fr)}}
        @media(max-width:720px){.reportes-container{padding:16px}.card-header{padding:20px 16px}.report-layout{padding:16px}.kpis-grid{grid-template-columns:1fr}}
    </style>
    <link href="../../Content/hotel-design.css?v=20260923-2" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="app">
            <aside class="sidebar">
                <div class="brand"><img class="brand-logo" src="../../Content/img/hotel-solaris-logo-login.png" alt="Hotel Solaris" /><div class="brand-title">HOTEL SOLARIS</div></div>
                <div class="nav-title">Menú principal</div>
                <nav class="nav-list" aria-label="Navegación principal">
                    <a class="nav-link" href="../Dashboard/Dashboard.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="6" height="6" rx="1.5"/><rect x="14" y="4" width="6" height="6" rx="1.5"/><rect x="4" y="14" width="6" height="6" rx="1.5"/><rect x="14" y="14" width="6" height="6" rx="1.5"/></svg>Dashboard</a>
                    <div class="nav-group-title">Operaciones</div>
                    <a class="nav-link" href="../Operaciones/CheckIn.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="16" height="16" rx="2.5"/><path d="m8 12 3 3 5-6"/></svg>Check-In / Check-Out</a>
                    <a class="nav-link" href="../Reservas/ConsultarReservas.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="5" width="16" height="16" rx="2"/><path d="M8 3v4"/><path d="M16 3v4"/><path d="M4 10h16"/></svg>Reservas</a>
                    <a class="nav-link" href="../Habitaciones/GestionHabitaciones.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 19V9"/><path d="M21 19v-6a3 3 0 0 0-3-3H9"/><path d="M3 13h18"/><path d="M7 13V9h2"/><path d="M3 19h18"/></svg>Habitaciones</a>
                    <div class="nav-group-title">Gestión y servicios</div>
                    <a class="nav-link" href="../Clientes/GestionClientes.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4"/><path d="M5 21a7 7 0 0 1 14 0"/></svg>Clientes</a>
                    <a class="nav-link" href="../Servicios/GestionServicios.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16"/><path d="M5 19V8l7-4 7 4v11"/><path d="M9 19v-6h6v6"/></svg>Servicios</a>
                    <a class="nav-link" href="../Pagos/RegistrarPago.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="6" width="18" height="12" rx="2"/><path d="M3 11h18"/><path d="M7 15h4"/></svg>Pagos</a>
                    <div class="nav-group-title">Administración y reportes</div>
                    <a class="nav-link" href="../Consultas/ConsultaDisponibilidad.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/></svg>Consultas</a>
                    <a aria-current="page" class="nav-link active" href="ReporteOcupacion.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16"/><path d="M7 16v-5"/><path d="M12 16V7"/><path d="M17 16v-3"/></svg>Reportes</a>
                    <a class="nav-link" href="../Seguridad/RegistroUsuario.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="10" cy="8" r="4"/><path d="M4 21a6 6 0 0 1 12 0"/><path d="M19 8v6"/><path d="M22 11h-6"/></svg>Usuarios</a>
                </nav>
                <div class="sidebar-footer">
                    <div class="user-mini"><div class="avatar"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4"/><path d="M5 21a7 7 0 0 1 14 0"/></svg></div><div><span class="user-name"><asp:Literal ID="ltlNombreUsuario" runat="server"/></span><span class="user-role"><asp:Literal ID="ltlRol" runat="server"/></span></div></div>
                    <asp:LinkButton ID="btnCerrarSesion" runat="server" CssClass="logout-button" OnClick="BtnCerrarSesion_Click"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9.5 19.5H6a2 2 0 0 1-2-2v-11a2 2 0 0 1 2-2h3.5"/><path d="M15.5 16.5 20 12l-4.5-4.5"/><path d="M20 12H9.5"/></svg>Cerrar sesión</asp:LinkButton>
                </div>
            </aside>
            <main class="main">
                <asp:Label ID="lblError" runat="server" CssClass="error"/>
                <div class="reportes-container">
                    <div class="reportes-card">
                        <div class="card-header">
                            <div class="header-left">
                                <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap;"><h1>Reportes y Analítica</h1><span class="badge-periodo"><asp:Literal ID="ltlPeriodoBadge" runat="server"/></span></div>
                                <p class="header-desc">Generación de informes de ingresos, ocupación hotelera y rendimiento operativo.</p>
                            </div>
                            <div class="header-actions">
                                <asp:LinkButton ID="btnExportarExcel" runat="server" CssClass="btn-header secondary" OnClick="BtnExportarExcel_Click" CausesValidation="false"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5.586a1 1 0 0 1 .707.293l5.414 5.414a1 1 0 0 1 .293.707V19a2 2 0 0 1-2 2z"/></svg>Exportar Excel</asp:LinkButton>
                                <asp:LinkButton ID="btnExportarPdf" runat="server" CssClass="btn-header primary" OnClick="BtnExportarPdf_Click" CausesValidation="false"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M17 17h2a2 2 0 0 0 2-2v-4a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v4a2 2 0 0 0 2 2h2m2 4h6a2 2 0 0 0 2-2v-4a2 2 0 0 0-2-2H9a2 2 0 0 0-2 2v4a2 2 0 0 0 2 2zm8-12V5a2 2 0 0 0-2-2H9a2 2 0 0 0-2 2v4h10z"/></svg>Exportar PDF</asp:LinkButton>
                            </div>
                        </div>
                        <div class="report-layout">
                            <!-- Filters Panel -->
                            <div class="filters-panel">
                                <div class="filters-title"><span>Filtros del Reporte</span><span class="reset" onclick="resetFilters()">Reiniciar</span></div>
                                <div class="field"><label>Tipo de reporte</label><asp:DropDownList ID="ddlTipoReporte" runat="server"><asp:ListItem Value="ingresos" Text="Ingresos por período" Selected="True"/><asp:ListItem Value="ocupacion" Text="Ocupación de habitaciones"/><asp:ListItem Value="servicios" Text="Consumo de servicios"/><asp:ListItem Value="cancelaciones" Text="Reporte de cancelaciones"/></asp:DropDownList></div>

                                <!-- Date Range Picker -->
                                <div class="field">
                                    <label>Rango de fechas</label>
                                    <div class="rango-fechas" data-start-input="fechaInicioInput" data-end-input="fechaFinInput" data-permitir-pasado="true"><button class="rango-fechas-boton" type="button"><span class="rango-fechas-resumen">Seleccionar fechas</span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="4" width="18" height="18" rx="2" /><path d="M16 2v4M8 2v4M3 10h18" /></svg></button><div class="rango-fechas-popover"><div class="rango-fechas-cabecera"><button type="button" class="rango-fechas-nav rango-fechas-prev"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="m15 18-6-6 6-6" /></svg></button><span class="rango-fechas-mes"></span><button type="button" class="rango-fechas-nav rango-fechas-next"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="m9 18 6-6-6-6" /></svg></button></div><div class="rango-fechas-grid"></div><div class="rango-fechas-acciones"><button type="button" class="rango-fechas-cancelar">Cancelar</button><button type="button" class="rango-fechas-aplicar">Aplicar rango</button></div></div></div><input type="hidden" id="fechaInicioInput" /><input type="hidden" id="fechaFinInput" />
                                </div>
                                <asp:HiddenField ID="hdnFechaInicio" runat="server"/>
                                <asp:HiddenField ID="hdnFechaFin" runat="server"/>

                                <!-- Cliente (selectable) -->
                                <div class="field">
                                    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
                                        <label style="margin-bottom:0;">Cliente</label>
                                        <span style="font-size:10px;font-weight:600;color:#2563eb;background:#eff6ff;padding:2px 8px;border-radius:4px;border:1px solid #dbeafe;">1 seleccionado</span>
                                    </div>
                                    <div class="selectable-input"><svg class="selectable-input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M16 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0zM12 14a7 7 0 0 0-7 7h14a7 7 0 0 0-7-7z"/></svg><input type="text" class="selectable-input-field" id="clienteInput" placeholder="Escribir cliente o ID..." autocomplete="off" oninput="filterOptions('cliente')" onfocus="showDropdown('cliente')"/><div class="selectable-input-dropdown" id="clienteDropdown"><asp:Literal ID="ltlClientesOptions" runat="server"/></div></div><asp:HiddenField ID="hdnClienteId" runat="server" Value="0"/>
                                </div>

                                <!-- Estado (selectable) -->
                                <div class="field"><label>Estado</label><div class="selectable-input"><svg class="selectable-input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 12l2 2 4-4m6 2a9 9 0 1 1-18 0 9 9 0 0 1 18 0z"/></svg><input type="text" class="selectable-input-field" id="estadoInput" value="Todos los estados" placeholder="Escribir estado..." autocomplete="off" oninput="filterOptions('estado')" onfocus="showDropdown('estado')"/><div class="selectable-input-dropdown" id="estadoDropdown"><div class="selectable-input-option" data-value="0" onclick="selectOption('estado','Todos los estados',0)">Todos los estados</div><div class="selectable-input-option" data-value="1" onclick="selectOption('estado','Pendiente',1)">Pendiente</div><div class="selectable-input-option" data-value="2" onclick="selectOption('estado','Confirmada',2)">Confirmada</div><div class="selectable-input-option" data-value="3" onclick="selectOption('estado','Cancelada',3)">Cancelada</div><div class="selectable-input-option" data-value="4" onclick="selectOption('estado','En curso',4)">En curso</div><div class="selectable-input-option" data-value="5" onclick="selectOption('estado','Finalizada',5)">Finalizada</div></div></div><asp:HiddenField ID="hdnEstadoId" runat="server" Value="0"/></div>

                                <!-- Habitación (selectable) -->
                                <div class="field">
                                    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
                                        <label style="margin-bottom:0;">Habitación</label>
                                        <span style="font-size:10px;font-weight:600;color:#2563eb;background:#eff6ff;padding:2px 8px;border-radius:4px;border:1px solid #dbeafe;">1 seleccionada</span>
                                    </div>
                                    <div class="selectable-input"><svg class="selectable-input-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 0 0 1 1h3m10-11l2 2m-2-2v10a1 1 0 0 1 1 1h-3m-6 0a1 1 0 0 0 1-1v-4a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1v4a1 1 0 0 0 1 1m-6 0h6"/></svg><input type="text" class="selectable-input-field" id="habitacionInput" placeholder="Escribir hab. o piso..." autocomplete="off" oninput="filterOptions('habitacion')" onfocus="showDropdown('habitacion')"/><div class="selectable-input-dropdown" id="habitacionDropdown"><asp:Literal ID="ltlHabitacionesOptions" runat="server"/></div></div><asp:HiddenField ID="hdnHabitacionId" runat="server" Value="0"/>
                                </div>

                                <asp:LinkButton ID="btnGenerar" runat="server" CssClass="btn-generate" OnClick="BtnGenerar_Click"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 19v-6a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h2a2 2 0 0 0 2-2zm0 0V9a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v10m-6 0a2 2 0 0 0 2 2h2a2 2 0 0 0 2-2m0 0V5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2z"/></svg>Generar reporte</asp:LinkButton>
                                <div class="filter-tip"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0z"/></svg>Los datos consolidan alojamiento, restaurante y servicios complementarios.</div>
                            </div>
                            <!-- Results Panel -->
                            <div class="results-panel">
                                <div class="kpis-grid">
                                    <div class="kpi-card"><span class="kpi-label">Ingresos del período</span><span class="kpi-value"><asp:Literal ID="ltlIngresosPeriodo" runat="server"/></span><span class="kpi-sub positive">↑ <asp:Literal ID="ltlIngresosPorc" runat="server"/>%</span></div>
                                    <div class="kpi-card"><span class="kpi-label">Reservas realizadas</span><span class="kpi-value"><asp:Literal ID="ltlReservasRealizadas" runat="server"/></span><span class="kpi-sub info"><asp:Literal ID="ltlHospedajes" runat="server"/> hospedajes</span></div>
                                    <div class="kpi-card"><span class="kpi-label">Pagos recibidos</span><span class="kpi-value"><asp:Literal ID="ltlPagosRecibidos" runat="server"/></span><span class="kpi-sub info"><asp:Literal ID="ltlEfectividad" runat="server"/>% efect.</span></div>
                                    <div class="kpi-card"><span class="kpi-label">Saldos pendientes</span><span class="kpi-value"><asp:Literal ID="ltlSaldosPendientes" runat="server"/></span><span class="kpi-sub warning"><asp:Literal ID="ltlPorLiquidar" runat="server"/> por liquidar</span></div>
                                </div>
                                <div class="chart-card">
                                    <div class="chart-header"><div><div class="chart-title">Evolución de Recaudación Diaria</div><div class="chart-subtitle">Comportamiento secuencial de ingresos facturados</div></div><div class="chart-legend"><div class="chart-legend-item"><span class="chart-legend-dot" style="background:#2563eb;"></span>Cobros Diarios ($)</div><div class="chart-legend-item"><span style="height:2px;background:#93c5fd;width:20px;display:inline-block;border-radius:1px;vertical-align:middle;"></span>Promedio ($<asp:Literal ID="ltlPromedio" runat="server"/>/día)</div></div></div>
                                    <div class="chart-area"><div class="chart-y-axis"><span><asp:Literal ID="ltlMaxValor" runat="server"/></span><span><asp:Literal ID="ltlMidValor" runat="server"/></span><span>$0</span></div><div class="chart-svg-container"><asp:Literal ID="ltlGrafica" runat="server"/></div><div class="chart-x-axis"><span><asp:Literal ID="ltlFechaInicioLabel" runat="server"/></span><span><asp:Literal ID="ltrFechaMitad" runat="server"/></span><span><asp:Literal ID="ltlFechaFinLabel" runat="server"/></span></div></div>
                                </div>
                                <div class="table-card">
                                    <div class="table-header"><span class="table-title">Desglose Cronológico de Facturación</span><span class="table-count">Mostrando <asp:Literal ID="ltlTotalRegistros" runat="server"/> registros</span></div>
                                    <div class="table-area"><asp:Literal ID="ltlTabla" runat="server"/></div>
                                    <div class="table-footer"><span>Mostrando 1 a <asp:Literal ID="ltlMostrando" runat="server"/> de <asp:Literal ID="ltlTotalDias" runat="server"/> días registrados</span><div class="pagination"><button class="page-btn" disabled>Anterior</button><button class="page-btn active">1</button><button class="page-btn">Siguiente</button></div></div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </form>
    <script>
        // Date inputs
        const fechaInicioInput = document.getElementById('fechaInicioInput');
        const fechaFinInput = document.getElementById('fechaFinInput');
        const hdnFechaInicio = document.getElementById('<%= hdnFechaInicio.ClientID %>');
        const hdnFechaFin = document.getElementById('<%= hdnFechaFin.ClientID %>');

        // Initialize dates
        document.addEventListener('DOMContentLoaded', function() {
            const inicio = new Date();
            inicio.setDate(1);
            const hoy = new Date();
            
            const fmt = (d) => d.toISOString().split('T')[0];
            fechaInicioInput.value = fmt(inicio);
            fechaFinInput.value = fmt(hoy);
            hdnFechaInicio.value = fmt(inicio);
            hdnFechaFin.value = fmt(hoy);
        });

        // Update hidden fields when dates change
        fechaInicioInput.addEventListener('change', function() {
            hdnFechaInicio.value = this.value;
        });
        fechaFinInput.addEventListener('change', function() {
            hdnFechaFin.value = this.value;
        });

        document.addEventListener('DOMContentLoaded', function () {
            ['cliente', 'estado', 'habitacion'].forEach(function (tipo) {
                var id = document.getElementById('hdn' + tipo.charAt(0).toUpperCase() + tipo.slice(1) + 'Id').value;
                var opciones = document.getElementById(tipo + 'Dropdown').querySelectorAll('.selectable-input-option');
                var seleccion = Array.from(opciones).find(function (opcion) { return opcion.dataset.value === id; });
                if (seleccion) document.getElementById(tipo + 'Input').value = seleccion.firstChild.textContent.trim();
            });
        });
        // Selectable inputs
        function filterOptions(type) {
            const input = document.getElementById(type + 'Input');
            const filter = input.value.toLowerCase();
            document.getElementById('hdn' + type.charAt(0).toUpperCase() + type.slice(1) + 'Id').value = '0';
            const opts = document.getElementById(type + 'Dropdown').querySelectorAll('.selectable-input-option');
            opts.forEach(o => {
                o.style.display = o.textContent.toLowerCase().includes(filter) ? 'flex' : 'none';
            });
            showDropdown(type);
        }
        function showDropdown(type) {
            document.querySelectorAll('.selectable-input-dropdown').forEach(d => d.classList.remove('show'));
            document.getElementById(type + 'Dropdown').classList.add('show');
        }
        function selectOption(type, value, id) {
            document.getElementById(type + 'Input').value = value;
            document.getElementById('hdn' + type.charAt(0).toUpperCase() + type.slice(1) + 'Id').value = id;
            document.getElementById(type + 'Dropdown').classList.remove('show');
        }
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.selectable-input')) {
                document.querySelectorAll('.selectable-input-dropdown').forEach(d => d.classList.remove('show'));
            }
        });

        function resetFilters() {
            document.getElementById('<%= ddlTipoReporte.ClientID %>').value = 'ingresos';
            document.getElementById('clienteInput').value = '';
            document.getElementById('<%= hdnClienteId.ClientID %>').value = '0';
            document.getElementById('estadoInput').value = 'Todos los estados';
            document.getElementById('<%= hdnEstadoId.ClientID %>').value = '0';
            document.getElementById('habitacionInput').value = '';
            document.getElementById('<%= hdnHabitacionId.ClientID %>').value = '0';
            // Reset dates to default
            const inicio = new Date();
            inicio.setDate(1);
            const hoy = new Date();
            const fmt = (d) => d.toISOString().split('T')[0];
            fechaInicioInput.value = fmt(inicio);
            fechaFinInput.value = fmt(hoy);
            hdnFechaInicio.value = fmt(inicio);
            hdnFechaFin.value = fmt(hoy);
        }
    </script>
    <script src="../../Scripts/rango-fechas.js?v=4"></script>
    <script src="../../Scripts/hotel-design.js"></script>
</body>
</html>
