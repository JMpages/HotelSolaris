Imports System.Data
Imports HotelSolaris.Datos

Public Class PagoService
    Private ReadOnly _repositorio As New PagoRepositorio()
    Private ReadOnly _auditoriaService As New AuditoriaService()

    Public Function ObtenerPagos() As DataTable
        Return _repositorio.ObtenerPagos()
    End Function

    Public Function ObtenerReservasConSaldo() As DataTable
        Return _repositorio.ObtenerReservasConSaldo()
    End Function

    Public Function ObtenerResumenReserva(idReserva As Integer) As DataTable
        If idReserva <= 0 Then
            Return New DataTable()
        End If
        Return _repositorio.ObtenerResumenReserva(idReserva)
    End Function

    Public Function ObtenerMetodosPago() As DataTable
        Return _repositorio.ObtenerMetodosPago()
    End Function

    Public Function RegistrarPago(idReserva As Integer, monto As Decimal, idMetodoPago As Integer, idUsuario As Integer, justificacion As String) As Integer
        If idReserva <= 0 Then Throw New ValidacionException("Debe seleccionar una reserva.")
        If monto <= 0D Then Throw New ValidacionException("El monto del pago debe ser mayor que cero.")
        If idMetodoPago <= 0 Then Throw New ValidacionException("Debe seleccionar un método de pago.")
        If idUsuario <= 0 Then Throw New ValidacionException("Debe iniciar sesión para registrar el pago.")

        Dim resumen = _repositorio.ObtenerResumenReserva(idReserva)
        If resumen.Rows.Count = 0 Then Throw New ValidacionException("No se encontró la reserva seleccionada.")

        Dim saldo = Convert.ToDecimal(resumen.Rows(0)("saldo_pendiente"))
        If monto > saldo AndAlso String.IsNullOrWhiteSpace(justificacion) Then
            Throw New ValidacionException("El pago supera el saldo pendiente. Agregue una justificación.")
        End If

        Dim idPago = _repositorio.RegistrarPago(idReserva, monto, idMetodoPago, idUsuario, justificacion)
        _auditoriaService.Registrar(idUsuario, "Registrar pago", "pagos", idPago, "Pago registrado para la reserva #" & idReserva.ToString() & ".")
        Return idPago
    End Function
End Class
