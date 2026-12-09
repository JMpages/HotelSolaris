Public Class MetodoPago
    Implements IEntidad

    Public Property IdMetodoPago As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdMetodoPago
        End Get
        Set(value As Integer)
            IdMetodoPago = value
        End Set
    End Property

    Public Property NombreMetodo As String
End Class
