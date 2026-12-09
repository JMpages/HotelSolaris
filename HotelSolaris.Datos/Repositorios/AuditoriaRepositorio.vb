Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class AuditoriaRepositorio
    Inherits RepositorioBase

    Public Sub Registrar(auditoria As Auditoria)
        Const sql As String = "INSERT INTO auditoria (id_usuario, accion, tabla_afectada, id_registro_afectado, detalle) VALUES (@id_usuario, @accion, @tabla_afectada, @id_registro_afectado, @detalle)"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_usuario", auditoria.IdUsuario)
            comando.Parameters.AddWithValue("@accion", auditoria.Accion)
            comando.Parameters.AddWithValue("@tabla_afectada", If(String.IsNullOrWhiteSpace(auditoria.TablaAfectada), DBNull.Value, CType(auditoria.TablaAfectada, Object)))
            comando.Parameters.AddWithValue("@id_registro_afectado", If(auditoria.IdRegistroAfectado.HasValue, CType(auditoria.IdRegistroAfectado.Value, Object), DBNull.Value))
            comando.Parameters.AddWithValue("@detalle", If(String.IsNullOrWhiteSpace(auditoria.Detalle), DBNull.Value, CType(auditoria.Detalle, Object)))
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub
End Class
