Option Strict On
Option Explicit On

Partial Public Class Dashboard
    Protected WithEvents form1 As Global.System.Web.UI.HtmlControls.HtmlForm
    Protected WithEvents btnCerrarSesion As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents ltlNombreUsuario As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlRol As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlIniciales As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents lblError As Global.System.Web.UI.WebControls.Label
    Protected WithEvents ltlDisponibles As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlTotalHabitaciones As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlReservasHoy As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlCheckInsHoy As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlIngresosHoy As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlFechaActual As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlReservas As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents donutChart As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents ltlTotalDonut As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlEstadosHabitacion As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlActividad As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlTotalDonut2 As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents badgeDisponibles As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents progressDisponibles As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents noteDisponibles As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents periodoIngresos As Global.System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents litDonutSegments As Global.System.Web.UI.WebControls.Literal
End Class
