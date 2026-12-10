Imports System.Globalization
Imports System.Text
Imports System.Web
Imports System.Web.UI.WebControls
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class CrearReserva
    Inherits System.Web.UI.Page

    Private ReadOnly _reservaService As New ReservaService()
    Private ReadOnly _servicioService As New ServicioService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return
        If Not IsPostBack Then
            txtFechaEntrada.Text = Date.Today.ToString("yyyy-MM-dd")
            CargarUsuario()
            CargarCatalogos()
            txtFechaSalida.Text = String.Empty
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnGuardar_Click(sender As Object, e As EventArgs)
        Dim idReserva As Integer
        Try
            idReserva = _reservaService.RegistrarReserva(LeerFormulario())
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
            Return
        End Try

        Dim idsServicios = ObtenerIdsServiciosSeleccionados()
        If idsServicios.Count = 0 Then
            Response.Redirect("ConsultarReservas.aspx", False)
            Return
        End If

        Dim idUsuario = Convert.ToInt32(Session("UsuarioId"))
        For Each idServicio In idsServicios
            Try
                _servicioService.AgregarServicioReserva(idReserva, idServicio, 1, idUsuario)
            Catch ex As Exception
                lblMensaje.Text = HttpUtility.HtmlEncode("La reserva #" & idReserva & " fue creada, pero no se pudo agregar el servicio #" & idServicio & ": " & ex.Message & " Puede agregar los servicios restantes desde Servicios por reserva.")
                Return
            End Try
        Next

        Response.Redirect("ConsultarReservas.aspx", False)
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarCatalogos()
        ddlCliente.Items.Clear()
        ddlCliente.Items.Add(New ListItem("Seleccione un cliente", ""))
        For Each fila As Data.DataRow In _reservaService.ObtenerClientesActivos().Rows
            Dim nombreCompleto = (Convert.ToString(fila("nombre")) & " " & Convert.ToString(fila("apellido"))).Trim()
            Dim idCliente = Convert.ToString(fila("id_cliente"))
            ddlCliente.Items.Add(New ListItem(nombreCompleto, idCliente))
        Next

        ddlHabitacion.Items.Clear()
        ddlHabitacion.Items.Add(New ListItem("Seleccione una habitación", ""))
        For Each fila As Data.DataRow In _reservaService.ObtenerHabitaciones().Rows
            Dim precio = Convert.ToDecimal(fila("precio_noche"))
            Dim texto = String.Format(CultureInfo.CreateSpecificCulture("es-PA"), "{0} - {1} (${2:N2})", fila("numero_habitacion"), fila("nombre_tipo"), precio)
            Dim item As New ListItem(texto, Convert.ToString(fila("id_habitacion")))
            item.Attributes("data-precio") = precio.ToString("0.00", CultureInfo.InvariantCulture)
            item.Attributes("data-capacidad") = Convert.ToInt32(fila("capacidad")).ToString(CultureInfo.InvariantCulture)
            ddlHabitacion.Items.Add(item)
        Next

        ddlEstado.DataSource = _reservaService.ObtenerEstadosReserva()
        ddlEstado.DataTextField = "nombre_estado"
        ddlEstado.DataValueField = "id_estado_reserva"
        ddlEstado.DataBind()
        ddlHabitacion.Attributes("onchange") = "updateSummary()"
        txtFechaEntrada.Attributes("onchange") = "updateSummary()"
        txtFechaSalida.Attributes("onchange") = "updateSummary()"
        txtHuespedes.Attributes("oninput") = "updateSummary()"
        txtDescuento.Attributes("oninput") = "updateSummary()"
        CargarTarjetasServicios()
    End Sub

    Private Sub CargarTarjetasServicios()
        Dim servicios = _servicioService.ObtenerServicios()
        Dim html As New StringBuilder()
        Dim cultura = CultureInfo.CreateSpecificCulture("es-PA")
        For Each servicio As Servicio In servicios
            If Not servicio.Activo Then Continue For
            html.Append("<button type=""button"" class=""servicio-card"" data-id=""")
            html.Append(servicio.IdServicio)
            html.Append(""" data-precio=""")
            html.Append(servicio.Precio.ToString("0.00", CultureInfo.InvariantCulture))
            html.Append(""" onclick=""toggleServicio(this)"">")
            html.Append("<span class=""servicio-nombre"">")
            html.Append(HttpUtility.HtmlEncode(servicio.NombreServicio))
            html.Append("</span>")
            html.Append("<span class=""servicio-precio"">")
            html.Append(HttpUtility.HtmlEncode("$" & servicio.Precio.ToString("N2", cultura)))
            html.Append("</span>")
            html.Append("<span class=""servicio-check""><svg viewBox=""0 0 24 24"" fill=""none"" stroke=""currentColor""><path d=""m8 12 3 3 5-6"" /></svg></span>")
            html.Append("</button>")
        Next
        litServiciosGrid.Text = html.ToString()
    End Sub

    Private Function ObtenerIdsServiciosSeleccionados() As List(Of Integer)
        Dim resultado As New List(Of Integer)()
        Dim crudo = hdnServiciosSeleccionados.Value
        If String.IsNullOrWhiteSpace(crudo) Then Return resultado
        For Each parte In crudo.Split(","c)
            Dim id As Integer
            If Integer.TryParse(parte.Trim(), id) AndAlso id > 0 AndAlso Not resultado.Contains(id) Then
                resultado.Add(id)
            End If
        Next
        Return resultado
    End Function

    Private Function LeerFormulario() As Reserva
        Dim fechaEntrada As Date
        Dim fechaSalida As Date
        Dim huespedes As Integer
        Dim descuento As Decimal
        If Not Date.TryParse(txtFechaEntrada.Text, fechaEntrada) Then Throw New Exception("La fecha de entrada no es válida.")
        If Not Date.TryParse(txtFechaSalida.Text, fechaSalida) Then Throw New Exception("La fecha de salida no es válida.")
        If String.IsNullOrWhiteSpace(ddlCliente.SelectedValue) Then Throw New Exception("Debe seleccionar un cliente.")
        If String.IsNullOrWhiteSpace(ddlHabitacion.SelectedValue) Then Throw New Exception("Debe seleccionar una habitación.")
        huespedes = ValidacionCampos.EnteroCorto(txtHuespedes.Text, "Cantidad de huéspedes", 1)
        descuento = ValidacionCampos.EnteroCorto(txtDescuento.Text, "Descuento", 2)
        ValidacionCampos.Requerido(txtObservaciones.Text, "observaciones")
        ValidacionCampos.LongitudMaxima(txtObservaciones.Text, "Observaciones", 200)

        Dim idHabitacion = Convert.ToInt32(ddlHabitacion.SelectedValue)
        Dim tarifa = _reservaService.ObtenerPrecioHabitacion(idHabitacion)
        Dim noches = Math.Max(0, CInt((fechaSalida - fechaEntrada).TotalDays))
        Dim subtotal = tarifa * noches
        Dim descuentoMonto = subtotal * (descuento / 100D)

        Return New Reserva With {
            .IdCliente = Convert.ToInt32(ddlCliente.SelectedValue),
            .IdHabitacion = idHabitacion,
            .FechaEntrada = fechaEntrada,
            .FechaSalida = fechaSalida,
            .CantidadHuespedes = huespedes,
            .Descuento = descuentoMonto,
            .IdEstadoReserva = Convert.ToInt32(ddlEstado.SelectedValue),
            .Observaciones = txtObservaciones.Text.Trim(),
            .IdUsuarioRegistro = Convert.ToInt32(Session("UsuarioId"))
        }
    End Function
End Class
