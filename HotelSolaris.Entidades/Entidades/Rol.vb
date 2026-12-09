Public Class Rol
    Implements IEntidad

    Public Property IdRol As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdRol
        End Get
        Set(value As Integer)
            IdRol = value
        End Set
    End Property

    Public Property NombreRol As String
    Public Property Descripcion As String
End Class
