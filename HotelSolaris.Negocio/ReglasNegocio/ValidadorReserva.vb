Imports HotelSolaris.Entidades

Public Class ValidadorReserva
    Public Const TasaImpuesto As Decimal = 0.07D

    Public Shared Sub ValidarDatosBasicos(reserva As Reserva)
        If reserva Is Nothing Then
            Throw New ValidacionException("Los datos de la reserva son obligatorios.")
        End If
        If reserva.IdCliente <= 0 Then
            Throw New ValidacionException("Debe seleccionar un cliente.")
        End If
        If reserva.IdHabitacion <= 0 Then
            Throw New ValidacionException("Debe seleccionar una habitación.")
        End If
        If reserva.FechaEntrada = Date.MinValue OrElse reserva.FechaSalida = Date.MinValue Then
            Throw New ValidacionException("Debe indicar las fechas de entrada y salida.")
        End If
        If reserva.FechaEntrada < Date.Today Then
            Throw New ValidacionException("La fecha de entrada no puede ser anterior a hoy.")
        End If
        If reserva.FechaSalida <= reserva.FechaEntrada Then
            Throw New ValidacionException("La fecha de salida debe ser posterior a la fecha de entrada.")
        End If
        If reserva.CantidadHuespedes <= 0 Then
            Throw New ValidacionException("La cantidad de huéspedes debe ser mayor que cero.")
        End If
        If reserva.Descuento < 0D Then
            Throw New ValidacionException("El descuento no puede ser negativo.")
        End If
        If reserva.IdEstadoReserva <= 0 Then
            Throw New ValidacionException("Debe seleccionar el estado de la reserva.")
        End If
        If reserva.IdEstadoReserva = 4 OrElse reserva.IdEstadoReserva = 5 Then
            Throw New ValidacionException("El estado En curso o Finalizada se asigna desde Check-In / Check-Out.")
        End If
        If reserva.IdUsuarioRegistro <= 0 Then
            Throw New ValidacionException("No se pudo identificar el usuario que registra la reserva.")
        End If
    End Sub

    Public Const MaxHuespedesExtra As Integer = 2
    Public Const TarifaHuespedExtraPorNoche As Decimal = 10D

    Public Shared Sub ValidarCapacidad(cantidadHuespedes As Integer, capacidadHabitacion As Integer)
        Dim maximo = capacidadHabitacion + MaxHuespedesExtra
        If cantidadHuespedes > maximo Then
            Throw New ValidacionException("La cantidad de huéspedes supera la capacidad de la habitación (máximo capacidad + " & MaxHuespedesExtra & " extras).")
        End If
    End Sub

    Public Shared Function CalcularRecargoHuespedesExtra(cantidadHuespedes As Integer, capacidadHabitacion As Integer, noches As Integer) As Decimal
        Dim extras = cantidadHuespedes - capacidadHabitacion
        If extras <= 0 Then Return 0D
        If extras > MaxHuespedesExtra Then extras = MaxHuespedesExtra
        If noches <= 0 Then Return 0D
        Return extras * TarifaHuespedExtraPorNoche * noches
    End Function

    Public Shared Sub ValidarHabitacionDisponibleParaReserva(estadoHabitacion As String)
        If String.Equals(estadoHabitacion, "En mantenimiento", StringComparison.OrdinalIgnoreCase) Then
            Throw New ValidacionException("No se puede reservar una habitación en mantenimiento.")
        End If
        If String.Equals(estadoHabitacion, "Ocupada", StringComparison.OrdinalIgnoreCase) Then
            Throw New ValidacionException("No se puede reservar una habitación ocupada.")
        End If
    End Sub

    Public Shared Sub CalcularImportes(reserva As Reserva)
        Dim noches = CalcularNoches(reserva.FechaEntrada, reserva.FechaSalida)
        reserva.Subtotal = reserva.TarifaNoche * noches + reserva.RecargoHuespedesExtra
        reserva.Impuestos = Math.Round(reserva.Subtotal * TasaImpuesto, 2)
        reserva.Total = Math.Max(0D, reserva.Subtotal + reserva.Impuestos - reserva.Descuento)
    End Sub

    Public Shared Function CalcularNoches(fechaEntrada As Date, fechaSalida As Date) As Integer
        Dim noches = CInt((fechaSalida - fechaEntrada).TotalDays)
        If noches <= 0 Then
            Throw New ValidacionException("La reserva debe tener al menos una noche.")
        End If
        Return noches
    End Function
End Class
