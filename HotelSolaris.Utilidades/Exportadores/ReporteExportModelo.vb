Imports System.Data

Namespace Exportadores
    Public Class ReporteExportModelo
        Public Property Titulo As String = String.Empty
        Public Property TipoReporte As String = String.Empty
        Public Property PeriodoTexto As String = String.Empty
        Public Property Usuario As String = String.Empty
        Public Property FechaEmision As DateTime = DateTime.Now
        Public Property LogoBytes As Byte()
        Public Property Filtros As New List(Of KeyValuePair(Of String, String))()
        Public Property Kpis As New List(Of KeyValuePair(Of String, String))()
        Public Property Tabla As DataTable
        Public Property Encabezados As String() = {}
        Public Property ColumnasDinero As Integer() = {}
        Public Property ColumnasFecha As Integer() = {}
        Public Property ColumnasCentro As Integer() = {}
        Public Property Graficas As New List(Of GraficaExportModelo)()
        Public Property NotaVacio As String = String.Empty
    End Class

    Public Class GraficaExportModelo
        Public Property Titulo As String = String.Empty
        Public Property Subtitulo As String = String.Empty
        Public Property Tipo As String = "linea"
        Public Property Etiquetas As String() = {}
        Public Property Valores As Decimal() = {}
    End Class
End Namespace
