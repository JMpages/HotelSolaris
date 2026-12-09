Imports System.Data
Imports HotelSolaris.Datos

Public Class EvaluacionCheckOut
    Public Property Estado As String = "normal"
    Public Property DebeBloquear As Boolean = False
    Public Property Recargo As Decimal = 0D
    Public Property PrecioNocheExtra As Decimal = 0D
    Public Property Subtotal As Decimal = 0D
    Public Property Impuestos As Decimal = 0D
    Public Property Total As Decimal = 0D
    Public Property SaldoPendiente As Decimal = 0D
    Public Property Mensaje As String = ""
    Public Property ConceptoVoucher As String = ""
    Public Property RequierePagoRecargo As Boolean = False
End Class

Public Class ResultadoCheckIn
    Public Property AplicoRecargo As Boolean
    Public Property Mensaje As String
    Public Property ConceptoVoucher As String
    Public Property RequierePagoRecargo As Boolean
End Class

Public Class CheckInOutService
    Private ReadOnly _repositorio As New CheckInOutRepositorio()
    Private ReadOnly _auditoriaService As New AuditoriaService()

    Public Const ServicioRecargoEarly As String = "Recargo early check-in (+25%)"
    Public Const ServicioRecargoLate As String = "Recargo late check-out (+50%)"

    Public Function ObtenerReservasParaCheckIn() As DataTable
        Return _repositorio.ObtenerReservasParaCheckIn()
    End Function

    Public Function ObtenerReservasParaCheckOut() As DataTable
        Return _repositorio.ObtenerReservasParaCheckOut()
    End Function

    Public Function ObtenerReservaOperacion(idReserva As Integer) As DataTable
        If idReserva <= 0 Then Throw New ArgumentException("Debe seleccionar una reserva válida.")
        Return _repositorio.ObtenerReservaOperacion(idReserva)
    End Function

    Public Function ContarSalidasHoy() As Integer
        Return _repositorio.ContarSalidasHoy()
    End Function

    Public Function ContarOcupadas() As Integer
        Return _repositorio.ContarOcupadas()
    End Function

    Public Function ContarTotalActivas() As Integer
        Return _repositorio.ContarTotalActivas()
    End Function

    Public Function ObtenerMetodosPago() As DataTable
        Return _repositorio.ObtenerMetodosPago()
    End Function

    Public Function RegistrarCheckIn(idReserva As Integer, idUsuario As Integer) As ResultadoCheckIn
        If idReserva <= 0 Then Throw New ArgumentException("Debe seleccionar una reserva válida.")
        If idUsuario <= 0 Then Throw New ArgumentException("Debe iniciar sesión para registrar el check-in.")

        Dim datos = _repositorio.ObtenerDatosRecargo(idReserva)
        If datos.Rows.Count = 0 Then Throw New ArgumentException("La reserva no existe.")

        Dim fila = datos.Rows(0)
        Dim fechaEntrada = Convert.ToDateTime(fila("fecha_entrada"))
        Dim subtotal = Convert.ToDecimal(fila("subtotal"))
        Dim totalPagado = Convert.ToDecimal(fila("total_pagado"))
        Dim totalReserva = Convert.ToDecimal(fila("total"))
        Dim saldoPendiente = totalReserva - totalPagado
        Dim ahora = DateTime.Now
        Dim limiteEarly = fechaEntrada.Date.AddHours(13)
        Dim limiteNormal = fechaEntrada.Date.AddHours(15)
        Dim recargoYaAplicado = Convert.ToInt32(fila("recargo_early_aplicado")) > 0

        If saldoPendiente > 0D Then
            Throw New ValidacionException("El cliente debe liquidar el saldo pendiente de " & saldoPendiente.ToString("N2") & " antes de registrar el check-in.")
        End If

        If fechaEntrada.Date <> DateTime.Today Then
            Throw New ValidacionException("El día no es el indicado en la reserva.")
        End If

        Dim finDia = fechaEntrada.Date.AddDays(1).AddMilliseconds(-1)
        If ahora > finDia Then
            Throw New ValidacionException("El día no es el indicado en la reserva.")
        End If

        If ahora < limiteEarly Then
            Throw New ValidacionException("El check-in antes de la 1:00 PM no está permitido. Solo se puede a la 1 con recargo del +25% (check-in normal desde las 3:00 PM).")
        End If

        Dim resultado As New ResultadoCheckIn()

        _repositorio.RegistrarCheckIn(idReserva, idUsuario)

        ' 15:00 hasta 23:59:59 del mismo día: check-in normal, sin recargo.
        Dim aplicaRecargoVentana = ahora < limiteNormal
        If aplicaRecargoVentana Then
            Dim recargo = Math.Round(subtotal * 0.25D, 2)
            If Not recargoYaAplicado AndAlso recargo > 0D Then
                _repositorio.AplicarServicioRecargo(idReserva, ServicioRecargoEarly, "Recargo early check-in +25% por llegada entre 1:00 PM y 3:00 PM", recargo)
            End If
            resultado.AplicoRecargo = True
            resultado.RequierePagoRecargo = True
            resultado.ConceptoVoucher = "RCCI-" & idReserva.ToString()
            datos = _repositorio.ObtenerDatosRecargo(idReserva)
            If datos.Rows.Count > 0 Then
                fila = datos.Rows(0)
                resultado.Mensaje = "Check-in registrado con recargo del 25% por llegada anticipada. Nuevo total: " & Convert.ToDecimal(fila("total")).ToString("N2") & ". Voucher de pago: " & resultado.ConceptoVoucher & "."
            Else
                resultado.Mensaje = "Check-in registrado con recargo del 25%. Voucher de pago: " & resultado.ConceptoVoucher & "."
            End If
        Else
            resultado.Mensaje = "Check-in registrado y habitación marcada como ocupada."
        End If

        _auditoriaService.Registrar(idUsuario, "Registrar check-in", "reservas", idReserva, resultado.Mensaje)
        Return resultado
    End Function

    Public Function EvaluarCheckOut(idReserva As Integer) As EvaluacionCheckOut
        Dim resultado As New EvaluacionCheckOut()
        If idReserva <= 0 Then
            resultado.Mensaje = "Debe seleccionar una reserva válida."
            Return resultado
        End If

        Dim datos = _repositorio.ObtenerDatosRecargo(idReserva)
        If datos.Rows.Count = 0 Then
            resultado.Mensaje = "La reserva no existe."
            Return resultado
        End If

        Dim fila = datos.Rows(0)
        Dim subtotal = Convert.ToDecimal(fila("subtotal"))
        Dim descuento = Convert.ToDecimal(fila("descuento"))
        Dim total = Convert.ToDecimal(fila("total"))
        Dim totalPagado = Convert.ToDecimal(fila("total_pagado"))
        Dim precioNoche = Convert.ToDecimal(fila("precio_noche"))
        Dim fechaSalida = Convert.ToDateTime(fila("fecha_salida"))
        Dim recargoLateYaAplicado = Convert.ToInt32(fila("recargo_late_aplicado")) > 0

        resultado.Subtotal = subtotal
        resultado.Impuestos = Convert.ToDecimal(fila("impuestos"))
        resultado.Total = total
        resultado.SaldoPendiente = total - totalPagado
        resultado.PrecioNocheExtra = precioNoche

        If fechaSalida.Date <> DateTime.Today Then
            resultado.Estado = "dia-invalido"
            resultado.DebeBloquear = True
            resultado.Mensaje = "El día no es el indicado en la reserva."
            Return resultado
        End If

        Dim limite12 = fechaSalida.Date.AddHours(12)
        Dim limite13 = fechaSalida.Date.AddHours(13)
        Dim ahora = DateTime.Now

        If ahora >= limite13 Then
            resultado.Estado = "bloqueado"
            resultado.DebeBloquear = True
            resultado.ConceptoVoucher = "RCCO-" & idReserva.ToString()
            Dim nocheYaAplicada = Convert.ToInt32(fila("noche_extra_aplicada")) > 0
            If Not nocheYaAplicada AndAlso precioNoche > 0D Then
                _repositorio.AplicarNocheExtraLateCheckOut(idReserva)
                datos = _repositorio.ObtenerDatosRecargo(idReserva)
                If datos.Rows.Count > 0 Then
                    fila = datos.Rows(0)
                    subtotal = Convert.ToDecimal(fila("subtotal"))
                    total = Convert.ToDecimal(fila("total"))
                    totalPagado = Convert.ToDecimal(fila("total_pagado"))
                    resultado.Subtotal = subtotal
                    resultado.Impuestos = Convert.ToDecimal(fila("impuestos"))
                    resultado.Total = total
                    resultado.SaldoPendiente = total - totalPagado
                End If
            End If
            resultado.Mensaje = "Check-out desde la 1:00 PM: debe pagarse una noche extra antes de liberar la habitación."
            resultado.RequierePagoRecargo = resultado.SaldoPendiente > 0D
            If resultado.SaldoPendiente <= 0D Then
                resultado.DebeBloquear = False
                resultado.Estado = "normal"
                resultado.Mensaje = "Noche extra ya pagada. Puede completar el check-out."
                resultado.RequierePagoRecargo = False
            End If
        ElseIf ahora >= limite12 Then
            resultado.Estado = "recargo50"
            resultado.Recargo = Math.Round(subtotal * 0.5D, 2)
            Dim nuevoSubtotal = subtotal + resultado.Recargo
            Dim nuevosImpuestos = Math.Round(nuevoSubtotal * ValidadorReserva.TasaImpuesto, 2)
            Dim nuevoTotal = Math.Max(0D, nuevoSubtotal + nuevosImpuestos - descuento)
            resultado.Mensaje = "Recargo por check-out tardío (+50%) entre las 12:00 y la 1:00 PM."
            resultado.Total = nuevoTotal
            resultado.Impuestos = nuevosImpuestos
            resultado.SaldoPendiente = Math.Max(0D, nuevoTotal - totalPagado)
            resultado.ConceptoVoucher = "RCCO-" & idReserva.ToString()
            resultado.RequierePagoRecargo = True
            resultado.Mensaje &= " Voucher de pago: " & resultado.ConceptoVoucher & "."
            If recargoLateYaAplicado Then
                resultado.Recargo = 0D
                resultado.RequierePagoRecargo = resultado.SaldoPendiente > 0D
            End If
        Else
            resultado.Estado = "normal"
            resultado.Mensaje = "Check-out dentro del horario normal (hasta las 12:00 PM)."
        End If

        Return resultado
    End Function

    Public Function CalcularRecargoCheckOut(idReserva As Integer) As (aplica As Boolean, monto As Decimal)
        Dim evaluacion = EvaluarCheckOut(idReserva)
        Return (evaluacion.Estado = "recargo50", evaluacion.Recargo)
    End Function

    Public Function RegistrarCheckOut(idReserva As Integer, idUsuario As Integer, cargosAdicionales As Decimal, montoPago As Decimal, idMetodoPago As Integer, justificacion As String) As (conceptoVoucher As String, requierePagoRecargo As Boolean)
        If idReserva <= 0 Then Throw New ArgumentException("Debe seleccionar una reserva válida.")
        If idUsuario <= 0 Then Throw New ArgumentException("Debe iniciar sesión para registrar el check-out.")
        If cargosAdicionales < 0D Then Throw New ArgumentException("Los cargos adicionales no pueden ser negativos.")
        If montoPago < 0D Then Throw New ArgumentException("El monto del pago no puede ser negativo.")
        If montoPago > 0D AndAlso idMetodoPago <= 0 Then Throw New ArgumentException("Debe seleccionar un método de pago.")

        Dim evaluacion = EvaluarCheckOut(idReserva)
        If evaluacion.DebeBloquear Then
            If evaluacion.Estado = "dia-invalido" Then
                Throw New ValidacionException("El día no es el indicado en la reserva.")
            End If
            Throw New ValidacionException(evaluacion.Mensaje & " Diríjase a Pagos para liquidar la noche extra.")
        End If

        Dim conceptoVoucher As String = ""
        Dim requierePagoRecargo As Boolean = False

        If evaluacion.Estado = "recargo50" Then
            Dim recargoAplicar = evaluacion.Recargo
            If recargoAplicar > 0D Then
                _repositorio.AplicarServicioRecargo(idReserva, ServicioRecargoLate, "Recargo late check-out +50% entre 12:00 PM y 1:00 PM", recargoAplicar)
                cargosAdicionales = 0D
            End If
            conceptoVoucher = evaluacion.ConceptoVoucher
            requierePagoRecargo = True
            montoPago = 0D
        End If

        _repositorio.RegistrarCheckOut(idReserva, idUsuario, cargosAdicionales, montoPago, idMetodoPago, justificacion)
        _auditoriaService.Registrar(idUsuario, "Registrar check-out", "reservas", idReserva, "Check-out registrado y habitación marcada como disponible.")
        Return (conceptoVoucher, requierePagoRecargo)
    End Function
End Class
