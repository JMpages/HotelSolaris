Imports System.Data
Imports HotelSolaris.Datos

Public Class ConsultaService
    Private ReadOnly _repositorio As New ConsultaRepositorio()

    Public Function ObtenerHabitacionesDisponibles(fechaEntrada As DateTime, fechaSalida As DateTime, huespedes As Integer, Optional tipoHabitacion As String = "") As DataTable
        If fechaEntrada.Date < Date.Today Then
            Throw New ValidacionException("La fecha de entrada no puede ser anterior a hoy.")
        End If

        If fechaSalida.Date <= fechaEntrada.Date Then
            Throw New ValidacionException("La fecha de salida debe ser mayor que la fecha de entrada.")
        End If

        If huespedes <= 0 Then
            Throw New ValidacionException("La cantidad de huéspedes debe ser mayor que cero.")
        End If

        Return _repositorio.ObtenerHabitacionesDisponibles(fechaEntrada, fechaSalida, huespedes, tipoHabitacion)
    End Function
End Class
