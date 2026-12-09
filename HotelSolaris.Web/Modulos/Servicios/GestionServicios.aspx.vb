Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class GestionServicios
    Inherits System.Web.UI.Page

    Private ReadOnly _servicioService As New ServicioService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me) Then Return

        CargarUsuarioSesion()

        If IsPostBack AndAlso Not String.IsNullOrWhiteSpace(Request.Form("accionEstado")) Then
            CambiarEstadoDesdeTabla(Request.Form("accionEstado"))
            Return
        End If

        If Not IsPostBack Then
            CargarServicios()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Private Sub CambiarEstadoDesdeTabla(valor As String)
        Try
            Dim partes = valor.Split("|"c)
            Dim idServicio = Convert.ToInt32(partes(0))
            Dim activo = Convert.ToBoolean(partes(1))
            _servicioService.CambiarEstado(idServicio, activo, Convert.ToInt32(Session("UsuarioId")))
            lblMensaje.Text = If(activo, "Servicio activado correctamente.", "Servicio desactivado correctamente.")
            lblMensaje.CssClass = "message"
            CargarUsuarioSesion()
            CargarServicios()
        Catch ex As Exception
            MostrarError(ex.Message)
        End Try
    End Sub

    Private Sub CargarUsuarioSesion()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlAvatar.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "U", If(nombre.Length > 1, nombre.Substring(0, 1).ToUpper(), nombre)))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarServicios()
        Try
            Dim servicios = _servicioService.ObtenerServicios()
            ltlServicios.Text = ConstruirFilasServicios(servicios)
            ltlContador.Text = $"{servicios.Count} registrados"
            ltlTotalServicios.Text = servicios.Count.ToString()
            ltlTotalServicios2.Text = servicios.Count.ToString()
        Catch
            MostrarError("No se pudo cargar la lista de servicios. Verifique XAMPP/MySQL.")
            ltlServicios.Text = "<tr><td colspan='5' style='padding:32px;text-align:center;color:#64748b;'>No hay servicios para mostrar.</td></tr>"
            ltlContador.Text = "0 registrados"
            ltlTotalServicios.Text = "0"
            ltlTotalServicios2.Text = "0"
        End Try
    End Sub

    Private Sub MostrarError(mensaje As String)
        lblMensaje.Text = HttpUtility.HtmlEncode(mensaje)
        lblMensaje.CssClass = "message error"
    End Sub

    Private Shared Function ConstruirFilasServicios(servicios As List(Of Servicio)) As String
        If servicios.Count = 0 Then Return "<tr><td colspan='5' style='padding:32px;text-align:center;color:#64748b;'>No hay servicios registrados.</td></tr>"

        Dim html As New StringBuilder()
        For Each servicio In servicios
            Dim estadoTexto = If(servicio.Activo, "Activo", "Inactivo")
            Dim estadoClase = If(servicio.Activo, "badge active", "badge inactive")
            Dim siguienteEstado = Not servicio.Activo
            Dim accionEstado = If(servicio.Activo, "Desactivar", "Activar")
            Dim iconoEstado = If(servicio.Activo, "<path d='M3 6h18' /><path d='M8 6V4h8v2' /><path d='M6 6l1 15h10l1-15' /><path d='M10 11v6' /><path d='M14 11v6' />", "<path d='M12 5v14' /><path d='M5 12h14' />")
            Dim categoria = ObtenerCategoriaServicio(servicio.NombreServicio)

            html.AppendFormat("<tr data-estado='{0}' data-tipo='{1}'>", If(servicio.Activo, "activo", "inactivo"), categoria)
            html.AppendFormat("<td data-categoria='{0}'><span style='font-weight:700;'>{1}</span></td>", categoria, HttpUtility.HtmlEncode(servicio.NombreServicio))
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(servicio.Descripcion), "-", servicio.Descripcion)))
            html.AppendFormat("<td><span style='font-weight:700;font-family:monospace;'>{0}</span></td>", FormatoDinero(servicio.Precio))
            html.AppendFormat("<td><span class='{0}'>{1}</span></td>", estadoClase, estadoTexto)
            html.Append("<td class='action-cell'><div class='action-group'>")
            html.AppendFormat("<a class='btn-action edit' href='NuevoServicio.aspx?editar={0}' title='Editar servicio'><svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z' /></svg></a>", servicio.IdServicio)
            html.AppendFormat("<button class='btn-action toggle' type='button' title='{2} servicio' onclick='return confirmarEstadoServicio(&quot;{3}&quot;, {4}, &quot;{0}|{1}&quot;);'><svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>{5}</svg></button>", servicio.IdServicio, siguienteEstado, accionEstado, HttpUtility.JavaScriptStringEncode(servicio.NombreServicio), If(siguienteEstado, "true", "false"), iconoEstado)
            html.Append("</div></td></tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ObtenerCategoriaServicio(nombre As String) As String
        Dim nombreLower = nombre.ToLowerInvariant()
        If nombreLower.Contains("desayuno") Or nombreLower.Contains("comida") Or nombreLower.Contains("restaurante") Or nombreLower.Contains("bar") Then
            Return "alimentacion"
        ElseIf nombreLower.Contains("spa") Or nombreLower.Contains("masaje") Or nombreLower.Contains("bienestar") Then
            Return "bienestar"
        Else
            Return "servicios"
        End If
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function
End Class
