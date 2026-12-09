Imports System.Data
Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Entidades
Imports HotelSolaris.Negocio

Public Class ConsultarReservas
    Inherits System.Web.UI.Page

    Private ReadOnly _reservaService As New ReservaService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return
        If Not IsPostBack Then
            CargarUsuario()
            CargarEstados()
            CargarReservas()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub BtnEliminarReserva_Click(sender As Object, e As EventArgs)
        Dim idReserva As Integer
        If Integer.TryParse(hdnReservaEliminar.Value, idReserva) Then
            Try
                _reservaService.EliminarReserva(idReserva, Convert.ToInt32(Session("UsuarioId")))
                CargarReservas()
            Catch
                lblError.Text = "No se pudo eliminar la reserva. Puede tener pagos o información relacionada."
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
        ' Estados loaded client-side via JS filter buttons
    End Sub

    Private Sub CargarReservas()
        Try
            Dim reservas = _reservaService.ObtenerReservas()
            ltlReservas.Text = ConstruirFilas(reservas)
            ltlResumenReservas.Text = reservas.Count & " registrada" & If(reservas.Count <> 1, "s", "")
        Catch
            lblError.Text = "No se pudo cargar la lista de reservas. Verifique que MySQL este activo en XAMPP."
            ltlReservas.Text = "<tr><td colspan='8'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><rect x='3' y='4' width='18"+"' height='"+ "18"+"' rx='"+ "2' /><path d='M16 2v4' /><path d='M8 2v4' /><path d='M3 10h18' /></svg></div><p class='empty-title'>No hay reservas registradas</p><p class='empty-desc'>Las nuevas reservas aparecerán aquí.</p><a class='btn-empty-action' href='CrearReserva.aspx'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 4v16' /><path d='M4 12h16' /></svg>Crear reserva</a></div></td></tr>"
            ltlResumenReservas.Text = "0 registradas"
        End Try
    End Sub

    Private Shared Function ConstruirFilas(reservas As List(Of Reserva)) As String
        If reservas.Count = 0 Then
            Return "<tr><td colspan='8'><div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><rect x='3' y='4' width='18' height='18' rx='2' /><path d='M16 2v4' /><path d='M8 2v4' /><path d='M3 10h18' /></svg></div><p class='empty-title'>No hay reservas registradas</p><p class='empty-desc'>Las nuevas reservas aparecerán aquí.</p><a class='btn-empty-action' href='CrearReserva.aspx'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 4v16' /><path d='M4 12h16' /></svg>Crear reserva</a></div></td></tr>"
        End If

        Dim html As New StringBuilder()
        For Each reserva In reservas
            Dim detalleReserva = String.Format("#{0} - {1} / Hab. {2}", reserva.IdReserva, reserva.Cliente, reserva.NumeroHabitacion)
            Dim iniciales = ObtenerIniciales(reserva.Cliente)
            Dim colores = ObtenerColorAvatar(reserva.IdReserva)

            Dim estadoMostrar = reserva.EstadoReserva

            Dim claseEstadoReserva = ObtenerClaseEstado(estadoMostrar)

            html.AppendFormat("<tr data-estado='{0}' data-tipo='{1}'>", HttpUtility.HtmlAttributeEncode(reserva.EstadoReserva.ToLowerInvariant()), HttpUtility.HtmlAttributeEncode(reserva.TipoHabitacion))

            ' Cliente con avatar
            html.Append("<td><div class='customer-cell'>")
            html.AppendFormat("<div class='customer-avatar' style='background:{0};color:{1};'>{2}</div>", colores.Background, colores.Foreground, iniciales)
            html.Append("<div class='customer-info'>")
            html.AppendFormat("<span class='customer-name'>{0}</span>", HttpUtility.HtmlEncode(reserva.Cliente))
            html.Append("<span class='customer-type'>Cliente</span>")
            html.Append("</div></div></td>")

            ' Habitación
            html.AppendFormat("<td><span class='room-badge'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6' /></svg>{0} <span class='room-type'>({1})</span></span></td>", HttpUtility.HtmlEncode(reserva.NumeroHabitacion), HttpUtility.HtmlEncode(reserva.TipoHabitacion))

            ' Fechas
            html.AppendFormat("<td class='date-cell'>{0:dd/MM/yyyy}</td>", reserva.FechaEntrada)
            html.AppendFormat("<td class='date-cell'>{0:dd/MM/yyyy}</td>", reserva.FechaSalida)

            ' Huéspedes
            html.AppendFormat("<td style='text-align:center;'><span class='huespedes-cell'>{0}</span></td>", reserva.CantidadHuespedes)

            ' Total
            html.AppendFormat("<td class='total-cell'>{0}</td>", FormatoDinero(reserva.Total))

            ' Estado
            html.AppendFormat("<td style='text-align:center;'><span class='badge-status {0}'><span class='dot'></span>{1}</span></td>", claseEstadoReserva, HttpUtility.HtmlEncode(estadoMostrar))

            ' Acciones
            html.Append("<td style='text-align:right;'><div class='actions-cell'>")
            html.AppendFormat("<a class='action-btn' href='EditarReserva.aspx?id={0}' title='Editar reserva'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M12 20h9' /><path d='M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z' /></svg></a>", reserva.IdReserva)
            html.AppendFormat("<button class='action-btn delete' type='button' onclick='return confirmarEliminarReserva({0}, ""{1}"");' title='Eliminar reserva'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 6h18' /><path d='M8 6V4h8v2' /><path d='M6 6l1 15h10l1-15' /><path d='M10 11v6' /><path d='M14 11v6' /></svg></button>", reserva.IdReserva, HttpUtility.JavaScriptStringEncode(detalleReserva))
            html.Append("</div></td></tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ObtenerClaseEstado(estado As String) As String
        Dim claseEstado As String = String.Empty
        Select Case estado.ToLowerInvariant()
            Case "pendiente"
                claseEstado = "pendiente"
            Case "confirmada"
                claseEstado = "confirmada"
            Case "cancelada"
                claseEstado = "cancelada"
            Case "en curso"
                claseEstado = "curso"
            Case "finalizada"
                claseEstado = "finalizada"
            Case Else
                claseEstado = String.Empty
        End Select
        Return claseEstado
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

    Private Shared Function ObtenerColorAvatar(id As Integer) As (Background As String, Foreground As String)
        Dim colorFondo As String
        Dim colorTexto As String

        Select Case id Mod 8
            Case 0
                colorFondo = "#dbeafe"
                colorTexto = "#1e40af"
            Case 1
                colorFondo = "#dcfce7"
                colorTexto = "#166534"
            Case 2
                colorFondo = "#fef3c7"
                colorTexto = "#92400e"
            Case 3
                colorFondo = "#f3e8ff"
                colorTexto = "#6b21a8"
            Case 4
                colorFondo = "#fce7f3"
                colorTexto = "#9d174d"
            Case 5
                colorFondo = "#cffafe"
                colorTexto = "#155e75"
            Case 6
                colorFondo = "#fed7aa"
                colorTexto = "#9a3412"
            Case Else
                colorFondo = "#e9d5ff"
                colorTexto = "#581c87"
        End Select

        Return (colorFondo, colorTexto)
    End Function
End Class
