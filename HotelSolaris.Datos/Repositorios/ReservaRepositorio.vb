Imports System.Data
Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class ReservaRepositorio
    Inherits RepositorioBase
    Implements IRepositorio(Of Reserva)

    Public Function ObtenerTodos() As List(Of Reserva) Implements IRepositorio(Of Reserva).ObtenerTodos
        Dim reservas As New List(Of Reserva)()
        Const sql As String = "SELECT r.id_reserva, r.id_cliente, c.nombre AS cliente_nombre, c.apellido AS cliente_apellido, COALESCE(dr.id_habitacion, 0) AS id_habitacion, COALESCE(h.numero_habitacion, '') AS numero_habitacion, COALESCE(th.nombre_tipo, '') AS tipo_habitacion, COALESCE(dr.tarifa_noche, h.precio_noche, 0) AS tarifa_noche, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.descuento, r.impuestos, r.subtotal, r.total, r.id_estado_reserva, er.nombre_estado, r.observaciones, r.fecha_creacion, r.id_usuario_registro, r.fecha_hora_checkin, r.id_usuario_checkin, r.fecha_hora_checkout, r.id_usuario_checkout FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva LEFT JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva LEFT JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion LEFT JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion ORDER BY r.fecha_entrada DESC, r.id_reserva DESC"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                While lector.Read()
                    reservas.Add(MapearReserva(lector))
                End While
            End Using
        End Using
        Return reservas
    End Function

    Public Function ObtenerPorId(id As Integer) As Reserva Implements IRepositorio(Of Reserva).ObtenerPorId
        Const sql As String = "SELECT r.id_reserva, r.id_cliente, c.nombre AS cliente_nombre, c.apellido AS cliente_apellido, COALESCE(dr.id_habitacion, 0) AS id_habitacion, COALESCE(h.numero_habitacion, '') AS numero_habitacion, COALESCE(th.nombre_tipo, '') AS tipo_habitacion, COALESCE(dr.tarifa_noche, h.precio_noche, 0) AS tarifa_noche, r.fecha_entrada, r.fecha_salida, r.cantidad_huespedes, r.descuento, r.impuestos, r.subtotal, r.total, r.id_estado_reserva, er.nombre_estado, r.observaciones, r.fecha_creacion, r.id_usuario_registro, r.fecha_hora_checkin, r.id_usuario_checkin, r.fecha_hora_checkout, r.id_usuario_checkout FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva LEFT JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva LEFT JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion LEFT JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion WHERE r.id_reserva = @id_reserva"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", id)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                If lector.Read() Then
                    Return MapearReserva(lector)
                End If
            End Using
        End Using
        Return Nothing
    End Function

    Public Function Insertar(reserva As Reserva) As Integer Implements IRepositorio(Of Reserva).Insertar
        Const sqlReserva As String = "INSERT INTO reservas (id_cliente, fecha_entrada, fecha_salida, cantidad_huespedes, descuento, impuestos, subtotal, total, id_estado_reserva, observaciones, id_usuario_registro) VALUES (@id_cliente, @fecha_entrada, @fecha_salida, @cantidad_huespedes, @descuento, @impuestos, @subtotal, @total, @id_estado_reserva, @observaciones, @id_usuario_registro); SELECT LAST_INSERT_ID();"
        Const sqlDetalle As String = "INSERT INTO detalle_reserva (id_reserva, id_habitacion, tarifa_noche, cantidad_noches, subtotal_habitacion) VALUES (@id_reserva, @id_habitacion, @tarifa_noche, @cantidad_noches, @subtotal_habitacion)"

        Using conexion = CrearConexion()
            conexion.Open()
            Using transaccion = conexion.BeginTransaction()
                Try
                    Dim idReserva As Integer
                    Using comando As New MySqlCommand(sqlReserva, conexion, transaccion)
                        AgregarParametrosReserva(comando, reserva)
                        idReserva = Convert.ToInt32(comando.ExecuteScalar())
                    End Using
                    Using comando As New MySqlCommand(sqlDetalle, conexion, transaccion)
                        AgregarParametrosDetalle(comando, idReserva, reserva)
                        comando.ExecuteNonQuery()
                    End Using
                    transaccion.Commit()
                    Return idReserva
                Catch
                    transaccion.Rollback()
                    Throw
                End Try
            End Using
        End Using
    End Function

    Public Sub Actualizar(reserva As Reserva) Implements IRepositorio(Of Reserva).Actualizar
        Const sqlReserva As String = "UPDATE reservas SET id_cliente = @id_cliente, fecha_entrada = @fecha_entrada, fecha_salida = @fecha_salida, cantidad_huespedes = @cantidad_huespedes, descuento = @descuento, impuestos = @impuestos, subtotal = @subtotal, total = @total, id_estado_reserva = @id_estado_reserva, observaciones = @observaciones WHERE id_reserva = @id_reserva"
        Const sqlBorrarDetalle As String = "DELETE FROM detalle_reserva WHERE id_reserva = @id_reserva"
        Const sqlDetalle As String = "INSERT INTO detalle_reserva (id_reserva, id_habitacion, tarifa_noche, cantidad_noches, subtotal_habitacion) VALUES (@id_reserva, @id_habitacion, @tarifa_noche, @cantidad_noches, @subtotal_habitacion)"

        Using conexion = CrearConexion()
            conexion.Open()
            Using transaccion = conexion.BeginTransaction()
                Try
                    Using comando As New MySqlCommand(sqlReserva, conexion, transaccion)
                        AgregarParametrosReserva(comando, reserva)
                        comando.Parameters.AddWithValue("@id_reserva", reserva.IdReserva)
                        comando.ExecuteNonQuery()
                    End Using
                    Using comando As New MySqlCommand(sqlBorrarDetalle, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", reserva.IdReserva)
                        comando.ExecuteNonQuery()
                    End Using
                    Using comando As New MySqlCommand(sqlDetalle, conexion, transaccion)
                        AgregarParametrosDetalle(comando, reserva.IdReserva, reserva)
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

    Public Sub ActualizarConRecargo(reserva As Reserva, recargo As Decimal)
        Const sqlReserva As String = "UPDATE reservas SET id_cliente = @id_cliente, fecha_entrada = @fecha_entrada, fecha_salida = @fecha_salida, cantidad_huespedes = @cantidad_huespedes, descuento = @descuento, impuestos = @impuestos, subtotal = @subtotal, total = @total, id_estado_reserva = @id_estado_reserva, observaciones = @observaciones WHERE id_reserva = @id_reserva"
        Const sqlBorrarDetalle As String = "DELETE FROM detalle_reserva WHERE id_reserva = @id_reserva"
        Const sqlDetalle As String = "INSERT INTO detalle_reserva (id_reserva, id_habitacion, tarifa_noche, cantidad_noches, subtotal_habitacion) VALUES (@id_reserva, @id_habitacion, @tarifa_noche, @cantidad_noches, @subtotal_habitacion)"

        Using conexion = CrearConexion()
            conexion.Open()
            Using transaccion = conexion.BeginTransaction()
                Try
                    Using comando As New MySqlCommand(sqlReserva, conexion, transaccion)
                        AgregarParametrosReserva(comando, reserva)
                        comando.Parameters.AddWithValue("@id_reserva", reserva.IdReserva)
                        comando.ExecuteNonQuery()
                    End Using
                    Using comando As New MySqlCommand(sqlBorrarDetalle, conexion, transaccion)
                        comando.Parameters.AddWithValue("@id_reserva", reserva.IdReserva)
                        comando.ExecuteNonQuery()
                    End Using
                    Using comando As New MySqlCommand(sqlDetalle, conexion, transaccion)
                        AgregarParametrosDetalleConRecargo(comando, reserva.IdReserva, reserva, recargo)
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

    Public Sub Eliminar(id As Integer) Implements IRepositorio(Of Reserva).Eliminar
        Const sql As String = "DELETE FROM reservas WHERE id_reserva = @id_reserva"
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", id)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Function ObtenerEstadosReserva() As DataTable
        Return EjecutarTabla("SELECT id_estado_reserva, nombre_estado FROM estados_reserva ORDER BY id_estado_reserva")
    End Function

    Public Function ObtenerClientesActivos() As DataTable
        Return EjecutarTabla("SELECT id_cliente, nombre, apellido FROM clientes WHERE activo = 1 ORDER BY apellido, nombre")
    End Function

    Public Function ObtenerHabitaciones() As DataTable
        Return EjecutarTabla("SELECT h.id_habitacion, h.numero_habitacion, th.nombre_tipo, h.precio_noche, h.capacidad FROM habitaciones h INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion WHERE h.activo = 1 ORDER BY h.numero_habitacion")
    End Function

    Public Function ObtenerPrecioHabitacion(idHabitacion As Integer) As Decimal
        Const sql As String = "SELECT precio_noche FROM habitaciones WHERE id_habitacion = @id_habitacion"
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_habitacion", idHabitacion)
            conexion.Open()
            Dim valor = comando.ExecuteScalar()
            Return If(valor Is Nothing OrElse IsDBNull(valor), 0D, Convert.ToDecimal(valor))
        End Using
    End Function

    Public Function ObtenerDatosHabitacion(idHabitacion As Integer) As DataTable
        Const sql As String = "SELECT h.precio_noche, h.capacidad, h.activo, eh.nombre_estado FROM habitaciones h INNER JOIN estados_habitacion eh ON eh.id_estado_habitacion = h.id_estado_habitacion WHERE h.id_habitacion = @id_habitacion AND h.activo = 1"
        Dim tabla As New DataTable()

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_habitacion", idHabitacion)
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using

        Return tabla
    End Function

    Private Function EjecutarTabla(sql As String) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter(sql, conexion)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function

    Private Shared Sub AgregarParametrosReserva(comando As MySqlCommand, reserva As Reserva)
        comando.Parameters.AddWithValue("@id_cliente", reserva.IdCliente)
        comando.Parameters.AddWithValue("@fecha_entrada", reserva.FechaEntrada)
        comando.Parameters.AddWithValue("@fecha_salida", reserva.FechaSalida)
        comando.Parameters.AddWithValue("@cantidad_huespedes", reserva.CantidadHuespedes)
        comando.Parameters.AddWithValue("@descuento", reserva.Descuento)
        comando.Parameters.AddWithValue("@impuestos", reserva.Impuestos)
        comando.Parameters.AddWithValue("@subtotal", reserva.Subtotal)
        comando.Parameters.AddWithValue("@total", reserva.Total)
        comando.Parameters.AddWithValue("@id_estado_reserva", reserva.IdEstadoReserva)
        comando.Parameters.AddWithValue("@observaciones", If(String.IsNullOrWhiteSpace(reserva.Observaciones), DBNull.Value, CType(reserva.Observaciones, Object)))
        comando.Parameters.AddWithValue("@id_usuario_registro", reserva.IdUsuarioRegistro)
    End Sub

    Private Shared Sub AgregarParametrosDetalle(comando As MySqlCommand, idReserva As Integer, reserva As Reserva)
        comando.Parameters.AddWithValue("@id_reserva", idReserva)
        comando.Parameters.AddWithValue("@id_habitacion", reserva.IdHabitacion)
        comando.Parameters.AddWithValue("@tarifa_noche", reserva.TarifaNoche)
        comando.Parameters.AddWithValue("@cantidad_noches", reserva.CantidadNoches)
        comando.Parameters.AddWithValue("@subtotal_habitacion", reserva.TarifaNoche * reserva.CantidadNoches + reserva.RecargoHuespedesExtra)
    End Sub

    Private Shared Sub AgregarParametrosDetalleConRecargo(comando As MySqlCommand, idReserva As Integer, reserva As Reserva, recargo As Decimal)
        Dim subtotalBase = reserva.TarifaNoche * reserva.CantidadNoches + reserva.RecargoHuespedesExtra
        Dim subtotalConRecargo = subtotalBase + recargo
        comando.Parameters.AddWithValue("@id_reserva", idReserva)
        comando.Parameters.AddWithValue("@id_habitacion", reserva.IdHabitacion)
        comando.Parameters.AddWithValue("@tarifa_noche", reserva.TarifaNoche)
        comando.Parameters.AddWithValue("@cantidad_noches", reserva.CantidadNoches)
        comando.Parameters.AddWithValue("@subtotal_habitacion", subtotalConRecargo)
    End Sub

    Private Shared Function MapearReserva(lector As MySqlDataReader) As Reserva
        Return New Reserva With {
            .IdReserva = Convert.ToInt32(lector("id_reserva")),
            .IdCliente = Convert.ToInt32(lector("id_cliente")),
            .Cliente = (Convert.ToString(lector("cliente_nombre")) & " " & Convert.ToString(lector("cliente_apellido"))).Trim(),
            .IdHabitacion = Convert.ToInt32(lector("id_habitacion")),
            .NumeroHabitacion = Convert.ToString(lector("numero_habitacion")),
            .TipoHabitacion = Convert.ToString(lector("tipo_habitacion")),
            .TarifaNoche = Convert.ToDecimal(lector("tarifa_noche")),
            .FechaEntrada = Convert.ToDateTime(lector("fecha_entrada")),
            .FechaSalida = Convert.ToDateTime(lector("fecha_salida")),
            .CantidadHuespedes = Convert.ToInt32(lector("cantidad_huespedes")),
            .Descuento = Convert.ToDecimal(lector("descuento")),
            .Impuestos = Convert.ToDecimal(lector("impuestos")),
            .Subtotal = Convert.ToDecimal(lector("subtotal")),
            .Total = Convert.ToDecimal(lector("total")),
            .IdEstadoReserva = Convert.ToInt32(lector("id_estado_reserva")),
            .EstadoReserva = Convert.ToString(lector("nombre_estado")),
            .Observaciones = If(IsDBNull(lector("observaciones")), Nothing, Convert.ToString(lector("observaciones"))),
            .FechaCreacion = Convert.ToDateTime(lector("fecha_creacion")),
            .IdUsuarioRegistro = If(IsDBNull(lector("id_usuario_registro")), 0, Convert.ToInt32(lector("id_usuario_registro"))),
            .FechaHoraCheckIn = If(IsDBNull(lector("fecha_hora_checkin")), CType(Nothing, DateTime?), Convert.ToDateTime(lector("fecha_hora_checkin"))),
            .IdUsuarioCheckIn = If(IsDBNull(lector("id_usuario_checkin")), CType(Nothing, Integer?), Convert.ToInt32(lector("id_usuario_checkin"))),
            .FechaHoraCheckOut = If(IsDBNull(lector("fecha_hora_checkout")), CType(Nothing, DateTime?), Convert.ToDateTime(lector("fecha_hora_checkout"))),
            .IdUsuarioCheckOut = If(IsDBNull(lector("id_usuario_checkout")), CType(Nothing, Integer?), Convert.ToInt32(lector("id_usuario_checkout")))
        }
    End Function
End Class
