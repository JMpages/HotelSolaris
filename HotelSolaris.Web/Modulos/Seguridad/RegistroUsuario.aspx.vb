Imports System.Text
Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class RegistroUsuario
    Inherits System.Web.UI.Page

    Private ReadOnly _usuarioService As New UsuarioService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me) Then Return

        If IsPostBack AndAlso Not String.IsNullOrWhiteSpace(Request.Form("accionEstado")) Then
            CambiarEstadoDesdeTabla(Request.Form("accionEstado"))
            Return
        End If

        If IsPostBack AndAlso Not String.IsNullOrWhiteSpace(Request.Form("idUsuarioEliminar")) Then
            EliminarDesdeTabla(Request.Form("idUsuarioEliminar"))
            Return
        End If

        If Not IsPostBack Then
            CargarUsuarioSesion()
            CargarRoles()
            CargarUsuarios()
            Dim idEditar As Integer
            Dim editarStr As String = If(RouteData.Values("editar") IsNot Nothing, RouteData.Values("editar").ToString(), Request.QueryString("editar"))
            If Integer.TryParse(editarStr, idEditar) AndAlso idEditar > 0 Then
                CargarUsuarioParaEditar(idEditar)
            Else
                PrepararNuevo()
            End If
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnNuevo_Click(sender As Object, e As EventArgs)
        PrepararNuevo()
    End Sub

    Protected Sub BtnCancelar_Click(sender As Object, e As EventArgs)
        PrepararNuevo()
    End Sub

    Protected Sub BtnEliminarUsuario_Click(sender As Object, e As EventArgs)
        EliminarDesdeTabla(Request.Form("idUsuarioEliminar"))
    End Sub

    Protected Sub BtnGuardar_Click(sender As Object, e As EventArgs)
        Try
            ValidarFormulario()
            Dim usuario = LeerFormulario()
            If usuario.IdUsuario > 0 Then
                _usuarioService.ActualizarUsuario(usuario, txtContrasena.Text, Convert.ToInt32(Session("UsuarioId")))
                lblMensaje.Text = "Usuario actualizado correctamente."
            Else
                _usuarioService.GuardarUsuario(usuario, txtContrasena.Text, Convert.ToInt32(Session("UsuarioId")))
                lblMensaje.Text = "Usuario registrado correctamente."
            End If

            lblMensaje.CssClass = "message"
            CargarUsuarios()
            PrepararNuevo()
        Catch ex As Exception
            MostrarError(ex.Message)
        End Try
    End Sub

    Private Sub ValidarFormulario()
        ValidacionCampos.Requerido(txtNombreUsuario.Text, "usuario")
        ValidacionCampos.LongitudMaxima(txtNombreUsuario.Text, "Usuario", 20)
        If String.IsNullOrWhiteSpace(hdnIdUsuario.Value) Then
            ValidacionCampos.Requerido(txtContrasena.Text, "contraseña")
        End If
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

    Private Sub CargarUsuarioParaEditar(idUsuario As Integer)
        Try
            Dim usuario = _usuarioService.ObtenerUsuarioPorId(idUsuario)
            If usuario Is Nothing Then
                MostrarError("No se encontró el usuario seleccionado.")
                Return
            End If

            hdnIdUsuario.Value = usuario.IdUsuario.ToString()
            txtNombreUsuario.Text = usuario.NombreUsuario
            txtContrasena.Text = String.Empty
            txtPrimerNombre.Text = usuario.PrimerNombre
            txtSegundoNombre.Text = usuario.SegundoNombre
            txtPrimerApellido.Text = usuario.PrimerApellido
            txtSegundoApellido.Text = usuario.SegundoApellido
            txtCorreo.Text = usuario.CorreoElectronico
            ddlRol.SelectedValue = usuario.IdRol.ToString()
            chkActivo.Checked = usuario.Activo
        chkActivo.Enabled = Not String.Equals(usuario.Rol, "Administrador", StringComparison.OrdinalIgnoreCase)
            ltlTituloFormulario.Text = "Editar usuario"
            btnGuardar.Text = "Guardar cambios"
        Catch ex As Exception
            MostrarError(ex.Message)
        End Try
    End Sub

    Private Sub CambiarEstadoDesdeTabla(valor As String)
        Try
            CargarUsuarioSesion()
            CargarRoles()
            Dim partes = valor.Split("|"c)
            Dim idUsuario = Convert.ToInt32(partes(0))
            Dim activo = Convert.ToBoolean(partes(1))
            _usuarioService.CambiarEstado(idUsuario, activo, Convert.ToInt32(Session("UsuarioId")))
            lblMensaje.Text = If(activo, "Usuario activado correctamente.", "Usuario desactivado correctamente.")
            lblMensaje.CssClass = "message"
            CargarUsuarios()
        Catch ex As Exception
            MostrarError(ex.Message)
        End Try
    End Sub

    Private Sub EliminarDesdeTabla(valor As String)
        Try
            Dim idUsuario As Integer
            If Not Integer.TryParse(valor, idUsuario) Then Throw New ArgumentException("El usuario seleccionado no es válido.")

            _usuarioService.EliminarUsuario(idUsuario, Convert.ToInt32(Session("UsuarioId")))
            lblMensaje.Text = "Usuario eliminado definitivamente."
            lblMensaje.CssClass = "message"
            CargarUsuarios()
        Catch ex As Exception
            MostrarError(ex.Message)
        End Try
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

    Private Sub CargarUsuarios()
        Try
            ltlUsuarios.Text = ConstruirFilas(_usuarioService.ObtenerUsuarios())
        Catch
            MostrarError("No se pudo cargar la lista de usuarios. Verifique XAMPP/MySQL.")
            ltlUsuarios.Text = "<tr class='empty-row'><td colspan='6'>No hay usuarios para mostrar.</td></tr>"
        End Try
    End Sub

    Private Sub PrepararNuevo()
        hdnIdUsuario.Value = String.Empty
        txtNombreUsuario.Text = String.Empty
        txtContrasena.Text = String.Empty
        txtPrimerNombre.Text = String.Empty
        txtSegundoNombre.Text = String.Empty
        txtPrimerApellido.Text = String.Empty
        txtSegundoApellido.Text = String.Empty
        txtCorreo.Text = String.Empty
        If ddlRol.Items.Count > 0 Then ddlRol.SelectedIndex = 0
        chkActivo.Checked = True
        ltlTituloFormulario.Text = "Nuevo usuario"
        btnGuardar.Text = "Guardar usuario"
    End Sub

    Private Function LeerFormulario() As Usuario
        Dim idUsuario As Integer
        Integer.TryParse(hdnIdUsuario.Value, idUsuario)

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

    Private Sub MostrarError(mensaje As String)
        lblMensaje.Text = HttpUtility.HtmlEncode(mensaje)
        lblMensaje.CssClass = "message error"
    End Sub

    Private Shared Function ConstruirFilas(usuarios As List(Of Usuario)) As String
        If usuarios.Count = 0 Then
            Return "<tr class='empty-row'><td colspan='6'>No hay usuarios registrados.</td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each usuario In usuarios
            Dim estadoTexto = If(usuario.Activo, "Activo", "Inactivo")
            Dim estadoClase = If(usuario.Activo, "active", "inactive")
            Dim siguienteEstado = Not usuario.Activo
            Dim accionEstado = If(usuario.Activo, "Desactivar", "Activar")
            Dim iconoEstado = If(usuario.Activo, "<img src='../../Content/img/desactivar-usuario.png' alt='' width='17' height='17' />", "<svg width='17' height='17' viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 5v14' /><path d='M5 12h14' /></svg>")

            html.Append("<tr>")
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(usuario.NombreUsuario))
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(usuario.NombreCompleto))
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(usuario.CorreoElectronico), "-", usuario.CorreoElectronico)))
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(usuario.Rol))
            html.AppendFormat("<td><span class='badge {0}'>{1}</span></td>", estadoClase, estadoTexto)
            html.Append("<td><div class='actions'>")
            html.AppendFormat("<a class='action-link' href='EditarUsuario.aspx?id={0}' title='Editar usuario' aria-label='Editar usuario {0}'><svg width='17' height='17' viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 20h9' /><path d='M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z' /></svg></a>", usuario.IdUsuario)
            If Not (usuario.Activo AndAlso String.Equals(usuario.Rol, "Administrador", StringComparison.OrdinalIgnoreCase)) Then
            html.AppendFormat("<button class='action-link warning' type='button' title='{2} usuario' onclick='return confirmarEstado(""{3}"", {4}, ""{0}|{1}"");'>{5}</button>", usuario.IdUsuario, siguienteEstado, accionEstado, HttpUtility.JavaScriptStringEncode(usuario.NombreUsuario), If(siguienteEstado, "true", "false"), iconoEstado)
            End If
                html.AppendFormat("<button class='action-link danger' type='button' title='Eliminar usuario' aria-label='Eliminar usuario {0}' onclick='return confirmarEliminarUsuario(""{1}"", {0});'><svg width='17' height='17' viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 6h18' /><path d='M8 6V4h8v2' /><path d='M6 6l1 15h10l1-15' /><path d='M10 11v6' /><path d='M14 11v6' /></svg></button>", usuario.IdUsuario, HttpUtility.JavaScriptStringEncode(usuario.NombreUsuario))
            html.Append("</div></td></tr>")
        Next

        Return html.ToString()
    End Function
End Class
