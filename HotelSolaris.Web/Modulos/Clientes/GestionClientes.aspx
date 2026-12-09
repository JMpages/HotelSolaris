<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="GestionClientes.aspx.vb" Inherits="HotelSolaris.Web.GestionClientes" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Clientes</title>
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

        .clientes-container { flex: 1; padding: 24px 32px 32px; }

        .clientes-card {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 16px;
            box-shadow: 0 1px 3px rgba(15, 32, 54, .04), 0 1px 2px rgba(15, 32, 54, .02);
            display: flex; flex-direction: column;
            min-height: calc(100vh - 64px);
            overflow: hidden;
        }

        /* Header */
        .card-header {
            padding: 24px 32px;
            border-bottom: 1px solid #f1f5f9;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 16px;
        }
        .header-left h1 { font-size: 24px; font-weight: 700; color: #0f172a; letter-spacing: -0.5px; margin: 0; }
        .badge-count {
            display: inline-flex; align-items: center;
            padding: 4px 12px; border-radius: 9999px;
            font-size: 12px; font-weight: 600;
            background: #eff6ff; color: #1d4ed8;
            border: 1px solid #dbeafe;
        }
        .header-desc { font-size: 14px; color: #64748b; margin: 8px 0 0; }
        .header-actions { display: flex; align-items: center; gap: 10px; }
        .btn-header {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 10px 18px; font-size: 14px; font-weight: 600;
            border: 0; border-radius: 8px; cursor: pointer;
            transition: all 0.15s;
        }
        .btn-header.secondary { background: #f1f5f9; color: #475569; }
        .btn-header.secondary:hover { background: #e2e8f0; }
        .btn-header.primary { background: #2563eb; color: #fff; }
        .btn-header.primary:hover { background: #1d4ed8; }
        .btn-header svg { width: 16px; height: 16px; }

        /* Toolbar */
        .toolbar-row {
            padding: 16px 32px;
            background: #f8fafc80;
            border-bottom: 1px solid #f1f5f9;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
        }
        .search-wrap { position: relative; flex: 1; min-width: 280px; max-width: 480px; }
        .search-wrap svg.icon {
            position: absolute; left: 14px; top: 50%; transform: translateY(-50%);
            width: 16px; height: 16px; color: #94a3b8;
        }
        .search-wrap input {
            width: 100%; padding: 10px 40px 10px 40px;
            font-size: 14px; border: 1px solid #e2e8f0;
            border-radius: 8px; background: #fff;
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
        .filter-group { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
        .filter-select {
            padding: 8px 32px 8px 12px; font-size: 13px; font-weight: 500;
            color: #475569; background: #fff;
            border: 1px solid #e2e8f0; border-radius: 8px;
            cursor: pointer; outline: none;
            appearance: none; -webkit-appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2'%3E%3Cpath d='M6 9l6 6 6-6'/%3E%3C/svg%3E");
            background-repeat: no-repeat; background-position: right 8px center;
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

        .customer-cell { display: flex; align-items: center; gap: 12px; }
        .customer-avatar {
            width: 36px; height: 36px; border-radius: 50%;
            display: grid; place-items: center;
            font-size: 12px; font-weight: 700; flex-shrink: 0;
        }
        .customer-info { display: flex; flex-direction: column; }
        .customer-name { font-weight: 600; color: #0f172a; transition: color 0.15s; }
        .table-area tbody tr:hover .customer-name { color: #2563eb; }
        .customer-type { font-size: 11px; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.05em; }

        .doc-badge {
            display: inline-flex; align-items: center;
            padding: 4px 10px; background: #f1f5f9;
            border-radius: 6px; font-size: 12px; font-weight: 600;
            color: #1e293b;
        }

        .phone-cell { display: flex; align-items: center; gap: 6px; color: #64748b; }
        .phone-cell svg { width: 16px; height: 16px; color: #94a3b8; }

        .email-cell { color: #64748b; }

        .actions-cell { display: flex; align-items: center; gap: 4px; }
        .action-btn {
            width: 32px; height: 32px;
            display: grid; place-items: center;
            border: 0; border-radius: 8px; background: transparent;
            color: #94a3b8; cursor: pointer;
            transition: all 0.15s;
        }
        .action-btn.view:hover { background: #eff6ff; color: #2563eb; }
        .action-btn.edit:hover { background: #f1f5f9; color: #1e293b; }
        .action-btn.delete:hover { background: #fef2f2; color: #ef4444; }
        .action-btn svg { width: 18px; height: 18px; }

        /* Empty State */
        .empty-state { padding: 64px 20px; text-align: center; }
        .empty-state .empty-icon {
            width: 48px; height: 48px; border-radius: 50%;
            background: #f1f5f9; display: grid; place-items: center;
            margin: 0 auto 12px; color: #94a3b8;
        }
        .empty-state .empty-icon svg { width: 24px; height: 24px; }
        .empty-state .empty-title { font-size: 14px; font-weight: 600; color: #334155; margin: 0; }
        .empty-state .empty-desc { font-size: 12px; color: #94a3b8; margin: 6px 0 16px; }

        /* Footer */
        .card-footer {
            padding: 16px 32px;
            border-top: 1px solid #f1f5f9;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
            background: #f8fafc80;
            font-size: 12px; color: #64748b;
        }
        .pagination { display: flex; align-items: center; gap: 4px; }
        .page-btn {
            width: 36px; height: 36px;
            display: grid; place-items: center;
            border: 0; border-radius: 8px;
            background: #f1f5f9; color: #94a3b8; cursor: pointer;
            font-size: 14px;
        }
        .page-btn:disabled { cursor: default; opacity: 0.5; }
        .page-current {
            min-width: 36px; height: 36px;
            display: grid; place-items: center;
            background: #2563eb; color: #fff;
            border-radius: 8px; font-weight: 700; font-size: 12px;
            padding: 0 8px;
        }

        /* Responsive */
        @media (max-width: 1180px) {
            .app { grid-template-columns: 1fr; }
            .sidebar { min-height: auto; }
        }
        @media (max-width: 720px) {
            .clientes-container { padding: 16px; }
            .card-header { padding: 20px 16px; }
            .toolbar-row { padding: 12px 16px; }
            .toolbar-row { flex-direction: column; align-items: stretch; }
            .search-wrap { max-width: 100%; }
            .card-footer { padding: 16px; }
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
                    <a class="nav-link" href="../Reservas/ConsultarReservas.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="5" width="16" height="16" rx="2" /><path d="M8 3v4" /><path d="M16 3v4" /><path d="M4 10h16" /></svg>Reservas</a>
                    <a class="nav-link" href="../Habitaciones/GestionHabitaciones.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 19V9" /><path d="M21 19v-6a3 3 0 0 0-3-3H9" /><path d="M3 13h18" /><path d="M7 13V9h2" /><path d="M3 19h18" /></svg>Habitaciones</a>
                    <div class="nav-group-title">Gestión y servicios</div>
                    <a aria-current="page" class="nav-link active" href="GestionClientes.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg>Clientes</a>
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
                <asp:HiddenField ID="hdnClienteEliminar" runat="server" />
                <asp:LinkButton ID="btnEliminarCliente" runat="server" OnClick="BtnEliminarCliente_Click" Style="display:none" />

                <div class="clientes-container">
                    <div class="clientes-card">
                        <!-- Header -->
                        <div class="card-header">
                            <div class="header-left">
                                <div style="display:flex;align-items:center;gap:12px;flex-wrap:wrap;">
                                    <h1>Clientes</h1>
                                    <span class="badge-count"><asp:Literal ID="ltlTotalClientes" runat="server" /></span>
                                </div>
                                <p class="header-desc">Directorio de huéspedes, información de contacto y documentación personal.</p>
                            </div>
                            <div class="header-actions">
                                <a class="btn-header primary" href="NuevoCliente.aspx">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M12 4v16M4 12h16" /></svg>
                                    + Nuevo cliente
                                </a>
                            </div>
                        </div>

                        <!-- Toolbar -->
                        <div class="toolbar-row">
                            <div class="search-wrap">
                                <svg class="icon" aria-hidden="true" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>
                                <input id="clientSearchInput" type="search" placeholder="Buscar cliente por nombre, documento o correo..." />
                            </div>
                            <div class="filter-group"><select class="filter-select" id="filtroEstancia" aria-label="Filtrar clientes por estancia"><option value="">Todos los clientes</option><option value="hoy">Hospedados hoy</option></select></div>
                        </div>

                        <!-- Table -->
                        <div class="table-area">
                            <table id="tablaClientes">
                                <thead>
                                    <tr>
                                        <th>NOMBRE COMPLETO</th>
                                        <th>DOCUMENTO</th>
                                        <th>TELÉFONO</th>
                                        <th>CORREO ELECTRÓNICO</th>
                                        <th style="text-align:right;">ACCIONES</th>
                                    </tr>
                                </thead>
                                <tbody id="clientsTableBody">
                                    <asp:Literal ID="ltlClientes" runat="server" />
                                </tbody>
                            </table>
                        </div>

                        <!-- Footer -->
                        <div class="card-footer">
                            <div>
                                <span>Mostrando <strong><asp:Literal ID="ltlResumenClientes" runat="server" /></strong> clientes</span>
                                <div style="display:flex;align-items:center;gap:8px;margin-left:16px;padding-left:16px;border-left:1px solid #e2e8f0;">
                                    <span style="color:#94a3b8;">Filas por página:</span>
                                    <select class="filter-select" style="padding:4px 24px 4px 8px;font-size:11px;">
                                        <option>10</option>
                                        <option>25</option>
                                        <option>50</option>
                                    </select>
                                </div>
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
            </main>
        </div>
    </form>
    <script src="../../Scripts/confirmacion-modal.js"></script>
    <script>
        function confirmarEliminarCliente(idCliente, nombreCliente) {
            HotelSolarisConfirm.open({
                title: 'Eliminar cliente',
                message: '¿Desea eliminar este cliente?',
                itemName: nombreCliente,
                confirmText: 'Eliminar',
                onConfirm: function () {
                    document.getElementById('<%= hdnClienteEliminar.ClientID %>').value = idCliente;
                    __doPostBack('<%= btnEliminarCliente.UniqueID %>', '');
                }
            });
            return false;
        }
    </script>
    <script src="../../Scripts/hotel-design.js"></script>
    <script src="../../Scripts/listas-filtros.js?v=20260923-4"></script>
</body>
</html>
