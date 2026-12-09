Imports System.Data
Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Negocio

Public Class Dashboard
    Inherits System.Web.UI.Page

    Private ReadOnly _dashboardService As New DashboardService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista, SeguridadPagina.Supervisor) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarDashboard()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))

        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarDashboard()
        Try
            Dim resumen = _dashboardService.ObtenerResumen()
            ltlDisponibles.Text = resumen.HabitacionesDisponibles.ToString()
            ltlTotalHabitaciones.Text = resumen.TotalHabitaciones.ToString()
            ltlTotalDonut.Text = resumen.TotalHabitaciones.ToString()
            ltlTotalDonut2.Text = resumen.TotalHabitaciones.ToString()
            ltlReservasHoy.Text = resumen.ReservasHoy.ToString()
            ltlCheckInsHoy.Text = resumen.CheckInsHoy.ToString()
            ltlIngresosHoy.Text = FormatoDinero(resumen.IngresosSemana)
            ltlFechaActual.Text = HttpUtility.HtmlEncode(DateTime.Now.ToString("dd/MM/yyyy", CultureInfo.InvariantCulture))

            ' Progress bar for available rooms
            Dim porcentajeDisponible = If(resumen.TotalHabitaciones = 0, 0, CInt(Math.Round((resumen.HabitacionesDisponibles / resumen.TotalHabitaciones) * 100)))
            badgeDisponibles.InnerText = porcentajeDisponible & "% libre"
            progressDisponibles.Style("width") = porcentajeDisponible & "%"

            ' Note for maintenance
            noteDisponibles.InnerText = resumen.HabitacionesMantenimiento & " en mantenimiento"

            ' Period text for revenue
            Dim inicioSemana = DateTime.Now.AddDays(-(CInt(DateTime.Now.DayOfWeek)))
            Dim finSemana = inicioSemana.AddDays(6)
            periodoIngresos.InnerText = "Período: " & inicioSemana.ToString("dd/MM/yyyy") & " - " & finSemana.ToString("dd/MM/yyyy")

            ltlReservas.Text = ConstruirReservas(_dashboardService.ObtenerReservasProximas())
            Dim habitacionesPorEstado = _dashboardService.ObtenerHabitacionesPorEstado()
            litDonutSegments.Text = ConstruirSegmentosDonut(habitacionesPorEstado, resumen.TotalHabitaciones)
            ltlEstadosHabitacion.Text = ConstruirEstados(habitacionesPorEstado, resumen.TotalHabitaciones)
            ltlActividad.Text = ConstruirActividad(_dashboardService.ObtenerActividadReciente())
        Catch ex As Exception
            lblError.Text = "No se pudo cargar el dashboard. Verifique que MySQL este activo en XAMPP y que la base sistema_hotelero exista."
        End Try
    End Sub

    Private Shared Function ConstruirReservas(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then
            Return "<tr><td colspan='5'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><rect x='3' y='4' width='18' height='18' rx='2' /><path d='M16 2v4' /><path d='M8 2v4' /><path d='M3 10h18' /></svg></div><p class='empty-title'>No hay reservas próximas registradas</p><p class='empty-desc'>Las nuevas confirmaciones aparecerán listadas aquí.</p><button class='btn-empty-action' onclick='window.location=""../Reservas/CrearReserva.aspx""'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 4v16' /><path d='M4 12h16' /></svg>Crear reserva</button></div></td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            Dim estado = Convert.ToString(fila("estado"))
            html.Append("<tr>")
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(Convert.ToString(fila("cliente"))))
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(Convert.ToString(fila("habitacion"))))
            html.AppendFormat("<td>{0:dd/MM/yyyy}</td>", Convert.ToDateTime(fila("fecha_entrada")))
            html.AppendFormat("<td>{0:dd/MM/yyyy}</td>", Convert.ToDateTime(fila("fecha_salida")))
            html.AppendFormat("<td><span class='badge {0}'>{1}</span></td>", ClaseEstado(estado), HttpUtility.HtmlEncode(estado))
            html.Append("</tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ConstruirEstados(tabla As DataTable, total As Integer) As String
        If tabla.Rows.Count = 0 Then
            Return "<div style='color:#64748b;font-size:13px;'>No hay habitaciones registradas.</div>"
        End If

        Dim colores As New Dictionary(Of String, String) From {
            {"Disponible", "#10b981"},
            {"Ocupada", "#2563eb"},
            {"Reservada", "#f59e0b"},
            {"En mantenimiento", "#ef4444"}
        }

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            Dim estado = Convert.ToString(fila("nombre_estado"))
            Dim cantidad = Convert.ToInt32(fila("cantidad"))
            Dim porcentaje = If(total = 0, 0, CInt(Math.Round((cantidad / total) * 100)))
            Dim color = If(colores.ContainsKey(estado), colores(estado), "#8a94a6")
            html.AppendFormat("<div class='legend-item'><div class='legend-left'><span class='legend-dot' style='background:{0}'></span><span class='legend-label'>{1}</span></div><div class='legend-right'><span class='legend-value'>{2}</span><span class='legend-percent'>({3}%)</span></div></div>", color, HttpUtility.HtmlEncode(PluralizarEstado(estado)), cantidad, porcentaje)
        Next

        Return html.ToString()
    End Function

    Private Shared Function ConstruirSegmentosDonut(tabla As DataTable, total As Integer) As String
        If total <= 0 OrElse tabla.Rows.Count = 0 Then
            Return ""
        End If

        Dim colores As New Dictionary(Of String, String) From {
            {"Disponible", "#10b981"},
            {"Ocupada", "#2563eb"},
            {"Reservada", "#f59e0b"},
            {"En mantenimiento", "#ef4444"}
        }

        Dim acumulado As Decimal = 0D
        Dim segmentos As New List(Of String)()
        For Each fila As DataRow In tabla.Rows
            Dim estado = Convert.ToString(fila("nombre_estado"))
            Dim cantidad = Convert.ToDecimal(fila("cantidad"))
            If cantidad <= 0 Then Continue For

            Dim porcentaje = cantidad / total * 100D
            Dim color = If(colores.ContainsKey(estado), colores(estado), "#94a3b8")

            Dim circunferencia As Decimal = 238.76D
            Dim segmentoLen As Decimal = porcentaje / 100D * circunferencia
            Dim dashoffset As Decimal = circunferencia - segmentoLen
            Dim inicioRotacion As Decimal = acumulado * 3.6D

            segmentos.Add(String.Format(CultureInfo.InvariantCulture, "<circle cx='50' cy='50' fill='transparent' r='38' stroke='{0}' stroke-width='12' stroke-dasharray='{1:0.##} {1:0.##}' stroke-dashoffset='{2:0.##}' transform='rotate({3:0.##} 50 50)' />", color, circunferencia, dashoffset, inicioRotacion))

            acumulado += porcentaje
        Next

        Return String.Join("", segmentos)
    End Function

    Private Shared Function PluralizarEstado(estado As String) As String
        Select Case estado
            Case "Disponible"
                Return "Disponibles"
            Case "Ocupada"
                Return "Ocupadas"
            Case "Reservada"
                Return "Reservadas"
            Case Else
                Return estado
        End Select
    End Function

    Private Shared Function ConstruirActividad(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then
            Return "<div style='padding:20px;text-align:center;color:#94a3b8;font-size:13px;'>No hay actividad reciente.</div>"
        End If

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            html.AppendFormat("<div class='activity-item'><span class='activity-dot'></span><span class='activity-text'>{0}</span><span class='activity-time'>{1:hh:mm tt}</span></div>", HttpUtility.HtmlEncode(Convert.ToString(fila("actividad"))), Convert.ToDateTime(fila("fecha")))
        Next

        Return html.ToString()
    End Function

    Private Shared Function ClaseEstado(estado As String) As String
        Select Case estado.ToLowerInvariant()
            Case "confirmada"
                Return "confirmada"
            Case "pendiente"
                Return "pendiente"
            Case "en curso"
                Return "curso"
            Case "cancelada"
                Return "cancelada"
            Case "finalizada"
                Return "finalizada"
            Case Else
                Return String.Empty
        End Select
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function

    Private Shared Function ObtenerIniciales(nombre As String) As String
        If String.IsNullOrWhiteSpace(nombre) Then
            Return "HS"
        End If

        Dim partes = nombre.Trim().Split({" "c}, StringSplitOptions.RemoveEmptyEntries)
        If partes.Length = 1 Then
            Return partes(0).Substring(0, 1).ToUpperInvariant()
        End If

        Return (partes(0).Substring(0, 1) & partes(partes.Length - 1).Substring(0, 1)).ToUpperInvariant()
    End Function
End Class
