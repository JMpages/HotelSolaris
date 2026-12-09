Public Class CheckOut
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Recepcionista) Then Return
        Response.Redirect("~/Modulos/Operaciones/CheckIn.aspx", True)
    End Sub
End Class
