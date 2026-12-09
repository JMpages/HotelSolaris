Imports System.Data
Imports MySql.Data.MySqlClient

Public Class CheckInOutRepositorio
    Inherits RepositorioBase

    Public Function ObtenerReservasParaCheckIn() As DataTable
        Const sql As String = "SELECT r.id_reserva, r.id_cliente, c.nombre, c.apellido, h.id_habitacion, h.numero_habitacion, th.nombre_tipo, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.subtotal, r.descuento, r.total, IFNULL(SUM(p.monto), 0) AS total_pagado, r.total - IFNULL(SUM(p.monto), 0) AS saldo_pendiente, er.nombre_estado FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva INNER JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva INNER JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion LEFT JOIN pagos p ON p.id_reserva = r.id_reserva WHERE er.nombre_estado IN ('Pendiente', 'Confirmada') GROUP BY r.id_reserva, r.id_cliente, c.nombre, c.apellido, h.id_habitacion, h.numero_habitacion, th.nombre_tipo, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.subtotal, r.descuento, r.total, er.nombre_estado ORDER BY r.fecha_entrada, r.id_reserva"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerReservasParaCheckOut() As DataTable
        Const sql As String = "SELECT r.id_reserva, r.id_cliente, c.nombre, c.apellido, h.id_habitacion, h.numero_habitacion, th.nombre_tipo, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.subtotal, r.descuento, r.impuestos, r.total, IFNULL(SUM(p.monto), 0) AS total_pagado, r.total - IFNULL(SUM(p.monto), 0) AS saldo_pendiente, er.nombre_estado, r.fecha_hora_checkin FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva INNER JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva INNER JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion LEFT JOIN pagos p ON p.id_reserva = r.id_reserva WHERE er.nombre_estado = 'En curso' AND r.fecha_hora_checkin IS NOT NULL GROUP BY r.id_reserva, r.id_cliente, c.nombre, c.apellido, h.id_habitacion, h.numero_habitacion, th.nombre_tipo, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.subtotal, r.descuento, r.impuestos, r.total, er.nombre_estado, r.fecha_hora_checkin ORDER BY r.fecha_entrada, r.id_reserva"
        Return EjecutarTabla(sql)
    End Function

    Public Function ContarSalidasHoy() As Integer
        Const sql As String = "SELECT COUNT(DISTINCT r.id_reserva) FROM reservas r INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva WHERE er.nombre_estado = 'En curso' AND r.fecha_salida = CURDATE()"
        Return Convert.ToInt32(Escalar(sql))
    End Function

    Public Function ContarOcupadas() As Integer
        Return Convert.ToInt32(Escalar("SELECT COUNT(*) FROM habitaciones WHERE activo = 1 AND id_estado_habitacion = 3"))
    End Function

    Public Function ContarTotalActivas() As Integer
        Return Convert.ToInt32(Escalar("SELECT COUNT(*) FROM habitaciones WHERE activo = 1"))
    End Function

    Public Function ObtenerReservaOperacion(idReserva As Integer) As DataTable
        Const sql As String = "SELECT r.id_reserva, r.id_cliente, c.nombre, c.apellido, h.id_habitacion, h.numero_habitacion, th.nombre_tipo, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.subtotal, r.descuento, r.impuestos, r.total, IFNULL(SUM(p.monto), 0) AS total_pagado, r.total - IFNULL(SUM(p.monto), 0) AS saldo_pendiente, er.nombre_estado, r.fecha_hora_checkin, r.fecha_hora_checkout FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva INNER JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva INNER JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion LEFT JOIN pagos p ON p.id_reserva = r.id_reserva WHERE r.id_reserva = @id_reserva GROUP BY r.id_reserva, r.id_cliente, c.nombre, c.apellido, h.id_habitacion, h.numero_habitacion, th.nombre_tipo, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.subtotal, r.descuento, r.impuestos, r.total, er.nombre_estado, r.fecha_hora_checkin, r.fecha_hora_checkout"

        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter(sql, conexion)
            adaptador.SelectCommand.Parameters.AddWithValue("@id_reserva", idReserva)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function

    Public Function ObtenerMetodosPago() As DataTable
        Return EjecutarTabla("SELECT id_metodo_pago, nombre_metodo FROM metodos_pago ORDER BY id_metodo_pago")
    End Function

    Public Function ObtenerDatosRecargo(idReserva As Integer) As DataTable
        Const sql As String = "SELECT r.subtotal, r.descuento, r.impuestos, r.total, r.fecha_entrada, r.fecha_salida, IFNULL((SELECT SUM(monto) FROM pagos p WHERE p.id_reserva = r.id_reserva), 0) AS total_pagado, IFNULL((SELECT SUM(h.precio_noche) FROM detalle_reserva dr INNER JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion WHERE dr.id_reserva = r.id_reserva), 0) AS precio_noche, IFNULL(r.observaciones, '') AS observaciones, IFNULL((SELECT ds.id_detalle_servicio FROM detalle_servicios ds INNER JOIN servicios s ON s.id_servicio = ds.id_servicio WHERE ds.id_reserva = r.id_reserva AND s.nombre_servicio = 'Noche extra late check-out' LIMIT 1), 0) AS noche_extra_aplicada, IFNULL((SELECT ds.id_detalle_servicio FROM detalle_servicios ds INNER JOIN servicios s ON s.id_servicio = ds.id_servicio WHERE ds.id_reserva = r.id_reserva AND s.nombre_servicio = 'Recargo early check-in (+25%)' LIMIT 1), 0) AS recargo_early_aplicado, IFNULL((SELECT ds.id_detalle_servicio FROM detalle_servicios ds INNER JOIN servicios s ON s.id_servicio = ds.id_servicio WHERE ds.id_reserva = r.id_reserva AND s.nombre_servicio = 'Recargo late check-out (+50%)' LIMIT 1), 0) AS recargo_late_aplicado FROM reservas r WHERE r.id_reserva = @id_reserva"
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", idReserva)
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using
        Return tabla
    End Function

    Public Function RegistrarCheckIn(idReserva As Integer, idUsuario As Integer) As Boolean
        Const sqlReserva As String = "UPDATE reservas SET fecha_hora_checkin = NOW(), id_usuario_checkin = @id_usuario, id_estado_reserva = 4 WHERE id_reserva = @id_reserva AND id_estado_reserva IN (1, 2)"
        Const sqlHabitacion As String = "UPDATE habitaciones h INNER JOIN detalle_reserva dr ON dr.id_habitacion = h.id_habitacion SET h.id_estado_habitacion = 3 WHERE dr.id_reserva = @id_reserva"

        Using conexion = CrearConexion()
            conexion.Open()
            Using transaccion = conexion.BeginTransaction()
                Try
                    Using comando As New MySqlCommand(sqlReserva, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        comando.Parameters.AddWithValue("@id_usuario", idUsuario)
                        If comando.ExecuteNonQuery() = 0 Then
                            Throw New InvalidOperationException("La reserva debe estar pendiente o confirmada para realizar el check-in.")
                        End If
                    End Using
                    Using comando As New MySqlCommand(sqlHabitacion, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        comando.ExecuteNonQuery()
                    End Using
                    transaccion.Commit()
                    Return True
                Catch
                    transaccion.Rollback()
                    Throw
                End Try
            End Using
        End Using
    End Function

    Public Function AplicarServicioRecargo(idReserva As Integer, nombreServicio As String, descripcion As String, monto As Decimal) As Boolean
        If monto <= 0D Then Return False
        Const sqlServicio As String = "INSERT INTO servicios (nombre_servicio, descripcion, precio, activo) VALUES (@nombre, @descripcion, 0, 1) ON DUPLICATE KEY UPDATE activo = 1, descripcion = VALUES(descripcion)"
        Const sqlExiste As String = "SELECT COUNT(*) FROM detalle_servicios ds INNER JOIN servicios s ON s.id_servicio = ds.id_servicio WHERE ds.id_reserva = @id_reserva AND s.nombre_servicio = @nombre"
        Const sqlInsertar As String = "INSERT INTO detalle_servicios (id_reserva, id_servicio, cantidad, precio_unitario, subtotal) SELECT @id_reserva, s.id_servicio, 1, @monto, @monto FROM servicios s WHERE s.nombre_servicio = @nombre"

        Using conexion = CrearConexion()
            conexion.Open()
            Using transaccion = conexion.BeginTransaction()
                Try
                    Using comando As New MySqlCommand(sqlServicio, conexion, transaccion)
                        comando.Parameters.AddWithValue("@nombre", nombreServicio)
                        comando.Parameters.AddWithValue("@descripcion", descripcion)
                        comando.ExecuteNonQuery()
                    End Using

                    Dim existentes As Integer = 0
                    Using comando As New MySqlCommand(sqlExiste, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        comando.Parameters.AddWithValue("@nombre", nombreServicio)
                        existentes = Convert.ToInt32(comando.ExecuteScalar())
                    End Using
                    If existentes > 0 Then
                        transaccion.Commit()
                        Return False
                    End If

                    Using comando As New MySqlCommand(sqlInsertar, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        comando.Parameters.AddWithValue("@nombre", nombreServicio)
                        comando.Parameters.AddWithValue("@monto", monto)
                        Dim filas = comando.ExecuteNonQuery()
                        transaccion.Commit()
                        Return filas > 0
                    End Using
                Catch
                    transaccion.Rollback()
                    Throw
                End Try
            End Using
        End Using
    End Function

    Public Function AplicarNocheExtraLateCheckOut(idReserva As Integer) As Boolean
        Const sqlServicio As String = "INSERT INTO servicios (nombre_servicio, descripcion, precio, activo) VALUES ('Noche extra late check-out', 'Cargo por late check-out después de la 1:00 PM', 0, 1) ON DUPLICATE KEY UPDATE activo = 1"
        Const sqlVerificar As String = "SELECT COUNT(*) FROM detalle_servicios ds INNER JOIN servicios s ON s.id_servicio = ds.id_servicio WHERE ds.id_reserva = @id_reserva AND s.nombre_servicio = 'Noche extra late check-out'"
        Const sqlInsertar As String = "INSERT INTO detalle_servicios (id_reserva, id_servicio, cantidad, precio_unitario, subtotal) SELECT @id_reserva, s.id_servicio, 1, @precio, @precio FROM servicios s WHERE s.nombre_servicio = 'Noche extra late check-out'"

        Using conexion = CrearConexion()
            conexion.Open()
            Using transaccion = conexion.BeginTransaction()
                Try
                    Using comando As New MySqlCommand(sqlServicio, conexion, transaccion)
                        comando.ExecuteNonQuery()
                    End Using

                    Dim existentes As Integer = 0
                    Using comando As New MySqlCommand(sqlVerificar, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        existentes = Convert.ToInt32(comando.ExecuteScalar())
                    End Using
                    If existentes > 0 Then
                        transaccion.Commit()
                        Return False
                    End If

                    Dim precioNoche As Decimal = 0D
                    Using comando As New MySqlCommand("SELECT IFNULL(SUM(h.precio_noche), 0) FROM detalle_reserva dr INNER JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion WHERE dr.id_reserva = @id_reserva", conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        precioNoche = Convert.ToDecimal(comando.ExecuteScalar())
                    End Using
                    If precioNoche <= 0D Then
                        transaccion.Commit()
                        Return False
                    End If

                    Using comando As New MySqlCommand(sqlInsertar, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        comando.Parameters.AddWithValue("@precio", precioNoche)
                        Dim filas = comando.ExecuteNonQuery()
                        transaccion.Commit()
                        Return filas > 0
                    End Using
                Catch
                    transaccion.Rollback()
                    Throw
                End Try
            End Using
        End Using
    End Function

    Public Sub RegistrarCheckOut(idReserva As Integer, idUsuario As Integer, cargosAdicionales As Decimal, montoPago As Decimal, idMetodoPago As Integer, justificacion As String)
        Const sqlCargos As String = "UPDATE reservas SET impuestos = ROUND((subtotal + @cargos) * 0.07, 2), total = GREATEST(0, (subtotal + @cargos) + ROUND((subtotal + @cargos) * 0.07, 2) - descuento), subtotal = subtotal + @cargos WHERE id_reserva = @id_reserva"
        Const sqlPago As String = "INSERT INTO pagos (id_reserva, monto, id_metodo_pago, id_usuario_registro, justificacion_excedente) VALUES (@id_reserva, @monto, @id_metodo_pago, @id_usuario, @justificacion)"
        Const sqlReserva As String = "UPDATE reservas SET fecha_hora_checkout = NOW(), id_usuario_checkout = @id_usuario, id_estado_reserva = 5 WHERE id_reserva = @id_reserva AND id_estado_reserva = 4 AND fecha_hora_checkin IS NOT NULL"
        Const sqlHabitacion As String = "UPDATE habitaciones h INNER JOIN detalle_reserva dr ON dr.id_habitacion = h.id_habitacion SET h.id_estado_habitacion = 1 WHERE dr.id_reserva = @id_reserva"

        Using conexion = CrearConexion()
            conexion.Open()
            Using transaccion = conexion.BeginTransaction()
                Try
                    If cargosAdicionales > 0D Then
                        Using comando As New MySqlCommand(sqlCargos, conexion, transaccion)
                            comando.Parameters.AddWithValue("@id_reserva", idReserva)
                            comando.Parameters.AddWithValue("@cargos", cargosAdicionales)
                            comando.ExecuteNonQuery()
                        End Using
                    End If

                    If montoPago > 0D Then
                        Using comando As New MySqlCommand(sqlPago, conexion, transaccion)
                            comando.Parameters.AddWithValue("@id_reserva", idReserva)
                            comando.Parameters.AddWithValue("@monto", montoPago)
                            comando.Parameters.AddWithValue("@id_metodo_pago", idMetodoPago)
                            comando.Parameters.AddWithValue("@id_usuario", idUsuario)
                            comando.Parameters.AddWithValue("@justificacion", If(String.IsNullOrWhiteSpace(justificacion), DBNull.Value, CType(justificacion, Object)))
                            comando.ExecuteNonQuery()
                        End Using
                    End If

                    Using comando As New MySqlCommand(sqlReserva, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        comando.Parameters.AddWithValue("@id_usuario", idUsuario)
                        If comando.ExecuteNonQuery() = 0 Then
                            Throw New InvalidOperationException("La reserva debe estar en curso para realizar el check-out.")
                        End If
                    End Using

                    Using comando As New MySqlCommand(sqlHabitacion, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", idReserva)
                        comando.ExecuteNonQuery()
                    End Using

                    transaccion.Commit()
                Catch
                    transaccion.Rollback()
                    Throw
                End Try
            End Using
        End Using
    End Sub

    Private Function EjecutarTabla(sql As String) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter(sql, conexion)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function

    Private Function Escalar(sql As String) As Object
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Return comando.ExecuteScalar()
        End Using
    End Function
End Class
