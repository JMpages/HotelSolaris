Imports System.Globalization
Imports System.Web
Imports System.Web.UI.WebControls
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class EditarReserva
    Inherits System.Web.UI.Page

    Private ReadOnly _reservaService As New ReservaService()
    Protected _reservaOriginal As Reserva = Nothing

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return
        If Not IsPostBack Then
            CargarUsuario()
            CargarCatalogos()
            CargarReserva()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnGuardar_Click(sender As Object, e As EventArgs)
        Try
            Dim idReserva = ObtenerIdReserva()
            _reservaOriginal = _reservaService.ObtenerReservaPorId(idReserva)

            If _reservaOriginal IsNot Nothing AndAlso _reservaOriginal.FechaSalida < Date.Today Then
                lblMensaje.Text = "La reserva ya finalizó. No se puede modificar."
                lblMensaje.CssClass = "error"
                Return
            End If

            Dim reserva = LeerFormulario()
            reserva.IdReserva = idReserva

            reserva.IdCliente = _reservaOriginal.IdCliente
            If _reservaOriginal.FechaEntrada = Date.Today Then
                If reserva.FechaEntrada <> _reservaOriginal.FechaEntrada OrElse reserva.FechaSalida <> _reservaOriginal.FechaSalida Then
                    Dim recargo = Math.Round(_reservaOriginal.Subtotal * 0.05D, 2)
                    reserva.Subtotal = _reservaOriginal.Subtotal + recargo
                    reserva.Impuestos = Math.Round(reserva.Subtotal * 0.07D, 2)
                    reserva.Total = Math.Max(0D, reserva.Subtotal + reserva.Impuestos - reserva.Descuento)
                    _reservaService.ActualizarReservaConRecargo(reserva, recargo)
                    Response.Redirect("ConsultarReservas.aspx", False)
                    Return
                End If
            End If

            _reservaService.ActualizarReserva(reserva)
            Response.Redirect("ConsultarReservas.aspx", False)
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
    End Sub

    Private Sub CargarReserva()
        Try
            Dim reserva = _reservaService.ObtenerReservaPorId(ObtenerIdReserva())
            If reserva Is Nothing Then
                Response.Redirect("ConsultarReservas.aspx", False)
                Return
            End If
            _reservaOriginal = reserva
            ddlCliente.SelectedValue = reserva.IdCliente.ToString()
            ddlHabitacion.SelectedValue = reserva.IdHabitacion.ToString()
            txtFechaEntrada.Text = reserva.FechaEntrada.ToString("yyyy-MM-dd")
            txtFechaSalida.Text = reserva.FechaSalida.ToString("yyyy-MM-dd")
            txtHuespedes.Text = reserva.CantidadHuespedes.ToString()
            txtTarifa.Text = "$" & reserva.TarifaNoche.ToString("0.00", CultureInfo.InvariantCulture)
            Dim descuentoPorcentaje = If(reserva.Subtotal <= 0D, 0D, reserva.Descuento / reserva.Subtotal * 100D)
            txtDescuento.Text = descuentoPorcentaje.ToString("0.##", CultureInfo.InvariantCulture)
            ddlEstado.SelectedValue = reserva.IdEstadoReserva.ToString()
            txtObservaciones.Text = reserva.Observaciones

            ddlCliente.Enabled = False

            If reserva.FechaSalida < Date.Today Then
                ddlEstado.SelectedValue = "5"
                ddlHabitacion.Enabled = False
                txtFechaEntrada.Enabled = False
                txtFechaSalida.Enabled = False
                txtHuespedes.Enabled = False
                txtDescuento.Enabled = False
                ddlEstado.Enabled = False
                txtObservaciones.Enabled = False
                btnGuardar.Enabled = False
                btnGuardar.CssClass = "button primary disabled"
                lblMensaje.Text = "La reserva ya finalizó. No se puede modificar."
                lblMensaje.CssClass = "message"
            End If
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
        End Try
    End Sub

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

    Private Function ObtenerIdReserva() As Integer
        Dim idReserva As Integer
        If Not Integer.TryParse(Request.QueryString("id"), idReserva) OrElse idReserva <= 0 Then
            Throw New Exception("Debe seleccionar una reserva válida.")
        End If
        Return idReserva
    End Function
End Class
