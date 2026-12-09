Public Class Cliente
    Inherits Persona
    Implements IEntidad

    Public Property IdCliente As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdCliente
        End Get
        Set(value As Integer)
            IdCliente = value
        End Set
    End Property

    Public Property Nacionalidad As String
    Public Property IdPais As Integer?
    Public Property Direccion As String
    Public Property FechaRegistro As DateTime
    Public Property Activo As Boolean = True

    Public ReadOnly Property NombreCompleto As String
        Get
            Return $"{Nombre} {Apellido}".Trim()
        End Get
    End Property
End Class
