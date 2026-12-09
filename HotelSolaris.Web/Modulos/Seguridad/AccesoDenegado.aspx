<%@ Page Language="vb" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Acceso denegado</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap');
        *{box-sizing:border-box}body{min-height:100vh;margin:0;display:grid;place-items:center;background:#f4f7fb;color:#101828;font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif}.card{width:min(460px,calc(100% - 32px));padding:30px;border:1px solid #e4eaf2;border-radius:8px;background:#fff;box-shadow:0 14px 34px rgba(15,32,54,.08);text-align:center}.icon{width:58px;height:58px;margin:0 auto 16px;display:grid;place-items:center;border-radius:50%;background:#fee2e2;color:#dc2626}.icon svg{width:30px;height:30px;stroke-width:2.3;stroke-linecap:round;stroke-linejoin:round}h1{margin:0 0 8px;font-size:24px;font-weight:800;text-transform:uppercase}p{margin:0;color:#64748b;font-size:14px;font-weight:700;line-height:1.55}.button{min-height:42px;margin-top:22px;display:inline-flex;align-items:center;justify-content:center;border-radius:7px;padding:0 18px;background:#2563eb;color:#fff;font-size:14px;font-weight:800;text-decoration:none}
    </style>
</head>
<body>
    <main class="card">
        <div class="icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor">
                <rect x="4" y="11" width="16" height="9" rx="2" />
                <path d="M8 11V8a4 4 0 0 1 8 0v3" />
            </svg>
        </div>
        <h1>ACCESO DENEGADO</h1>
        <p>No tiene permiso para entrar a esta sección.</p>
        <a class="button" href="../Dashboard/Dashboard.aspx">Volver al Dashboard</a>
    </main>
</body>
</html>
