Imports System.Data
Imports MySql.Data.MySqlClient

Public Class PagoRepositorio
    Inherits RepositorioBase

    Public Function ObtenerPagos() As DataTable
        Const sql As String = "SELECT p.id_pago, p.id_reserva, CONCAT(CONVERT(c.nombre USING utf8mb4), ' ', CONVERT(c.apellido USING utf8mb4)) AS cliente, " &
                      "COALESCE((SELECT GROUP_CONCAT(CONCAT(h.numero_habitacion, ' - ', th.nombre_tipo) ORDER BY h.numero_habitacion SEPARATOR ', ') " &
                      "FROM detalle_reserva dr " &
                      "INNER JOIN habitaciones h ON h.id_habitacion = dr.id_habitacion " &
                      "INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion " &
                      "WHERE dr.id_reserva = p.id_reserva), '-') AS numero_habitacion, " &
                      "er.nombre_estado, p.fecha_pago, p.monto, mp.nombre_metodo, " &
                      "CONCAT(u.primer_nombre, ' ', IFNULL(u.segundo_nombre, ''), ' ', u.primer_apellido, ' ', IFNULL(u.segundo_apellido, '')) AS usuario_registro, " &
                      "r.subtotal, r.impuestos, r.descuento, r.total, r.cantidad_huespedes, c.documento_identidad, " &
                      "CASE WHEN p.justificacion_excedente LIKE 'RCCI-%' OR p.justificacion_excedente LIKE 'RCCO-%' THEN p.justificacion_excedente ELSE CONCAT(CASE mp.nombre_metodo WHEN 'Efectivo' THEN 'efect' WHEN 'Tarjeta de crédito' THEN 'cred' WHEN 'Tarjeta de débito' THEN 'deb' WHEN 'Transferencia bancaria' THEN 'trans' ELSE 'pago' END, '-', p.id_pago) END AS numero_voucher " &
                              "FROM pagos p " &
                              "INNER JOIN reservas r ON r.id_reserva = p.id_reserva " &
                              "INNER JOIN clientes c ON c.id_cliente = r.id_cliente " &
                      "INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva " &
                              "INNER JOIN metodos_pago mp ON mp.id_metodo_pago = p.id_metodo_pago " &
                              "INNER JOIN usuarios u ON u.id_usuario = p.id_usuario_registro " &
                              "ORDER BY p.fecha_pago DESC, p.id_pago DESC"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerReservasConSaldo() As DataTable
        Const sql As String = "SELECT id_reserva, " &
                              "CONCAT('#', id_reserva, ' - ', CONVERT(nombre USING utf8mb4), ' ', CONVERT(apellido USING utf8mb4), ' - Saldo ', CAST(saldo_pendiente AS CHAR)) AS descripcion_reserva, " &
                              "total, total_pagado, saldo_pendiente, estado_reserva " &
                              "FROM vista_saldo_reservas " &
                              "WHERE saldo_pendiente > 0 AND estado_reserva <> 'Cancelada' " &
                              "ORDER BY id_reserva DESC"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerResumenReserva(idReserva As Integer) As DataTable
        Const sql As String = "SELECT id_reserva, CONCAT(CONVERT(nombre USING utf8mb4), ' ', CONVERT(apellido USING utf8mb4)) AS cliente, total, total_pagado, saldo_pendiente, estado_reserva " &
                              "FROM vista_saldo_reservas WHERE id_reserva = @id_reserva"
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", idReserva)
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using
        Return tabla
    End Function

    Public Function ObtenerMetodosPago() As DataTable
        Const sql As String = "SELECT id_metodo_pago, nombre_metodo FROM metodos_pago ORDER BY id_metodo_pago"
        Return EjecutarTabla(sql)
    End Function

    Public Function RegistrarPago(idReserva As Integer, monto As Decimal, idMetodoPago As Integer, idUsuario As Integer, justificacion As String) As Integer
        Const sql As String = "INSERT INTO pagos (id_reserva, monto, id_metodo_pago, id_usuario_registro, justificacion_excedente) " &
                              "VALUES (@id_reserva, @monto, @id_metodo_pago, @id_usuario_registro, @justificacion); SELECT LAST_INSERT_ID();"
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_reserva", idReserva)
            comando.Parameters.AddWithValue("@monto", monto)
            comando.Parameters.AddWithValue("@id_metodo_pago", idMetodoPago)
            comando.Parameters.AddWithValue("@id_usuario_registro", idUsuario)
            comando.Parameters.AddWithValue("@justificacion", If(String.IsNullOrWhiteSpace(justificacion), DBNull.Value, CType(justificacion, Object)))
            conexion.Open()
            Return Convert.ToInt32(comando.ExecuteScalar())
        End Using
    End Function

    Private Function EjecutarTabla(sql As String) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter(sql, conexion)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function
End Class
