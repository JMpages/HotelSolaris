Imports System.Data
Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades

Public Class ReservaService
    Private ReadOnly _reservaRepositorio As ReservaRepositorio
    Private ReadOnly _auditoriaService As AuditoriaService

    Public Sub New()
        Me.New(New ReservaRepositorio(), New AuditoriaService())
    End Sub

    Public Sub New(reservaRepositorio As ReservaRepositorio)
        Me.New(reservaRepositorio, New AuditoriaService())
    End Sub

    Public Sub New(reservaRepositorio As ReservaRepositorio, auditoriaService As AuditoriaService)
        _reservaRepositorio = reservaRepositorio
        _auditoriaService = auditoriaService
    End Sub

    Public Function ObtenerReservas() As List(Of Reserva)
        Return _reservaRepositorio.ObtenerTodos()
    End Function

    Public Function ObtenerReservaPorId(idReserva As Integer) As Reserva
        If idReserva <= 0 Then
            Throw New ValidacionException("Debe seleccionar una reserva válida.")
        End If
        Return _reservaRepositorio.ObtenerPorId(idReserva)
    End Function

    Public Function RegistrarReserva(reserva As Reserva) As Integer
        PrepararReserva(reserva)
        Dim idReserva = _reservaRepositorio.Insertar(reserva)
        _auditoriaService.Registrar(reserva.IdUsuarioRegistro, "Registrar reserva", "reservas", idReserva, "Reserva creada desde el módulo de reservas.")
        Return idReserva
    End Function

    Public Sub ActualizarReserva(reserva As Reserva)
        If reserva Is Nothing OrElse reserva.IdReserva <= 0 Then
            Throw New ValidacionException("Debe seleccionar una reserva válida para actualizar.")
        End If
        PrepararReserva(reserva)
        _reservaRepositorio.Actualizar(reserva)
        _auditoriaService.Registrar(reserva.IdUsuarioRegistro, "Actualizar reserva", "reservas", reserva.IdReserva, "Reserva actualizada desde el módulo de reservas.")
    End Sub

    Public Sub ActualizarReservaConRecargo(reserva As Reserva, recargo As Decimal)
        If reserva Is Nothing OrElse reserva.IdReserva <= 0 Then
            Throw New ValidacionException("Debe seleccionar una reserva válida para actualizar.")
        End If
        ValidadorReserva.ValidarDatosBasicos(reserva)
        Dim datosHabitacion = _reservaRepositorio.ObtenerDatosHabitacion(reserva.IdHabitacion)
        If datosHabitacion.Rows.Count = 0 Then
            Throw New ValidacionException("No se encontró la habitación seleccionada.")
        End If
        Dim fila = datosHabitacion.Rows(0)
        Dim capacidad = Convert.ToInt32(fila("capacidad"))
        ValidadorReserva.ValidarCapacidad(reserva.CantidadHuespedes, capacidad)
        ValidadorReserva.ValidarHabitacionDisponibleParaReserva(Convert.ToString(fila("nombre_estado")))
        reserva.TarifaNoche = Convert.ToDecimal(fila("precio_noche"))
        reserva.RecargoHuespedesExtra = ValidadorReserva.CalcularRecargoHuespedesExtra(reserva.CantidadHuespedes, capacidad, reserva.CantidadNoches)
        _reservaRepositorio.ActualizarConRecargo(reserva, recargo)
        _auditoriaService.Registrar(reserva.IdUsuarioRegistro, "Actualizar reserva con recargo", "reservas", reserva.IdReserva, "Reserva actualizada con recargo del 5% por cambio de fecha el mismo día.")
    End Sub

    Public Sub EliminarReserva(idReserva As Integer, Optional idUsuario As Integer = 0)
        If idReserva <= 0 Then
            Throw New ValidacionException("Debe seleccionar una reserva válida para eliminar.")
        End If
        _reservaRepositorio.Eliminar(idReserva)
        If idUsuario > 0 Then
            _auditoriaService.Registrar(idUsuario, "Eliminar reserva", "reservas", idReserva, "Reserva eliminada desde el módulo de reservas.")
        End If
    End Sub

    Public Function ObtenerEstadosReserva() As DataTable
        Return _reservaRepositorio.ObtenerEstadosReserva()
    End Function

    Public Function ObtenerClientesActivos() As DataTable
        Return _reservaRepositorio.ObtenerClientesActivos()
    End Function

    Public Function ObtenerHabitaciones() As DataTable
        Return _reservaRepositorio.ObtenerHabitaciones()
    End Function

    Public Function ObtenerPrecioHabitacion(idHabitacion As Integer) As Decimal
        If idHabitacion <= 0 Then
            Return 0D
        End If
        Return _reservaRepositorio.ObtenerPrecioHabitacion(idHabitacion)
    End Function

    Private Sub PrepararReserva(reserva As Reserva)
        ValidadorReserva.ValidarDatosBasicos(reserva)

        Dim datosHabitacion = _reservaRepositorio.ObtenerDatosHabitacion(reserva.IdHabitacion)
        If datosHabitacion.Rows.Count = 0 Then
            Throw New ValidacionException("No se encontró la habitación seleccionada.")
        End If

        Dim fila = datosHabitacion.Rows(0)
        Dim capacidad = Convert.ToInt32(fila("capacidad"))
        ValidadorReserva.ValidarCapacidad(reserva.CantidadHuespedes, capacidad)
        ValidadorReserva.ValidarHabitacionDisponibleParaReserva(Convert.ToString(fila("nombre_estado")))
        reserva.TarifaNoche = Convert.ToDecimal(fila("precio_noche"))
        reserva.RecargoHuespedesExtra = ValidadorReserva.CalcularRecargoHuespedesExtra(reserva.CantidadHuespedes, capacidad, reserva.CantidadNoches)
        ValidadorReserva.CalcularImportes(reserva)
    End Sub
End Class
