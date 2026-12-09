Imports System.Globalization
Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class NuevoServicio
    Inherits System.Web.UI.Page

    Private ReadOnly _servicioService As New ServicioService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me) Then Return

        If Not IsPostBack Then
            CargarUsuarioSesion()
            PrepararFormulario()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnGuardar_Click(sender As Object, e As EventArgs)
        Try
            Dim servicio = LeerFormulario()
            _servicioService.GuardarServicio(servicio, Convert.ToInt32(Session("UsuarioId")))
            Response.Redirect("GestionServicios.aspx", False)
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

    Private Sub PrepararFormulario()
        Dim idEditar As Integer
        If Integer.TryParse(Request.QueryString("editar"), idEditar) AndAlso idEditar > 0 Then
            CargarServicioParaEditar(idEditar)
            Return
        End If

        hdnIdServicio.Value = String.Empty
        txtNombreServicio.Text = String.Empty
        txtPrecio.Text = String.Empty
        txtDescripcion.Text = String.Empty
        chkActivo.Checked = True
        ltlTituloPagina.Text = "Nuevo servicio"
    End Sub

    Private Sub CargarServicioParaEditar(idServicio As Integer)
        Dim servicio = _servicioService.ObtenerServicioPorId(idServicio)
        If servicio Is Nothing Then
            MostrarError("No se encontró el servicio seleccionado.")
            Return
        End If

        hdnIdServicio.Value = servicio.IdServicio.ToString()
        txtNombreServicio.Text = servicio.NombreServicio
        txtPrecio.Text = servicio.Precio.ToString("0.00", CultureInfo.InvariantCulture)
        txtDescripcion.Text = servicio.Descripcion
        chkActivo.Checked = servicio.Activo
        ltlTituloPagina.Text = "Editar servicio"
    End Sub

    Private Function LeerFormulario() As Servicio
        Dim idServicio As Integer

        Integer.TryParse(hdnIdServicio.Value, idServicio)
        ValidacionCampos.SoloLetras(txtNombreServicio.Text, "Servicio", 45)
        Dim precio = ValidacionCampos.DecimalSinLimite(txtPrecio.Text, "Precio", 2)
        ValidacionCampos.Requerido(txtDescripcion.Text, "descripción")
        ValidacionCampos.LongitudMaxima(txtDescripcion.Text, "Descripción", 200)

        Return New Servicio With {
            .IdServicio = idServicio,
            .NombreServicio = txtNombreServicio.Text.Trim(),
            .Descripcion = txtDescripcion.Text.Trim(),
            .Precio = precio,
            .Activo = chkActivo.Checked
        }
    End Function

    Private Sub MostrarError(mensaje As String)
        lblMensaje.Text = HttpUtility.HtmlEncode(mensaje)
        lblMensaje.CssClass = "message error"
    End Sub
End Class
