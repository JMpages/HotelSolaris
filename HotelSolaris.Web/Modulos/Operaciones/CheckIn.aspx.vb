Imports System.Data
Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Negocio

Public Class CheckIn
    Inherits System.Web.UI.Page

    Private ReadOnly _service As New CheckInOutService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarReservas()
            CargarMetricas()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnConfirmarCheckIn_Click(sender As Object, e As EventArgs)
        Dim idReserva As Integer
        If Not Integer.TryParse(hdnReservaCheckIn.Value, idReserva) Then
            MostrarError("Debe seleccionar una reserva válida.")
            CargarReservas()
            CargarMetricas()
            Return
        End If

        Try
            Dim resultado = _service.RegistrarCheckIn(idReserva, Convert.ToInt32(Session("UsuarioId")))
            If resultado.AplicoRecargo Then
                Dim concepto = HttpUtility.UrlEncode(resultado.ConceptoVoucher)
                Response.Redirect("../Pagos/RegistrarPago.aspx?reserva=" & idReserva.ToString(CultureInfo.InvariantCulture) & "&concepto=" & concepto, False)
                Context.ApplicationInstance.CompleteRequest()
                Return
            End If
            lblMensaje.Text = HttpUtility.HtmlEncode(resultado.Mensaje)
            lblMensaje.CssClass = "message"
            CargarReservas()
            CargarMetricas()
        Catch ex As ValidacionException
            MostrarError(ex.Message)
            CargarReservas()
            CargarMetricas()
        Catch ex As Exception
            MostrarError(ex.Message)
            CargarReservas()
            CargarMetricas()
        End Try
    End Sub

    Protected Sub BtnConfirmarCheckOut_Click(sender As Object, e As EventArgs)
        Dim idReserva As Integer
        If Not Integer.TryParse(hdnReservaCheckOut.Value, idReserva) Then
            MostrarError("Debe seleccionar una reserva válida.")
            CargarReservas()
            CargarMetricas()
            Return
        End If

        Try
            Dim evaluacion = _service.EvaluarCheckOut(idReserva)
            If evaluacion.Estado = "bloqueado" AndAlso evaluacion.DebeBloquear AndAlso evaluacion.RequierePagoRecargo Then
                Dim conceptoNoche = HttpUtility.UrlEncode(If(String.IsNullOrEmpty(evaluacion.ConceptoVoucher), "RCCO-" & idReserva.ToString(CultureInfo.InvariantCulture), evaluacion.ConceptoVoucher))
                Response.Redirect("../Pagos/RegistrarPago.aspx?reserva=" & idReserva.ToString(CultureInfo.InvariantCulture) & "&concepto=" & conceptoNoche, False)
                Context.ApplicationInstance.CompleteRequest()
                Return
            End If

            Dim resultado = _service.RegistrarCheckOut(idReserva, Convert.ToInt32(Session("UsuarioId")), 0D, 0D, 0, String.Empty)
            If resultado.requierePagoRecargo AndAlso Not String.IsNullOrEmpty(resultado.conceptoVoucher) Then
                Dim concepto = HttpUtility.UrlEncode(resultado.conceptoVoucher)
                Response.Redirect("../Pagos/RegistrarPago.aspx?reserva=" & idReserva.ToString(CultureInfo.InvariantCulture) & "&concepto=" & concepto, False)
                Context.ApplicationInstance.CompleteRequest()
                Return
            End If
            lblMensaje.Text = HttpUtility.HtmlEncode("Check-out registrado y habitación liberada.")
            lblMensaje.CssClass = "message"
            CargarReservas()
            CargarMetricas()
        Catch ex As ValidacionException
            MostrarError(ex.Message)
            CargarReservas()
            CargarMetricas()
        Catch ex As Exception
            MostrarError(ex.Message)
            CargarReservas()
            CargarMetricas()
        End Try
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarMetricas()
        Try
            Dim tabla = _service.ObtenerReservasParaCheckIn()
            ltlLlegadasHoy.Text = Convert.ToString(tabla.Rows.Count)
            ltlCountCheckIn.Text = Convert.ToString(tabla.Rows.Count)
            Dim salidasHoy = _service.ContarSalidasHoy()
            ltlSalidasHoy.Text = Convert.ToString(salidasHoy)
            ltlCountCheckOut.Text = Convert.ToString(salidasHoy)
            Dim ocupadas = _service.ContarOcupadas()
            Dim totalActivas = _service.ContarTotalActivas()
            ltlOcupadas.Text = Convert.ToString(ocupadas)
            ltlOcupacion.Text = If(totalActivas > 0, Math.Round(ocupadas * 100D / totalActivas, 0).ToString("0") & "%", "0%")
            ltlFechaHoy.Text = DateTime.Now.ToString("dd MMM yyyy", CultureInfo.InvariantCulture)
        Catch
            ltlLlegadasHoy.Text = "0"
            ltlSalidasHoy.Text = "0"
            ltlOcupadas.Text = "0"
            ltlOcupacion.Text = "0%"
            ltlCountCheckIn.Text = "0"
            ltlCountCheckOut.Text = "0"
            ltlFechaHoy.Text = DateTime.Now.ToString("dd MMM yyyy", CultureInfo.InvariantCulture)
        End Try
    End Sub

    Private Sub CargarReservas()
        Try
            Dim tabla = _service.ObtenerReservasParaCheckIn()
            ltlReservas.Text = ConstruirFilas(tabla)
            ltlTotalOperaciones.Text = tabla.Rows.Count.ToString()
        Catch ex As Exception
            MostrarError("No se pudo cargar las reservas para check-in: " & ex.Message)
            ltlReservas.Text = "<tr><td colspan='6'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M21 16v-2l-8-5V3.5c0-.83-.67-1.5-1.5-1.5S10 2.67 10 3.5V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5l8 2.5z'/></svg></div><p class='empty-title'>No hay reservas pendientes para check-in</p><p class='empty-desc'>Las reservas confirmadas aparecerán aquí.</p></div></td></tr>"
            ltlTotalOperaciones.Text = "0"
        End Try
        CargarReservasCheckOut()
    End Sub

    Private Sub CargarReservasCheckOut()
        Try
            Dim tabla = _service.ObtenerReservasParaCheckOut()
            ltlReservasCheckOut.Text = ConstruirFilasCheckOut(tabla)
            ltlTotalCheckOut.Text = tabla.Rows.Count.ToString()
        Catch ex As Exception
            ltlReservasCheckOut.Text = "<tr><td colspan='6'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M21 16v-2l-8-5V3.5c0-.83-.67-1.5-1.5-1.5S10 2.67 10 3.5V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5l8 2.5z'/></svg></div><p class='empty-title'>No se pudo cargar la lista de check-out</p><p class='empty-desc'>Intente de nuevo más tarde.</p></div></td></tr>"
            ltlTotalCheckOut.Text = "0"
        End Try
    End Sub

    Private Sub MostrarError(mensaje As String)
        lblMensaje.Text = HttpUtility.HtmlEncode(mensaje)
        lblMensaje.CssClass = "error"
    End Sub

    Private Shared Function ConstruirFilas(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then
            Return "<tr><td colspan='6'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M21 16v-2l-8-5V3.5c0-.83-.67-1.5-1.5-1.5S10 2.67 10 3.5V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5l8 2.5z'/></svg></div><p class='empty-title'>No hay reservas pendientes para check-in</p><p class='empty-desc'>Las reservas confirmadas aparecerán aquí.</p></div></td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            Dim idReserva = Convert.ToInt32(fila("id_reserva"))
            Dim cliente = (Convert.ToString(fila("nombre")) & " " & Convert.ToString(fila("apellido"))).Trim()
            Dim iniciales = ObtenerIniciales(cliente)
            Dim colores = ObtenerColorAvatar(idReserva)
            Dim clasePago = ObtenerClasePago(Convert.ToString(fila("nombre_estado")))
            Dim saldoPendiente = Convert.ToDecimal(fila("saldo_pendiente"))
            Dim pagado = saldoPendiente <= 0D

            html.Append("<tr>")

            ' Cliente
            html.Append("<td><div class='customer-cell'>")
            html.AppendFormat("<div class='customer-avatar' style='background:{0};color:{1};'>{2}</div>", colores.Background, colores.Foreground, iniciales)
            html.Append("<div class='customer-info'>")
            html.AppendFormat("<span class='customer-name'>{0}</span>", HttpUtility.HtmlEncode(cliente))
            html.AppendFormat("<span class='customer-type'>{0}</span>", "Reserva directa")
            html.Append("</div></div></td>")

            ' Habitación
            html.Append("<td><div class='room-info'>")
            html.AppendFormat("<span class='room-number'>Hab. {0}</span>", HttpUtility.HtmlEncode(Convert.ToString(fila("numero_habitacion"))))
            html.AppendFormat("<span class='room-details'>{0}</span>", HttpUtility.HtmlEncode(Convert.ToString(fila("nombre_tipo"))))
            html.Append("</div></td>")

            ' Entrada
            html.Append("<td><div class='date-info'>")
            html.AppendFormat("<span class='date-main'>{0:dd/MM/yyyy}</span>", Convert.ToDateTime(fila("fecha_entrada")))
            html.AppendFormat("<span class='date-sub'>{0}:00 hrs</span>", DateTime.Now.ToString("HH"))
            html.Append("</div></td>")

            ' Salida
            html.Append("<td><div class='date-info'>")
            html.AppendFormat("<span class='date-main'>{0:dd/MM/yyyy}</span>", Convert.ToDateTime(fila("fecha_salida")))
            Dim noches = CInt((Convert.ToDateTime(fila("fecha_salida")) - Convert.ToDateTime(fila("fecha_entrada"))).TotalDays)
            html.AppendFormat("<span class='date-sub'>{0} noches</span>", noches)
            html.Append("</div></td>")

            ' Estado de Pago
            html.AppendFormat("<td><span class='payment-badge {0}'><span class='dot'></span>{1}</span></td>", clasePago, HttpUtility.HtmlEncode(Convert.ToString(fila("nombre_estado"))))

            ' Acción
            html.Append("<td class='action-cell'>")
            Dim fechaEntrada = Convert.ToDateTime(fila("fecha_entrada"))
            Dim claseAccionCheckIn = If(fechaEntrada.Date = DateTime.Today, "primary", "danger")
            html.AppendFormat("<button class='btn-action {0}' type='button' data-reserva='{1}' data-cliente='{2}' data-habitacion='{3}' data-tipo='{4}' data-entrada='{5:dd/MM/yyyy}' data-salida='{6:dd/MM/yyyy}' data-noches='{7}' data-pago='{8}' data-subtotal='{9}' data-descuento='{10}' onclick='return abrirCheckInModal(this);'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M20 6L9 17l-5-5'/></svg>Realizar Check-In</button>", claseAccionCheckIn, idReserva, HttpUtility.HtmlAttributeEncode(cliente), HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("numero_habitacion"))), HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("nombre_tipo"))), fechaEntrada, Convert.ToDateTime(fila("fecha_salida")), noches, If(pagado, "pagado", "pendiente"), Convert.ToDecimal(fila("subtotal")).ToString("F2", CultureInfo.InvariantCulture), Convert.ToDecimal(fila("descuento")).ToString("F2", CultureInfo.InvariantCulture))
            html.Append("</td></tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ConstruirFilasCheckOut(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then
            Return "<tr><td colspan='6'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4'/><polyline points='16 17 21 12 16 7'/><line x1='21' y1='12' x2='9' y2='12'/></svg></div><p class='empty-title'>No hay reservas en curso para check-out</p><p class='empty-desc'>Las reservas con check-in registrado aparecerán aquí.</p></div></td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            Dim idReserva = Convert.ToInt32(fila("id_reserva"))
            Dim cliente = (Convert.ToString(fila("nombre")) & " " & Convert.ToString(fila("apellido"))).Trim()
            Dim iniciales = ObtenerIniciales(cliente)
            Dim colores = ObtenerColorAvatar(idReserva)
            Dim saldoPendiente = Convert.ToDecimal(fila("saldo_pendiente"))
            Dim pagado = saldoPendiente <= 0D
            Dim clasePago = If(pagado, "paid", "pending")
            Dim estadoPago = If(pagado, "Pagado", "Saldo pendiente")

            html.Append("<tr>")

            html.Append("<td><div class='customer-cell'>")
            html.AppendFormat("<div class='customer-avatar' style='background:{0};color:{1};'>{2}</div>", colores.Background, colores.Foreground, iniciales)
            html.Append("<div class='customer-info'>")
            html.AppendFormat("<span class='customer-name'>{0}</span>", HttpUtility.HtmlEncode(cliente))
            html.AppendFormat("<span class='customer-type'>{0}</span>", "Reserva directa")
            html.Append("</div></div></td>")

            html.Append("<td><div class='room-info'>")
            html.AppendFormat("<span class='room-number'>Hab. {0}</span>", HttpUtility.HtmlEncode(Convert.ToString(fila("numero_habitacion"))))
            html.AppendFormat("<span class='room-details'>{0}</span>", HttpUtility.HtmlEncode(Convert.ToString(fila("nombre_tipo"))))
            html.Append("</div></td>")

            html.Append("<td><div class='date-info'>")
            html.AppendFormat("<span class='date-main'>{0:dd/MM/yyyy}</span>", Convert.ToDateTime(fila("fecha_entrada")))
            html.AppendFormat("<span class='date-sub'>{0}:00 hrs</span>", DateTime.Now.ToString("HH"))
            html.Append("</div></td>")

            html.Append("<td><div class='date-info'>")
            html.AppendFormat("<span class='date-main'>{0:dd/MM/yyyy}</span>", Convert.ToDateTime(fila("fecha_salida")))
            Dim noches = CInt((Convert.ToDateTime(fila("fecha_salida")) - Convert.ToDateTime(fila("fecha_entrada"))).TotalDays)
            html.AppendFormat("<span class='date-sub'>{0} noches</span>", noches)
            html.Append("</div></td>")

            html.AppendFormat("<td><span class='payment-badge {0}'><span class='dot'></span>{1}</span></td>", clasePago, HttpUtility.HtmlEncode(estadoPago))

            html.Append("<td class='action-cell'>")
            Dim fechaSalidaCheckOut = Convert.ToDateTime(fila("fecha_salida"))
            Dim claseAccionCheckOut = If(fechaSalidaCheckOut.Date = DateTime.Today, "primary", "danger")
            Dim totalReserva = Convert.ToDecimal(fila("total"))
            Dim totalPagadoReserva = Convert.ToDecimal(fila("total_pagado"))
            Dim saldoReserva = Convert.ToDecimal(fila("saldo_pendiente"))
            html.AppendFormat("<button class='btn-action {0}' type='button' data-reserva='{1}' data-cliente='{2}' data-habitacion='{3}' data-tipo='{4}' data-entrada='{5:dd/MM/yyyy}' data-salida='{6:dd/MM/yyyy}' data-total='{7}' data-pagado='{8}' data-saldo='{9}' onclick='return abrirCheckOutModal(this);'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M5 12h14'/><path d='m13 6 6 6-6 6'/></svg>Procesar salida</button>", claseAccionCheckOut, idReserva, HttpUtility.HtmlAttributeEncode(cliente), HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("numero_habitacion"))), HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("nombre_tipo"))), Convert.ToDateTime(fila("fecha_entrada")), fechaSalidaCheckOut, totalReserva.ToString("F2", CultureInfo.InvariantCulture), totalPagadoReserva.ToString("F2", CultureInfo.InvariantCulture), saldoReserva.ToString("F2", CultureInfo.InvariantCulture))
            html.Append("</td></tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ObtenerClasePago(estado As String) As String
        Dim clase As String = String.Empty
        Select Case estado.ToLowerInvariant()
            Case "pagado"
                clase = "paid"
            Case "saldo pendiente", "pendiente"
                clase = "pending"
            Case Else
                clase = "no-payment"
        End Select
        Return clase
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
        Dim colorFondo As String
        Dim colorTexto As String

        Select Case id Mod 8
            Case 0
                colorFondo = "#dbeafe"
                colorTexto = "#1e40af"
            Case 1
                colorFondo = "#dcfce7"
                colorTexto = "#166534"
            Case 2
                colorFondo = "#fef3c7"
                colorTexto = "#92400e"
            Case 3
                colorFondo = "#f3e8ff"
                colorTexto = "#6b21a8"
            Case 4
                colorFondo = "#fce7f3"
                colorTexto = "#9d174d"
            Case 5
                colorFondo = "#cffafe"
                colorTexto = "#155e75"
            Case 6
                colorFondo = "#fed7aa"
                colorTexto = "#9a3412"
            Case Else
                colorFondo = "#e9d5ff"
                colorTexto = "#581c87"
        End Select

        Return (colorFondo, colorTexto)
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function
End Class
