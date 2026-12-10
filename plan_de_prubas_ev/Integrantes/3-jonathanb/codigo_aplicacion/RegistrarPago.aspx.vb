Imports System.Data
Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Negocio

Public Class RegistrarPago
    Inherits System.Web.UI.Page

    Private ReadOnly _pagoService As New PagoService()
    Private _conceptoRecargo As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarCatalogosPago()
            PreseleccionarReservaDesdeQuery()
            PreseleccionarConceptoRecargo()
            CargarMetricas()
            CargarPagos()
        ElseIf hdnModalPagoAbierto.Value = "1" Then
            ClientScript.RegisterStartupScript(GetType(Page), "reopenPagoModal",
                "document.getElementById('payment-modal').classList.add('visible'); if (typeof updateFooterTotal==='function') updateFooterTotal();", True)
        End If
    End Sub

    Private Sub PreseleccionarReservaDesdeQuery()
        Dim valor = Request.QueryString("reserva")
        If String.IsNullOrWhiteSpace(valor) Then Return
        Dim idReserva As Integer
        If Not Integer.TryParse(valor, idReserva) Then Return
        Dim item = ddlReserva.Items.FindByValue(idReserva.ToString(CultureInfo.InvariantCulture))
        If item Is Nothing Then Return
        ddlReserva.SelectedValue = item.Value
        CargarResumenReserva()
    End Sub

    Private Sub PreseleccionarConceptoRecargo()
        Dim concepto = Request.QueryString("concepto")
        If String.IsNullOrWhiteSpace(concepto) Then Return
        concepto = concepto.Trim().ToUpperInvariant()
        If Not (concepto.StartsWith("RCCI-") OrElse concepto.StartsWith("RCCO-")) Then Return
        _conceptoRecargo = concepto
        pnlConceptoRecargo.Visible = True
        ltlConceptoRecargo.Text = HttpUtility.HtmlEncode(concepto)
        Dim prefijo = If(concepto.StartsWith("RCCI-"), "recargo early check-in (+25%)", "recargo late check-out (+50%) / noche extra")
        ltlConceptoRecargoDetalle.Text = "Concepto: " & HttpUtility.HtmlEncode(prefijo) & " • Voucher: " & HttpUtility.HtmlEncode(concepto)
        txtJustificacion.Text = concepto
    End Sub

    Private Sub CargarCatalogosPago()
        ddlReserva.DataSource = _pagoService.ObtenerReservasConSaldo()
        ddlReserva.DataTextField = "descripcion_reserva"
        ddlReserva.DataValueField = "id_reserva"
        ddlReserva.DataBind()
        ddlReserva.Items.Insert(0, New ListItem("Seleccione una reserva con saldo", ""))
        CargarResumenReserva()
    End Sub

    Protected Sub DdlReserva_SelectedIndexChanged(sender As Object, e As EventArgs)
        CargarResumenReserva()
    End Sub

    Private Sub CargarResumenReserva()
        ltlTotalReserva.Text = "$0.00"
        ltlPagado.Text = "$0.00"
        ltlSaldo.Text = "$0.00"
        txtMonto.Text = String.Empty
        If String.IsNullOrWhiteSpace(ddlReserva.SelectedValue) Then Return

        Dim tabla = _pagoService.ObtenerResumenReserva(Convert.ToInt32(ddlReserva.SelectedValue))
        If tabla.Rows.Count = 0 Then Return
        Dim fila = tabla.Rows(0)
        Dim saldo = Convert.ToDecimal(fila("saldo_pendiente"))
        ltlTotalReserva.Text = FormatoDinero(Convert.ToDecimal(fila("total")))
        ltlPagado.Text = FormatoDinero(Convert.ToDecimal(fila("total_pagado")))
        ltlSaldo.Text = FormatoDinero(saldo)
        ltlSaldoQuick.Text = FormatoDinero(saldo)
        txtMonto.Text = saldo.ToString("0.00", CultureInfo.InvariantCulture)
    End Sub

    Protected Sub BtnGuardarPago_Click(sender As Object, e As EventArgs)
        Try
            Dim idReserva As Integer
            If Not Integer.TryParse(ddlReserva.SelectedValue, idReserva) OrElse idReserva <= 0 Then
                Throw New ValidacionException("Debe seleccionar una reserva.")
            End If

            Dim monto As Decimal
            If Not Decimal.TryParse(txtMonto.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, monto) Then
                Throw New ValidacionException("El monto del pago no es válido.")
            End If
            Dim idMetodoPago As Integer
            If Not Integer.TryParse(hdnMetodoPago.Value, idMetodoPago) OrElse idMetodoPago <= 0 Then
                Throw New ValidacionException("Debe seleccionar un método de pago.")
            End If
            Dim concepto = Request.QueryString("concepto")
            If Not String.IsNullOrWhiteSpace(concepto) Then
                concepto = concepto.Trim().ToUpperInvariant()
                If concepto.StartsWith("RCCI-") OrElse concepto.StartsWith("RCCO-") Then
                    txtJustificacion.Text = concepto
                Else
                    concepto = ""
                End If
            Else
                concepto = ""
            End If
            Dim idPago = _pagoService.RegistrarPago(idReserva, monto, idMetodoPago, Convert.ToInt32(Session("UsuarioId")), If(String.IsNullOrEmpty(concepto), txtJustificacion.Text.Trim(), concepto))
            Dim numeroVoucher = If(String.IsNullOrEmpty(concepto), ObtenerPrefijoVoucher(idMetodoPago) & "-" & idPago.ToString(), concepto)
            txtVoucherDisplay.Text = numeroVoucher
            lblMensaje.Text = "Pago registrado. Voucher: " & HttpUtility.HtmlEncode(numeroVoucher)
            lblMensaje.CssClass = "message"
            CargarCatalogosPago()
            CargarMetricas()
            CargarPagos()
        Catch ex As Exception
            lblMensaje.Text = HttpUtility.HtmlEncode(ex.Message)
            lblMensaje.CssClass = "error"
        End Try
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarMetricas()
        Try
            Dim tabla = _pagoService.ObtenerPagos()
            Dim totalRecaudado As Decimal = 0D
            Dim transaccionesHoy As Integer = 0
            Dim saldosCobrar As Decimal = 0D
            Dim foliosPendientes As Integer = 0

            For Each fila As DataRow In tabla.Rows
                Dim monto = Convert.ToDecimal(fila("monto"))
                Dim estado = Convert.ToString(fila("nombre_estado")).ToLowerInvariant()
                Dim fecha = Convert.ToDateTime(fila("fecha_pago"))

                totalRecaudado += monto
                If fecha.Date = DateTime.Today Then
                    transaccionesHoy += 1
                End If
                If estado = "pendiente" Or estado = "saldo pendiente" Then
                    saldosCobrar += monto
                    foliosPendientes += 1
                End If
            Next

            ltlTotalRecaudado.Text = FormatoDinero(totalRecaudado)
            ltlTransaccionesHoy.Text = transaccionesHoy.ToString()
            ltlIngresosTurno.Text = FormatoDinero(totalRecaudado)
            ltlSaldosCobrar.Text = FormatoDinero(saldosCobrar)
            ltlFoliosPendientes.Text = foliosPendientes.ToString()
            ltlTransaccionesPOS.Text = tabla.Rows.Count.ToString()
            ltlEfectivoCaja.Text = FormatoDinero(totalRecaudado * 0.3D)
            ltlTotalTransacciones.Text = tabla.Rows.Count.ToString()
            ltlTotalPagos.Text = tabla.Rows.Count.ToString()
            ltlTotalPagos2.Text = tabla.Rows.Count.ToString()
        Catch
            ltlTotalRecaudado.Text = "$0.00"
            ltlTransaccionesHoy.Text = "0"
            ltlIngresosTurno.Text = "$0.00"
            ltlSaldosCobrar.Text = "$0.00"
            ltlFoliosPendientes.Text = "0"
            ltlTransaccionesPOS.Text = "0"
            ltlEfectivoCaja.Text = "$0.00"
            ltlTotalTransacciones.Text = "0"
            ltlTotalPagos.Text = "0"
            ltlTotalPagos2.Text = "0"
        End Try
    End Sub

    Private Sub CargarPagos()
        Try
            Dim tabla = _pagoService.ObtenerPagos()
            ltlPagos.Text = ConstruirFilasPagos(tabla)
        Catch
            lblMensaje.Text = "No se pudieron cargar los pagos."
            lblMensaje.CssClass = "error"
            ltlPagos.Text = "<tr><td colspan='7'><div class='empty-state'><div class='empty-icon'><span class='material-symbols-outlined'>payments</span></div><p class='empty-title'>No hay pagos registrados</p><p class='empty-desc'>Los pagos realizados aparecerán aquí.</p></div></td></tr>"
        End Try
    End Sub

    Private Shared Function ConstruirFilasPagos(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then
            Return "<tr><td colspan='7'><div class='empty-state'><div class='empty-icon'><span class='material-symbols-outlined'>payments</span></div><p class='empty-title'>No hay pagos registrados</p><p class='empty-desc'>Los pagos realizados aparecerán aquí.</p></div></td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            Dim idPago = Convert.ToInt32(fila("id_pago"))
            Dim cliente = HttpUtility.HtmlEncode(Convert.ToString(fila("cliente")))
            Dim habitacion = HttpUtility.HtmlEncode(Convert.ToString(fila("numero_habitacion")))
            Dim fecha = Convert.ToDateTime(fila("fecha_pago")).ToString("HH:mm")
            Dim monto = FormatoDinero(Convert.ToDecimal(fila("monto")))
            Dim montoRaw = Convert.ToDecimal(fila("monto")).ToString("F2", CultureInfo.InvariantCulture)
            Dim metodo = HttpUtility.HtmlEncode(Convert.ToString(fila("nombre_metodo")))
            Dim estado = Convert.ToString(fila("nombre_estado")).ToLowerInvariant()

            Dim claseEstado As String = ObtenerClaseEstado(estado)
            Dim iconoMetodo As String = ObtenerIconoMetodo(metodo)
            Dim voucher = Convert.ToString(fila("numero_voucher"))
            Dim tipoRecibo As String = "pago"
            If voucher.StartsWith("RCCI-", StringComparison.OrdinalIgnoreCase) Then
                tipoRecibo = "rcci"
            ElseIf voucher.StartsWith("RCCO-", StringComparison.OrdinalIgnoreCase) Then
                tipoRecibo = "rcco"
            End If
            Dim metodoKey = Convert.ToString(fila("nombre_metodo")).Trim().ToLowerInvariant()
            Dim estadoKey = Convert.ToString(fila("nombre_estado")).Trim().ToLowerInvariant()
            Dim clienteRaw = Convert.ToString(fila("cliente"))
            Dim habitacionRaw = Convert.ToString(fila("numero_habitacion"))
            Dim busqueda = (voucher & " " & clienteRaw & " " & habitacionRaw).ToLowerInvariant()

            html.Append("<tr data-voucher='" & HttpUtility.HtmlAttributeEncode(voucher) & "' data-tipo='" & tipoRecibo & "' data-metodo='" & HttpUtility.HtmlAttributeEncode(metodoKey) & "' data-estado='" & HttpUtility.HtmlAttributeEncode(estadoKey) & "' data-busqueda='" & HttpUtility.HtmlAttributeEncode(busqueda) & "'>")
            html.AppendFormat("<td><span class='folio-cell'>{0}</span></td>", HttpUtility.HtmlEncode(voucher))
            html.AppendFormat("<td><div class='guest-cell'><span class='guest-name'>{0}</span><span class='guest-room'>Hab. {1}</span></div></td>", cliente, habitacion)
            html.AppendFormat("<td><span class='method-cell'><span class='material-symbols-outlined'>{0}</span>{1}</span></td>", iconoMetodo, metodo)
            html.AppendFormat("<td>Hoy, {0}</td>", fecha)
            html.AppendFormat("<td class='amount-cell'>{0}</td>", monto)
            html.AppendFormat("<td style='text-align:center;'><span class='badge-status {0}'><span class='dot'></span>{1}</span></td>", claseEstado, HttpUtility.HtmlEncode(Convert.ToString(fila("nombre_estado"))))
            html.AppendFormat("<td style='text-align:right;'><button class='action-btn' type='button' onclick='return abrirComprobante(this);' data-id='{0}' data-cliente='{1}' data-habitacion='{2}' data-monto='{3}' data-metodo='{4}' data-fecha='{5}' data-voucher='{6}' data-reserva='{7}' data-subtotal='{8}' data-impuestos='{9}' data-descuento='{10}' data-total='{11}' data-huespedes='{12}' data-documento='{13}' data-usuario='{14}'><span class='material-symbols-outlined'>receipt_long</span></button></td>",
                             idPago,
                             HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("cliente"))),
                             HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("numero_habitacion"))),
                             montoRaw,
                             HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("nombre_metodo"))),
                             HttpUtility.HtmlAttributeEncode(Convert.ToDateTime(fila("fecha_pago")).ToString("dd/MM/yyyy HH:mm")),
                             HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("numero_voucher"))),
                             Convert.ToInt32(fila("id_reserva")),
                             Convert.ToDecimal(fila("subtotal")).ToString("F2", CultureInfo.InvariantCulture),
                             Convert.ToDecimal(fila("impuestos")).ToString("F2", CultureInfo.InvariantCulture),
                             Convert.ToDecimal(fila("descuento")).ToString("F2", CultureInfo.InvariantCulture),
                             Convert.ToDecimal(fila("total")).ToString("F2", CultureInfo.InvariantCulture),
                             Convert.ToInt32(fila("cantidad_huespedes")),
                             HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("documento_identidad"))),
                             HttpUtility.HtmlAttributeEncode(Convert.ToString(fila("usuario_registro"))))
            html.Append("</tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ObtenerClaseEstado(estado As String) As String
        Dim clase As String = String.Empty
        Select Case estado
            Case "liquidado", "pagado"
                clase = "liquidado"
            Case "pendiente", "saldo pendiente"
                clase = "pendiente"
            Case Else
                clase = "pendiente"
        End Select
        Return clase
    End Function

    Private Shared Function ObtenerIconoMetodo(metodo As String) As String
        Dim icono As String = "credit_card"
        Select Case metodo.ToLowerInvariant()
            Case "efectivo"
                icono = "payments"
            Case "tarjeta de crédito", "tarjeta de débito", "tarjeta"
                icono = "credit_card"
            Case "transferencia", "transferencia bancaria"
                icono = "account_balance"
            Case Else
                icono = "credit_card"
        End Select
        Return icono
    End Function

    Private Shared Function ObtenerPrefijoVoucher(idMetodo As Integer) As String
        Select Case idMetodo
            Case 1 : Return "efect"
            Case 2 : Return "cred"
            Case 3 : Return "deb"
            Case 4 : Return "trans"
            Case Else : Return "pago"
        End Select
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function
End Class
