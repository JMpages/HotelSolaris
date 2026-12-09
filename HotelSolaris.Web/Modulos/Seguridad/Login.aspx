<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="Login.aspx.vb" Inherits="HotelSolaris.Web.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Inicio de Sesión</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');

        :root {
            --azul: #082b50;
            --azul-vivo: #2475d8;
            --texto: #112033;
            --texto-suave: #63758e;
            --borde: #d7e0ee;
            --fondo: #ffffff;
        }

        * { box-sizing: border-box; }

        html,
        body {
            width: 100%;
            height: 100%;
            margin: 0;
        }

        body {
            font-family: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif;
            background: var(--fondo);
            color: var(--texto);
            overflow: hidden;
        }

        form {
            width: 100%;
            height: 100vh;
            overflow: hidden;
        }

        .login-page {
            width: 100%;
            height: 100vh;
            display: grid;
            grid-template-columns: minmax(0, 1.35fr) minmax(500px, 600px);
            background: #fff;
            overflow: hidden;
        }

        .hotel-photo {
            position: relative;
            height: 100vh;
            display: flex;
            align-items: center;
            padding: 56px;
            background-image: linear-gradient(90deg, rgba(3, 20, 36, .06), rgba(3, 20, 36, .22)), url('https://luxuryrentalsmanhattan.com/sites/default/files/imagecache/building_mobile_slider_2x/images/lobby_trump_international_1_central_park_west.jpg');
            background-size: cover;
            background-position: center;
        }

        .hotel-photo::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(90deg, rgba(7, 34, 61, .88) 0%, rgba(7, 34, 61, .58) 42%, rgba(7, 34, 61, .10) 76%);
        }

        .photo-content {
            position: relative;
            z-index: 1;
            max-width: 430px;
            color: #fff;
            font-family: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif;
        }

        .photo-logo {
            width: 178px;
            height: 132px;
            display: block;
            object-fit: contain;
            filter: brightness(0) invert(1);
            margin-bottom: 28px;
        }

        .photo-title {
            margin: 0;
            color: #fff;
            font-size: 38px;
            line-height: 1.08;
            font-weight: 800;
        }

        .photo-subtitle {
            margin: 8px 0 0;
            color: rgba(255,255,255,.86);
            font-size: 15px;
            line-height: 1.35;
            font-weight: 800;
            text-transform: uppercase;
        }

        .photo-divider {
            width: 42px;
            height: 3px;
            margin: 34px 0 24px;
            border-radius: 999px;
            background: #f7c04a;
        }

        .photo-heading {
            margin: 0 0 12px;
            color: #fff;
            font-size: 34px;
            line-height: 1.2;
            font-weight: 800;
        }

        .photo-text {
            max-width: 420px;
            margin: 0;
            color: rgba(255,255,255,.86);
            font-size: 18px;
            line-height: 1.7;
            font-weight: 600;
        }

        .login-panel {
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 30px 72px;
            background: #fff;
            overflow: hidden;
        }

        .login-card {
            width: 100%;
            max-width: 440px;
            transform: translateY(-8px);
        }

        .brand {
            text-align: center;
            margin-bottom: 64px;
        }

        .brand-logo {
            width: 184px;
            height: 124px;
            display: block;
            margin: 0 auto 10px;
            object-fit: contain;
        }

        h1,
        h2,
        p { margin-top: 0; }

        h1 {
            margin-bottom: 8px;
            font-size: 40px;
            line-height: 1.05;
            font-weight: 800;
            letter-spacing: 0;
            color: var(--azul);
        }

        .brand p {
            margin-bottom: 0;
            font-size: 19px;
            line-height: 1.45;
            font-weight: 700;
            letter-spacing: 0;
            color: #526780;
            text-transform: uppercase;
        }

        h2 {
            margin-bottom: 10px;
            text-align: center;
            font-size: 34px;
            line-height: 1.15;
            font-weight: 800;
            color: #111d30;
        }

        .hint {
            margin-bottom: 52px;
            text-align: center;
            color: var(--texto-suave);
            font-size: 17px;
            line-height: 1.45;
        }

        .field {
            margin-bottom: 26px;
        }

        .field + .field {
            margin-top: 8px;
        }

        label {
            display: block;
            margin-bottom: 7px;
            font-size: 15px;
            line-height: 1.3;
            font-weight: 800;
            color: #223148;
        }

        .input-shell {
            position: relative;
            display: flex;
            align-items: center;
        }

        .field-icon {
            position: absolute;
            left: 18px;
            width: 20px;
            height: 20px;
            color: #677b96;
            pointer-events: none;
        }

        .input {
            width: 100%;
            height: 54px;
            border: 1px solid var(--borde);
            border-radius: 8px;
            padding: 0 15px 0 50px;
            font-family: inherit;
            font-size: 15px;
            color: var(--texto);
            outline: none;
            transition: border .16s ease, box-shadow .16s ease;
        }

        .password-input {
            padding-right: 50px;
        }

        .input::placeholder {
            color: #8190a6;
        }

        .input:focus {
            border-color: var(--azul-vivo);
            box-shadow: 0 0 0 4px rgba(36, 117, 216, .13);
        }

        .toggle-password {
            position: absolute;
            right: 10px;
            width: 32px;
            height: 32px;
            display: grid;
            place-items: center;
            border: 0;
            border-radius: 8px;
            background: transparent;
            color: #657991;
            cursor: pointer;
        }

        .toggle-password:hover,
        .toggle-password:focus {
            background: #eef4fb;
            color: var(--azul);
            outline: none;
        }

        .toggle-password svg {
            width: 24px;
            height: 24px;
        }

        .btn-login {
            width: 100%;
            height: 56px;
            margin-top: 12px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            border: 0;
            border-radius: 8px;
            background: #2677d9;
            color: #fff;
            font-family: inherit;
            font-size: 17px;
            font-weight: 800;
            cursor: pointer;
            box-shadow: 0 12px 24px rgba(36, 117, 216, .20);
            transition: background .16s ease, transform .16s ease, box-shadow .16s ease;
        }

        .btn-login:hover,
        .btn-login:focus {
            background: #1d62b9;
            box-shadow: 0 14px 28px rgba(36, 117, 216, .26);
            outline: none;
        }

        .btn-login:active {
            transform: translateY(1px);
        }

        .btn-login svg {
            width: 21px;
            height: 21px;
            flex: 0 0 auto;
        }

        .login-footer {
            margin-top: 16px;
            padding-top: 18px;
            border-top: 1px solid #e9eef5;
            text-align: center;
            color: #7a889a;
            font-size: 12px;
            font-weight: 400;
        }

        .message {
            display: block;
            min-height: 24px;
            margin-top: 12px;
            margin-bottom: 4px;
            text-align: center;
            color: #c92d2d;
            font-size: 16px;
            line-height: 1.35;
            font-weight: 700;
        }

        @media (max-width: 1180px) {
            .login-page {
                grid-template-columns: minmax(0, 1.25fr) minmax(460px, 560px);
            }

            .login-panel {
                padding: 28px 52px;
            }

            .login-card {
                max-width: 430px;
                transform: translateY(-4px);
            }
        }

        @media (max-width: 900px) {
            body,
            form,
            .login-page {
                height: auto;
                min-height: 100vh;
                overflow: auto;
            }

            body { overflow-x: hidden; }

            .login-page {
                grid-template-columns: 1fr;
            }

            .hotel-photo {
                height: 220px;
                padding: 24px;
            }

            .photo-content { max-width: 100%; }
            .photo-logo { width: 98px; height: 72px; margin-bottom: 6px; }
            .photo-title { font-size: 26px; }
            .photo-subtitle { font-size: 11px; }
            .photo-divider,
            .photo-heading,
            .photo-text { display: none; }

            .login-panel {
                height: auto;
                min-height: calc(100vh - 220px);
                padding: 34px 24px 42px;
            }

            .login-card {
                transform: none;
            }
        }

        @media (max-height: 760px) and (min-width: 901px) {
            .hotel-photo { padding: 42px; }
            .photo-logo { width: 132px; height: 96px; margin-bottom: 18px; }
            .photo-title { font-size: 32px; }
            .photo-subtitle { font-size: 13px; }
            .photo-divider { margin: 24px 0 18px; }
            .photo-heading { font-size: 28px; }
            .photo-text { font-size: 15px; line-height: 1.55; }
            .brand-logo { width: 148px; height: 104px; margin-bottom: 8px; }
            .brand { margin-bottom: 34px; }
            h1 { font-size: 34px; }
            .brand p { font-size: 14px; line-height: 1.35; }
            h2 { font-size: 29px; margin-bottom: 8px; }
            .hint { font-size: 15px; margin-bottom: 30px; }
            .field { margin-bottom: 12px; }
            .field + .field { margin-top: 6px; }
            label { font-size: 14px; margin-bottom: 6px; }
            .input { height: 48px; font-size: 15px; }
            .btn-login { height: 50px; font-size: 17px; margin-top: 8px; }
            .login-footer { margin-top: 20px; padding-top: 15px; }
            .message { margin-top: 12px; font-size: 14px; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <main class="login-page">
            <section class="hotel-photo" aria-label="Lobby de hotel">
                <div class="photo-content">
                    <img class="photo-logo" src="../../Content/img/hotel-solaris-logo-login.png" alt="Hotel Solaris" />
                    <div class="photo-divider"></div>
                    <h3 class="photo-heading">Bienvenido</h3>
                    <p class="photo-text">Administre sus reservas,<br />habitaciones, clientes y servicios<br />de manera eficiente y segura.</p>
                </div>
            </section>
            <section class="login-panel">
                <div class="login-card">
                    <div class="brand">
                        <img class="brand-logo" src="../../Content/img/hotel-solaris-logo-login.png" alt="Hotel Solaris" />
                        <h1>Hotel Solaris</h1>
                        <p>Sistema de reservas<br />y gestión hotelera</p>
                    </div>

                    <h2>Iniciar sesión</h2>
                    <p class="hint">Ingrese sus credenciales para acceder al sistema</p>

                    <div class="field">
                        <label for="txtUsuario">USUARIO</label>
                        <div class="input-shell">
                            <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M20 21a8 8 0 0 0-16 0" />
                                <circle cx="12" cy="7" r="4" />
                            </svg>
                            <asp:TextBox ID="txtUsuario" runat="server" CssClass="input" MaxLength="20" placeholder="Ingrese su usuario" />
                        </div>
                    </div>

                    <div class="field">
                        <label for="txtContrasena">CONTRASEÑA</label>
                        <div class="input-shell">
                            <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
                                <path d="M7 11V7a5 5 0 0 1 10 0v4" />
                            </svg>
                            <asp:TextBox ID="txtContrasena" runat="server" CssClass="input password-input" TextMode="Password" MaxLength="20" placeholder="Ingrese su contraseña" />
                            <button class="toggle-password" type="button" aria-label="Mostrar contraseña" aria-pressed="false" onclick="alternarContrasena()">
                                <svg id="iconEye" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z" />
                                    <circle cx="12" cy="12" r="3" />
                                </svg>
                            </button>
                        </div>
                    </div>

                    <button id="btnLogin" runat="server" class="btn-login" type="submit" onserverclick="BtnLogin_Click">
                        <span>Iniciar Sesión</span>
                        <svg viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M5 12h14" />
                            <path d="m13 6 6 6-6 6" />
                        </svg>
                    </button>
                    <asp:Label ID="lblMensaje" runat="server" CssClass="message" />
                    <div class="login-footer">© 2026 Hotel Solaris. Todos los derechos reservados.</div>
                </div>
            </section>
        </main>
    </form>

    <script>
        function alternarContrasena() {
            var input = document.getElementById('<%= txtContrasena.ClientID %>');
            var button = document.querySelector('.toggle-password');
            var icon = document.getElementById('iconEye');
            var visible = input.type === 'text';

            input.type = visible ? 'password' : 'text';
            button.setAttribute('aria-pressed', visible ? 'false' : 'true');
            button.setAttribute('aria-label', visible ? 'Mostrar contraseña' : 'Ocultar contraseña');
            icon.innerHTML = visible
                ? '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z" /><circle cx="12" cy="12" r="3" />'
                : '<path d="M9.88 9.88a3 3 0 1 0 4.24 4.24" /><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c6.5 0 10 7 10 7a17.97 17.97 0 0 1-3.05 3.95" /><path d="M6.61 6.61A17.38 17.38 0 0 0 2 12s3.5 7 10 7a9.7 9.7 0 0 0 5.39-1.61" /><path d="M2 2l20 20" />';
        }
    </script>
</body>
</html>
