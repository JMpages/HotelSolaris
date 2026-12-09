Imports System.Data
Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class UsuarioRepositorio
    Inherits RepositorioBase
    Implements IRepositorio(Of Usuario)

    Public Function ObtenerTodos() As List(Of Usuario) Implements IRepositorio(Of Usuario).ObtenerTodos
        Dim usuarios As New List(Of Usuario)()
        Const sql As String = "SELECT u.id_usuario, u.nombre_usuario, u.contrasena_hash, u.primer_nombre, u.segundo_nombre, u.primer_apellido, u.segundo_apellido, u.correo_electronico, u.id_rol, r.nombre_rol, u.activo, u.fecha_creacion, u.ultimo_acceso FROM usuarios u INNER JOIN roles r ON r.id_rol = u.id_rol ORDER BY u.id_usuario"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                While lector.Read()
                    usuarios.Add(MapearUsuario(lector))
                End While
            End Using
        End Using

        Return usuarios
    End Function

    Public Function ObtenerPorId(id As Integer) As Usuario Implements IRepositorio(Of Usuario).ObtenerPorId
        Const sql As String = "SELECT u.id_usuario, u.nombre_usuario, u.contrasena_hash, u.primer_nombre, u.segundo_nombre, u.primer_apellido, u.segundo_apellido, u.correo_electronico, u.id_rol, r.nombre_rol, u.activo, u.fecha_creacion, u.ultimo_acceso FROM usuarios u INNER JOIN roles r ON r.id_rol = u.id_rol WHERE u.id_usuario = @id_usuario"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_usuario", id)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                If lector.Read() Then Return MapearUsuario(lector)
            End Using
        End Using

        Return Nothing
    End Function

    Public Function Insertar(usuario As Usuario) As Integer Implements IRepositorio(Of Usuario).Insertar
        Const sql As String = "INSERT INTO usuarios (nombre_usuario, contrasena_hash, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido, correo_electronico, id_rol, activo) VALUES (@nombre_usuario, @contrasena_hash, @primer_nombre, @segundo_nombre, @primer_apellido, @segundo_apellido, @correo_electronico, @id_rol, @activo); SELECT LAST_INSERT_ID();"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosUsuario(comando, usuario)
            conexion.Open()
            Return Convert.ToInt32(comando.ExecuteScalar())
        End Using
    End Function

    Public Sub Actualizar(usuario As Usuario) Implements IRepositorio(Of Usuario).Actualizar
        Dim sql As String = "UPDATE usuarios SET nombre_usuario = @nombre_usuario, primer_nombre = @primer_nombre, segundo_nombre = @segundo_nombre, primer_apellido = @primer_apellido, segundo_apellido = @segundo_apellido, correo_electronico = @correo_electronico, id_rol = @id_rol, activo = @activo"
        If Not String.IsNullOrWhiteSpace(usuario.ContrasenaHash) Then
            sql &= ", contrasena_hash = @contrasena_hash"
        End If
        sql &= " WHERE id_usuario = @id_usuario"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosUsuario(comando, usuario)
            comando.Parameters.AddWithValue("@id_usuario", usuario.IdUsuario)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Sub Eliminar(id As Integer) Implements IRepositorio(Of Usuario).Eliminar
        Const sql As String = "DELETE FROM usuarios WHERE id_usuario = @id_usuario"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_usuario", id)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Sub CambiarEstado(idUsuario As Integer, activo As Boolean)
        Const sql As String = "UPDATE usuarios SET activo = @activo WHERE id_usuario = @id_usuario"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_usuario", idUsuario)
            comando.Parameters.AddWithValue("@activo", activo)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Function ObtenerRoles() As DataTable
        Return EjecutarTabla("SELECT id_rol, nombre_rol FROM roles ORDER BY id_rol")
    End Function

    Public Function ExisteNombreUsuario(nombreUsuario As String, Optional idUsuarioExcluir As Integer = 0) As Boolean
        Const sql As String = "SELECT COUNT(*) FROM usuarios WHERE nombre_usuario = @nombre_usuario AND id_usuario <> @id_usuario"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@nombre_usuario", nombreUsuario)
            comando.Parameters.AddWithValue("@id_usuario", idUsuarioExcluir)
            conexion.Open()
            Return Convert.ToInt32(comando.ExecuteScalar()) > 0
        End Using
    End Function

    Private Function EjecutarTabla(sql As String) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter(sql, conexion)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function

    Private Shared Sub AgregarParametrosUsuario(comando As MySqlCommand, usuario As Usuario)
        comando.Parameters.AddWithValue("@nombre_usuario", usuario.NombreUsuario)
        comando.Parameters.AddWithValue("@contrasena_hash", If(String.IsNullOrWhiteSpace(usuario.ContrasenaHash), DBNull.Value, CType(usuario.ContrasenaHash, Object)))
        comando.Parameters.AddWithValue("@primer_nombre", usuario.PrimerNombre)
        comando.Parameters.AddWithValue("@segundo_nombre", If(String.IsNullOrWhiteSpace(usuario.SegundoNombre), DBNull.Value, CType(usuario.SegundoNombre, Object)))
        comando.Parameters.AddWithValue("@primer_apellido", usuario.PrimerApellido)
        comando.Parameters.AddWithValue("@segundo_apellido", If(String.IsNullOrWhiteSpace(usuario.SegundoApellido), DBNull.Value, CType(usuario.SegundoApellido, Object)))
        comando.Parameters.AddWithValue("@correo_electronico", If(String.IsNullOrWhiteSpace(usuario.CorreoElectronico), DBNull.Value, CType(usuario.CorreoElectronico, Object)))
        comando.Parameters.AddWithValue("@id_rol", usuario.IdRol)
        comando.Parameters.AddWithValue("@activo", usuario.Activo)
    End Sub

    Private Shared Function MapearUsuario(lector As MySqlDataReader) As Usuario
        Return New Usuario With {
            .IdUsuario = Convert.ToInt32(lector("id_usuario")),
            .NombreUsuario = Convert.ToString(lector("nombre_usuario")),
            .ContrasenaHash = Convert.ToString(lector("contrasena_hash")),
            .PrimerNombre = Convert.ToString(lector("primer_nombre")),
            .SegundoNombre = If(IsDBNull(lector("segundo_nombre")), Nothing, Convert.ToString(lector("segundo_nombre"))),
            .PrimerApellido = Convert.ToString(lector("primer_apellido")),
            .SegundoApellido = If(IsDBNull(lector("segundo_apellido")), Nothing, Convert.ToString(lector("segundo_apellido"))),
            .CorreoElectronico = If(IsDBNull(lector("correo_electronico")), Nothing, Convert.ToString(lector("correo_electronico"))),
            .IdRol = Convert.ToInt32(lector("id_rol")),
            .Rol = Convert.ToString(lector("nombre_rol")),
            .Activo = Convert.ToBoolean(lector("activo")),
            .FechaCreacion = Convert.ToDateTime(lector("fecha_creacion")),
            .UltimoAcceso = If(IsDBNull(lector("ultimo_acceso")), CType(Nothing, DateTime?), Convert.ToDateTime(lector("ultimo_acceso")))
        }
    End Function
End Class
