Imports System.Data
Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades

Public Class HabitacionService
    Private ReadOnly _habitacionRepositorio As HabitacionRepositorio
    Private ReadOnly _auditoriaService As AuditoriaService

    Public Sub New()
        Me.New(New HabitacionRepositorio(), New AuditoriaService())
    End Sub

    Public Sub New(habitacionRepositorio As HabitacionRepositorio)
        Me.New(habitacionRepositorio, New AuditoriaService())
    End Sub

    Public Sub New(habitacionRepositorio As HabitacionRepositorio, auditoriaService As AuditoriaService)
        _habitacionRepositorio = habitacionRepositorio
        _auditoriaService = auditoriaService
    End Sub

    Public Function ObtenerHabitaciones() As List(Of Habitacion)
        Return _habitacionRepositorio.ObtenerTodos()
    End Function

    Public Function ObtenerHabitacionPorId(idHabitacion As Integer) As Habitacion
        If idHabitacion <= 0 Then
            Throw New ValidacionException("Debe seleccionar una habitación válida.")
        End If

        Return _habitacionRepositorio.ObtenerPorId(idHabitacion)
    End Function

    Public Function RegistrarHabitacion(habitacion As Habitacion, Optional idUsuario As Integer = 0) As Integer
        ValidarHabitacion(habitacion)
        Dim idHabitacion = _habitacionRepositorio.Insertar(habitacion)
        If idUsuario > 0 Then
            _auditoriaService.Registrar(idUsuario, "Registrar habitación", "habitaciones", idHabitacion, "Habitación creada: " & habitacion.NumeroHabitacion & ".")
        End If
        Return idHabitacion
    End Function

    Public Sub ActualizarHabitacion(habitacion As Habitacion, Optional idUsuario As Integer = 0)
        If habitacion Is Nothing OrElse habitacion.IdHabitacion <= 0 Then
            Throw New ValidacionException("Debe seleccionar una habitación válida para actualizar.")
        End If

        ValidarHabitacion(habitacion)
        _habitacionRepositorio.Actualizar(habitacion)
        If idUsuario > 0 Then
            _auditoriaService.Registrar(idUsuario, "Actualizar habitación", "habitaciones", habitacion.IdHabitacion, "Habitación actualizada: " & habitacion.NumeroHabitacion & ".")
        End If
    End Sub

    Public Sub EliminarHabitacion(idHabitacion As Integer, Optional idUsuario As Integer = 0)
        If idHabitacion <= 0 Then
            Throw New ValidacionException("Debe seleccionar una habitación válida para eliminar.")
        End If

        _habitacionRepositorio.Eliminar(idHabitacion)
        If idUsuario > 0 Then
            _auditoriaService.Registrar(idUsuario, "Eliminar habitación", "habitaciones", idHabitacion, "Habitación marcada como inactiva.")
        End If
    End Sub

    Public Function ObtenerTiposHabitacion() As DataTable
        Return _habitacionRepositorio.ObtenerTiposHabitacion()
    End Function

    Public Function ObtenerEstadosHabitacion() As DataTable
        Return _habitacionRepositorio.ObtenerEstadosHabitacion()
    End Function

    Private Shared Sub ValidarHabitacion(habitacion As Habitacion)
        If habitacion Is Nothing Then
            Throw New ValidacionException("Los datos de la habitación son obligatorios.")
        End If

        If String.IsNullOrWhiteSpace(habitacion.NumeroHabitacion) Then
            Throw New ValidacionException("El número de habitación es obligatorio.")
        End If

        If habitacion.IdTipoHabitacion <= 0 Then
            Throw New ValidacionException("Debe seleccionar el tipo de habitación.")
        End If

        If habitacion.Capacidad <= 0 Then
            Throw New ValidacionException("La capacidad debe ser mayor que cero.")
        End If

        If habitacion.PrecioNoche < 0D Then
            Throw New ValidacionException("El precio por noche no puede ser negativo.")
        End If

        If habitacion.IdEstadoHabitacion <= 0 Then
            Throw New ValidacionException("Debe seleccionar el estado de la habitación.")
        End If
    End Sub
End Class
