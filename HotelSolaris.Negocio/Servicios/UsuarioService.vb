Imports System.Data
Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades
Imports HotelSolaris.Utilidades

Public Class UsuarioService
    Private ReadOnly _repositorio As New UsuarioRepositorio()
    Private ReadOnly _auditoriaService As New AuditoriaService()

    Public Function ObtenerUsuarios() As List(Of Usuario)
        Return _repositorio.ObtenerTodos()
    End Function

    Public Function ObtenerUsuarioPorId(idUsuario As Integer) As Usuario
        If idUsuario <= 0 Then Throw New ArgumentException("Debe seleccionar un usuario válido.")
        Return _repositorio.ObtenerPorId(idUsuario)
    End Function

    Public Function ObtenerRoles() As DataTable
        Return _repositorio.ObtenerRoles()
    End Function

    Public Sub GuardarUsuario(usuario As Usuario, contrasena As String, idUsuarioAuditoria As Integer)
        ValidarUsuario(usuario)
        If idUsuarioAuditoria <= 0 Then Throw New ArgumentException("Debe iniciar sesión para guardar el usuario.")
        If String.IsNullOrWhiteSpace(contrasena) Then Throw New ArgumentException("Debe ingresar una contraseña.")
        If _repositorio.ExisteNombreUsuario(usuario.NombreUsuario) Then Throw New ArgumentException("El nombre de usuario ya existe.")

        ValidarRolAdministradorActivo(usuario)
        usuario.ContrasenaHash = HashHelper.Generar(contrasena)
        Dim idUsuario = _repositorio.Insertar(usuario)
        _auditoriaService.Registrar(idUsuarioAuditoria, "Registrar usuario", "usuarios", idUsuario, "Usuario creado: " & usuario.NombreUsuario & ".")
    End Sub

    Public Sub ActualizarUsuario(usuario As Usuario, contrasena As String, idUsuarioAuditoria As Integer)
        ValidarUsuario(usuario)
        If usuario.IdUsuario <= 0 Then Throw New ArgumentException("Debe seleccionar un usuario válido.")
        If idUsuarioAuditoria <= 0 Then Throw New ArgumentException("Debe iniciar sesión para actualizar el usuario.")
        If _repositorio.ExisteNombreUsuario(usuario.NombreUsuario, usuario.IdUsuario) Then Throw New ArgumentException("El nombre de usuario ya existe.")

        usuario.ContrasenaHash = If(String.IsNullOrWhiteSpace(contrasena), Nothing, HashHelper.Generar(contrasena))
        If Not usuario.Activo Then
            ValidarDesactivacionAdministrador(_repositorio.ObtenerPorId(usuario.IdUsuario))
            ValidarRolAdministradorActivo(usuario)
        End If
        _repositorio.Actualizar(usuario)
        _auditoriaService.Registrar(idUsuarioAuditoria, "Actualizar usuario", "usuarios", usuario.IdUsuario, "Usuario actualizado: " & usuario.NombreUsuario & ".")
    End Sub

    Public Sub CambiarEstado(idUsuario As Integer, activo As Boolean, idUsuarioAuditoria As Integer)
        If idUsuario <= 0 Then Throw New ArgumentException("Debe seleccionar un usuario válido.")
        If idUsuarioAuditoria <= 0 Then Throw New ArgumentException("Debe iniciar sesión para cambiar el estado del usuario.")
        If Not activo Then ValidarDesactivacionAdministrador(_repositorio.ObtenerPorId(idUsuario))
        _repositorio.CambiarEstado(idUsuario, activo)
        _auditoriaService.Registrar(idUsuarioAuditoria, If(activo, "Activar usuario", "Desactivar usuario"), "usuarios", idUsuario, "Estado del usuario actualizado.")
    End Sub

    Public Sub EliminarUsuario(idUsuario As Integer, idUsuarioAuditoria As Integer)
        If idUsuario <= 0 Then Throw New ArgumentException("Debe seleccionar un usuario válido.")
        If idUsuarioAuditoria <= 0 Then Throw New ArgumentException("Debe iniciar sesión para eliminar el usuario.")
        If idUsuario = idUsuarioAuditoria Then Throw New ArgumentException("No puede eliminar el usuario con el que inició sesión.")

        _repositorio.Eliminar(idUsuario)
        _auditoriaService.Registrar(idUsuarioAuditoria, "Eliminar usuario", "usuarios", idUsuario, "Usuario eliminado definitivamente.")
    End Sub

    Private Shared Sub ValidarDesactivacionAdministrador(usuario As Usuario)
        If usuario IsNot Nothing AndAlso String.Equals(usuario.Rol, "Administrador", StringComparison.OrdinalIgnoreCase) Then
            Throw New ArgumentException("No se puede desactivar una cuenta de administrador.")
        End If
    End Sub

    Private Sub ValidarRolAdministradorActivo(usuario As Usuario)
        If usuario.Activo Then Return
        For Each rol As DataRow In _repositorio.ObtenerRoles().Rows
            If Convert.ToInt32(rol("id_rol")) = usuario.IdRol AndAlso String.Equals(Convert.ToString(rol("nombre_rol")), "Administrador", StringComparison.OrdinalIgnoreCase) Then
                Throw New ArgumentException("Las cuentas de administrador deben permanecer activas.")
            End If
        Next
    End Sub

    Private Shared Sub ValidarUsuario(usuario As Usuario)
        If usuario Is Nothing Then Throw New ArgumentException("Debe ingresar los datos del usuario.")
        If String.IsNullOrWhiteSpace(usuario.NombreUsuario) Then Throw New ArgumentException("Debe ingresar el usuario.")
        If String.IsNullOrWhiteSpace(usuario.PrimerNombre) Then Throw New ArgumentException("Debe ingresar el primer nombre.")
        If String.IsNullOrWhiteSpace(usuario.PrimerApellido) Then Throw New ArgumentException("Debe ingresar el primer apellido.")
        If usuario.IdRol <= 0 Then Throw New ArgumentException("Debe seleccionar un rol.")
    End Sub
End Class
