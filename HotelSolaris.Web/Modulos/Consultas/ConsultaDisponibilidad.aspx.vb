Imports System.Data
Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Negocio

Public Class ConsultaDisponibilidad
    Inherits System.Web.UI.Page

    Private ReadOnly _consultaService As New ConsultaService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista, SeguridadPagina.Supervisor) Then Return

        CargarUsuario()

        If Not IsPostBack Then
            txtFechaEntrada.Text = DateTime.Today.ToString("yyyy-MM-dd")
            txtFechaSalida.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd")
            txtHuespedes.Text = "1"
            CargarDisponibilidad()
        End If
    End Sub

    Protected Sub BtnBuscar_Click(sender As Object, e As EventArgs)
        CargarDisponibilidad()
    End Sub

    Protected Sub BtnLimpiar_Click(sender As Object, e As EventArgs)
        txtFechaEntrada.Text = DateTime.Today.ToString("yyyy-MM-dd")
        txtFechaSalida.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd")
        txtHuespedes.Text = "1"
        tipoHabitacionFiltro.SelectedValue = String.Empty
        CargarDisponibilidad()
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Private Sub CargarUsuario()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlAvatar.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "U", If(nombre.Length > 1, nombre.Substring(0, 1).ToUpper(), nombre)))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarDisponibilidad()
        Try
            lblError.Text = String.Empty
            Dim fechaEntrada = DateTime.Parse(txtFechaEntrada.Text, CultureInfo.InvariantCulture)
            Dim fechaSalida = DateTime.Parse(txtFechaSalida.Text, CultureInfo.InvariantCulture)
            Dim huespedes = ValidacionCampos.EnteroCorto(txtHuespedes.Text, "Huéspedes", 2)
            Dim tipoSeleccionado = If(tipoHabitacionFiltro.SelectedValue Is Nothing, String.Empty, tipoHabitacionFiltro.SelectedValue)
            Dim tabla = _consultaService.ObtenerHabitacionesDisponibles(fechaEntrada, fechaSalida, huespedes, tipoSeleccionado)
            ltlContador.Text = $"{tabla.Rows.Count} disponibles"
            ltlMostrando.Text = tabla.Rows.Count.ToString()
            ltlTotalHabitaciones.Text = tabla.Rows.Count.ToString()
            ltlTotalHabitaciones2.Text = tabla.Rows.Count.ToString()
            ltlHabitaciones.Text = ConstruirHabitaciones(tabla)
        Catch ex As ValidacionException
            MostrarError(ex.Message)
        Catch ex As Exception
            MostrarError("No se pudo cargar la disponibilidad. Verifique XAMPP/MySQL.")
        End Try
    End Sub

    Private Sub MostrarError(mensaje As String)
        lblError.Text = HttpUtility.HtmlEncode(mensaje)
        lblError.Visible = True
        ltlContador.Text = "0 disponibles"
        ltlHabitaciones.Text = ConstruirVacio("No hay habitaciones disponibles para esos datos.")
    End Sub

    Private Shared Function ConstruirHabitaciones(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then
            Return ConstruirVacio("No hay habitaciones disponibles para esos datos.")
        End If

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            Dim numeroHabitacion = Convert.ToString(fila("numero_habitacion"))
            Dim imagenHabitacion = ObtenerImagenHabitacion(numeroHabitacion)
            Dim nombreTipo = Convert.ToString(fila("nombre_tipo"))
            Dim capacidad = Convert.ToInt32(fila("capacidad"))
            Dim precioNoche = Convert.ToDecimal(fila("precio_noche"))
            Dim piso = ObtenerPiso(numeroHabitacion)
            Dim esPremium = nombreTipo.IndexOf("Suite", StringComparison.OrdinalIgnoreCase) >= 0

            html.Append("<article class='room-card'>")

            ' Image area
            html.Append("<div class='room-image'>")
            If Not String.IsNullOrWhiteSpace(imagenHabitacion) Then
                html.AppendFormat("<img alt='Habitación {0}' src='{1}' />", HttpUtility.HtmlAttributeEncode(numeroHabitacion), HttpUtility.HtmlAttributeEncode(imagenHabitacion))
            Else
                html.Append("<div class='placeholder-img'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='1.5'><path d='M3 19V9' /><path d='M21 19v-6a3 3 0 0 0-3-3H9' /><path d='M3 13h18' /><path d='M7 13V9h2' /><path d='M3 19h18' /></svg></div>")
            End If

            ' Status badge (top-right)
            html.Append("<div class='room-badge-status'>")
            html.Append("<span class='pulse-dot'></span>")
            html.Append("Disponible</div>")

            ' Floor badge (bottom-left)
            html.Append("<div class='room-badge-floor'>")
            If esPremium Then
                html.Append("<span class='premium-tag'>Premium</span>")
            End If
            html.AppendFormat("<span class='floor-tag'>Piso {0}</span>", piso)
            html.Append("</div></div>")

            ' Card Body
            html.Append("<div class='room-body'><div>")

            ' Room number and capacity
            html.Append("<div class='room-top'>")
            html.AppendFormat("<h3 class='room-number'>Hab. {0}</h3>", HttpUtility.HtmlEncode(numeroHabitacion))
            html.AppendFormat("<span class='room-guests' title='{0} huésped(es)'>", capacidad)
            html.Append("<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z' /></svg>")
            html.AppendFormat("<span>{0}</span></span>", capacidad)
            html.Append("<span class='extra-badge' title='Admite hasta 2 huéspedes extra (+$10.00/noche c/u)'>+2 extra</span>")
            html.Append("</div>")

            ' Room type
            html.AppendFormat("<p class='room-type'>{0}</p>", HttpUtility.HtmlEncode(nombreTipo))

            ' Amenities pills
            html.Append("<div class='room-amenities'>")
            html.Append(ObtenerAmenidadesPills(nombreTipo))
            html.Append("</div></div>")

            ' Bottom: Price and Reservar button
            html.Append("<div class='room-footer'>")
            html.AppendFormat("<div class='room-price'>{0}<small>/ noche</small></div>", FormatoDinero(precioNoche))
            html.Append("<a href='../Reservas/CrearReserva.aspx' class='room-book'>Reservar</a>")
            html.Append("</div></article>")
        Next
        Return html.ToString()
    End Function

    Private Shared Function ObtenerPiso(numeroHabitacion As String) As String
        If String.IsNullOrWhiteSpace(numeroHabitacion) Then Return "-"
        Dim piso As Integer
        If Integer.TryParse(numeroHabitacion, piso) Then Return Math.Max(1, piso \ 100).ToString()
        Return "-"
    End Function

    Private Shared Function ObtenerAmenidadesPills(nombreTipo As String) As String
        Dim amenidades = ObtenerListaAmenidades(nombreTipo)
        Dim html As New StringBuilder()
        For Each amenidad In amenidades
            Dim icono = ObtenerIconoAmenidad(amenidad)
            html.AppendFormat("<span class='amenity-pill' title='{0}'>{1}{0}</span>", HttpUtility.HtmlEncode(amenidad), icono)
        Next
        Return html.ToString()
    End Function

    Private Shared Function ObtenerListaAmenidades(nombreTipo As String) As List(Of String)
        Dim base As New List(Of String) From {"Wi-Fi", "A/C"}
        If nombreTipo.IndexOf("Suite", StringComparison.OrdinalIgnoreCase) >= 0 Then
            base.Add("Jacuzzi")
            base.Add("Vista al mar")
            base.Add("Minibar")
        ElseIf nombreTipo.IndexOf("Familiar", StringComparison.OrdinalIgnoreCase) >= 0 Then
            base.Add("2 Camas Queen")
            base.Add("Sala")
        ElseIf nombreTipo.IndexOf("Doble", StringComparison.OrdinalIgnoreCase) >= 0 Then
            base.Add("Smart TV")
            base.Add("Balcón")
        Else
            base.Add("TV")
        End If
        Return base
    End Function

    Private Shared Function ObtenerIconoAmenidad(amenidad As String) As String
        Select Case amenidad
            Case "Wi-Fi"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M8.111 16.404a5.5 5.5 0 017.778 0M12 20h.01m-7.08-7.071c3.904-3.905 10.236-3.905 14.141 0M1.394 9.393c5.857-5.857 15.355-5.857 21.213 0' /></svg>"
            Case "A/C", "Aire acondicionado"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M12 3v1m0 16v1m9-9h-1M4 12H3m15.364 6.364l-.707-.707M6.343 6.343l-.707-.707m12.728 0l-.707.707M6.343 17.657l-.707.707M16 12a4 4 0 11-8 0 4 4 0 018 0z' /></svg>"
            Case "Smart TV", "TV"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M9.75 17L9 20l-1 1h8l-1-1-.75-3M3 13h18M5 17h14a2 2 0 002-2V5a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z' /></svg>"
            Case "Balcón"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6' /></svg>"
            Case "Jacuzzi"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10' /></svg>"
            Case "Vista al mar"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M3 15a4 4 0 004 4h9a5 5 0 10-.1-9.999 5.002 5.002 0 00-9.78 2.096A4.001 4.001 0 003 15z' /></svg>"
            Case "Minibar"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M18 8h1a4 4 0 010 8h-1M2 8h16v9a4 4 0 01-4 4H6a4 4 0 01-4-4V8z' /></svg>"
            Case "2 Camas Queen"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M3 10h18M3 14h18m-9-4v8m-7 0h14a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z' /></svg>"
            Case "Sala"
                Return "<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='2'><path d='M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6' /></svg>"
            Case Else
                Return ""
        End Select
    End Function

    Private Shared Function ObtenerImagenHabitacion(numeroHabitacion As String) As String
        Select Case numeroHabitacion
            Case "101"
                Return "https://lh3.googleusercontent.com/aida-public/AB6AXuDkxP-0T39lD69A2nvFyIEecB_H5GQPA5yRyKHoolgTZpcni3w9_WrfXbY4UH9UdQbr6JsMdimDvfysQRET7MAlq5n2Gt1R0AlMqZm0zmP5jS1MbSoHAfGcEBFTWmBfatQ8WnupxrgeyZLmEOFr8u6PiQE7xrVqTkXf6vfr43c7cQMff1Jj8HzWe63QCwWFCfyZINd-8wjbMLxafAGTxapwXvaxJ31_07j-G1Ocjhn-Ir2h7Qjt5kvS"
            Case "102"
                Return "https://lh3.googleusercontent.com/aida-public/AB6AXuASD0vkVVrApZG54EqxuXjq-J4kF7JbHFR9lF2vqvH0G3syiqD97k5ypsqCAR19lOJ_V5DGtMq-ISA8dWUJnRk84pK7Ff_euH_NHLYf1xkzgzXvBwqzw6ftUw9B0HqVeqdVDClWTCWEgJjPHFhhtu7uQunRPZk6tEEQV78Hu4ZLV13yLaFseN3-d2P8nS6M1BCGN1hsEM-oQ4AQsc4F-pnyJXT_ldcQUi2yDOkg7VMA-WXXYoMWFys6"
            Case "201"
                Return "https://lh3.googleusercontent.com/aida-public/AB6AXuC_nCSxyNxcFk7DTpbzKG7V6gyjD3dox2TjuGSTrUIBZjX7rX3aO8CkIuKEHl_dyig-XZKBtJMsabw_Dk7J455NJ-g3jQDUt-3YwNMbkvli1aQuUhKUip24dWBRaGk-C6FK4Y8ptvYo-634zPLNcaXqGKcM2GLjaqoXQiFGeHcTv00p2NlsS3fYnq9SOsCdYJYn9D_EDLkZQdf_ygNRIifte9gJ-ZLqUdWCXe89t0FVTnTLkho2WDLo"
            Case "202"
                Return "https://lh3.googleusercontent.com/aida-public/AB6AXuDvCFSDDKr2yo95YgXNG6oa8bMAnYX91HcTetMlCSULpi69TyjF_lhdVvIrfwS70DwUyWqgMgiBzMCqN1lslgh3wMmkrgYSgGtuMsHYTNQnXmymCF6uLRnxwYKhTiXXq-rCVcPS4wihZBON2rInhqJTCCJ2DDLyFrDdjshxnTX5LnghIcXSs3unrsdS6xVPkOlpU4O1M5dQX40rhsSUIbMkCQ6MTjAv0fGwSgxigFx0cCl1qiWQx9lu"
            Case "301"
                Return "https://lh3.googleusercontent.com/aida-public/AB6AXuC_nCSxyNxcFk7DTpbzKG7V6gyjD3dox2TjuGSTrUIBZjX7rX3aO8CkIuKEHl_dyig-XZKBtJMsabw_Dk7J455NJ-g3jQDUt-3YwNMbkvli1aQuUhKUip24dWBRaGk-C6FK4Y8ptvYo-634zPLNcaXqGKcM2GLjaqoXQiFGeHcTv00p2NlsS3fYnq9SOsCdYJYn9D_EDLkZQdf_ygNRIifte9gJ-ZLqUdWCXe89t0FVTnTLkho2WDLo"
            Case Else
                Return String.Empty
        End Select
    End Function

    Private Shared Function ConstruirVacio(mensaje As String) As String
        Return $"<div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-linecap='round' stroke-linejoin='round' stroke-width='1.5'><path d='M8 2v4M16 2v4M3 10h18' /><rect x='3' y='4' width='18' height='18' rx='2' /><path d='M8 15h8' /></svg></div><p class='empty-title'>{HttpUtility.HtmlEncode(mensaje)}</p></div>"
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function
End Class