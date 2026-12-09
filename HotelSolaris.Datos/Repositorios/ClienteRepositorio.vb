Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class ClienteRepositorio
    Inherits RepositorioBase
    Implements IRepositorio(Of Cliente)

    Public Function ObtenerTodos() As List(Of Cliente) Implements IRepositorio(Of Cliente).ObtenerTodos
        Dim clientes As New List(Of Cliente)()
        Const sql As String = "SELECT c.id_cliente, c.nombre, c.apellido, c.documento_identidad, c.id_pais, c.nacionalidad, c.telefono, c.correo_electronico, c.direccion, c.fecha_registro, c.activo FROM clientes c ORDER BY c.id_cliente"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                While lector.Read()
                    clientes.Add(MapearCliente(lector))
                End While
            End Using
        End Using

        Return clientes
    End Function

    Public Function ObtenerIdsHospedadosHoy() As HashSet(Of Integer)
        Dim ids As New HashSet(Of Integer)()
        Const sql As String = "SELECT DISTINCT r.id_cliente FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva WHERE c.activo = 1 AND er.nombre_estado = 'En curso' AND r.fecha_hora_checkin IS NOT NULL AND r.fecha_hora_checkin <= NOW() AND r.fecha_hora_checkout IS NULL"
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                While lector.Read()
                    ids.Add(Convert.ToInt32(lector("id_cliente")))
                End While
            End Using
        End Using
        Return ids
    End Function

    Public Function ObtenerPorId(id As Integer) As Cliente Implements IRepositorio(Of Cliente).ObtenerPorId
        Const sql As String = "SELECT c.id_cliente, c.nombre, c.apellido, c.documento_identidad, c.id_pais, c.nacionalidad, c.telefono, c.correo_electronico, c.direccion, c.fecha_registro, c.activo FROM clientes c WHERE c.id_cliente = @id_cliente"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_cliente", id)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                If lector.Read() Then
                    Return MapearCliente(lector)
                End If
            End Using
        End Using

        Return Nothing
    End Function

    Public Function Insertar(cliente As Cliente) As Integer Implements IRepositorio(Of Cliente).Insertar
        Const sql As String = "INSERT INTO clientes (nombre, apellido, documento_identidad, id_pais, nacionalidad, telefono, correo_electronico, direccion, activo) VALUES (@nombre, @apellido, @documento_identidad, @id_pais, @nacionalidad, @telefono, @correo_electronico, @direccion, @activo); SELECT LAST_INSERT_ID();"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosCliente(comando, cliente)
            conexion.Open()
            Return Convert.ToInt32(comando.ExecuteScalar())
        End Using
    End Function

    Public Sub Actualizar(cliente As Cliente) Implements IRepositorio(Of Cliente).Actualizar
        Const sql As String = "UPDATE clientes SET nombre = @nombre, apellido = @apellido, documento_identidad = @documento_identidad, id_pais = @id_pais, nacionalidad = @nacionalidad, telefono = @telefono, correo_electronico = @correo_electronico, direccion = @direccion, activo = @activo WHERE id_cliente = @id_cliente"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosCliente(comando, cliente)
            comando.Parameters.AddWithValue("@id_cliente", cliente.IdCliente)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Sub Eliminar(id As Integer) Implements IRepositorio(Of Cliente).Eliminar
        Const sql As String = "UPDATE clientes SET activo = 0 WHERE id_cliente = @id_cliente"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_cliente", id)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Function ObtenerPaises() As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter("SELECT id_pais, nombre FROM pais ORDER BY nombre", conexion)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function

    Private Shared Sub AgregarParametrosCliente(comando As MySqlCommand, cliente As Cliente)
        comando.Parameters.AddWithValue("@nombre", cliente.Nombre)
        comando.Parameters.AddWithValue("@apellido", cliente.Apellido)
        comando.Parameters.AddWithValue("@documento_identidad", cliente.DocumentoIdentidad)
        comando.Parameters.AddWithValue("@id_pais", If(cliente.IdPais.HasValue, CType(cliente.IdPais.Value, Object), DBNull.Value))
        comando.Parameters.AddWithValue("@nacionalidad", If(String.IsNullOrWhiteSpace(cliente.Nacionalidad), DBNull.Value, CType(cliente.Nacionalidad, Object)))
        comando.Parameters.AddWithValue("@telefono", If(String.IsNullOrWhiteSpace(cliente.Telefono), DBNull.Value, CType(cliente.Telefono, Object)))
        comando.Parameters.AddWithValue("@correo_electronico", If(String.IsNullOrWhiteSpace(cliente.CorreoElectronico), DBNull.Value, CType(cliente.CorreoElectronico, Object)))
        comando.Parameters.AddWithValue("@direccion", If(String.IsNullOrWhiteSpace(cliente.Direccion), DBNull.Value, CType(cliente.Direccion, Object)))
        comando.Parameters.AddWithValue("@activo", cliente.Activo)
    End Sub

    Private Shared Function MapearCliente(lector As MySqlDataReader) As Cliente
        Return New Cliente With {
            .IdCliente = Convert.ToInt32(lector("id_cliente")),
            .Nombre = Convert.ToString(lector("nombre")),
            .Apellido = Convert.ToString(lector("apellido")),
            .DocumentoIdentidad = Convert.ToString(lector("documento_identidad")),
            .IdPais = If(IsDBNull(lector("id_pais")), CType(Nothing, Integer?), Convert.ToInt32(lector("id_pais"))),
            .Nacionalidad = If(IsDBNull(lector("nacionalidad")), Nothing, Convert.ToString(lector("nacionalidad"))),
            .Telefono = If(IsDBNull(lector("telefono")), Nothing, Convert.ToString(lector("telefono"))),
            .CorreoElectronico = If(IsDBNull(lector("correo_electronico")), Nothing, Convert.ToString(lector("correo_electronico"))),
            .Direccion = If(IsDBNull(lector("direccion")), Nothing, Convert.ToString(lector("direccion"))),
            .FechaRegistro = Convert.ToDateTime(lector("fecha_registro")),
            .Activo = Convert.ToBoolean(lector("activo"))
        }
    End Function
End Class
