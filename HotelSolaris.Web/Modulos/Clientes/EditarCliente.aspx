<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="EditarCliente.aspx.vb" Inherits="HotelSolaris.Web.EditarCliente" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Editar Cliente</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');

        :root {
            --sidebar: #08233f;
            --sidebar-2: #061b32;
            --active: #1f74d8;
            --blue: #2563eb;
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
        .sidebar { position: sticky; top: 0; height: 100vh; min-height: 100vh; display: flex; flex-direction: column; padding: 16px; background: linear-gradient(180deg, var(--sidebar), var(--sidebar-2)); color: #fff; }
        .brand { display: flex; align-items: center; gap: 15px; padding: 6px 12px 16px; border-bottom: 1px solid rgba(255,255,255,.14); }
        .brand-logo { width: 76px; height: 68px; object-fit: contain; flex: 0 0 auto; filter: brightness(0) invert(1); }
        .brand-title { font-size: 19px; line-height: 1.05; font-weight: 800; color: #fff; }
        .nav-title { padding: 18px 12px 9px; color: #b7c8dc; font-size: 13px; font-weight: 800; text-transform: uppercase; }
        .nav-list { display: flex; flex-direction: column; gap: 5px; }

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
        .nav-link:hover { background: var(--active); color: #fff; }
        .logout-button { color: #fca5a5; }
        .logout-button:hover { background: rgba(239, 68, 68, .15); color: #fecaca; }
        .sidebar-footer { margin-top: auto; padding-top: 12px; }
        .user-mini { display: grid; grid-template-columns: 46px 1fr; align-items: center; gap: 12px; padding: 10px 12px; border-top: 1px solid rgba(255,255,255,.14); }
        .avatar { width: 46px; height: 46px; border-radius: 50%; display: grid; place-items: center; background: linear-gradient(135deg, #2563eb, #0f766e); color: #fff; }
        .avatar svg { width: 26px; height: 26px; display: block; overflow: visible; stroke-width: 2.2; stroke-linecap: round; stroke-linejoin: round; }
        .user-name { display: block; color: #fff; font-size: 14px; font-weight: 800; line-height: 1.2; }
        .user-role { display: block; margin-top: 2px; color: #bfd0e2; font-size: 12px; font-weight: 700; }

        .main { min-width: 0; min-height: 100vh; display: flex; flex-direction: column; }
        .topbar { height: 68px; flex: 0 0 68px; display: flex; align-items: center; justify-content: space-between; padding: 0 30px; background: #fff; border-bottom: 1px solid var(--line); }
        .topbar h1 { margin: 0; font-size: 19px; font-weight: 800; }
        .back-link { min-height: 36px; display: inline-flex; align-items: center; gap: 8px; padding: 0 13px; border: 1px solid var(--line); border-radius: 7px; background: #fff; color: #40516b; font-size: 12px; font-weight: 800; text-decoration: none; }
        .back-link svg,
        .button svg { stroke-width: 2.2; stroke-linecap: round; stroke-linejoin: round; }

        .content { flex: 1; padding: 18px 30px 24px; }
        .form-panel { max-width: 980px; background: var(--card); border: 1px solid var(--line); border-radius: 8px; box-shadow: 0 10px 26px rgba(15, 32, 54, .05); padding: 22px; }
        .form-head { padding-bottom: 16px; margin-bottom: 18px; border-bottom: 1px solid #edf1f6; }
        .form-head h2 { margin: 0 0 4px; font-size: 18px; font-weight: 800; color: var(--text); }
        .form-head p { margin: 0; color: var(--muted); font-size: 13px; font-weight: 700; }
        .form-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; }
        .field.full { grid-column: 1 / -1; }
        .field label { display: block; margin-bottom: 7px; color: #26364d; font-size: 12px; font-weight: 800; text-transform: uppercase; }
        .field input,
        .field select,
        .field textarea {
            width: 100%;
            min-height: 42px;
            border: 1px solid var(--line);
            border-radius: 6px;
            padding: 0 12px;
            color: #273244;
            font-family: inherit;
            font-size: 13px;
            font-weight: 650;
            outline: none;
        }

        .field textarea { min-height: 86px; padding-top: 11px; resize: vertical; }
        .field input[readonly],
        .field select[disabled] { background: #f8fafc; color: #64748b; cursor: not-allowed; }
        .field input:focus,
        .field select:focus,
        .field textarea:focus { border-color: #80b7ff; box-shadow: 0 0 0 3px rgba(37, 99, 235, .12); }

        .pais-search-wrapper { position: relative; }
        .pais-search-input {
            width: 100%;
            min-height: 42px;
            border: 1px solid var(--line);
            border-radius: 6px;
            padding: 0 12px;
            color: #273244;
            font-family: inherit;
            font-size: 13px;
            font-weight: 650;
            outline: none;
            background: #fff;
        }
        .pais-search-input:focus { border-color: #80b7ff; box-shadow: 0 0 0 3px rgba(37, 99, 235, .12); }
        .pais-search-input::placeholder { color: #98a2b3; }
        .pais-dropdown-list {
            display: none;
            position: absolute;
            z-index: 1000;
            top: 100%;
            left: 0;
            right: 0;
            max-height: 360px;
            overflow-y: auto;
            background: #fff;
            border: 1px solid var(--line);
            border-top: 0;
            border-radius: 0 0 6px 6px;
            box-shadow: 0 6px 16px rgba(15, 32, 54, .12);
        }
        .pais-dropdown-list .pais-option {
            padding: 9px 12px;
            cursor: pointer;
            font-size: 13px;
            font-weight: 600;
            color: #273244;
        }
        .pais-dropdown-list .pais-option:hover { background: #e8f0fe; color: #1a56db; }
        .pais-dropdown-list .pais-option-empty {
            padding: 12px;
            text-align: center;
            color: var(--muted);
            font-size: 13px;
            font-weight: 600;
        }
        .error { display: block; margin-bottom: 14px; color: #b42318; font-size: 13px; font-weight: 800; }
        .actions-row { display: flex; justify-content: flex-end; gap: 10px; margin-top: 20px; padding-top: 18px; border-top: 1px solid #edf1f6; }
        .button { min-height: 40px; display: inline-flex; align-items: center; justify-content: center; gap: 8px; border: 0; border-radius: 7px; padding: 0 16px; font-family: inherit; font-size: 13px; font-weight: 800; cursor: pointer; text-decoration: none; }
        .button.secondary { border: 1px solid var(--line); background: #fff; color: #40516b; }
        .button.primary { background: var(--blue); color: #fff; box-shadow: 0 8px 18px rgba(37, 99, 235, .2); }

        @media (max-width: 1180px) {
            .app { grid-template-columns: 1fr; }
            .sidebar { min-height: auto; }
        }

        @media (max-width: 720px) {
            .topbar,
            .content { padding-left: 16px; padding-right: 16px; }
            .form-grid { grid-template-columns: 1fr; }
            .actions-row { align-items: stretch; flex-direction: column; }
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
                <nav class="nav-list" aria-label="Navegación principal"><a class="nav-link" href="../Dashboard/Dashboard.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="4" y="4" width="6" height="6" rx="1.5" /><rect x="14" y="4" width="6" height="6" rx="1.5" /><rect x="4" y="14" width="6" height="6" rx="1.5" /><rect x="14" y="14" width="6" height="6" rx="1.5" /></svg>Dashboard</a>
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
                <header class="topbar">
                    <h1>Editar cliente</h1>
                    <a class="back-link" href="GestionClientes.aspx"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="m15 18-6-6 6-6" /></svg>Volver</a>
                </header>

                <section class="content">
                    <section class="form-panel">
                        <div class="form-head">
                            <h2>Datos del cliente</h2>
                            <p>Actualice la información registrada del cliente.</p>
                        </div>

                        <asp:Label ID="lblMensaje" runat="server" CssClass="error" />

                        <div class="form-grid">
                            <div class="field">
                                <label for="txtNombre">Nombre</label>
                                <asp:TextBox ID="txtNombre" runat="server" MaxLength="20" data-only-letters="true" data-required-message="Debe ingresar nombre." />
                            </div>
                            <div class="field">
                                <label for="txtApellido">Apellido</label>
                                <asp:TextBox ID="txtApellido" runat="server" MaxLength="20" data-only-letters="true" data-required-message="Debe ingresar apellido." />
                            </div>
                            <div class="field" id="panelCedula">
                                <label>Cédula panameña</label>
                                <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px"><asp:DropDownList ID="txtPrefijo" runat="server" Enabled="false"><asp:ListItem Value="">Prefijo</asp:ListItem><asp:ListItem Value="01">01</asp:ListItem><asp:ListItem Value="02">02</asp:ListItem><asp:ListItem Value="03">03</asp:ListItem><asp:ListItem Value="04">04</asp:ListItem><asp:ListItem Value="05">05</asp:ListItem><asp:ListItem Value="06">06</asp:ListItem><asp:ListItem Value="07">07</asp:ListItem><asp:ListItem Value="08">08</asp:ListItem><asp:ListItem Value="09">09</asp:ListItem><asp:ListItem Value="10">10</asp:ListItem><asp:ListItem Value="11">11</asp:ListItem><asp:ListItem Value="12">12</asp:ListItem><asp:ListItem Value="13">13</asp:ListItem></asp:DropDownList><asp:TextBox ID="txtTomo" runat="server" MaxLength="4" placeholder="Tomo" data-only-digits="true" ReadOnly="true" /><asp:TextBox ID="txtAsiento" runat="server" MaxLength="4" placeholder="Asiento" data-only-digits="true" ReadOnly="true" /></div>
                            </div>
                            <div class="field" id="panelPasaporte" style="display:none">
                                <label for="txtPasaporte">Pasaporte</label>
                                <asp:TextBox ID="txtPasaporte" runat="server" MaxLength="30" data-required-message="Debe ingresar pasaporte." />
                            </div>
                            <div class="field">
                                <label for="txtTelefono">Teléfono</label>
                                <asp:TextBox ID="txtTelefono" runat="server" MaxLength="9" data-phone-mask="true" data-required-message="Debe ingresar teléfono." />
                            </div>
                            <div class="field">
                                <label for="txtCorreo">Correo</label>
                                <asp:TextBox ID="txtCorreo" runat="server" MaxLength="65" TextMode="Email" data-email-safe="true" data-required-message="Debe ingresar correo." />
                            </div>
                            <div class="field">
                                <label for="txtPais">País</label>
                                <div class="pais-search-wrapper">
                                    <input type="text" id="txtPais" class="pais-search-input" placeholder="Buscar país..." autocomplete="off" data-required-message="Debe seleccionar un país." data-required-target="hfPais" data-empty-value="0" />
                                    <input type="hidden" id="hfPais" value="0" runat="server" />
                                    <div id="listaPaises" class="pais-dropdown-list"></div>
                                </div>
                            </div>
                            <div class="field full">
                                <label for="txtDireccion">Dirección</label>
                                <asp:TextBox ID="txtDireccion" runat="server" MaxLength="200" TextMode="MultiLine" data-required-message="Debe ingresar dirección." />
                            </div>
                        </div>

                        <div class="actions-row">
                            <a class="button secondary" href="GestionClientes.aspx">Cancelar</a>
                            <asp:LinkButton ID="btnGuardar" runat="server" CssClass="button primary" OnClick="BtnGuardar_Click"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2Z" /><path d="M17 21v-8H7v8" /><path d="M7 3v5h8" /></svg>Guardar cambios</asp:LinkButton>
                        </div>
                    </section>
                </section>
            </main>
        </div>
    </form>
    <script>
        var paises = <%= JsonPaises %>;
        document.addEventListener('DOMContentLoaded', function () {
            var input = document.getElementById('txtPais');
            var hf = document.getElementById('<%= hfPais.ClientID %>');
            var lista = document.getElementById('listaPaises');
            var MAX_VISIBLE = 10;
            var panelCedula = document.getElementById('panelCedula');
            var panelPasaporte = document.getElementById('panelPasaporte');

            function cambiarDocumento() {
                var pais = paises.find(function (p) { return String(p.id) === hf.value; });
                if (pais && pais.nombre === 'Panamá') {
                    panelCedula.style.display = '';
                    panelPasaporte.style.display = 'none';
                } else {
                    panelCedula.style.display = 'none';
                    panelPasaporte.style.display = '';
                }
            }

            function renderizar(filtro) {
                lista.innerHTML = '';
                var filtradas = filtro
                    ? paises.filter(function (p) { return p.nombre.toLowerCase().indexOf(filtro.toLowerCase()) !== -1; })
                    : paises;
                var mostradas = filtradas.slice(0, MAX_VISIBLE);
                mostradas.forEach(function (p) {
                    var div = document.createElement('div');
                    div.className = 'pais-option';
                    div.textContent = p.nombre;
                    div.addEventListener('click', function () {
                        hf.value = p.id;
                        input.value = p.nombre;
                        lista.style.display = 'none';
                        cambiarDocumento();
                    });
                    lista.appendChild(div);
                });
                if (filtradas.length > MAX_VISIBLE) {
                    var more = document.createElement('div');
                    more.className = 'pais-option-empty';
                    more.textContent = '...y ' + (filtradas.length - MAX_VISIBLE) + ' más. Escribe para filtrar.';
                    lista.appendChild(more);
                }
                if (filtradas.length === 0) {
                    var empty = document.createElement('div');
                    empty.className = 'pais-option-empty';
                    empty.textContent = 'No se encontró el país';
                    lista.appendChild(empty);
                }
                lista.style.display = 'block';
            }

            input.addEventListener('focus', function () { renderizar(input.value); });
            input.addEventListener('input', function () { renderizar(this.value); });
            input.addEventListener('keydown', function (e) {
                if (e.key === 'Escape') { lista.style.display = 'none'; input.blur(); }
            });
            document.addEventListener('click', function (e) {
                if (!e.target.closest('.pais-search-wrapper')) lista.style.display = 'none';
            });

            if (hf.value && hf.value !== '0') {
                var sel = paises.find(function (p) { return String(p.id) === hf.value; });
                if (sel) input.value = sel.nombre;
                cambiarDocumento();
            }
        });
    </script>
    <script src="../../Scripts/validaciones-formularios.js"></script>
    <script src="../../Scripts/hotel-design.js"></script>
</body>
</html>
