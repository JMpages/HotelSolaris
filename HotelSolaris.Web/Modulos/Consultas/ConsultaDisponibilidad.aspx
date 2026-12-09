<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="ConsultaDisponibilidad.aspx.vb" Inherits="HotelSolaris.Web.ConsultaDisponibilidad" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Consultas</title>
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
            --card: #ffffff;
        }

        * { box-sizing: border-box; }
        html, body { min-height: 100%; margin: 0; }
        body { font-family: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif; background: var(--bg); color: var(--text); }
        form { min-height: 100vh; }

        .app { min-height: 100vh; display: grid; grid-template-columns: 292px minmax(0, 1fr); }

        .sidebar {
            position: sticky; top: 0; height: 100vh; min-height: 100vh;
            display: flex; flex-direction: column; padding: 16px 16px;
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

        .main { min-width: 0; min-height: 100vh; display: flex; flex-direction: column; }
        .error { display: block; margin: 16px 32px 0; color: #b42318; font-size: 14px; font-weight: 800; }

        .consulta-surface { flex: 1; padding: 24px 32px 32px; }
        .consulta-card {
            background: #fff; border: 1px solid var(--line); border-radius: 16px;
            box-shadow: 0 1px 3px rgba(15,32,54,.04), 0 1px 2px rgba(15,32,54,.02);
            display: flex; flex-direction: column; min-height: calc(100vh - 64px); padding: 28px 32px;
        }

        .consulta-header { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 16px; padding-bottom: 24px; border-bottom: 1px solid #f1f5f9; }
        .consulta-header h1 { font-size: 24px; font-weight: 700; color: #0f172a; letter-spacing: -0.5px; margin: 0; }
        .consulta-header .badge { display: inline-flex; align-items: center; padding: 4px 10px; border-radius: 9999px; font-size: 12px; font-weight: 600; background: #eff6ff; color: #2563eb; border: 1px solid #dbeafe; }
        .consulta-header p { font-size: 14px; color: #64748b; margin: 8px 0 0; }

        .filters-section { margin: 24px 0; padding: 16px; background: rgba(248,250,252,.7); border: 1px solid #e2e8f0; border-radius: 12px; }
        .filters-row { display: flex; flex-wrap: wrap; align-items: flex-end; gap: 12px; width: 100%; }
        .filter-group { display: flex; flex-direction: column; gap: 6px; flex: 1; min-width: 220px; }
        .filter-group.narrow { min-width: 180px; }
        .filter-group label { display: block; font-size: 12px; font-weight: 700; color: #334155; margin-bottom: 6px; }
        .filter-group select, .filter-group input[type="text"] {
            width: 100%; height: 44px; padding: 0 14px; border: 1px solid #e2e8f0; border-radius: 12px;
            background: #fff; color: #1e293b; font: inherit; font-size: 13px; font-weight: 500; outline: none;
            box-shadow: 0 1px 2px rgba(15,23,42,.04);
        }
        .filter-group select:focus, .filter-group input:focus { border-color: #2563eb; box-shadow: 0 0 0 3px rgba(37,99,235,.1); }
        .filter-group select { cursor: pointer; appearance: none; background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2394a3b8' stroke-width='2'%3E%3Cpath d='M6 9l6 6 6-6'/%3E%3C/svg%3E"); background-repeat: no-repeat; background-position: right 12px center; padding-right: 32px; }

        .date-button {
            width: 100%; height: 44px; display: flex; align-items: center; justify-content: space-between;
            padding: 0 14px; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px;
            cursor: pointer; transition: all 0.2s; text-align: left; box-shadow: 0 1px 2px rgba(15,23,42,.04);
        }
        .date-button:hover { border-color: #60a5fa; }
        .date-button:focus { outline: none; border-color: #2563eb; box-shadow: 0 0 0 3px rgba(37,99,235,.1); }
        .date-button .date-left { display: flex; align-items: center; gap: 10px; min-width: 0; }
        .date-button .date-icon {
            width: 28px; height: 28px; display: flex; align-items: center; justify-content: center;
            border-radius: 8px; background: #eff6ff; color: #2563eb; flex-shrink: 0;
            transition: background 0.2s, color 0.2s;
        }
        .date-button:hover .date-icon { background: #2563eb; color: #fff; }
        .date-button .date-icon svg { width: 16px; height: 16px; }
        .date-button .date-text { font-size: 12px; font-weight: 700; color: #0f172a; }
        .date-button .date-year { font-size: 11px; color: #94a3b8; font-weight: 500; margin-left: 4px; }
        .date-button .date-right { display: flex; align-items: center; gap: 6px; flex-shrink: 0; }
        .date-button .nights-badge {
            padding: 2px 8px; border-radius: 6px; background: #eff6ff; color: #1d4ed8;
            font-size: 11px; font-weight: 600; border: 1px solid #dbeafe;
        }
        .date-button .chevron { width: 14px; height: 14px; color: #94a3b8; }

        .filter-actions { display: flex; align-items: flex-end; gap: 8px; }
        .btn-buscar {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            height: 44px; padding: 0 18px; background: #2563eb; color: #fff;
            font-size: 13px; font-weight: 700; border: 0; border-radius: 12px; cursor: pointer;
            box-shadow: 0 2px 4px rgba(37,99,235,.15); transition: background 0.15s;
        }
        .btn-buscar:hover { background: #1d4ed8; }
        .btn-buscar svg { width: 16px; height: 16px; }
        .btn-limpiar {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            height: 44px; padding: 0 18px; background: #fff; color: #475569;
            font-size: 13px; font-weight: 700; border: 1px solid #e2e8f0; border-radius: 12px;
            cursor: pointer; transition: background 0.15s;
        }
        .btn-limpiar:hover { background: #f8fafc; }
        .btn-limpiar svg { width: 16px; height: 16px; }

        .results-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; }
        .results-header h2 { font-size: 16px; font-weight: 700; color: #0f172a; margin: 0; }
        .results-count { font-size: 12px; font-weight: 500; color: #64748b; }

        .rooms-grid { display: grid; grid-template-columns: repeat(1, 1fr); gap: 24px; }
        @media (min-width: 768px) { .rooms-grid { grid-template-columns: repeat(2, 1fr); } }
        @media (min-width: 1024px) { .rooms-grid { grid-template-columns: repeat(4, 1fr); } }

        .room-card {
            display: flex; flex-direction: column; background: #fff;
            border: 1px solid rgba(226,232,240,.9); border-radius: 16px; overflow: hidden;
            transition: box-shadow 0.2s, border-color 0.2s;
        }
        .room-card:hover { box-shadow: 0 10px 15px -3px rgba(0,0,0,.1), 0 4px 6px -2px rgba(0,0,0,.05); border-color: #bfdbfe; }

        .room-image { position: relative; height: 192px; width: 100%; background: #f1f5f9; overflow: hidden; }
        .room-image img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.3s; }
        .room-card:hover .room-image img { transform: scale(1.05); }
        .room-image .placeholder-img {
            width: 100%; height: 100%; display: flex; align-items: center; justify-content: center;
            background: linear-gradient(135deg, #f1f5f9, #e2e8f0); color: #94a3b8;
        }
        .room-image .placeholder-img svg { width: 64px; height: 64px; }
        .room-badge-status {
            position: absolute; top: 12px; right: 12px;
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 10px; border-radius: 9999px; font-size: 12px; font-weight: 600;
            background: rgba(255,255,255,.95); color: #047857; border: 1px solid #a7f3d0;
            box-shadow: 0 1px 3px rgba(0,0,0,.08); backdrop-filter: blur(4px);
        }
        .room-badge-status .pulse-dot {
            width: 8px; height: 8px; border-radius: 50%; background: #10b981;
            animation: pulse-anim 2s infinite;
        }
        @keyframes pulse-anim { 0%, 100% { opacity: 1; } 50% { opacity: .5; } }
        .room-badge-floor {
            position: absolute; bottom: 12px; left: 12px; display: flex; align-items: center; gap: 6px;
        }
        .room-badge-floor span {
            font-size: 11px; font-weight: 700; padding: 2px 8px; border-radius: 6px;
            backdrop-filter: blur(4px);
        }
        .floor-tag { background: rgba(15,23,42,.8); color: #fff; }
        .premium-tag { background: #2563eb; color: #fff; }

        .room-body { padding: 20px; flex: 1; display: flex; flex-direction: column; }
        .room-top { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 4px; }
        .room-number { font-size: 16px; font-weight: 700; color: #0f172a; white-space: nowrap; }
        .room-guests {
            display: inline-flex; align-items: center; gap: 4px;
            padding: 4px 8px; background: #f8fafc; border: 1px solid rgba(226,232,240,.7);
            border-radius: 8px; font-size: 12px; font-weight: 600; color: #475569;
        }
        .room-guests svg { width: 14px; height: 14px; color: #64748b; }
        .extra-badge {
            display: inline-flex; align-items: center; margin-left: 6px;
            padding: 3px 8px; border-radius: 9999px;
            background: #fef2f2; color: #dc2626; border: 1px solid #fecaca;
            font-size: 11px; font-weight: 800; white-space: nowrap;
        }
        .room-type { font-size: 12px; font-weight: 600; color: #2563eb; margin-bottom: 14px; }
        .room-amenities {
            display: flex; flex-wrap: wrap; gap: 6px;
            padding-top: 14px; border-top: 1px solid #f1f5f9; margin-bottom: 14px;
        }
        .amenity-pill {
            display: inline-flex; align-items: center; gap: 4px;
            padding: 4px 8px; background: #f8fafc; border: 1px solid rgba(226,232,240,.7);
            border-radius: 6px; font-size: 11px; font-weight: 500; color: #475569;
        }
        .amenity-pill svg { width: 12px; height: 12px; color: #2563eb; flex-shrink: 0; }
        .room-footer {
            display: flex; align-items: flex-end; justify-content: space-between; gap: 12px;
            margin-top: auto; padding-top: 14px; border-top: 1px solid #f1f5f9;
        }
        .room-price { font-size: 22px; font-weight: 800; color: #0f172a; }
        .room-price small { font-size: 12px; font-weight: 500; color: #64748b; margin-left: 4px; }
        .room-book {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            padding: 8px 16px; background: #2563eb; color: #fff;
            font-size: 12px; font-weight: 700; border: 0; border-radius: 8px;
            cursor: pointer; text-decoration: none; transition: background 0.15s;
        }
        .room-book:hover { background: #1d4ed8; }

        .empty-state { grid-column: 1 / -1; display: flex; flex-direction: column; align-items: center; justify-content: center; min-height: 320px; gap: 12px; }
        .empty-icon { width: 64px; height: 64px; display: flex; align-items: center; justify-content: center; border-radius: 50%; background: #f1f5f9; color: #94a3b8; }
        .empty-icon svg { width: 32px; height: 32px; }
        .empty-title { margin: 0; color: #64748b; font-size: 14px; font-weight: 700; text-align: center; }

        .consulta-footer {
            display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 16px;
            padding-top: 24px; margin-top: 32px; border-top: 1px solid #f1f5f9;
            font-size: 12px; color: #64748b;
        }
        .consulta-footer strong { color: #0f172a; font-weight: 600; }
        .footer-right { display: flex; align-items: center; gap: 16px; }
        .per-page { display: flex; align-items: center; gap: 8px; }
        .per-page strong { background: #f1f5f9; padding: 2px 8px; border-radius: 4px; font-weight: 600; color: #1e293b; }
        .pagination { display: flex; align-items: center; gap: 4px; }
        .page-btn {
            width: 32px; height: 32px; display: flex; align-items: center; justify-content: center;
            border: 1px solid #e2e8f0; border-radius: 8px; background: #fff; color: #475569; cursor: pointer;
        }
        .page-btn:disabled { color: #cbd5e1; cursor: not-allowed; }
        .page-btn svg { width: 16px; height: 16px; }
        .page-current {
            width: 32px; height: 32px; display: flex; align-items: center; justify-content: center;
            background: #2563eb; color: #fff; border-radius: 8px; font-weight: 600; font-size: 12px;
        }

        @media (max-width: 1180px) { .app { grid-template-columns: 1fr; } .sidebar { min-height: auto; } }
        @media (max-width: 720px) { .consulta-surface { padding: 16px; } .consulta-card { padding: 20px 16px; } .filters-row { flex-direction: column; } .rooms-grid { grid-template-columns: 1fr; } }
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
                    <a class="nav-link" href="../Operaciones/CheckIn.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="16" height="16" rx="2.5" /><path d="m8 12 3 3 5-6" /></svg>Check-In / Check-Out</a>
                    <a class="nav-link" href="../Reservas/ConsultarReservas.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="5" width="16" height="16" rx="2" /><path d="M8 3v4" /><path d="M16 3v4" /><path d="M4 10h16" /></svg>Reservas</a>
                    <a class="nav-link" href="../Habitaciones/GestionHabitaciones.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 19V9" /><path d="M21 19v-6a3 3 0 0 0-3-3H9" /><path d="M3 13h18" /><path d="M7 13V9h2" /><path d="M3 19h18" /></svg>Habitaciones</a>
                    <div class="nav-group-title">Gestión y servicios</div>
                    <a class="nav-link" href="../Clientes/GestionClientes.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg>Clientes</a>
                    <a class="nav-link" href="../Servicios/GestionServicios.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M5 19V8l7-4 7 4v11" /><path d="M9 19v-6h6v6" /></svg>Servicios</a>
                    <a class="nav-link" href="../Pagos/RegistrarPago.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="6" width="18" height="12" rx="2" /><path d="M3 11h18" /><path d="M7 15h4" /></svg>Pagos</a>
                    <div class="nav-group-title">Administración y reportes</div>
                    <a aria-current="page" class="nav-link active" href="ConsultaDisponibilidad.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>Consultas</a>
                    <a class="nav-link" href="../Reportes/ReporteOcupacion.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M7 16v-5" /><path d="M12 16V7" /><path d="M17 16v-3" /></svg>Reportes</a>
                    <a class="nav-link" href="../Seguridad/RegistroUsuario.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="10" cy="8" r="4" /><path d="M4 21a6 6 0 0 1 12 0" /><path d="M19 8v6" /><path d="M22 11h-6" /></svg>Usuarios</a>
                </nav>
                <div class="sidebar-footer">
                    <div class="user-mini">
                        <div class="avatar"><asp:Literal ID="ltlAvatar" runat="server" /></div>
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
                <asp:Label ID="lblError" runat="server" CssClass="error" Visible="false" />

                <div class="consulta-surface">
                    <div class="consulta-card">
                        <!-- Header -->
                        <header class="consulta-header">
                            <div>
                                <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap;">
                                    <h1>Consultas de Disponibilidad</h1>
                                    <span class="badge"><asp:Literal ID="ltlContador" runat="server" /></span>
                                </div>
                                <p>Verifique en tiempo real habitaciones libres, tarifas por noche y capacidad para fechas seleccionadas.</p>
                            </div>
                        </header>

                        <!-- Filters -->
                        <section class="filters-section">
                            <div class="filters-row">
                                <!-- Fechas -->
                                <div class="filter-group">
                                    <label>Fechas de estadía</label>
                                    <div class="rango-fechas" data-start-input="<%= txtFechaEntrada.ClientID %>" data-end-input="<%= txtFechaSalida.ClientID %>">
                                        <button class="date-button rango-fechas-boton" type="button">
                                            <div class="date-left">
                                                <div class="date-icon">
                                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>
                                                </div>
                                                <div>
                                                    <span class="rango-fechas-resumen date-text">Seleccionar fechas</span>
                                                </div>
                                            </div>
                                            <div class="date-right">
                                                <svg class="chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M19 9l-7 7-7-7" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>
                                            </div>
                                        </button>
                                        <div class="rango-fechas-popover">
                                            <div class="rango-fechas-cabecera">
                                                <button type="button" class="rango-fechas-nav rango-fechas-prev">&#8249;</button>
                                                <span class="rango-fechas-mes"></span>
                                                <button type="button" class="rango-fechas-nav rango-fechas-next">&#8250;</button>
                                            </div>
                                            <div class="rango-fechas-grid"></div>
                                            <div class="rango-fechas-acciones">
                                                <button type="button" class="rango-fechas-cancelar">Cancelar</button>
                                                <button type="button" class="rango-fechas-aplicar">Aplicar rango</button>
                                            </div>
                                        </div>
                                    </div>
                                    <asp:TextBox ID="txtFechaEntrada" runat="server" TextMode="Date" CssClass="date-range-source" style="display:none;" />
                                    <asp:TextBox ID="txtFechaSalida" runat="server" TextMode="Date" CssClass="date-range-source" style="display:none;" />
                                </div>
                                <!-- Huespedes -->
                                <div class="filter-group narrow">
                                    <label>Huéspedes</label>
                                    <asp:TextBox ID="txtHuespedes" runat="server" data-only-digits="true" />
                                </div>
                                <!-- Tipo habitacion -->
                                <div class="filter-group narrow">
                                    <label for="tipoHabitacionFiltro">Tipo de habitación</label>
                                    <asp:DropDownList ID="tipoHabitacionFiltro" ClientIDMode="Static" runat="server">
                                        <asp:ListItem Value="" Text="Todas las categorías" />
                                        <asp:ListItem Value="Sencilla" Text="Sencilla" />
                                        <asp:ListItem Value="Doble" Text="Doble" />
                                        <asp:ListItem Value="Suite" Text="Suite" />
                                        <asp:ListItem Value="Familiar" Text="Familiar" />
                                    </asp:DropDownList>
                                </div>
                                <!-- Botones -->
                                <div class="filter-actions">
                                    <asp:LinkButton ID="btnBuscar" runat="server" CssClass="btn-buscar" OnClick="BtnBuscar_Click">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>
                                        Buscar
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnLimpiar" runat="server" CssClass="btn-limpiar" OnClick="BtnLimpiar_Click" CausesValidation="false">
                                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M15 3h4a2 2 0 012 2v14a2 2 0 01-2 2h-4M10 17l5-5-5-5M15 12H3" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>
                                        Limpiar
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </section>

                        <!-- Results Header -->
                        <div class="results-header">
                            <h2>Resultados de disponibilidad</h2>
                            <span class="results-count">Mostrando <asp:Literal ID="ltlMostrando" runat="server" /> opciones en tiempo real</span>
                        </div>

                        <!-- Room Cards Grid -->
                        <section class="rooms-grid">
                            <asp:Literal ID="ltlHabitaciones" runat="server" />
                        </section>
                    </div>

                    <!-- Footer Pagination -->
                    <footer class="consulta-footer">
                        <div>
                            Mostrando <strong>1</strong> a <strong><asp:Literal ID="ltlTotalHabitaciones" runat="server" /></strong> de <strong><asp:Literal ID="ltlTotalHabitaciones2" runat="server" /></strong> habitaciones disponibles
                        </div>
                        <div class="footer-right">
                            <div class="per-page">
                                <span>Resultados por página:</span>
                                <strong>8</strong>
                            </div>
                            <div class="pagination">
                                <button class="page-btn" disabled>
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M15 19l-7-7 7-7" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>
                                </button>
                                <span class="page-current">1</span>
                                <button class="page-btn" disabled>
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9 5l7 7-7 7" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>
                                </button>
                            </div>
                        </div>
                    </footer>
                </div>
            </main>
        </div>
    <script src="../../Scripts/validaciones-formularios.js"></script>
    <script src="../../Scripts/rango-fechas.js?v=4"></script>
            <script>
        (function () {
            var filtro = document.getElementById('tipoHabitacionFiltro');
            var cards = function () { return Array.prototype.slice.call(document.querySelectorAll('.rooms-grid .room-card')); };
            function filtrar() {
                if (!filtro) return;
                var valor = filtro.value.toLowerCase();
                var visibles = 0;
                cards().forEach(function (card) { var coincide = !valor || card.textContent.toLowerCase().indexOf(valor) >= 0; card.hidden = !coincide; if (coincide) visibles++; });
                var span = document.querySelector('.results-count');
                if (span) span.textContent = 'Mostrando ' + visibles + ' opciones en tiempo real';
            }
            if (filtro) filtro.addEventListener('change', filtrar);
            document.addEventListener('DOMContentLoaded', filtrar);
        })();
    </script>
    <script src="../../Scripts/hotel-design.js"></script>
    </form>
</body>
</html>
