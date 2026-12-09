Imports System.Data
Imports MySql.Data.MySqlClient

Public Class ConsultaRepositorio
    Inherits RepositorioBase

    Public Function ObtenerHabitacionesDisponibles(fechaEntrada As DateTime, fechaSalida As DateTime, huespedes As Integer, Optional tipoHabitacion As String = "") As DataTable
        Dim sql As String = "SELECT h.id_habitacion, h.numero_habitacion, th.nombre_tipo, h.capacidad, h.precio_noche, eh.nombre_estado AS estado_actual " &
                              "FROM habitaciones h " &
                              "INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion " &
                              "INNER JOIN estados_habitacion eh ON eh.id_estado_habitacion = h.id_estado_habitacion " &
                              "WHERE h.activo = 1 " &
                              "AND (h.capacidad + 2) >= @huespedes " &
                              "AND eh.nombre_estado <> 'En mantenimiento' " &
                              "AND (@fecha_entrada > @hoy OR eh.nombre_estado <> 'Ocupada') " &
                              "AND NOT EXISTS (" &
                              "SELECT 1 FROM detalle_reserva dr " &
                              "INNER JOIN reservas r ON r.id_reserva = dr.id_reserva " &
                              "INNER JOIN estados_reserva er ON er.id_estado_reserva = r.id_estado_reserva " &
                              "WHERE dr.id_habitacion = h.id_habitacion " &
                              "AND er.nombre_estado IN ('Pendiente', 'Confirmada', 'En curso') " &
                              "AND r.fecha_entrada < @fecha_salida " &
                              "AND r.fecha_salida > @fecha_entrada)"

        If Not String.IsNullOrWhiteSpace(tipoHabitacion) Then
            sql &= " AND th.nombre_tipo = @tipo"
        End If

        sql &= " ORDER BY h.numero_habitacion"

        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@fecha_entrada", fechaEntrada.Date)
            comando.Parameters.AddWithValue("@fecha_salida", fechaSalida.Date)
            comando.Parameters.AddWithValue("@hoy", DateTime.Today)
            comando.Parameters.AddWithValue("@huespedes", huespedes)
            If Not String.IsNullOrWhiteSpace(tipoHabitacion) Then
                comando.Parameters.AddWithValue("@tipo", tipoHabitacion.Trim())
            End If
            Using adaptador As New MySqlDataAdapter(comando)
                adaptador.Fill(tabla)
            End Using
        End Using
        Return tabla
    End Function
End Class
