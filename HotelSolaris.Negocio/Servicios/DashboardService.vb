Imports System.Data
Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades

Public Class DashboardService
    Private ReadOnly _repositorio As DashboardRepositorio

    Public Sub New()
        Me.New(New DashboardRepositorio())
    End Sub

    Public Sub New(repositorio As DashboardRepositorio)
        _repositorio = repositorio
    End Sub

    Public Function ObtenerResumen() As DashboardViewModel
        Return _repositorio.ObtenerResumen()
    End Function

    Public Function ObtenerReservasProximas() As DataTable
        Return _repositorio.ObtenerReservasProximas()
    End Function

    Public Function ObtenerHabitacionesPorEstado() As DataTable
        Return _repositorio.ObtenerHabitacionesPorEstado()
    End Function

    Public Function ObtenerActividadReciente() As DataTable
        Return _repositorio.ObtenerActividadReciente()
    End Function
End Class
