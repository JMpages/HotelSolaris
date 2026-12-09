Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class NuevoUsuario
    Inherits System.Web.UI.Page

    Private ReadOnly _usuarioService As New UsuarioService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me) Then Return

        If Not IsPostBack Then
            CargarUsuarioSesion()
            CargarRoles()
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
            _usuarioService.GuardarUsuario(LeerFormulario(), txtContrasena.Text, Convert.ToInt32(Session("UsuarioId")))
            Response.Redirect("RegistroUsuario.aspx", False)
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
        End Try
    End Sub

    Private Sub ValidarFormulario()
        ValidacionCampos.Requerido(txtNombreUsuario.Text, "usuario")
        ValidacionCampos.LongitudMaxima(txtNombreUsuario.Text, "Usuario", 20)
        ValidacionCampos.Requerido(txtContrasena.Text, "contraseña")
        ValidacionCampos.LongitudMaxima(txtContrasena.Text, "Contraseña", 20)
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

    Private Function LeerFormulario() As Usuario
        Return New Usuario With {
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
End Class
