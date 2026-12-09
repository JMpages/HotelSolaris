<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="NuevaHabitacion.aspx.vb" Inherits="HotelSolaris.Web.NuevaHabitacion" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Nueva Habitación</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');
        :root { --sidebar:#08233f; --sidebar-2:#061b32; --active:#1f74d8; --blue:#2563eb; --red:#ef4444; --text:#101828; --muted:#64748b; --line:#e4eaf2; --bg:#f4f7fb; --card:#fff; }
        *{box-sizing:border-box} html,body{min-height:100%;margin:0} body{font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif;background:var(--bg);color:var(--text)} form{min-height:100vh}
        .app{min-height:100vh;display:grid;grid-template-columns:292px minmax(0,1fr)} .sidebar{position:sticky;top:0;height:100vh;min-height:100vh;display:flex;flex-direction:column;padding:16px;background:linear-gradient(180deg,var(--sidebar),var(--sidebar-2));color:#fff}
        .brand{display:flex;align-items:center;gap:15px;padding:6px 12px 16px;border-bottom:1px solid rgba(255,255,255,.14)} .brand-logo{width:76px;height:68px;object-fit:contain;filter:brightness(0) invert(1)} .brand-title{font-size:19px;line-height:1.05;font-weight:800;color:#fff}
        .nav-title{padding:18px 12px 9px;color:#b7c8dc;font-size:13px;font-weight:800;text-transform:uppercase}.nav-list{display:flex;flex-direction:column;gap:5px}
        .nav-link,.logout-button{width:100%;min-height:39px;display:flex;align-items:center;gap:12px;border:0;border-radius:8px;padding:0 14px;background:transparent;color:#e1ecf8;font-family:inherit;font-size:14px;font-weight:800;text-align:left;text-decoration:none;cursor:pointer}
        .nav-link svg,.logout-button svg{width:23px;height:23px;flex:0 0 auto;display:block;overflow:visible;stroke-width:2.2;stroke-linecap:round;stroke-linejoin:round}.nav-link.active,.nav-link:hover{background:var(--active);color:#fff}.logout-button{color:#fca5a5}.logout-button:hover{background:rgba(239,68,68,.15);color:#fecaca}
        .sidebar-footer{margin-top:auto;padding-top:12px}.user-mini{display:grid;grid-template-columns:46px 1fr;align-items:center;gap:12px;padding:10px 12px;border-top:1px solid rgba(255,255,255,.14)}.avatar{width:46px;height:46px;border-radius:50%;display:grid;place-items:center;background:linear-gradient(135deg,#2563eb,#0f766e);color:#fff}.avatar svg{width:26px;height:26px;stroke-width:2.2;stroke-linecap:round;stroke-linejoin:round}.user-name{display:block;color:#fff;font-size:14px;font-weight:800}.user-role{display:block;margin-top:2px;color:#bfd0e2;font-size:12px;font-weight:700}
        .main{min-width:0;min-height:100vh;display:flex;flex-direction:column}.topbar{height:68px;flex:0 0 68px;display:flex;align-items:center;justify-content:space-between;padding:0 30px;background:#fff;border-bottom:1px solid var(--line)}.topbar h1{margin:0;font-size:19px;font-weight:800}.back-link{min-height:36px;display:inline-flex;align-items:center;gap:8px;padding:0 13px;border:1px solid var(--line);border-radius:7px;background:#fff;color:#40516b;font-size:12px;font-weight:800;text-decoration:none}.back-link svg,.button svg{width:18px;height:18px;stroke-width:2.8;stroke-linecap:round;stroke-linejoin:round}
        .content{flex:1;padding:18px 30px 24px}.form-panel{max-width:980px;background:var(--card);border:1px solid var(--line);border-radius:8px;box-shadow:0 10px 26px rgba(15,32,54,.05);padding:22px}.form-head{padding-bottom:16px;margin-bottom:18px;border-bottom:1px solid #edf1f6}.form-head h2{margin:0 0 4px;font-size:18px;font-weight:800}.form-head p{margin:0;color:var(--muted);font-size:13px;font-weight:700}.form-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}.field.full{grid-column:1/-1}.field label{display:block;margin-bottom:7px;color:#26364d;font-size:12px;font-weight:800;text-transform:uppercase}.field input,.field textarea,.field select{width:100%;min-height:42px;border:1px solid var(--line);border-radius:6px;padding:0 12px;color:#273244;background:#fff;font-family:inherit;font-size:13px;font-weight:650;outline:none}.field textarea{min-height:86px;padding-top:11px;resize:vertical}.field input:focus,.field textarea:focus,.field select:focus{border-color:#80b7ff;box-shadow:0 0 0 3px rgba(37,99,235,.12)}.error{display:block;margin-bottom:14px;color:#b42318;font-size:13px;font-weight:800}.actions-row{display:flex;justify-content:flex-end;gap:10px;margin-top:20px;padding-top:18px;border-top:1px solid #edf1f6}.button{min-height:40px;display:inline-flex;align-items:center;justify-content:center;gap:8px;border:0;border-radius:7px;padding:0 16px;font-family:inherit;font-size:13px;font-weight:800;cursor:pointer;text-decoration:none}.button.secondary{border:1px solid var(--line);background:#fff;color:#40516b}.button.primary{background:var(--blue);color:#fff;box-shadow:0 8px 18px rgba(37,99,235,.2)}
        @media(max-width:1180px){.app{grid-template-columns:1fr}.sidebar{min-height:auto}} @media(max-width:720px){.topbar,.content{padding-left:16px;padding-right:16px}.form-grid{grid-template-columns:1fr}.actions-row{align-items:stretch;flex-direction:column}}
    </style>
    <link href="../../Content/hotel-design.css?v=20260923-2" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="app">
            <aside class="sidebar">
                <div class="brand"><img class="brand-logo" src="../../Content/img/hotel-solaris-logo-login.png" alt="Hotel Solaris" /><div class="brand-title">HOTEL SOLARIS</div></div>
                <div class="nav-title">Menú principal</div>
                <nav class="nav-list" aria-label="Navegación principal"><a class="nav-link" href="../Dashboard/Dashboard.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="6" height="6" rx="1.5" /><rect x="14" y="4" width="6" height="6" rx="1.5" /><rect x="4" y="14" width="6" height="6" rx="1.5" /><rect x="14" y="14" width="6" height="6" rx="1.5" /></svg>Dashboard</a>
<div class="nav-group-title">Operaciones</div>
<a class="nav-link" href="../Operaciones/CheckIn.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="16" height="16" rx="2.5" /><path d="m8 12 3 3 5-6" /></svg>Check-In / Check-Out</a>
<a class="nav-link" href="../Reservas/ConsultarReservas.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="5" width="16" height="16" rx="2" /><path d="M8 3v4" /><path d="M16 3v4" /><path d="M4 10h16" /></svg>Reservas</a>
<a aria-current="page" class="nav-link active" href="GestionHabitaciones.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 19V9" /><path d="M21 19v-6a3 3 0 0 0-3-3H9" /><path d="M3 13h18" /><path d="M7 13V9h2" /><path d="M3 19h18" /></svg>Habitaciones</a>
<div class="nav-group-title">Gestión y servicios</div>
<a class="nav-link" href="../Clientes/GestionClientes.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg>Clientes</a>
<a class="nav-link" href="../Servicios/GestionServicios.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M5 19V8l7-4 7 4v11" /><path d="M9 19v-6h6v6" /></svg>Servicios</a>
<a class="nav-link" href="../Pagos/RegistrarPago.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="6" width="18" height="12" rx="2" /><path d="M3 11h18" /><path d="M7 15h4" /></svg>Pagos</a>
<div class="nav-group-title">Administración y reportes</div>
<a class="nav-link" href="../Consultas/ConsultaDisponibilidad.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></svg>Consultas</a>
<a class="nav-link" href="../Reportes/ReporteOcupacion.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 19h16" /><path d="M7 16v-5" /><path d="M12 16V7" /><path d="M17 16v-3" /></svg>Reportes</a>
<a class="nav-link" href="../Seguridad/RegistroUsuario.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="10" cy="8" r="4" /><path d="M4 21a6 6 0 0 1 12 0" /><path d="M19 8v6" /><path d="M22 11h-6" /></svg>Usuarios</a></nav>
                <div class="sidebar-footer"><div class="user-mini"><div class="avatar"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" /></svg></div><div><span class="user-name"><asp:Literal ID="ltlNombreUsuario" runat="server" /></span><span class="user-role"><asp:Literal ID="ltlRol" runat="server" /></span></div></div><asp:LinkButton ID="btnCerrarSesion" runat="server" CssClass="logout-button" OnClick="BtnCerrarSesion_Click"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M9.5 19.5H6a2 2 0 0 1-2-2v-11a2 2 0 0 1 2-2h3.5" /><path d="M15.5 16.5 20 12l-4.5-4.5" /><path d="M20 12H9.5" /></svg>Cerrar sesión</asp:LinkButton></div>
            </aside>
            <main class="main">
                <header class="topbar"><h1>Nueva habitación</h1><a class="back-link" href="GestionHabitaciones.aspx"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="m15 18-6-6 6-6" /></svg>Volver</a></header>
                <section class="content"><section class="form-panel">
                    <div class="form-head"><h2>Datos de la habitación</h2><p>Complete la información para registrar una nueva habitación.</p></div>
                    <asp:Label ID="lblMensaje" runat="server" CssClass="error" />
                    <div class="form-grid">
                        <div class="field"><label for="txtNumero">Número de habitación</label><asp:TextBox ID="txtNumero" runat="server" MaxLength="3" data-only-digits="true" data-required-message="Debe ingresar número de habitación." /></div>
                        <div class="field"><label for="ddlTipo">Tipo</label><asp:DropDownList ID="ddlTipo" runat="server" data-required-message="Debe seleccionar tipo de habitación." /></div>
                        <div class="field"><label for="txtCapacidad">Capacidad</label><asp:TextBox ID="txtCapacidad" runat="server" MaxLength="1" data-only-digits="true" data-required-message="Debe ingresar capacidad." /></div>
                        <div class="field"><label for="txtPrecio">Precio por noche</label><asp:TextBox ID="txtPrecio" runat="server" placeholder="0.00" data-decimal-free="true" data-max-decimals="2" data-required-message="Debe ingresar precio por noche." /></div>
                        <div class="field"><label for="ddlEstado">Estado</label><asp:DropDownList ID="ddlEstado" runat="server" data-required-message="Debe seleccionar estado." /></div>
                        <div class="field full"><label for="txtDescripcion">Descripción</label><asp:TextBox ID="txtDescripcion" runat="server" MaxLength="200" TextMode="MultiLine" data-required-message="Debe ingresar descripción." /></div>
                    </div>
                    <div class="actions-row"><a class="button secondary" href="GestionHabitaciones.aspx">Cancelar</a><asp:LinkButton ID="btnGuardar" runat="server" CssClass="button primary" OnClick="BtnGuardar_Click"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2Z" /><path d="M17 21v-8H7v8" /><path d="M7 3v5h8" /></svg>Guardar habitación</asp:LinkButton></div>
                </section></section>
            </main>
        </div>
    </form>
    <script src="../../Scripts/validaciones-formularios.js"></script>
    <script src="../../Scripts/hotel-design.js"></script>
</body>
</html>
