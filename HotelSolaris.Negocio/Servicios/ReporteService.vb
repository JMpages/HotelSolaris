Imports System.Data
Imports HotelSolaris.Datos

Public Class ReporteService
    Private ReadOnly _repositorio As New ReporteRepositorio()

    Public Function ObtenerClientes() As DataTable
        Return _repositorio.ObtenerClientes()
    End Function

    Public Function ObtenerEstadosReserva() As DataTable
        Return _repositorio.ObtenerEstadosReserva()
    End Function

    Public Function ObtenerHabitaciones() As DataTable
        Return _repositorio.ObtenerHabitaciones()
    End Function

    Public Function ObtenerIngresosPorPeriodo(fechaInicio As DateTime, fechaFin As DateTime, Optional idCliente As Integer = 0, Optional idEstado As Integer = 0, Optional idHabitacion As Integer = 0) As DataTable
        ValidarFechas(fechaInicio, fechaFin)
        Return _repositorio.ObtenerIngresosPorPeriodo(fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerResumenIngresos(fechaInicio As DateTime, fechaFin As DateTime, Optional idCliente As Integer = 0, Optional idEstado As Integer = 0, Optional idHabitacion As Integer = 0) As DataTable
        ValidarFechas(fechaInicio, fechaFin)
        Return _repositorio.ObtenerResumenIngresos(fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerHabitacionesPorEstado() As DataTable
        Return _repositorio.ObtenerHabitacionesPorEstado()
    End Function

    Public Function ObtenerReservasPorEstado(fechaInicio As DateTime, fechaFin As DateTime, idCliente As Integer, idEstado As Integer, idHabitacion As Integer) As DataTable
        ValidarFechas(fechaInicio, fechaFin)
        Return _repositorio.ObtenerReservasPorEstado(fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerReservasDetalle(fechaInicio As DateTime, fechaFin As DateTime, idCliente As Integer, idEstado As Integer, idHabitacion As Integer) As DataTable
        ValidarFechas(fechaInicio, fechaFin)
        Return _repositorio.ObtenerReservasDetalle(fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerOcupacionPorPeriodo(fechaInicio As DateTime, fechaFin As DateTime, Optional idCliente As Integer = 0, Optional idEstado As Integer = 0, Optional idHabitacion As Integer = 0) As DataTable
        ValidarFechas(fechaInicio, fechaFin)
        Return _repositorio.ObtenerOcupacionPorPeriodo(fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerHistorialCliente(idCliente As Integer) As DataTable
        Return _repositorio.ObtenerHistorialCliente(idCliente)
    End Function

    Private Shared Sub ValidarFechas(fechaInicio As DateTime, fechaFin As DateTime)
        If fechaFin.Date < fechaInicio.Date Then
            Throw New ValidacionException("La fecha final no puede ser menor que la fecha inicial.")
        End If
    End Sub
End Class
