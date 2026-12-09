Imports System.Data
Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class GestionHabitaciones
    Inherits System.Web.UI.Page

    Private ReadOnly _habitacionService As New HabitacionService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarEstados()
            CargarHabitaciones()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnEliminarHabitacion_Click(sender As Object, e As EventArgs)
        Dim idHabitacion As Integer
        If Integer.TryParse(hdnHabitacionEliminar.Value, idHabitacion) Then
            Try
                _habitacionService.EliminarHabitacion(idHabitacion, Convert.ToInt32(Session("UsuarioId")))
                CargarHabitaciones()
            Catch
                lblError.Text = "No se pudo eliminar la habitación. Puede estar vinculada a una reserva."
            End Try
        End If
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarEstados()
        ' Filter buttons are client-side only
    End Sub

    Private Sub CargarHabitaciones()
        Try
            Dim habitaciones = _habitacionService.ObtenerHabitaciones()
            ltlHabitaciones.Text = ConstruirFilas(habitaciones)
            ltlTotalHabitaciones.Text = habitaciones.Count & " registrada" & If(habitaciones.Count <> 1, "s", "")
            ltlDisponibles.Text = habitaciones.Where(Function(h) h.EstadoHabitacion = "Disponible").Count & " disponibles"
            ltlResumenHabitaciones.Text = habitaciones.Count.ToString()
        Catch
            lblError.Text = "No se pudo cargar la lista de habitaciones. Verifique que MySQL este activo en XAMPP."
            ltlHabitaciones.Text = "<tr><td colspan='6'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 19V9'/><path d='M21 19v-6a3 3 0 0 0-3-3H9'/><path d='M3 13h18'/><path d='M7 13V9h2'/><path d='M3 19h18'/></svg></div><p class='empty-title'>No hay habitaciones registradas</p><p class='empty-desc'>Las nuevas habitaciones aparecerán aquí.</p><a class='btn-empty-action' href='NuevaHabitacion.aspx'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 4v16M4 12h16'/></svg>Crear habitación</a></div></td></tr>"
            ltlTotalHabitaciones.Text = "0 registradas"
            ltlDisponibles.Text = "0 disponibles"
            ltlResumenHabitaciones.Text = "0"
        End Try
    End Sub

    Private Shared Function ConstruirFilas(habitaciones As List(Of Habitacion)) As String
        If habitaciones.Count = 0 Then
            Return "<tr><td colspan='6'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 19V9'/><path d='M21 19v-6a3 3 0 0 0-3-3H9'/><path d='M3 13h18'/><path d='M7 13V9h2'/><path d='M3 19h18'/></svg></div><p class='empty-title'>No hay habitaciones registradas</p><p class='empty-desc'>Las nuevas habitaciones aparecerán aquí.</p><a class='btn-empty-action' href='NuevaHabitacion.aspx'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 4v16M4 12h16'/></svg>Crear habitación</a></div></td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each habitacion In habitaciones
            Dim claseEstadoHabitacion As String = ObtenerClaseEstado(habitacion.EstadoHabitacion)

            html.AppendFormat("<tr data-estado='{0}' data-tipo='{1}'>", HttpUtility.HtmlAttributeEncode(habitacion.EstadoHabitacion.ToLowerInvariant()), HttpUtility.HtmlAttributeEncode(habitacion.TipoHabitacion))

            ' Número de habitación
            html.AppendFormat("<td><span class='room-number'>{0}</span></td>", HttpUtility.HtmlEncode(habitacion.NumeroHabitacion))

            ' Tipo
            html.AppendFormat("<td style='font-weight:600;color:#0f172a;'>{0}</td>", HttpUtility.HtmlEncode(habitacion.TipoHabitacion))

            ' Capacidad
            html.AppendFormat("<td style='text-align:center;'><span class='capacidad-cell'>{0}</span></td>", habitacion.Capacidad)

            ' Precio
            html.AppendFormat("<td class='precio-cell'>{0}</td>", FormatoDinero(habitacion.PrecioNoche))

            ' Estado
            html.AppendFormat("<td style='text-align:center;'><span class='badge-status {0}'><span class='dot'></span>{1}</span></td>", claseEstadoHabitacion, HttpUtility.HtmlEncode(habitacion.EstadoHabitacion))

            ' Acciones
            html.Append("<td style='text-align:right;'><div class='actions-cell'>")
            html.AppendFormat("<a class='action-btn' href='EditarHabitacion.aspx?id={0}' title='Editar habitación'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 20h9' /><path d='M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z' /></svg></a>", habitacion.IdHabitacion)
            html.AppendFormat("<button class='action-btn delete' type='button' onclick='return confirmarEliminarHabitacion({0}, ""{1}"");' title='Eliminar habitación'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 6h18' /><path d='M8 6V4h8v2' /><path d='M6 6l1 15h10l1-15' /><path d='M10 11v6' /><path d='M14 11v6' /></svg></button>", habitacion.IdHabitacion, HttpUtility.JavaScriptStringEncode(habitacion.NumeroHabitacion))
            html.Append("</div></td></tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ObtenerClaseEstado(estado As String) As String
        Dim claseEstado As String = String.Empty
        Select Case estado.ToLowerInvariant()
            Case "disponible"
                claseEstado = "disponible"
            Case "reservada"
                claseEstado = "reservada"
            Case "ocupada"
                claseEstado = "ocupada"
            Case "en mantenimiento"
                claseEstado = "mantenimiento"
            Case Else
                claseEstado = String.Empty
        End Select
        Return claseEstado
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function
End Class
