Imports System.Data
Imports MySql.Data.MySqlClient

Public Class ReporteRepositorio
    Inherits RepositorioBase

    Public Function ObtenerClientes() As DataTable
        Const sql As String = "SELECT id_cliente, CONCAT(CONVERT(nombre USING utf8mb4), ' ', CONVERT(apellido USING utf8mb4)) AS nombre_completo FROM clientes WHERE activo = 1 ORDER BY apellido, nombre"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerEstadosReserva() As DataTable
        Const sql As String = "SELECT id_estado_reserva, nombre_estado FROM estados_reserva ORDER BY id_estado_reserva"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerHabitaciones() As DataTable
        Const sql As String = "SELECT id_habitacion, numero_habitacion FROM habitaciones WHERE activo = 1 ORDER BY numero_habitacion"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerIngresosPorPeriodo(fechaInicio As DateTime, fechaFin As DateTime, Optional idCliente As Integer = 0, Optional idEstado As Integer = 0, Optional idHabitacion As Integer = 0) As DataTable
        Const sql As String = "SELECT DATE(fecha_pago) AS fecha, SUM(monto) AS total " &
                              "FROM pagos INNER JOIN reservas r ON r.id_reserva = pagos.id_reserva " &
                              "WHERE DATE(fecha_pago) BETWEEN @fecha_inicio AND @fecha_fin AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) AND (@id_habitacion = 0 OR EXISTS (SELECT 1 FROM detalle_reserva filtro_dr WHERE filtro_dr.id_reserva = r.id_reserva AND filtro_dr.id_habitacion = @id_habitacion)) " &
                              "GROUP BY DATE(fecha_pago) " &
                              "ORDER BY DATE(fecha_pago)"
        Return EjecutarTablaConFechas(sql, fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerResumenIngresos(fechaInicio As DateTime, fechaFin As DateTime, Optional idCliente As Integer = 0, Optional idEstado As Integer = 0, Optional idHabitacion As Integer = 0) As DataTable
        Const sql As String = "SELECT " &
                              "(SELECT IFNULL(SUM(monto), 0) FROM pagos INNER JOIN reservas r ON r.id_reserva = pagos.id_reserva WHERE DATE(fecha_pago) BETWEEN @fecha_inicio AND @fecha_fin AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) AND (@id_habitacion = 0 OR EXISTS (SELECT 1 FROM detalle_reserva filtro_dr WHERE filtro_dr.id_reserva = r.id_reserva AND filtro_dr.id_habitacion = @id_habitacion)) ) AS ingresos_periodo, " &
                              "(SELECT COUNT(*) FROM reservas r WHERE DATE(fecha_creacion) BETWEEN @fecha_inicio AND @fecha_fin AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) AND (@id_habitacion = 0 OR EXISTS (SELECT 1 FROM detalle_reserva filtro_dr WHERE filtro_dr.id_reserva = r.id_reserva AND filtro_dr.id_habitacion = @id_habitacion)) ) AS reservas_realizadas, " &
                              "(SELECT COUNT(*) FROM pagos INNER JOIN reservas r ON r.id_reserva = pagos.id_reserva WHERE DATE(fecha_pago) BETWEEN @fecha_inicio AND @fecha_fin AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) AND (@id_habitacion = 0 OR EXISTS (SELECT 1 FROM detalle_reserva filtro_dr WHERE filtro_dr.id_reserva = r.id_reserva AND filtro_dr.id_habitacion = @id_habitacion)) ) AS pagos_recibidos, " &
                              "(SELECT IFNULL(SUM(GREATEST(saldo_pendiente, 0)), 0) FROM vista_saldo_reservas saldo INNER JOIN reservas r ON r.id_reserva = saldo.id_reserva WHERE estado_reserva <> 'Cancelada' AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) AND (@id_habitacion = 0 OR EXISTS (SELECT 1 FROM detalle_reserva filtro_dr WHERE filtro_dr.id_reserva = r.id_reserva AND filtro_dr.id_habitacion = @id_habitacion)) ) AS saldos_pendientes"
        Return EjecutarTablaConFechas(sql, fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerHabitacionesPorEstado() As DataTable
        Const sql As String = "SELECT eh.nombre_estado, COUNT(h.id_habitacion) AS cantidad " &
                              "FROM estados_habitacion eh " &
                              "LEFT JOIN habitaciones h ON h.id_estado_habitacion = eh.id_estado_habitacion AND h.activo = 1 " &
                              "GROUP BY eh.id_estado_habitacion, eh.nombre_estado " &
                              "ORDER BY eh.id_estado_habitacion"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerReservasPorEstado(fechaInicio As DateTime, fechaFin As DateTime, idCliente As Integer, idEstado As Integer, idHabitacion As Integer) As DataTable
        Const sql As String = "SELECT er.nombre_estado, COUNT(DISTINCT r.id_reserva) AS cantidad " &
                              "FROM estados_reserva er " &
                              "LEFT JOIN reservas r ON r.id_estado_reserva = er.id_estado_reserva " &
                              "AND r.fecha_entrada BETWEEN @fecha_inicio AND @fecha_fin " &
                              "AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) " &
                              "AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) " &
                              "LEFT JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva " &
                              "AND (@id_habitacion = 0 OR dr.id_habitacion = @id_habitacion) " &
                              "WHERE @id_habitacion = 0 OR dr.id_habitacion IS NOT NULL " &
                              "GROUP BY er.id_estado_reserva, er.nombre_estado " &
                              "ORDER BY er.id_estado_reserva"
        Return EjecutarTablaReporteReservas(sql, fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerReservasDetalle(fechaInicio As DateTime, fechaFin As DateTime, idCliente As Integer, idEstado As Integer, idHabitacion As Integer) As DataTable
        Const sql As String = "SELECT r.id_reserva, CONCAT(CONVERT(c.nombre USING utf8mb4), ' ', CONVERT(c.apellido USING utf8mb4)) AS cliente, " &
                              "IFNULL(CONVERT(h.numero_habitacion USING utf8mb4), '-') AS habitacion, " &
                              "r.fecha_entrada, r.fecha_salida, er.nombre_estado AS estado, r.total " &
                              "FROM reservas r " &
                              "INNER JOIN clientes c ON c.id_cliente = r.id_cliente " &
                              "INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva " &
                              "LEFT JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva " &
                              "LEFT JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion " &
                              "WHERE r.fecha_entrada BETWEEN @fecha_inicio AND @fecha_fin " &
                              "AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) " &
                              "AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) " &
                              "AND (@id_habitacion = 0 OR dr.id_habitacion = @id_habitacion) " &
                              "ORDER BY r.fecha_entrada DESC, r.id_reserva DESC"
        Return EjecutarTablaReporteReservas(sql, fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerOcupacionPorPeriodo(fechaInicio As DateTime, fechaFin As DateTime, Optional idCliente As Integer = 0, Optional idEstado As Integer = 0, Optional idHabitacion As Integer = 0) As DataTable
        Const sql As String = "SELECT " &
                              "(SELECT COUNT(*) FROM habitaciones WHERE activo = 1 AND (@id_habitacion = 0 OR id_habitacion = @id_habitacion)) AS total_habitaciones, " &
                              "DATEDIFF(@fecha_fin, @fecha_inicio) + 1 AS dias_periodo, " &
                              "IFNULL(SUM(GREATEST(0, DATEDIFF(LEAST(DATE_ADD(r.fecha_salida, INTERVAL 1 DAY), DATE_ADD(@fecha_fin, INTERVAL 1 DAY)), GREATEST(r.fecha_entrada, @fecha_inicio)))), 0) AS noches_ocupadas " &
                              "FROM reservas r " &
                              "INNER JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva " &
                              "INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva " &
                              "WHERE er.nombre_estado IN ('Confirmada', 'En curso', 'Finalizada') " &
                              "AND r.fecha_entrada <= @fecha_fin " &
                              "AND r.fecha_salida >= @fecha_inicio AND (@id_cliente = 0 OR r.id_cliente = @id_cliente) AND (@id_estado = 0 OR r.id_estado_reserva = @id_estado) AND (@id_habitacion = 0 OR EXISTS (SELECT 1 FROM detalle_reserva filtro_dr WHERE filtro_dr.id_reserva = r.id_reserva AND filtro_dr.id_habitacion = @id_habitacion)) "
        Return EjecutarTablaConFechas(sql, fechaInicio, fechaFin, idCliente, idEstado, idHabitacion)
    End Function

    Public Function ObtenerHistorialCliente(idCliente As Integer) As DataTable
        Const sql As String = "SELECT r.id_reserva, CONCAT(CONVERT(c.nombre USING utf8mb4), ' ', CONVERT(c.apellido USING utf8mb4)) AS cliente, " &
                              "IFNULL(CONVERT(h.numero_habitacion USING utf8mb4), '-') AS habitacion, " &
                              "r.fecha_entrada, r.fecha_salida, er.nombre_estado AS estado, r.total, IFNULL(SUM(p.monto), 0) AS pagado " &
                              "FROM reservas r " &
                              "INNER JOIN clientes c ON c.id_cliente = r.id_cliente " &
                              "INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva " &
                              "LEFT JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva " &
                              "LEFT JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion " &
                              "LEFT JOIN pagos p ON p.id_reserva = r.id_reserva " &
                              "WHERE @id_cliente = 0 OR r.id_cliente = @id_cliente " &
                              "GROUP BY r.id_reserva, c.nombre, c.apellido, h.numero_habitacion, r.fecha_entrada, r.fecha_salida, er.nombre_estado, r.total " &
                              "ORDER BY r.fecha_entrada DESC, r.id_reserva DESC LIMIT 100"

        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_cliente", idCliente)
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

    Private Function EjecutarTablaConFechas(sql As String, fechaInicio As DateTime, fechaFin As DateTime, Optional idCliente As Integer = 0, Optional idEstado As Integer = 0, Optional idHabitacion As Integer = 0) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@fecha_inicio", fechaInicio.Date)
            comando.Parameters.AddWithValue("@fecha_fin", fechaFin.Date)
            comando.Parameters.AddWithValue("@id_cliente", idCliente)
            comando.Parameters.AddWithValue("@id_estado", idEstado)
            comando.Parameters.AddWithValue("@id_habitacion", idHabitacion)
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using
        Return tabla
    End Function

    Private Function EjecutarTablaReporteReservas(sql As String, fechaInicio As DateTime, fechaFin As DateTime, idCliente As Integer, idEstado As Integer, idHabitacion As Integer) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@fecha_inicio", fechaInicio.Date)
            comando.Parameters.AddWithValue("@fecha_fin", fechaFin.Date)
            comando.Parameters.AddWithValue("@id_cliente", idCliente)
            comando.Parameters.AddWithValue("@id_estado", idEstado)
            comando.Parameters.AddWithValue("@id_habitacion", idHabitacion)
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using
        Return tabla
    End Function
End Class
