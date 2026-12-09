Option Strict On
Option Explicit On

Partial Public Class ReporteOcupacion

    Protected WithEvents form1 As Global.System.Web.UI.HtmlControls.HtmlForm
    Protected WithEvents ltlNombreUsuario As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlRol As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents btnCerrarSesion As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents lblError As Global.System.Web.UI.WebControls.Label
    Protected WithEvents ddlTipoReporte As Global.System.Web.UI.WebControls.DropDownList
    Protected WithEvents btnExportarExcel As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents btnExportarPdf As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents btnGenerar As Global.System.Web.UI.WebControls.LinkButton
    Protected WithEvents hdnFechaInicio As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents hdnFechaFin As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents hdnClienteId As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents hdnEstadoId As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents hdnHabitacionId As Global.System.Web.UI.WebControls.HiddenField
    Protected WithEvents ltlPeriodoBadge As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlIngresosPeriodo As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlIngresosPorc As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlReservasRealizadas As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlHospedajes As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlPagosRecibidos As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlEfectividad As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlSaldosPendientes As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlPorLiquidar As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlPromedio As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlMaxValor As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlMidValor As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlTotalRegistros As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlMostrando As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlTotalDias As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlGrafica As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlTabla As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlFechaInicioLabel As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltrFechaMitad As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlFechaFinLabel As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlClientesOptions As Global.System.Web.UI.WebControls.Literal
    Protected WithEvents ltlHabitacionesOptions As Global.System.Web.UI.WebControls.Literal
End Class
