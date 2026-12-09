Public Class Pago
    Implements IEntidad

    Public Property IdPago As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdPago
        End Get
        Set(value As Integer)
            IdPago = value
        End Set
    End Property

    Public Property IdReserva As Integer
    Public Property FechaPago As DateTime
    Public Property Monto As Decimal
    Public Property IdMetodoPago As Integer
    Public Property MetodoPago As String
    Public Property IdUsuarioRegistro As Integer
    Public Property JustificacionExcedente As String
End Class
