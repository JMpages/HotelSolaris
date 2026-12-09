Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades

Public Class AuditoriaService
    Private ReadOnly _repositorio As AuditoriaRepositorio

    Public Sub New()
        Me.New(New AuditoriaRepositorio())
    End Sub

    Public Sub New(repositorio As AuditoriaRepositorio)
        _repositorio = repositorio
    End Sub

    Public Sub Registrar(idUsuario As Integer, accion As String, tablaAfectada As String, idRegistroAfectado As Integer?, detalle As String)
        If idUsuario <= 0 Then Throw New ValidacionException("No se pudo identificar el usuario para registrar la auditoría.")
        If String.IsNullOrWhiteSpace(accion) Then Throw New ValidacionException("La acción de auditoría es obligatoria.")

        _repositorio.Registrar(New Auditoria With {
            .IdUsuario = idUsuario,
            .Accion = accion.Trim(),
            .TablaAfectada = If(tablaAfectada, String.Empty).Trim(),
            .IdRegistroAfectado = idRegistroAfectado,
            .Detalle = If(detalle, String.Empty).Trim()
        })
    End Sub
End Class
