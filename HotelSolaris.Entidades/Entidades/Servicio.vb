Public Class Servicio
    Implements IEntidad

    Public Property IdServicio As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdServicio
        End Get
        Set(value As Integer)
            IdServicio = value
        End Set
    End Property

    Public Property NombreServicio As String
    Public Property Descripcion As String
    Public Property Precio As Decimal
    Public Property Activo As Boolean = True
End Class
