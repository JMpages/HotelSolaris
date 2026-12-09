Public Class DetalleReserva
    Implements IEntidad

    Public Property IdDetalleReserva As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdDetalleReserva
        End Get
        Set(value As Integer)
            IdDetalleReserva = value
        End Set
    End Property

    Public Property IdReserva As Integer
    Public Property IdHabitacion As Integer
    Public Property TarifaNoche As Decimal
    Public Property CantidadNoches As Integer
    Public Property SubtotalHabitacion As Decimal
End Class
