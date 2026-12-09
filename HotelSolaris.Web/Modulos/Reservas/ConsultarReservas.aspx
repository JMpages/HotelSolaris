<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="ConsultarReservas.aspx.vb" Inherits="HotelSolaris.Web.ConsultarReservas" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Reservas</title>
    <link href="../../Content/confirmacion-modal.css" rel="stylesheet" />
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
            display: flex; align-items: center; gap: 15px;
            padding: 6px 12px 16px;
            border-bottom: 1px solid rgba(255,255,255,.14);
        }
        .brand-logo {
            width: 76px; height: 68px; object-fit: contain;
            filter: brightness(0) invert(1);
        }
        .brand-title { font-size: 19px; font-weight: 800; color: #fff; }
        .nav-title {
            padding: 18px 12px 9px; color: #b7c8dc;
            font-size: 13px; font-weight: 800; text-transform: uppercase;
        }
        .nav-list { display: flex; flex-direction: column; gap: 5px; }
        .nav-link, .logout-button {
            width: 100%; min-height: 39px;
            display: flex; align-items: center; gap: 12px;
            border: 0; border-radius: 8px; padding: 0 14px;
            background: transparent; color: #e1ecf8;
            font-family: inherit; font-size: 14px; font-weight: 800;
            text-align: left; text-decoration: none; cursor: pointer;
        }
        .nav-link svg, .logout-button svg {
            width: 23px; height: 23px; stroke-width: 2.2;
            stroke-linecap: round; stroke-linejoin: round;
        }
        .nav-link.active, .nav-link:hover { background: var(--active); color: #fff; }
        .logout-button { color: #fca5a5; }
        .logout-button:hover { background: rgba(239,68,68,.15); color: #fecaca; }
        .sidebar-footer { margin-top: auto; padding-top: 12px; }
        .user-mini {
            display: grid; grid-template-columns: 46px 1fr;
            align-items: center; gap: 12px; padding: 10px 12px;
            border-top: 1px solid rgba(255,255,255,.14);
        }
        .avatar {
            width: 46px; height: 46px; border-radius: 50%;
            display: grid; place-items: center;
            background: linear-gradient(135deg, #2563eb, #0f766e); color: #fff;
        }
        .avatar svg { width: 26px; height: 26px; stroke-width: 2.2; }
        .user-name { display: block; color: #fff; font-size: 14px; font-weight: 800; }
        .user-role { display: block; margin-top: 2px; color: #bfd0e2; font-size: 12px; font-weight: 700; }

        /* ===== MAIN CONTENT ===== */
        .main { min-width: 0; min-height: 100vh; display: flex; flex-direction: column; }

        .error {
            display: block; margin: 16px 32px 0;
            color: #b42318; font-size: 14px; font-weight: 800;
        }

        .reservas-container { flex: 1; padding: 24px 32px 32px; }

        .reservas-card {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 16px;
            box-shadow: 0 1px 3px rgba(15, 32, 54, .04), 0 1px 2px rgba(15, 32, 54, .02);
            display: flex; flex-direction: column;
            min-height: calc(100vh - 64px);
        }

        /* Header */
        .card-header {
            padding: 24px 32px;
            border-bottom: 1px solid #f1f5f9;
            display: flex; flex-direction: column; gap: 20px;
        }
        .header-row {
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 16px;
        }
        .header-left h1 {
            font-size: 24px; font-weight: 700;
            color: #0f172a; letter-spacing: -0.5px; margin: 0;
        }
        .header-badges {
            display: flex; align-items: center; gap: 10px;
            flex-wrap: wrap; margin-top: 8px;
        }
        .badge-count {
            display: inline-flex; align-items: center;
            padding: 4px 12px; border-radius: 9999px;
            font-size: 12px; font-weight: 600;
            background: #eff6ff; color: #1d4ed8;
            border: 1px solid #dbeafe;
        }
        .header-desc {
            font-size: 14px; color: #64748b; margin: 0;
        }
        .btn-nueva {
            display: inline-flex; align-items: center; gap: 8px;
            padding: 10px 20px; background: #2563eb; color: #fff;
            font-size: 14px; font-weight: 600; border: 0;
            border-radius: 10px; cursor: pointer; text-decoration: none;
            box-shadow: 0 2px 4px rgba(37, 99, 235, .15);
        }
        .btn-nueva:hover { background: #1d4ed8; }
        .btn-nueva svg { width: 16px; height: 16px; stroke-width: 2.5; }

        /* Toolbar */
        .toolbar-row {
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
        }
        .search-wrap {
            position: relative; flex: 1; min-width: 240px; max-width: 400px;
        }
        .search-wrap svg.icon {
            position: absolute; left: 14px; top: 50%; transform: translateY(-50%);
            width: 16px; height: 16px; color: #94a3b8;
        }
        .search-wrap input {
            width: 100%; padding: 10px 40px 10px 40px;
            font-size: 14px; border: 1px solid #e2e8f0;
            border-radius: 10px; background: #f8fafc;
            transition: all 0.15s; outline: none;
        }
        .search-wrap input:focus {
            background: #fff; border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, .1);
        }
        .search-wrap .kbd {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            padding: 2px 6px; font-size: 10px; font-weight: 600;
            color: #94a3b8; background: #fff;
            border: 1px solid #e2e8f0; border-radius: 4px;
        }
        .filter-group { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
        .filter-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 14px; font-size: 12px; font-weight: 500;
            color: #475569; background: #f1f5f9; border: 0;
            border-radius: 8px; cursor: pointer;
            transition: background 0.15s;
        }
        .filter-btn:hover { background: #e2e8f0; }
        .filter-btn svg { width: 14px; height: 14px; color: #64748b; }

        /* Table */
        .table-area { flex: 1; overflow-x: auto; }
        .table-area table {
            width: 100%; border-collapse: collapse;
            min-width: 960px;
        }
        .table-area thead tr {
            background: #f8fafc; border-bottom: 1px solid #f1f5f9;
        }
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

        .customer-cell {
            display: flex; align-items: center; gap: 10px;
        }
        .customer-avatar {
            width: 32px; height: 32px; border-radius: 50%;
            display: grid; place-items: center;
            font-size: 11px; font-weight: 700; flex-shrink: 0;
        }
        .customer-info { display: flex; flex-direction: column; }
        .customer-name { font-weight: 600; color: #0f172a; }
        .customer-type { font-size: 11px; color: #94a3b8; }

        .room-badge {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 10px; background: #f1f5f9;
            border-radius: 6px; font-size: 12px; font-weight: 600;
            color: #1e293b;
        }
        .room-badge svg { width: 14px; height: 14px; color: #64748b; }
        .room-type { color: #94a3b8; font-weight: 400; }

        .date-cell {
            font-size: 12px; color: #475569;
            white-space: nowrap; font-weight: 500;
        }

        .huespedes-cell {
            display: inline-flex; align-items: center; justify-content: center;
            width: 24px; height: 24px; border-radius: 50%;
            background: #f1f5f9; font-size: 12px; font-weight: 600; color: #1e293b;
        }

        .total-cell {
            font-size: 14px; font-weight: 700; color: #0f172a;
            text-align: right;
        }

        .badge-status {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 12px; border-radius: 9999px;
            font-size: 11px; font-weight: 600;
        }
        .badge-status .dot {
            width: 6px; height: 6px; border-radius: 50%;
        }
        .badge-status.confirmada { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .badge-status.confirmada .dot { background: #10b981; }
        .badge-status.pendiente { background: #fffbeb; color: #92400e; border: 1px solid #fde68a; }
        .badge-status.pendiente .dot { background: #f59e0b; }
        .badge-status.curso { background: #eff6ff; color: #1e40af; border: 1px solid #bfdbfe; }
        .badge-status.curso .dot { background: #2563eb; }
        .badge-status.cancelada { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }
        .badge-status.cancelada .dot { background: #ef4444; }
        .badge-status.finalizada { background: #f1f5f9; color: #475569; border: 1px solid #e2e8f0; }
        .badge-status.finalizada .dot { background: #94a3b8; }

        .actions-cell {
            display: flex; align-items: center; gap: 4px; justify-content: flex-end;
        }
        .action-btn {
            width: 32px; height: 32px;
            display: grid; place-items: center;
            border: 0; border-radius: 8px; background: transparent;
            color: #94a3b8; cursor: pointer;
            transition: all 0.15s;
        }
        .action-btn:hover { background: #eff6ff; color: #2563eb; }
        .action-btn.delete:hover { background: #fef2f2; color: #ef4444; }
        .action-btn svg { width: 16px; height: 16px; }

        /* Empty State */
        .empty-state {
            padding: 64px 20px; text-align: center;
        }
        .empty-state .empty-icon {
            width: 48px; height: 48px; border-radius: 50%;
            background: #f1f5f9; display: grid; place-items: center;
            margin: 0 auto 12px; color: #94a3b8;
        }
        .empty-state .empty-title {
            font-size: 14px; font-weight: 600; color: #334155; margin: 0;
        }
        .empty-state .empty-desc {
            font-size: 12px; color: #94a3b8; margin: 6px 0 16px;
        }
        .btn-empty-action {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 14px; background: #2563eb; color: #fff;
            font-size: 12px; font-weight: 600; border: 0;
            border-radius: 6px; cursor: pointer; text-decoration: none;
        }

        /* Pagination Footer */
        .card-footer {
            margin-top: auto; padding: 16px 32px;
            border-top: 1px solid #f1f5f9;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
            font-size: 12px; color: #64748b;
        }
        .page-size-select {
            padding: 4px 8px; border: 1px solid #e2e8f0;
            border-radius: 6px; font-size: 12px; color: #334155;
            background: #f8fafc;
        }
        .pagination {
            display: flex; align-items: center; gap: 4px;
        }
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

        /* Responsive */
        @media (max-width: 1180px) {
            .app { grid-template-columns: 1fr; }
            .sidebar { min-height: auto; }
        }
        @media (max-width: 720px) {
            .reservas-container { padding: 16px; }
            .card-header { padding: 20px 16px; }
            .toolbar-row { flex-direction: column; align-items: stretch; }
            .search-wrap { max-width: 100%; }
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
                    <a class="nav-link" href="../Operaciones/CheckIn.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="16" height="16" rx="2.5" /><path d="m8 12 3 3 5-6" /></svg>Check-In / Check-Out</a>
                    <a aria-current="page" class="nav-link active" href="ConsultarReservas.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="5" width="16" height="16" rx="2" /><path d="M8 3v4" /><path d="M16 3v4" /><path d="M4 10h16" /></svg>Reservas</a>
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
                <asp:Label ID="lblError" runat="server" CssClass="error" />
                <asp:HiddenField ID="hdnReservaEliminar" runat="server" />
                <asp:LinkButton ID="btnEliminarReserva" runat="server" OnClick="BtnEliminarReserva_Click" Style="display:none" />

                <div class="reservas-container">
                    <div class="reservas-card">
                        <!-- Header -->
                        <div class="card-header">
                            <div class="header-row">
                                <div class="header-left">
                                    <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap;">
                                        <h1>Reservas</h1>
                                        <span class="badge-count"><asp:Literal ID="ltlResumenReservas" runat="server" /></span>
                                    </div>
                                    <p class="header-desc">Gestione y supervise las estancias, llegadas y salidas de huéspedes.</p>
                                </div>
                                <a class="btn-nueva" href="CrearReserva.aspx">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M12 4v16" /><path d="M4 12h16" /></svg>
                                    Nueva reserva
                                </a>
                            </div>

                            <!-- Toolbar -->
                            <div class="toolbar-row">
                                <div class="search-wrap">
                                    <svg class="icon" aria-hidden="true" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>
                                    <input id="txtBuscarReserva" type="search" placeholder="Buscar por cliente o habitación..." />
                                    
                                </div>
                                <div class="filter-group"><select class="filter-select" id="filtroTipo" aria-label="Filtrar por tipo de habitación"><option value="">Todos los tipos</option></select><select class="filter-select" id="filtroEstado" aria-label="Filtrar por estado"><option value="">Todos los estados</option><option value="pendiente">Pendiente</option><option value="confirmada">Confirmada</option><option value="cancelada">Cancelada</option><option value="en curso">En curso</option><option value="finalizada">Finalizada</option></select><button class="filter-btn" type="button" id="limpiarFiltros" title="Limpiar filtros" aria-label="Limpiar filtros"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4v5h5M20 20v-5h-5M5 9a7 7 0 0 1 12-4M19 15a7 7 0 0 1-12 4"/></svg></button></div>
                            </div>
                        </div>

                        <!-- Table -->
                        <div class="table-area">
                            <table id="tablaReservas" data-page-size="7" data-summary-target="resumenReservas" data-item-label="reservas">
                                <thead>
                                    <tr>
                                        <th>Cliente</th>
                                        <th>Habitación</th>
                                        <th>Entrada</th>
                                        <th>Salida</th>
                                        <th style="text-align:center;">Huéspedes</th>
                                        <th style="text-align:right;">Total</th>
                                        <th style="text-align:center;">Estado</th>
                                        <th style="text-align:right;">Acciones</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Literal ID="ltlReservas" runat="server" />
                                </tbody>
                            </table>
                        </div>

                        <!-- Footer -->
                        <div class="card-footer">
                            <div style="display:flex;align-items:center;gap:8px;">
                                <span style="color:#94a3b8;">Mostrando</span>
                                <strong id="showingFrom">1</strong>
                                <span style="color:#94a3b8;">a</span>
                                <strong id="showingTo">1</strong>
                                <span style="color:#94a3b8;">de</span>
                                <strong id="showingTotal">1</strong>
                                <span style="color:#94a3b8;">reservas</span>
                            </div>
                            <div style="display:flex;align-items:center;gap:16px;">
                                <div style="display:flex;align-items:center;gap:6px;">
                                    <span style="color:#94a3b8;">Filas por página:</span>
                                    <select class="page-size-select">
                                        <option>10</option>
                                        <option>25</option>
                                        <option>50</option>
                                    </select>
                                </div>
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
    </form>
    <script src="../../Scripts/confirmacion-modal.js"></script>
    <script>
        function confirmarEliminarReserva(idReserva, detalleReserva) {
            HotelSolarisConfirm.open({
                title: 'Eliminar reserva',
                message: '¿Desea eliminar esta reserva?',
                itemName: detalleReserva,
                confirmText: 'Eliminar',
                onConfirm: function () {
                    document.getElementById('<%= hdnReservaEliminar.ClientID %>').value = idReserva;
                    __doPostBack('<%= btnEliminarReserva.UniqueID %>', '');
                }
            });
            return false;
        }
    </script>
    <script src="../../Scripts/hotel-design.js"></script>
    <script src="../../Scripts/listas-filtros.js"></script>
</body>
</html>
