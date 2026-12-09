Public Class TipoHabitacion
    Implements IEntidad

    Public Property IdTipoHabitacion As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdTipoHabitacion
        End Get
        Set(value As Integer)
            IdTipoHabitacion = value
        End Set
    End Property

    Public Property NombreTipo As String
    Public Property Descripcion As String
    Public Property CapacidadMaxima As Integer
    Public Property PrecioBase As Decimal
End Class
