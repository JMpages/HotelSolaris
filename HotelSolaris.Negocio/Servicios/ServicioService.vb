Imports System.Data
Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades

Public Class ServicioService
    Private ReadOnly _repositorio As New ServicioRepositorio()
    Private ReadOnly _auditoriaService As New AuditoriaService()

    Public Function ObtenerServicios() As List(Of Servicio)
        Return _repositorio.ObtenerTodos()
    End Function

    Public Function ObtenerServicioPorId(idServicio As Integer) As Servicio
        If idServicio <= 0 Then Throw New ArgumentException("Debe seleccionar un servicio válido.")
        Return _repositorio.ObtenerPorId(idServicio)
    End Function

    Public Function ObtenerServiciosActivos() As DataTable
        Return _repositorio.ObtenerServiciosActivos()
    End Function

    Public Function ObtenerReservasDisponibles() As DataTable
        Return _repositorio.ObtenerReservasDisponibles()
    End Function

    Public Function ObtenerDetalleServicios(idReserva As Integer) As DataTable
        If idReserva <= 0 Then Return New DataTable()
        Return _repositorio.ObtenerDetalleServicios(idReserva)
    End Function

    Public Function ObtenerResumenReserva(idReserva As Integer) As DataTable
        If idReserva <= 0 Then Return New DataTable()
        Return _repositorio.ObtenerResumenReserva(idReserva)
    End Function

    Public Sub GuardarServicio(servicio As Servicio, idUsuario As Integer)
        ValidarServicio(servicio)
        If idUsuario <= 0 Then Throw New ArgumentException("Debe iniciar sesión para guardar el servicio.")

        If servicio.IdServicio > 0 Then
            _repositorio.Actualizar(servicio)
            _auditoriaService.Registrar(idUsuario, "Actualizar servicio", "servicios", servicio.IdServicio, "Servicio actualizado: " & servicio.NombreServicio & ".")
        Else
            Dim idServicio = _repositorio.Insertar(servicio)
            _auditoriaService.Registrar(idUsuario, "Registrar servicio", "servicios", idServicio, "Servicio creado: " & servicio.NombreServicio & ".")
        End If
    End Sub

    Public Sub CambiarEstado(idServicio As Integer, activo As Boolean, idUsuario As Integer)
        If idServicio <= 0 Then Throw New ArgumentException("Debe seleccionar un servicio válido.")
        If idUsuario <= 0 Then Throw New ArgumentException("Debe iniciar sesión para cambiar el estado del servicio.")
        _repositorio.CambiarEstado(idServicio, activo)
        _auditoriaService.Registrar(idUsuario, If(activo, "Activar servicio", "Desactivar servicio"), "servicios", idServicio, "Estado del servicio actualizado.")
    End Sub

    Public Sub AgregarServicioReserva(idReserva As Integer, idServicio As Integer, cantidad As Integer, idUsuario As Integer)
        If idReserva <= 0 Then Throw New ArgumentException("Debe seleccionar una reserva.")
        If idServicio <= 0 Then Throw New ArgumentException("Debe seleccionar un servicio.")
        If cantidad <= 0 Then Throw New ArgumentException("La cantidad debe ser mayor que cero.")
        If idUsuario <= 0 Then Throw New ArgumentException("Debe iniciar sesión para agregar servicios a la reserva.")
        _repositorio.AgregarServicioReserva(idReserva, idServicio, cantidad)
        _auditoriaService.Registrar(idUsuario, "Agregar servicio a reserva", "detalle_servicios", Nothing, "Servicio #" & idServicio.ToString() & " agregado a la reserva #" & idReserva.ToString() & ".")
    End Sub

    Public Sub EliminarDetalleServicio(idDetalleServicio As Integer, idUsuario As Integer)
        If idDetalleServicio <= 0 Then Throw New ArgumentException("Debe seleccionar un servicio agregado válido.")
        If idUsuario <= 0 Then Throw New ArgumentException("Debe iniciar sesión para quitar servicios de la reserva.")
        _repositorio.EliminarDetalleServicio(idDetalleServicio)
        _auditoriaService.Registrar(idUsuario, "Quitar servicio de reserva", "detalle_servicios", idDetalleServicio, "Servicio agregado removido de una reserva.")
    End Sub

    Private Shared Sub ValidarServicio(servicio As Servicio)
        If servicio Is Nothing Then Throw New ArgumentException("Debe ingresar los datos del servicio.")
        If String.IsNullOrWhiteSpace(servicio.NombreServicio) Then Throw New ArgumentException("Debe ingresar el nombre del servicio.")
        If servicio.Precio < 0D Then Throw New ArgumentException("El precio no puede ser negativo.")
    End Sub
End Class
