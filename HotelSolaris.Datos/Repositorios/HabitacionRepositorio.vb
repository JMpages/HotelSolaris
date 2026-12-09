Imports System.Data
Imports HotelSolaris.Entidades
Imports MySql.Data.MySqlClient

Public Class HabitacionRepositorio
    Inherits RepositorioBase
    Implements IRepositorio(Of Habitacion)

    Public Function ObtenerTodos() As List(Of Habitacion) Implements IRepositorio(Of Habitacion).ObtenerTodos
        Dim habitaciones As New List(Of Habitacion)()
        Const sql As String = "SELECT h.id_habitacion, h.numero_habitacion, h.id_tipo_habitacion, th.nombre_tipo, h.capacidad, h.precio_noche, h.id_estado_habitacion, h.activo, eh.nombre_estado, h.descripcion FROM habitaciones h INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion INNER JOIN estados_habitacion eh ON eh.id_estado_habitacion = h.id_estado_habitacion WHERE h.activo = 1 ORDER BY h.numero_habitacion"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                While lector.Read()
                    habitaciones.Add(MapearHabitacion(lector))
                End While
            End Using
        End Using

        Return habitaciones
    End Function

    Public Function ObtenerPorId(id As Integer) As Habitacion Implements IRepositorio(Of Habitacion).ObtenerPorId
        Const sql As String = "SELECT h.id_habitacion, h.numero_habitacion, h.id_tipo_habitacion, th.nombre_tipo, h.capacidad, h.precio_noche, h.id_estado_habitacion, h.activo, eh.nombre_estado, h.descripcion FROM habitaciones h INNER JOIN tipos_habitacion th ON th.id_tipo_habitacion = h.id_tipo_habitacion INNER JOIN estados_habitacion eh ON eh.id_estado_habitacion = h.id_estado_habitacion WHERE h.id_habitacion = @id_habitacion"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_habitacion", id)
            conexion.Open()
            Using lector = comando.ExecuteReader()
                If lector.Read() Then
                    Return MapearHabitacion(lector)
                End If
            End Using
        End Using

        Return Nothing
    End Function

    Public Function Insertar(habitacion As Habitacion) As Integer Implements IRepositorio(Of Habitacion).Insertar
        Const sql As String = "INSERT INTO habitaciones (numero_habitacion, id_tipo_habitacion, capacidad, precio_noche, id_estado_habitacion, descripcion) VALUES (@numero_habitacion, @id_tipo_habitacion, @capacidad, @precio_noche, @id_estado_habitacion, @descripcion); SELECT LAST_INSERT_ID();"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosHabitacion(comando, habitacion)
            conexion.Open()
            Return Convert.ToInt32(comando.ExecuteScalar())
        End Using
    End Function

    Public Sub Actualizar(habitacion As Habitacion) Implements IRepositorio(Of Habitacion).Actualizar
        Const sql As String = "UPDATE habitaciones SET numero_habitacion = @numero_habitacion, id_tipo_habitacion = @id_tipo_habitacion, capacidad = @capacidad, precio_noche = @precio_noche, id_estado_habitacion = @id_estado_habitacion, descripcion = @descripcion WHERE id_habitacion = @id_habitacion"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            AgregarParametrosHabitacion(comando, habitacion)
            comando.Parameters.AddWithValue("@id_habitacion", habitacion.IdHabitacion)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Sub Eliminar(id As Integer) Implements IRepositorio(Of Habitacion).Eliminar
        Const sql As String = "UPDATE habitaciones SET activo = 0 WHERE id_habitacion = @id_habitacion"

        Using conexion = CrearConexion(), comando As New MySqlCommand(sql, conexion)
            comando.Parameters.AddWithValue("@id_habitacion", id)
            conexion.Open()
            comando.ExecuteNonQuery()
        End Using
    End Sub

    Public Function ObtenerTiposHabitacion() As DataTable
        Const sql As String = "SELECT id_tipo_habitacion, nombre_tipo, capacidad_maxima, precio_base FROM tipos_habitacion ORDER BY nombre_tipo"
        Return EjecutarTabla(sql)
    End Function

    Public Function ObtenerEstadosHabitacion() As DataTable
        Const sql As String = "SELECT id_estado_habitacion, nombre_estado FROM estados_habitacion ORDER BY id_estado_habitacion"
        Return EjecutarTabla(sql)
    End Function

    Private Function EjecutarTabla(sql As String) As DataTable
        Dim tabla As New DataTable()
        Using conexion = CrearConexion(), adaptador As New MySqlDataAdapter(sql, conexion)
            adaptador.Fill(tabla)
        End Using
        Return tabla
    End Function

    Private Shared Sub AgregarParametrosHabitacion(comando As MySqlCommand, habitacion As Habitacion)
        comando.Parameters.AddWithValue("@numero_habitacion", habitacion.NumeroHabitacion)
        comando.Parameters.AddWithValue("@id_tipo_habitacion", habitacion.IdTipoHabitacion)
        comando.Parameters.AddWithValue("@capacidad", habitacion.Capacidad)
        comando.Parameters.AddWithValue("@precio_noche", habitacion.PrecioNoche)
        comando.Parameters.AddWithValue("@id_estado_habitacion", habitacion.IdEstadoHabitacion)
        comando.Parameters.AddWithValue("@descripcion", If(String.IsNullOrWhiteSpace(habitacion.Descripcion), DBNull.Value, CType(habitacion.Descripcion, Object)))
    End Sub

    Private Shared Function MapearHabitacion(lector As MySqlDataReader) As Habitacion
        Return New Habitacion With {
            .IdHabitacion = Convert.ToInt32(lector("id_habitacion")),
            .NumeroHabitacion = Convert.ToString(lector("numero_habitacion")),
            .IdTipoHabitacion = Convert.ToInt32(lector("id_tipo_habitacion")),
            .TipoHabitacion = Convert.ToString(lector("nombre_tipo")),
            .Capacidad = Convert.ToInt32(lector("capacidad")),
            .PrecioNoche = Convert.ToDecimal(lector("precio_noche")),
            .IdEstadoHabitacion = Convert.ToInt32(lector("id_estado_habitacion")),
            .Activo = Convert.ToBoolean(lector("activo")),
            .EstadoHabitacion = Convert.ToString(lector("nombre_estado")),
            .Descripcion = If(IsDBNull(lector("descripcion")), Nothing, Convert.ToString(lector("descripcion")))
        }
    End Function
End Class
