Imports System.Data
Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class DashboardRepositorio
    Inherits RepositorioBase

    Public Function ObtenerResumen() As DashboardViewModel
        Dim resumen As New DashboardViewModel With {
            .TotalHabitaciones = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM habitaciones WHERE activo = 1")),
            .HabitacionesDisponibles = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM habitaciones h INNER JOIN estados_habitacion e ON e.id_estado_habitacion = h.id_estado_habitacion WHERE h.activo = 1 AND e.nombre_estado = 'Disponible'")),
            .HabitacionesOcupadas = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM habitaciones h INNER JOIN estados_habitacion e ON e.id_estado_habitacion = h.id_estado_habitacion WHERE h.activo = 1 AND e.nombre_estado = 'Ocupada'")),
            .HabitacionesReservadas = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM habitaciones h INNER JOIN estados_habitacion e ON e.id_estado_habitacion = h.id_estado_habitacion WHERE h.activo = 1 AND e.nombre_estado = 'Reservada'")),
            .HabitacionesMantenimiento = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM habitaciones h INNER JOIN estados_habitacion e ON e.id_estado_habitacion = h.id_estado_habitacion WHERE h.activo = 1 AND e.nombre_estado = 'En mantenimiento'")),
            .ReservasHoy = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM reservas WHERE fecha_entrada = CURDATE()")),
            .CheckInsHoy = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM reservas WHERE DATE(fecha_hora_checkin) = CURDATE()")),
            .ReservasPendientes = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM reservas r INNER JOIN estados_reserva e ON e.id_estado_reserva = r.id_estado_reserva WHERE e.nombre_estado = 'Pendiente'")),
            .ReservasConfirmadas = Convert.ToInt32(Escalar("SELECT COUNT(*) FROM reservas r INNER JOIN estados_reserva e ON e.id_estado_reserva = r.id_estado_reserva WHERE e.nombre_estado = 'Confirmada'")),
            .IngresosDia = Convert.ToDecimal(Escalar("SELECT IFNULL(SUM(monto), 0) FROM pagos WHERE DATE(fecha_pago) = CURDATE()")),
            .IngresosSemana = Convert.ToDecimal(Escalar("SELECT IFNULL(SUM(monto), 0) FROM pagos WHERE YEARWEEK(fecha_pago, 1) = YEARWEEK(CURDATE(), 1)")),
            .IngresosMes = Convert.ToDecimal(Escalar("SELECT IFNULL(SUM(monto), 0) FROM pagos WHERE YEAR(fecha_pago) = YEAR(CURDATE()) AND MONTH(fecha_pago) = MONTH(CURDATE())"))
        }

        Return resumen
    End Function

    Public Function ObtenerReservasProximas() As DataTable
        Const sql As String = "SELECT r.id_reserva, CONCAT(c.nombre, ' ', c.apellido) AS cliente, IFNULL(GROUP_CONCAT(h.numero_habitacion ORDER BY h.numero_habitacion SEPARATOR ', '), '-') AS habitacion, r.fecha_entrada, r.fecha_salida, er.nombre_estado AS estado FROM reservas r INNER JOIN clientes c ON c.id_cliente = r.id_cliente INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva LEFT JOIN detalle_reserva dr ON dr.id_reserva = r.id_reserva LEFT JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion WHERE r.fecha_salida >= CURDATE() GROUP BY r.id_reserva, c.nombre, c.apellido, r.fecha_entrada, r.fecha_salida, er.nombre_estado ORDER BY r.fecha_entrada LIMIT 5"
        Return Consultar(sql)
    End Function

    Public Function ObtenerHabitacionesPorEstado() As DataTable
        Const sql As String = "SELECT e.nombre_estado, COUNT(h.id_habitacion) AS cantidad FROM estados_habitacion e LEFT JOIN habitaciones h ON h.id_estado_habitacion = e.id_estado_habitacion AND h.activo = 1 GROUP BY e.id_estado_habitacion, e.nombre_estado ORDER BY e.id_estado_habitacion"
        Return Consultar(sql)
    End Function

    Public Function ObtenerActividadReciente() As DataTable
        Const sql As String = "SELECT actividad, fecha FROM (SELECT CONCAT('Cliente registrado - ', nombre, ' ', apellido) AS actividad, fecha_registro AS fecha FROM clientes UNION ALL SELECT CONCAT('Reserva creada - #', id_reserva) AS actividad, fecha_creacion AS fecha FROM reservas UNION ALL SELECT CONCAT('Pago registrado - reserva #', id_reserva) AS actividad, fecha_pago AS fecha FROM pagos) movimientos ORDER BY fecha DESC LIMIT 4"
        Return Consultar(sql)
    End Function

    Private Function Escalar(sql As String) As Object
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Return comando.ExecuteScalar()
        End Using
    End Function

    Private Function Consultar(sql As String) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion), adaptador As New MySqlDataAdapter(comando)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function
End Class
