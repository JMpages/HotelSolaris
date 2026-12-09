Imports HotelSolaris.Negocio

Public Class Login
    Inherits System.Web.UI.Page

    Private ReadOnly _autenticacionService As New AutenticacionService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not IsPostBack AndAlso Session("UsuarioId") IsNot Nothing Then
            Response.Redirect("~/Modulos/Dashboard/Dashboard.aspx", False)
        End If
    End Sub

    Protected Sub BtnLogin_Click(sender As Object, e As EventArgs)
        lblMensaje.Text = String.Empty

        Try
            Dim usuario = _autenticacionService.IniciarSesion(txtUsuario.Text, txtContrasena.Text)
            Session.Timeout = 1440
            Session("UsuarioId") = usuario.IdUsuario
            Session("NombreUsuario") = usuario.NombreUsuario
            Session("NombreCompleto") = usuario.NombreCompleto
            Session("Rol") = usuario.Rol
            Response.Redirect("~/Modulos/Dashboard/Dashboard.aspx", False)
        Catch ex As ValidacionException
            lblMensaje.Text = ex.Message
        Catch ex As Exception
            lblMensaje.Text = "No se pudo conectar con la base de datos. Verifique XAMPP/MySQL."
        End Try
    End Sub
End Class
