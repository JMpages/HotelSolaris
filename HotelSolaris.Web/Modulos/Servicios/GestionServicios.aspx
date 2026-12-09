<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="GestionServicios.aspx.vb" Inherits="HotelSolaris.Web.GestionServicios" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Servicios</title>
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

        .servicios-container { flex: 1; padding: 24px 32px 32px; }
        .servicios-card {
            background: #fff; border: 1px solid var(--line); border-radius: 16px;
            box-shadow: 0 1px 3px rgba(15,32,54,.04), 0 1px 2px rgba(15,32,54,.02);
            display: flex; flex-direction: column; min-height: calc(100vh - 64px); padding: 28px 32px;
        }
        .card-header { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 16px; padding-bottom: 24px; border-bottom: 1px solid #f1f5f9; }
        .header-left h1 { font-size: 24px; font-weight: 700; color: #0f172a; letter-spacing: -0.5px; margin: 0; }
        .header-desc { font-size: 14px; color: #64748b; margin: 8px 0 0; }
        .header-actions { display: flex; align-items: center; gap: 12px; }
        .btn-header { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; font-size: 13px; font-weight: 600; border: 0; border-radius: 8px; cursor: pointer; transition: all 0.15s; text-decoration: none; }
        .btn-header.secondary { background: #f1f5f9; color: #475569; }
        .btn-header.secondary:hover { background: #e2e8f0; }
        .btn-header.primary { background: #2563eb; color: #fff; }
        .btn-header.primary:hover { background: #1d4ed8; }
        .btn-header svg { width: 16px; height: 16px; }

        .search-row { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px; padding: 12px; background: #f8fafc; border-radius: 12px; margin-bottom: 20px; }
        .search-wrap { position: relative; flex: 1; min-width: 240px; }
        .search-wrap svg.icon { position: absolute; left: 14px; top: 50%; transform: translateY(-50%); width: 16px; height: 16px; color: #94a3b8; }
        .search-wrap input { width: 100%; padding: 10px 40px 10px 40px; font-size: 14px; border: 1px solid #e2e8f0; border-radius: 10px; background: #fff; transition: all 0.15s; outline: none; }
        .search-wrap input:focus { border-color: #2563eb; box-shadow: 0 0 0 3px rgba(37,99,235,.1); }
        .search-wrap .kbd { position: absolute; right: 12px; top: 50%; transform: translateY(-50%); padding: 2px 6px; font-size: 10px; font-weight: 600; color: #94a3b8; background: #f1f5f9; border: 1px solid #e2e8f0; border-radius: 4px; }
        .search-filters { display: flex; align-items: center; gap: 8px; }
        .filter-select { padding: 8px 12px; font-size: 13px; font-weight: 600; border: 1px solid #e2e8f0; border-radius: 8px; background: #fff; color: #475569; cursor: pointer; }
        .filter-btn { display: inline-flex; align-items: center; gap: 6px; padding: 8px 12px; background: #fff; color: #475569; border: 1px solid #e2e8f0; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer; }
        .filter-btn:hover { background: #f8fafc; }

        .table-area { flex: 1; overflow-x: auto; }
        .table-area table { width: 100%; border-collapse: collapse; min-width: 800px; }
        .table-area thead tr { background: #f8fafc; border-bottom: 1px solid #f1f5f9; }
        .table-area th { padding: 12px 16px; font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: #64748b; text-align: left; }
        .table-area td { padding: 14px 16px; font-size: 13px; font-weight: 500; color: #1e293b; border-bottom: 1px solid #f8fafc; }
        .table-area tbody tr:hover { background: #f8fafc80; }
        .table-area th:first-child, .table-area td:first-child { padding-left: 32px; }

        .badge { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border-radius: 9999px; font-size: 11px; font-weight: 600; }
        .badge.active { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .badge.inactive { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }
        .badge .dot { width: 6px; height: 6px; border-radius: 50%; background: currentColor; }

        .action-cell { text-align: right; }
        .btn-action { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; font-size: 12px; font-weight: 600; border: 0; border-radius: 8px; cursor: pointer; transition: all 0.15s; }
        .btn-action.edit { background: #f1f5f9; color: #475569; }
        .btn-action.edit:hover { background: #e2e8f0; }
        .btn-action.toggle { background: #f1f5f9; color: #475569; }
        .btn-action.toggle:hover { background: #ef4444; color: #fff; }
        .btn-action svg { width: 16px; height: 16px; }
        .action-group { display: inline-flex; align-items: center; gap: 8px; }

        .card-footer { margin-top: auto; padding: 16px 0 0; border-top: 1px solid #f1f5f9; display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px; font-size: 12px; color: #64748b; }
        .pagination { display: flex; align-items: center; gap: 4px; }
        .page-btn { width: 32px; height: 32px; display: grid; place-items: center; border: 1px solid #e2e8f0; border-radius: 8px; background: #fff; color: #475569; cursor: pointer; }
        .page-btn:disabled { color: #cbd5e1; cursor: default; }
        .page-current { min-width: 32px; height: 32px; display: grid; place-items: center; background: #2563eb; color: #fff; border-radius: 8px; font-weight: 600; font-size: 12px; padding: 0 8px; }

        @media (max-width: 1180px) { .app { grid-template-columns: 1fr; } .sidebar { min-height: auto; } }
        @media (max-width: 720px) { .servicios-container { padding: 16px; } .servicios-card { padding: 20px 16px; } .search-row { flex-direction: column; align-items: stretch; } }
    </style>
    <link href="../../Content/confirmacion-modal.css" rel="stylesheet" />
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
                    <a aria-current="page" class="nav-link active" href="GestionServicios.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M5 19V8l7-4 7 4v11" /><path d="M9 19v-6h6v6" /></svg>Servicios</a>
                    <a class="nav-link" href="../Pagos/RegistrarPago.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="6" width="18" height="12" rx="2" /><path d="M3 11h18" /><path d="M7 15h4" /></svg>Pagos</a>
                    <div class="nav-group-title">Administración y reportes</div>
                    <a class="nav-link" href="../Consultas/ConsultaDisponibilidad.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>Consultas</a>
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
                <asp:Label ID="lblMensaje" runat="server" CssClass="error" />

                <div class="servicios-container">
                    <div class="servicios-card">
                        <div class="card-header">
                            <div class="header-left">
                                <div style="display:flex;align-items:center;gap:16px;flex-wrap:wrap;">
                                    <h1>Servicios adicionales</h1>
                                    <span style="display:inline-flex;align-items:center;padding:4px 12px;border-radius:9999px;font-size:12px;font-weight:600;background:#eff6ff;color:#1d4ed8;border:1px solid #dbeafe;">
                                        <asp:Literal ID="ltlContador" runat="server" />
                                    </span>
                                </div>
                                <p class="header-desc">Administre los servicios y consumos que pueden agregarse a las reservas del hotel.</p>
                            </div>
                            <div class="header-actions">
                                <a class="btn-header secondary" href="ServiciosReserva.aspx">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 6h16M4 10h16M4 14h16M4 18h16" stroke-linecap="round" stroke-linejoin="round" /></svg>
                                    Servicios por reserva
                                </a>
                                <a class="btn-header primary" href="NuevoServicio.aspx">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M12 4v16m8-8H4" stroke-linecap="round" stroke-linejoin="round" /></svg>
                                    Nuevo servicio
                                </a>
                            </div>
                        </div>

                        <div class="search-row">
                            <div class="search-wrap">
                                <svg class="icon" aria-hidden="true" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>
                                <input id="txtBuscar" type="search" placeholder="Buscar servicio por nombre o descripción..." />
                                
                            </div>
                            <div class="search-filters">
                                <select class="filter-select" id="filtroTipo">
                                    <option value="">Todos los tipos</option>
                                    <option value="alimentacion">Alimentación</option>
                                    <option value="bienestar">Bienestar</option>
                                    <option value="servicios">Servicios</option>
                                </select>
                                <select class="filter-select" id="filtroEstado" aria-label="Filtrar por estado"><option value="">Todos los estados</option><option value="activo" selected="selected">Activos</option><option value="inactivo">Inactivos</option></select>
                            </div>
                        </div>

                        <div class="table-area">
                            <table id="tablaServicios">
                                <thead>
                                    <tr>
                                        <th>Servicio</th>
                                        <th>Descripción</th>
                                        <th>Precio Unitario</th>
                                        <th>Estado</th>
                                        <th style="text-align:right;">Acciones</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Literal ID="ltlServicios" runat="server" />
                                </tbody>
                            </table>
                        </div>

                        <div class="card-footer">
                            <div>
                                Mostrando <strong>1</strong> a <strong><asp:Literal ID="ltlTotalServicios" runat="server" /></strong> de <strong><asp:Literal ID="ltlTotalServicios2" runat="server" /></strong> servicios
                            </div>
                            <div style="display:flex;align-items:center;gap:12px;">
                                <span style="font-size:11px;color:#94a3b8;text-transform:uppercase;letter-spacing:0.05em;">Filas por página: <strong style="color:#1e293b;">10</strong></span>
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
    <script src="../../Scripts/confirmacion-modal.js"></script>
    <script>
        function confirmarEstadoServicio(nombre, activo, valor){
            HotelSolarisConfirm.open({title: activo ? 'Activar servicio' : 'Desactivar servicio', message: activo ? '¿Desea activar este servicio?' : '¿Desea desactivar este servicio?', itemName: nombre, confirmText: activo ? 'Activar' : 'Desactivar', onConfirm:function(){var input=document.createElement('input');input.type='hidden';input.name='accionEstado';input.value=valor;document.getElementById('form1').appendChild(input);document.getElementById('form1').submit();}});
            return false;
        }
        document.addEventListener('keydown', function(e) {
            if ((e.metaKey || e.ctrlKey) && e.key === 'k') {
                e.preventDefault();
                document.getElementById('txtBuscar').focus();
            }
        });
    </script>
    <script src="../../Scripts/hotel-design.js"></script>
    </form>
    <script src="../../Scripts/listas-filtros.js"></script>
</body>
</html>
