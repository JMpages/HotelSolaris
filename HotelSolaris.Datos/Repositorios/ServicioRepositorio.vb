Imports System.Data
Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class ServicioRepositorio
    Inherits RepositorioBase
    Implements IRepositorio(Of Servicio)

    Public Function ObtenerTodos() As List(Of Servicio) Implements IRepositorio(Of Servicio).ObtenerTodos
        Dim servicios As New List(Of Servicio)()
        Const sql As String = "SELECT id_servicio, nombre_servicio, descripcion, precio, activo FROM servicios ORDER BY id_servicio"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                While lector.Read()
                    servicios.Add(MapearServicio(lector))
                End While
            End Using
        End Using

        Return servicios
    End Function

    Public Function ObtenerPorId(id As Integer) As Servicio Implements IRepositorio(Of Servicio).ObtenerPorId
        Const sql As String = "SELECT id_servicio, nombre_servicio, descripcion, precio, activo FROM servicios WHERE id_servicio = @id_servicio"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_servicio", id)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                If lector.Read() Then Return MapearServicio(lector)
            End Using
        End Using

        Return Nothing
    End Function

    Public Function Insertar(servicio As Servicio) As Integer Implements IRepositorio(Of Servicio).Insertar
        Const sql As String = "INSERT INTO servicios (nombre_servicio, descripcion, precio, activo) VALUES (@nombre_servicio, @descripcion, @precio, @activo); SELECT LAST_INSERT_ID();"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosServicio(comando, servicio)
            conexion.Open()
            Return Convert.ToInt32(comando.ExecuteScalar())
        End Using
    End Function

    Public Sub Actualizar(servicio As Servicio) Implements IRepositorio(Of Servicio).Actualizar
        Const sql As String = "UPDATE servicios SET nombre_servicio = @nombre_servicio, descripcion = @descripcion, precio = @precio, activo = @activo WHERE id_servicio = @id_servicio"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosServicio(comando, servicio)
            comando.Parameters.AddWithValue("@id_servicio", servicio.IdServicio)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Sub Eliminar(id As Integer) Implements IRepositorio(Of Servicio).Eliminar
        Const sql As String = "UPDATE servicios SET activo = 0 WHERE id_servicio = @id_servicio"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_servicio", id)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Sub CambiarEstado(idServicio As Integer, activo As Boolean)
        Const sql As String = "UPDATE servicios SET activo = @activo WHERE id_servicio = @id_servicio"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_servicio", idServicio)
            comando.Parameters.AddWithValue("@activo", activo)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Function ObtenerServiciosActivos() As DataTable
        Const sql As String = "SELECT id_servicio, CONCAT(CONVERT(nombre_servicio USING utf8mb4), ' - $', CAST(precio AS CHAR)) AS descripcion_servicio FROM servicios WHERE activo = 1 ORDER BY nombre_servicio"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerReservasDisponibles() As DataTable
        Const sql As String = "SELECT r.id_reserva, CONCAT('#', r.id_reserva, ' - ', CONVERT(c.nombre USING utf8mb4), ' ', CONVERT(c.apellido USING utf8mb4), ' - Hab. ', IFNULL(GROUP_CONCAT(h.numero_habitacion ORDER BY h.numero_habitacion SEPARATOR ', '), '-')) AS descripcion_reserva FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva LEFT JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva LEFT JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion AND h.activo = 1 WHERE er.nombre_estado NOT IN ('Cancelada', 'Finalizada') GROUP BY r.id_reserva, c.nombre, c.apellido ORDER BY r.id_reserva DESC"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerDetalleServicios(idReserva As Integer) As DataTable
        Const sql As String = "SELECT ds.id_detalle_servicio, ds.id_reserva, ds.id_servicio, s.nombre_servicio, ds.cantidad, ds.precio_unitario, ds.subtotal, ds.fecha_registro FROM detalle_servicios ds INNER JOIN servicios s ON s.id_servicio = ds.id_servicio WHERE ds.id_reserva = @id_reserva ORDER BY ds.fecha_registro DESC, ds.id_detalle_servicio DESC"
        Dim tabla As New DataTable()

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", idReserva)
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using

        Return tabla
    End Function

    Public Function ObtenerResumenReserva(idReserva As Integer) As DataTable
        Const sql As String = "SELECT id_reserva, CONCAT(CONVERT(nombre USING utf8mb4), ' ', CONVERT(apellido USING utf8mb4)) AS cliente, total, total_pagado, saldo_pendiente, estado_reserva FROM vista_saldo_reservas WHERE id_reserva = @id_reserva"
        Dim tabla As New DataTable()

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", idReserva)
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using

        Return tabla
    End Function

    Public Sub AgregarServicioReserva(idReserva As Integer, idServicio As Integer, cantidad As Integer)
        Const sql As String = "INSERT INTO detalle_servicios (id_reserva, id_servicio, cantidad, precio_unitario, subtotal) SELECT @id_reserva, id_servicio, @cantidad, precio, precio * @cantidad FROM servicios WHERE id_servicio = @id_servicio AND activo = 1"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", idReserva)
            comando.Parameters.AddWithValue("@id_servicio", idServicio)
            comando.Parameters.AddWithValue("@cantidad", cantidad)
            conexion.Open()
            If comando.ExecuteNonQuery() = 0 Then Throw New InvalidOperationException("No se pudo agregar el servicio seleccionado.")
        End Using
    End Sub

    Public Sub EliminarDetalleServicio(idDetalleServicio As Integer)
        Const sql As String = "DELETE FROM detalle_servicios WHERE id_detalle_servicio = @id_detalle_servicio"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_detalle_servicio", idDetalleServicio)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Private Function EjecutarTabla(sql As String) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter(sql, conexion)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function

    Private Shared Sub AgregarParametrosServicio(comando As MySqlCommand, servicio As Servicio)
        comando.Parameters.AddWithValue("@nombre_servicio", servicio.NombreServicio)
        comando.Parameters.AddWithValue("@descripcion", If(String.IsNullOrWhiteSpace(servicio.Descripcion), DBNull.Value, CType(servicio.Descripcion, Object)))
        comando.Parameters.AddWithValue("@precio", servicio.Precio)
        comando.Parameters.AddWithValue("@activo", servicio.Activo)
    End Sub

    Private Shared Function MapearServicio(lector As MySqlDataReader) As Servicio
        Return New Servicio With {
            .IdServicio = Convert.ToInt32(lector("id_servicio")),
            .NombreServicio = Convert.ToString(lector("nombre_servicio")),
            .Descripcion = If(IsDBNull(lector("descripcion")), Nothing, Convert.ToString(lector("descripcion"))),
            .Precio = Convert.ToDecimal(lector("precio")),
            .Activo = Convert.ToBoolean(lector("activo"))
        }
    End Function
End Class
