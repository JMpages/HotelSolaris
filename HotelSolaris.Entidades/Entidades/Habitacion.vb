Public Class Habitacion
    Implements IEntidad

    Public Property IdHabitacion As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdHabitacion
        End Get
        Set(value As Integer)
            IdHabitacion = value
        End Set
    End Property

    Public Property NumeroHabitacion As String
    Public Property IdTipoHabitacion As Integer
    Public Property TipoHabitacion As String
    Public Property Capacidad As Integer
    Public Property PrecioNoche As Decimal
    Public Property IdEstadoHabitacion As Integer
    Public Property Activo As Boolean
    Public Property EstadoHabitacion As String
    Public Property Descripcion As String

    Public ReadOnly Property EstaEnMantenimiento As Boolean
        Get
            Return String.Equals(EstadoHabitacion, "En mantenimiento", StringComparison.OrdinalIgnoreCase) OrElse IdEstadoHabitacion = 4
        End Get
    End Property
End Class
