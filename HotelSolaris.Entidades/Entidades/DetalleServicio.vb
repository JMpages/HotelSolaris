Public Class DetalleServicio
    Implements IEntidad

    Public Property IdDetalleServicio As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdDetalleServicio
        End Get
        Set(value As Integer)
            IdDetalleServicio = value
        End Set
    End Property

    Public Property IdReserva As Integer
    Public Property IdServicio As Integer
    Public Property Servicio As String
    Public Property Cantidad As Integer = 1
    Public Property PrecioUnitario As Decimal
    Public Property Subtotal As Decimal
    Public Property FechaRegistro As DateTime
End Class
