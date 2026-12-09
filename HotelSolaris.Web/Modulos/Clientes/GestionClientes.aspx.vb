Imports System.Linq
Imports System.Text
Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class GestionClientes
    Inherits System.Web.UI.Page

    Private ReadOnly _clienteService As New ClienteService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarClientes()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnEliminarCliente_Click(sender As Object, e As EventArgs)
        Dim idCliente As Integer
        If Integer.TryParse(hdnClienteEliminar.Value, idCliente) Then
            Try
                _clienteService.EliminarCliente(idCliente, Convert.ToInt32(Session("UsuarioId")))
                CargarClientes()
            Catch ex As Exception
                lblError.Text = HttpUtility.HtmlEncode(ex.Message)
            End Try
        End If
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarClientes()
        Try
            Dim clientes = _clienteService.ObtenerClientes().Where(Function(cliente) cliente.Activo).ToList()
            ltlClientes.Text = ConstruirFilas(clientes, _clienteService.ObtenerIdsHospedadosHoy())
            ltlTotalClientes.Text = clientes.Count & " registrado" & If(clientes.Count <> 1, "s", "")
            ltlResumenClientes.Text = clientes.Count.ToString()
        Catch
            lblError.Text = "No se pudo cargar la lista de clientes. Verifique que MySQL este activo en XAMPP."
            ltlClientes.Text = "<tr><td colspan='5'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M16 7a4 4 0 11-8 0 4 4 0 018 0z'/><path d='M12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z'/></svg></div><p class='empty-title'>No hay clientes registrados</p><p class='empty-desc'>Los nuevos clientes aparecerán aquí.</p></div></td></tr>"
            ltlTotalClientes.Text = "0 registrados"
            ltlResumenClientes.Text = "0"
        End Try
    End Sub

    Private Shared Function ConstruirFilas(clientes As List(Of Cliente), hospedadosHoy As HashSet(Of Integer)) As String
        If clientes.Count = 0 Then
            Return "<tr><td colspan='5'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M16 7a4 4 0 11-8 0 4 4 0 018 0z'/><path d='M12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z'/></svg></div><p class='empty-title'>No hay clientes registrados</p><p class='empty-desc'>Los nuevos clientes aparecerán aquí.</p></div></td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each cliente In clientes
            Dim iniciales = ObtenerIniciales(cliente.NombreCompleto)
            Dim colores = ObtenerColorAvatar(cliente.IdCliente)

            html.AppendFormat("<tr data-hospedado='{2}' data-estado='{0}' data-tipo='{1}'>", If(cliente.Activo, "activo", "inactivo"), If(If(cliente.Nacionalidad, String.Empty).Trim().StartsWith("Panam", StringComparison.OrdinalIgnoreCase), "cedula", "pasaporte"), If(hospedadosHoy.Contains(cliente.IdCliente), "true", "false"))

            ' Cliente con avatar
            html.Append("<td><div class='customer-cell'>")
            html.AppendFormat("<div class='customer-avatar' style='background:{0};color:{1};'>{2}</div>", colores.Background, colores.Foreground, iniciales)
            html.Append("<div class='customer-info'>")
            html.AppendFormat("<span class='customer-name'>{0}</span>", HttpUtility.HtmlEncode(cliente.NombreCompleto))
            html.AppendFormat("<span class='customer-type'>{0}</span>", If(String.IsNullOrWhiteSpace(cliente.Nacionalidad), "Cliente Regular", cliente.Nacionalidad))
            html.Append("</div></div></td>")

            ' Documento
            html.AppendFormat("<td><span class='doc-badge'>{0}</span></td>", HttpUtility.HtmlEncode(cliente.DocumentoIdentidad))

            ' Teléfono
            html.Append("<td><div class='phone-cell'>")
            html.Append("<svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z'/></svg>")
            html.AppendFormat("<span>{0}</span>", HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(cliente.Telefono), "—", cliente.Telefono)))
            html.Append("</div></td>")

            ' Correo
            html.AppendFormat("<td class='email-cell'>{0}</td>", HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(cliente.CorreoElectronico), "—", cliente.CorreoElectronico)))

            ' Acciones
            html.Append("<td><div class='actions-cell'>")
            html.AppendFormat("<a class='action-btn edit' href='EditarCliente.aspx?id={0}' title='Editar cliente'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z'/></svg></a>", cliente.IdCliente)
            html.AppendFormat("<button class='action-btn delete' type='button' onclick='return confirmarEliminarCliente({0}, ""{1}"");' title='Eliminar registro'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 6h18'/><path d='M8 6V4h8v2'/><path d='M6 6l1 15h10l1-15'/><path d='M10 11v6'/><path d='M14 11v6'/></svg></button>", cliente.IdCliente, HttpUtility.JavaScriptStringEncode(cliente.NombreCompleto))
            html.Append("</div></td></tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ObtenerIniciales(nombre As String) As String
        If String.IsNullOrWhiteSpace(nombre) Then
            Return "HS"
        End If

        Dim partes = nombre.Trim().Split({" "c}, StringSplitOptions.RemoveEmptyEntries)
        If partes.Length = 1 Then
            Return partes(0).Substring(0, 1).ToUpperInvariant()
        End If

        Return (partes(0).Substring(0, 1) & partes(partes.Length - 1).Substring(0, 1)).ToUpperInvariant()
    End Function

    Private Shared Function ObtenerColorAvatar(id As Integer) As (Background As String, Foreground As String)
        Dim colores() As (Background As String, Foreground As String) = {
            ("#dbeafe", "#1e40af"),
            ("#dcfce7", "#166534"),
            ("#fef3c7", "#92400e"),
            ("#f3e8ff", "#6b21a8"),
            ("#fce7f3", "#9d174d"),
            ("#cffafe", "#155e75"),
            ("#fed7aa", "#9a3412"),
            ("#e9d5ff", "#581c87")
        }
        Return colores(id Mod colores.Length)
    End Function
End Class
