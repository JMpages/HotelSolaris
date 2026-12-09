Imports System.Web
Imports System.Text.RegularExpressions
Imports System.Data
Imports System.Text
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class EditarCliente
    Inherits System.Web.UI.Page

    Private ReadOnly _clienteService As New ClienteService()

    Public ReadOnly Property JsonPaises As String
        Get
            Dim dt = _clienteService.ObtenerPaises()
            Dim sb As New StringBuilder("[")
            Dim primero = True
            For Each row As DataRow In dt.Rows
                If Not primero Then sb.Append(",")
                sb.Append("{""id"":").Append(row("id_pais").ToString())
                sb.Append(",""nombre"":""").Append(row("nombre").ToString().Replace("""", "\""")).Append("""}")
                primero = False
            Next
            sb.Append("]")
            Return sb.ToString()
        End Get
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarCliente()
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

            Dim idCliente = ObtenerIdCliente()
            Dim nombrePais = ObtenerNombrePais()

            Dim cliente As New Cliente With {
                .IdCliente = idCliente,
                .Nombre = txtNombre.Text.Trim(),
                .Apellido = txtApellido.Text.Trim(),
                .DocumentoIdentidad = ObtenerDocumento(),
                .Telefono = txtTelefono.Text.Trim(),
                .CorreoElectronico = txtCorreo.Text.Trim(),
                .IdPais = Convert.ToInt32(hfPais.Value),
                .Nacionalidad = nombrePais,
                .Direccion = txtDireccion.Text.Trim(),
                .Activo = True
            }

            _clienteService.ActualizarCliente(cliente, Convert.ToInt32(Session("UsuarioId")))
            Response.Redirect("GestionClientes.aspx", False)
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
        End Try
    End Sub

    Private Sub ValidarFormulario()
        ValidacionCampos.SoloLetras(txtNombre.Text, "Nombre", 20)
        ValidacionCampos.SoloLetras(txtApellido.Text, "Apellido", 20)
        ValidacionCampos.Telefono(txtTelefono.Text)
        ValidacionCampos.Correo(txtCorreo.Text)
        If hfPais.Value = "0" Then Throw New ArgumentException("Debe seleccionar un país.")
        ValidarDocumento()
        ValidacionCampos.Requerido(txtDireccion.Text, "dirección")
        ValidacionCampos.LongitudMaxima(txtDireccion.Text, "Dirección", 200)
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))

        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarCliente()
        Try
            Dim cliente = _clienteService.ObtenerClientePorId(ObtenerIdCliente())
            If cliente Is Nothing OrElse Not cliente.Activo Then
                Response.Redirect("GestionClientes.aspx", False)
                Return
            End If

            txtNombre.Text = cliente.Nombre
            txtApellido.Text = cliente.Apellido
            Dim partesDocumento = cliente.DocumentoIdentidad.Split("-"c)
            If partesDocumento.Length = 3 Then
                Dim prefijo = partesDocumento(0).PadLeft(2, "0"c)
                If txtPrefijo.Items.FindByValue(prefijo) IsNot Nothing Then txtPrefijo.SelectedValue = prefijo
                txtTomo.Text = partesDocumento(1)
                txtAsiento.Text = partesDocumento(2)
            Else
                txtPasaporte.Text = cliente.DocumentoIdentidad
            End If
            txtTelefono.Text = cliente.Telefono
            txtCorreo.Text = cliente.CorreoElectronico
            If cliente.IdPais.HasValue Then
                hfPais.Value = cliente.IdPais.Value.ToString()
            End If
            txtDireccion.Text = cliente.Direccion
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
        End Try
    End Sub

    Private Function ObtenerNombrePais() As String
        Dim dt = _clienteService.ObtenerPaises()
        Dim rows = dt.Select("id_pais = " & hfPais.Value)
        If rows.Length > 0 Then Return rows(0)("nombre").ToString()
        Return ""
    End Function

    Private Sub ValidarDocumento()
        If ObtenerNombrePais() = "Panamá" Then
            If Not Regex.IsMatch(txtPrefijo.SelectedValue.Trim(), "^(?:0[1-9]|1[0-3])$") Then Throw New ArgumentException("El prefijo debe estar entre 01 y 13.")
            If Not Regex.IsMatch(txtTomo.Text.Trim(), "^[1-9][0-9]{0,3}$") Then Throw New ArgumentException("El tomo debe tener de 1 a 4 dígitos y no iniciar en cero.")
            If Not Regex.IsMatch(txtAsiento.Text.Trim(), "^[1-9][0-9]{0,3}$") Then Throw New ArgumentException("El asiento debe tener de 1 a 4 dígitos y no iniciar en cero.")
        ElseIf String.IsNullOrWhiteSpace(txtPasaporte.Text) Then
            Throw New ArgumentException("El pasaporte es obligatorio.")
        End If
    End Sub

    Private Function ObtenerDocumento() As String
        If ObtenerNombrePais() = "Panamá" Then Return txtPrefijo.SelectedValue.Trim() & "-" & txtTomo.Text.Trim() & "-" & txtAsiento.Text.Trim()
        Return txtPasaporte.Text.Trim()
    End Function

    Private Function ObtenerIdCliente() As Integer
        Dim idCliente As Integer
        If Not Integer.TryParse(Request.QueryString("id"), idCliente) OrElse idCliente <= 0 Then
            Throw New Exception("Debe seleccionar un cliente válido.")
        End If

        Return idCliente
    End Function
End Class
