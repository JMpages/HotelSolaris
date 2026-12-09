Public Class EstadoReserva
    Implements IEntidad

    Public Property IdEstadoReserva As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdEstadoReserva
        End Get
        Set(value As Integer)
            IdEstadoReserva = value
        End Set
    End Property

    Public Property NombreEstado As String
End Class
