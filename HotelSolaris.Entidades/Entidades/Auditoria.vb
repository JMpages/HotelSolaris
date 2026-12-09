Public Class Auditoria
    Implements IEntidad

    Public Property IdAuditoria As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdAuditoria
        End Get
        Set(value As Integer)
            IdAuditoria = value
        End Set
    End Property

    Public Property IdUsuario As Integer
    Public Property Accion As String
    Public Property TablaAfectada As String
    Public Property IdRegistroAfectado As Integer?
    Public Property Detalle As String
    Public Property FechaHora As DateTime
End Class
