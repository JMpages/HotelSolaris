Imports System.Data
Imports System.Globalization
Imports System.Text
Imports System.Web
Imports HotelSolaris.Negocio

Public Class ServiciosReserva
    Inherits System.Web.UI.Page

    Private ReadOnly _servicioService As New ServicioService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me) Then Return

        If IsPostBack AndAlso Not String.IsNullOrWhiteSpace(Request.Form("accionDetalle")) Then
            QuitarDetalleDesdeTabla(Request.Form("accionDetalle"))
            Return
        End If

        If Not IsPostBack Then
            CargarUsuarioSesion()
            CargarCombos()
            CargarDetalleReserva()
        End If
    End Sub

    Protected Sub BtnCerrarSesion_Click(sender As Object, e As EventArgs)
        Session.Clear()
        Session.Abandon()
        Response.Redirect("~/Modulos/Seguridad/Login.aspx", False)
    End Sub

    Protected Sub DdlReserva_SelectedIndexChanged(sender As Object, e As EventArgs)
        CargarDetalleReserva()
    End Sub

    Protected Sub BtnAgregarDetalle_Click(sender As Object, e As EventArgs)
        Try
            Dim idReserva = Convert.ToInt32(ddlReserva.SelectedValue)
            Dim idServicio = Convert.ToInt32(ddlServicioReserva.SelectedValue)
            Dim cantidad = ValidacionCampos.EnteroSinLimite(txtCantidad.Text, "Cantidad")

            _servicioService.AgregarServicioReserva(idReserva, idServicio, cantidad, Convert.ToInt32(Session("UsuarioId")))
            lblMensaje.Text = "Servicio agregado a la reserva correctamente."
            lblMensaje.CssClass = "message"
            txtCantidad.Text = "1"
            CargarDetalleReserva()
        Catch ex As Exception
            MostrarError(ex.Message)
        End Try
    End Sub

    Private Sub QuitarDetalleDesdeTabla(valor As String)
        Try
            _servicioService.EliminarDetalleServicio(Convert.ToInt32(valor), Convert.ToInt32(Session("UsuarioId")))
            lblMensaje.Text = "Servicio quitado de la reserva correctamente."
            lblMensaje.CssClass = "message"
            CargarUsuarioSesion()
            CargarCombos()
            CargarDetalleReserva()
        Catch ex As Exception
            MostrarError(ex.Message)
        End Try
    End Sub

    Private Sub CargarUsuarioSesion()
        Dim nombre = Convert.ToString(Session("NombreCompleto"))
        Dim rol = Convert.ToString(Session("Rol"))
        ltlNombreUsuario.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(nombre), "Usuario", nombre))
        ltlRol.Text = HttpUtility.HtmlEncode(If(String.IsNullOrWhiteSpace(rol), "Sin rol", rol))
    End Sub

    Private Sub CargarCombos()
        ddlReserva.DataSource = _servicioService.ObtenerReservasDisponibles()
        ddlReserva.DataTextField = "descripcion_reserva"
        ddlReserva.DataValueField = "id_reserva"
        ddlReserva.DataBind()
        ddlReserva.Items.Insert(0, New ListItem("Seleccione una reserva", "0"))

        ddlServicioReserva.DataSource = _servicioService.ObtenerServiciosActivos()
        ddlServicioReserva.DataTextField = "descripcion_servicio"
        ddlServicioReserva.DataValueField = "id_servicio"
        ddlServicioReserva.DataBind()
        ddlServicioReserva.Items.Insert(0, New ListItem("Seleccione un servicio", "0"))
    End Sub

    Private Sub CargarDetalleReserva()
        Dim idReserva As Integer
        If Not Integer.TryParse(ddlReserva.SelectedValue, idReserva) OrElse idReserva <= 0 Then
            pnlResumen.Visible = False
            ltlDetalleServicios.Text = "<tr class='empty-row'><td colspan='5'>Seleccione una reserva para ver servicios.</td></tr>"
            Return
        End If

        ltlDetalleServicios.Text = ConstruirFilasDetalle(_servicioService.ObtenerDetalleServicios(idReserva))
        ltlResumenReserva.Text = ConstruirResumenReserva(_servicioService.ObtenerResumenReserva(idReserva))
        pnlResumen.Visible = True
    End Sub

    Private Sub MostrarError(mensaje As String)
        lblMensaje.Text = HttpUtility.HtmlEncode(mensaje)
        lblMensaje.CssClass = "message error"
    End Sub

    Private Shared Function ConstruirFilasDetalle(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then Return "<tr class='empty-row'><td colspan='5'>No hay servicios agregados.</td></tr>"

        Dim html As New StringBuilder()
        For Each fila As DataRow In tabla.Rows
            Dim nombre = Convert.ToString(fila("nombre_servicio"))
            html.Append("<tr>")
            html.AppendFormat("<td>{0}</td>", HttpUtility.HtmlEncode(nombre))
            html.AppendFormat("<td>{0}</td>", Convert.ToInt32(fila("cantidad")))
            html.AppendFormat("<td class='money'>{0}</td>", FormatoDinero(Convert.ToDecimal(fila("precio_unitario"))))
            html.AppendFormat("<td class='money'>{0}</td>", FormatoDinero(Convert.ToDecimal(fila("subtotal"))))
            html.AppendFormat("<td><button class='delete-button' type='button' title='Quitar servicio' onclick='return confirmarQuitarDetalle(""{0}"", ""{1}"");'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M3 6h18' /><path d='M8 6V4h8v2' /><path d='M6 6l1 15h10l1-15' /><path d='M10 11v6' /><path d='M14 11v6' /></svg></button></td>", HttpUtility.JavaScriptStringEncode(nombre), Convert.ToInt32(fila("id_detalle_servicio")))
            html.Append("</tr>")
        Next

        Return html.ToString()
    End Function

    Private Shared Function ConstruirResumenReserva(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then Return String.Empty

        Dim fila = tabla.Rows(0)
        Dim html As New StringBuilder()
        html.AppendFormat("<div class='summary-line'><span>Cliente</span><strong>{0}</strong></div>", HttpUtility.HtmlEncode(Convert.ToString(fila("cliente"))))
        html.AppendFormat("<div class='summary-line'><span>Total</span><strong>{0}</strong></div>", FormatoDinero(Convert.ToDecimal(fila("total"))))
        html.AppendFormat("<div class='summary-line'><span>Pagado</span><strong>{0}</strong></div>", FormatoDinero(Convert.ToDecimal(fila("total_pagado"))))
        html.AppendFormat("<div class='summary-line'><span>Saldo</span><strong>{0}</strong></div>", FormatoDinero(Convert.ToDecimal(fila("saldo_pendiente"))))
        Return html.ToString()
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function
End Class
