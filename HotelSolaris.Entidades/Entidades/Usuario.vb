Public Class Usuario
    Inherits Persona
    Implements IEntidad

    Public Property IdUsuario As Integer

    Public Property Id As Integer Implements IEntidad.Id
        Get
            Return IdUsuario
        End Get
        Set(value As Integer)
            IdUsuario = value
        End Set
    End Property

    Public Property NombreUsuario As String
    Public Property ContrasenaHash As String
    Public Property PrimerNombre As String
    Public Property SegundoNombre As String
    Public Property PrimerApellido As String
    Public Property SegundoApellido As String

    Public ReadOnly Property NombreCompleto As String
        Get
            Dim partes As New List(Of String)
            If Not String.IsNullOrWhiteSpace(PrimerNombre) Then partes.Add(PrimerNombre.Trim())
            If Not String.IsNullOrWhiteSpace(SegundoNombre) Then partes.Add(SegundoNombre.Trim())
            If Not String.IsNullOrWhiteSpace(PrimerApellido) Then partes.Add(PrimerApellido.Trim())
            If Not String.IsNullOrWhiteSpace(SegundoApellido) Then partes.Add(SegundoApellido.Trim())
            Return String.Join(" ", partes)
        End Get
    End Property

    Public Property IdRol As Integer
    Public Property Rol As String
    Public Property Activo As Boolean = True
    Public Property FechaCreacion As DateTime
    Public Property UltimoAcceso As DateTime?
End Class
