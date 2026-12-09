Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class EditarUsuario
    Inherits System.Web.UI.Page

    Private ReadOnly _usuarioService As New UsuarioService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me) Then Return

        If Not IsPostBack Then
            CargarUsuarioSesion()
            CargarRoles()
            CargarUsuario()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnGuardar_Click(sender As Object, e As EventArgs)
        Try
            ValidarFormulario()
            Dim usuario = LeerFormulario()
            _usuarioService.ActualizarUsuario(usuario, txtContrasena.Text, Convert.ToInt32(Session("UsuarioId")))
            Response.Redirect("RegistroUsuario.aspx", False)
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
        End Try
    End Sub

    Private Sub ValidarFormulario()
        ValidacionCampos.Requerido(txtNombreUsuario.Text, "usuario")
        ValidacionCampos.LongitudMaxima(txtNombreUsuario.Text, "Usuario", 20)
        If Not String.IsNullOrEmpty(txtContrasena.Text) Then
            ValidacionCampos.LongitudMaxima(txtContrasena.Text, "Contraseña", 20)
        End If
        ValidacionCampos.Requerido(txtPrimerNombre.Text, "primer nombre")
        ValidacionCampos.SoloLetras(txtPrimerNombre.Text, "Primer nombre", 50)
        If Not String.IsNullOrWhiteSpace(txtSegundoNombre.Text) Then ValidacionCampos.SoloLetras(txtSegundoNombre.Text, "Segundo nombre", 50)
        ValidacionCampos.Requerido(txtPrimerApellido.Text, "primer apellido")
        ValidacionCampos.SoloLetras(txtPrimerApellido.Text, "Primer apellido", 50)
        If Not String.IsNullOrWhiteSpace(txtSegundoApellido.Text) Then ValidacionCampos.SoloLetras(txtSegundoApellido.Text, "Segundo apellido", 50)
        ValidacionCampos.Correo(txtCorreo.Text, False)
        If String.IsNullOrWhiteSpace(ddlRol.SelectedValue) Then Throw New ArgumentException("Debe seleccionar un rol.")
    End Sub

    Private Sub CargarUsuarioSesion()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarRoles()
        ddlRol.DataSource = _usuarioService.ObtenerRoles()
        ddlRol.DataTextField = "nombre_rol"
        ddlRol.DataValueField = "id_rol"
        ddlRol.DataBind()
    End Sub

    Private Sub CargarUsuario()
        Dim idUsuario = ObtenerIdUsuario()
        Dim usuario = _usuarioService.ObtenerUsuarioPorId(idUsuario)
        If usuario Is Nothing Then
            Response.Redirect("RegistroUsuario.aspx", False)
            Return
        End If

        txtNombreUsuario.Text = usuario.NombreUsuario
        txtPrimerNombre.Text = usuario.PrimerNombre
        txtSegundoNombre.Text = usuario.SegundoNombre
        txtPrimerApellido.Text = usuario.PrimerApellido
        txtSegundoApellido.Text = usuario.SegundoApellido
        txtCorreo.Text = usuario.CorreoElectronico
        ddlRol.SelectedValue = usuario.IdRol.ToString()
        chkActivo.Checked = usuario.Activo
        chkActivo.Enabled = Not String.Equals(usuario.Rol, "Administrador", StringComparison.OrdinalIgnoreCase)
    End Sub

    Private Function LeerFormulario() As Usuario
        Dim idUsuario As Integer
        Dim idStr As String = If(RouteData.Values("id") IsNot Nothing, RouteData.Values("id").ToString(), Request.QueryString("id"))
        Integer.TryParse(idStr, idUsuario)

        Return New Usuario With {
            .IdUsuario = idUsuario,
            .NombreUsuario = txtNombreUsuario.Text.Trim(),
            .PrimerNombre = txtPrimerNombre.Text.Trim(),
            .SegundoNombre = txtSegundoNombre.Text.Trim(),
            .PrimerApellido = txtPrimerApellido.Text.Trim(),
            .SegundoApellido = txtSegundoApellido.Text.Trim(),
            .CorreoElectronico = txtCorreo.Text.Trim(),
            .IdRol = Convert.ToInt32(ddlRol.SelectedValue),
            .Activo = chkActivo.Checked
        }
    End Function

    Private Function ObtenerIdUsuario() As Integer
        Dim idUsuario As Integer
        If Not Integer.TryParse(Request.QueryString("id"), idUsuario) OrElse idUsuario <= 0 Then
            Throw New Exception("Debe seleccionar un usuario válido.")
        End If
        Return idUsuario
    End Function
End Class
