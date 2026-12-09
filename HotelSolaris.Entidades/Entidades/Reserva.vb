Public Class Reserva
    Implements IEntidad, IAuditable

    Public Property IdReserva As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdReserva
        End Get
        Set(value As Integer)
            IdReserva = value
        End Set
    End Property

    Public Property IdCliente As Integer
    Public Property Cliente As String
    Public Property IdHabitacion As Integer
    Public Property NumeroHabitacion As String
    Public Property TipoHabitacion As String
    Public Property TarifaNoche As Decimal
    Public Property FechaEntrada As Date
    Public Property FechaSalida As Date
    Public Property CantidadHuespedes As Integer
    Public Property RecargoHuespedesExtra As Decimal = 0D
    Public Property Descuento As Decimal
    Public Property Impuestos As Decimal
    Public Property Subtotal As Decimal
    Public Property Total As Decimal
    Public Property IdEstadoReserva As Integer
    Public Property EstadoReserva As String
    Public Property Observaciones As String
    Public Property FechaCreacion As DateTime Implements IAuditable.FechaCreacion
    Public Property IdUsuarioRegistro As Integer Implements IAuditable.IdUsuarioRegistro
    Public Property FechaHoraCheckIn As DateTime?
    Public Property IdUsuarioCheckIn As Integer?
    Public Property FechaHoraCheckOut As DateTime?
    Public Property IdUsuarioCheckOut As Integer?

    Public ReadOnly Property CantidadNoches As Integer
        Get
            Return Math.Max(0, CInt((FechaSalida - FechaEntrada).TotalDays))
        End Get
    End Property
End Class
