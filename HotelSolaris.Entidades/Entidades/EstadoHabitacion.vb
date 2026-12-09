Public Class EstadoHabitacion
    Implements IEntidad

    Public Property IdEstadoHabitacion As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdEstadoHabitacion
        End Get
        Set(value As Integer)
            IdEstadoHabitacion = value
        End Set
    End Property

    Public Property NombreEstado As String
End Class
