Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades
Imports HotelSolaris.Utilidades

Public Class AutenticacionService
    Private ReadOnly _repositorio As AutenticacionRepositorio

    Public Sub New()
        Me.New(New AutenticacionRepositorio())
    End Sub

    Public Sub New(repositorio As AutenticacionRepositorio)
        _repositorio = repositorio
    End Sub

    Public Function IniciarSesion(nombreUsuario As String, contrasena As String) As Usuario
        If String.IsNullOrWhiteSpace(nombreUsuario) OrElse String.IsNullOrWhiteSpace(contrasena) Then
            Throw New ValidacionException("Ingrese usuario y contraseña.")
        End If

        Dim usuario = _repositorio.ObtenerUsuarioPorNombre(nombreUsuario.Trim())
        If usuario Is Nothing OrElse Not HashHelper.Verificar(contrasena, usuario.ContrasenaHash) Then
            Throw New ValidacionException("Usuario o contraseña incorrectos.")
        End If

        _repositorio.RegistrarUltimoAcceso(usuario.IdUsuario)
        Return usuario
    End Function
End Class
