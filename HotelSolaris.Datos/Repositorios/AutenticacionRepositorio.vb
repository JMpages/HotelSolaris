Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class AutenticacionRepositorio
    Inherits RepositorioBase

    Public Function ObtenerUsuarioPorNombre(nombreUsuario As String) As Usuario
        Const sql As String = "SELECT u.id_usuario, u.nombre_usuario, u.contrasena_hash, u.primer_nombre, u.segundo_nombre, u.primer_apellido, u.segundo_apellido, u.correo_electronico, u.id_rol, r.nombre_rol, u.activo, u.fecha_creacion, u.ultimo_acceso FROM usuarios u INNER JOIN roles r ON r.id_rol = u.id_rol WHERE BINARY u.nombre_usuario = BINARY @nombre_usuario AND u.activo = 1 LIMIT 1"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@nombre_usuario", nombreUsuario)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                If lector.Read() Then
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
                End If
            End Using
        End Using

        Return Nothing
    End Function

    Public Sub RegistrarUltimoAcceso(idUsuario As Integer)
        Const sql As String = "UPDATE usuarios SET ultimo_acceso = NOW() WHERE id_usuario = @id_usuario"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_usuario", idUsuario)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub
End Class
