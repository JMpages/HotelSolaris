Imports System.Globalization
Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class EditarHabitacion
    Inherits System.Web.UI.Page

    Private ReadOnly _habitacionService As New HabitacionService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarCatalogos()
            CargarHabitacion()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnGuardar_Click(sender As Object, e As EventArgs)
        Try
            Dim habitacion = LeerFormulario()
            habitacion.IdHabitacion = ObtenerIdHabitacion()
            _habitacionService.ActualizarHabitacion(habitacion, Convert.ToInt32(Session("UsuarioId")))
            Response.Redirect("GestionHabitaciones.aspx", False)
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
        End Try
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarCatalogos()
        ddlTipo.DataSource = _habitacionService.ObtenerTiposHabitacion()
        ddlTipo.DataTextField = "nombre_tipo"
        ddlTipo.DataValueField = "id_tipo_habitacion"
        ddlTipo.DataBind()

        ddlEstado.DataSource = _habitacionService.ObtenerEstadosHabitacion()
        ddlEstado.DataTextField = "nombre_estado"
        ddlEstado.DataValueField = "id_estado_habitacion"
        ddlEstado.DataBind()
    End Sub

    Private Sub CargarHabitacion()
        Try
            Dim habitacion = _habitacionService.ObtenerHabitacionPorId(ObtenerIdHabitacion())
            If habitacion Is Nothing Then
                Response.Redirect("GestionHabitaciones.aspx", False)
                Return
            End If

            txtNumero.Text = habitacion.NumeroHabitacion
            ddlTipo.SelectedValue = habitacion.IdTipoHabitacion.ToString()
            txtCapacidad.Text = habitacion.Capacidad.ToString()
            txtPrecio.Text = habitacion.PrecioNoche.ToString("0.00", CultureInfo.InvariantCulture)
            ddlEstado.SelectedValue = habitacion.IdEstadoHabitacion.ToString()
            txtDescripcion.Text = habitacion.Descripcion
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
        End Try
    End Sub

    Private Function LeerFormulario() As Habitacion
        Dim numeroHabitacion = txtNumero.Text.Trim()
        ValidacionCampos.Requerido(numeroHabitacion, "número de habitación")
        If numeroHabitacion.Length > 3 OrElse Not numeroHabitacion.All(AddressOf Char.IsDigit) Then
            Throw New Exception("El número de habitación solo permite números y máximo 3 caracteres.")
        End If

        Dim capacidad = ValidacionCampos.EnteroCorto(txtCapacidad.Text, "Capacidad", 1)
        Dim precio = ValidacionCampos.DecimalSinLimite(txtPrecio.Text, "Precio por noche", 2)

        ValidacionCampos.Requerido(txtDescripcion.Text, "descripción")
        ValidacionCampos.LongitudMaxima(txtDescripcion.Text, "Descripción", 200)

        Return New Habitacion With {
            .NumeroHabitacion = numeroHabitacion,
            .IdTipoHabitacion = Convert.ToInt32(ddlTipo.SelectedValue),
            .Capacidad = capacidad,
            .PrecioNoche = precio,
            .IdEstadoHabitacion = Convert.ToInt32(ddlEstado.SelectedValue),
            .Descripcion = txtDescripcion.Text.Trim()
        }
    End Function

    Private Function ObtenerIdHabitacion() As Integer
        Dim idHabitacion As Integer
        If Not Integer.TryParse(Request.QueryString("id"), idHabitacion) OrElse idHabitacion <= 0 Then
            Throw New Exception("Debe seleccionar una habitación válida.")
        End If

        Return idHabitacion
    End Function
End Class
