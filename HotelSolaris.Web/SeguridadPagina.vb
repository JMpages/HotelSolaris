Imports System
Imports System.Linq
Imports System.Web
Imports System.Web.UI

Public NotInheritable Class SeguridadPagina
    Private Sub New()
    End Sub

    Public Const Administrador As String = "Administrador"
    Public Const Recepcionista As String = "Recepcionista"
    Public Const Supervisor As String = "Supervisor"

    Public Shared Function ValidarAcceso(pagina As Page, ParamArray rolesPermitidos As String()) As Boolean
        If pagina.Session("UsuarioId") Is Nothing Then
            Redirigir(pagina, "~/Modulos/Seguridad/Login.aspx")
            Return False
        End If

        Dim rolActual = Convert.ToString(pagina.Session("Rol"))
        Dim esAdministrador = String.Equals(rolActual, Administrador, StringComparison.OrdinalIgnoreCase)
        Dim permitido = esAdministrador OrElse rolesPermitidos.Any(Function(rol) String.Equals(rol, rolActual, StringComparison.OrdinalIgnoreCase))

        If Not permitido Then
            Redirigir(pagina, "~/Modulos/Seguridad/AccesoDenegado.aspx")
            Return False
        End If

        RegistrarMenuPorRol(pagina, rolActual)
        Return True
    End Function

    Public Shared Sub RegistrarMenuPorRol(pagina As Page, rolActual As String)
        Dim rolSeguro = HttpUtility.JavaScriptStringEncode(If(rolActual, String.Empty).ToLowerInvariant())
        Dim script = "(function(){var rol='" & rolSeguro & "';" &
                     "function ocultar(fragmento){document.querySelectorAll('.nav-link').forEach(function(a){var href=a.getAttribute('href')||'';if(href.indexOf(fragmento)>=0){a.style.display='none';}});}" &
                     "function iconoServicios(){return '<svg viewBox=""0 0 24 24"" fill=""none"" stroke=""currentColor""><path d=""M4 19h16"" /><path d=""M5 19V8l7-4 7 4v11"" /><path d=""M9 19v-6h6v6"" /></svg>';}" &
                     "function agregarServicios(){var nav=document.querySelector('.nav-list');if(!nav||document.querySelector('.nav-link[href*=""Servicios""]'))return;var pagos=document.querySelector('.nav-link[href*=""/Pagos/""],.nav-link[href*=""Pagos""]');var link=document.createElement('a');link.className='nav-link';link.href='../Servicios/GestionServicios.aspx';link.innerHTML=iconoServicios()+'Servicios';if(pagos&&pagos.parentNode===nav){pagos.insertAdjacentElement('afterend',link);}else{nav.appendChild(link);}}" &
                     "function ocultarGruposVacios(){document.querySelectorAll('.nav-group-title').forEach(function(g){var siguiente=g.nextElementSibling;var visible=false;while(siguiente&&!siguiente.classList.contains('nav-group-title')){if(siguiente.matches('.nav-link')&&siguiente.style.display!=='none'){visible=true;}siguiente=siguiente.nextElementSibling;}g.hidden=!visible;});}" &
                     "function listo(){if(rol==='administrador'){agregarServicios();}else if(rol==='recepcionista'){ocultar('/Reportes/');ocultar('/Seguridad/');ocultar('/Servicios/');}else if(rol==='supervisor'){ocultar('/Clientes/');ocultar('/Habitaciones/');ocultar('/Reservas/');ocultar('/Operaciones/');ocultar('/Pagos/');ocultar('/Seguridad/');ocultar('/Servicios/');}ocultarGruposVacios();}" &
                     "if(document.readyState==='loading'){document.addEventListener('DOMContentLoaded',listo);}else{listo();}})();"
        pagina.ClientScript.RegisterStartupScript(pagina.GetType(), "menu-por-rol", script, True)
    End Sub

    Private Shared Sub Redirigir(pagina As Page, ruta As String)
        pagina.Response.Redirect(pagina.ResolveUrl(ruta), False)
        HttpContext.Current.ApplicationInstance.CompleteRequest()
    End Sub
End Class
