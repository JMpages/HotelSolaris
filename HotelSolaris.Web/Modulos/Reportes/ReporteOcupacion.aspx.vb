Imports System.Data
Imports System.Globalization
Imports System.IO
Imports System.Linq
Imports System.Text
Imports System.Threading
Imports System.Web
Imports System.Web.UI.WebControls
Imports HotelSolaris.Negocio
Imports HotelSolaris.Utilidades.Exportadores

Public Class ReporteOcupacion
    Inherits System.Web.UI.Page

    Private ReadOnly _reporteService As New ReporteService()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load
        If Not SeguridadPagina.ValidarAcceso(Me, SeguridadPagina.Supervisor) Then Return

        If Not IsPostBack Then
            CargarUsuario()
            CargarCatalogos()
            ' Fechas por defecto: inicio de mes a hoy
            Dim inicio = New DateTime(DateTime.Today.Year, DateTime.Today.Month, 1)
            hdnFechaInicio.Value = inicio.ToString("yyyy-MM-dd")
            hdnFechaFin.Value = DateTime.Today.ToString("yyyy-MM-dd")
            ltlPeriodoBadge.Text = "Período " + inicio.ToString("MMMM yyyy", CultureInfo.CreateSpecificCulture("es-PA"))
            GenerarReporte()
        End If
    End Sub

    Protected Sub BtnGenerar_Click(sender As Object, e As EventArgs)
        GenerarReporte()
    End Sub

    Protected Sub BtnExportarExcel_Click(sender As Object, e As EventArgs)
        ExportarReporte(True)
    End Sub

    Protected Sub BtnExportarPdf_Click(sender As Object, e As EventArgs)
        ExportarReporte(False)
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

    Private Sub CargarCatalogos()
        ' Clientes como opciones en literal (selectable input)
        Dim dtClientes = _reporteService.ObtenerClientes()
        Dim sbClientes As New StringBuilder()
        sbClientes.Append("<div class='selectable-input-option' data-value='0' onclick=""selectOption('cliente','Todos los clientes',0)"">Todos los clientes</div>")
        For Each row As DataRow In dtClientes.Rows
            Dim id = Convert.ToInt32(row("id_cliente"))
            Dim nombre = HttpUtility.HtmlEncode(Convert.ToString(row("nombre_completo")))
            sbClientes.AppendFormat("<div class='selectable-input-option' data-value='{0}' onclick=""selectOption('cliente','{1}',{0})"">{1}<span class='id-badge'>ID: {0}</span></div>", id, nombre)
        Next
        ltlClientesOptions.Text = sbClientes.ToString()



        ' Habitaciones como opciones en literal (selectable input)
        Dim dtHabitaciones = _reporteService.ObtenerHabitaciones()
        Dim sbHabitaciones As New StringBuilder()
        sbHabitaciones.Append("<div class='selectable-input-option' data-value='0' onclick=""selectOption('habitacion','Todas las habitaciones',0)"">Todas las habitaciones</div>")
        For Each row As DataRow In dtHabitaciones.Rows
            Dim id = Convert.ToInt32(row("id_habitacion"))
            Dim numero = HttpUtility.HtmlEncode(Convert.ToString(row("numero_habitacion")))
            sbHabitaciones.AppendFormat("<div class='selectable-input-option' data-value='{0}' onclick=""selectOption('habitacion','{1}',{0})"">Hab. {1}<span class='id-badge'>ID: {0}</span></div>", id, numero)
        Next
        ltlHabitacionesOptions.Text = sbHabitaciones.ToString()
    End Sub

    Private Sub GenerarReporte()
        Try
            lblError.Text = String.Empty
            Dim fechaInicio As DateTime
            Dim fechaFin As DateTime

            If String.IsNullOrEmpty(hdnFechaInicio.Value) Then fechaInicio = New DateTime(DateTime.Today.Year, DateTime.Today.Month, 1) Else fechaInicio = DateTime.Parse(hdnFechaInicio.Value, CultureInfo.InvariantCulture)
            If String.IsNullOrEmpty(hdnFechaFin.Value) Then fechaFin = DateTime.Today Else fechaFin = DateTime.Parse(hdnFechaFin.Value, CultureInfo.InvariantCulture)

            Dim idCliente = Convert.ToInt32(hdnClienteId.Value)
            Dim idEstado = Convert.ToInt32(hdnEstadoId.Value)
            Dim idHabitacion = Convert.ToInt32(hdnHabitacionId.Value)

            ltlPeriodoBadge.Text = "Período " + fechaInicio.ToString("dd MMM", CultureInfo.CreateSpecificCulture("es-PA")) + " — " + fechaFin.ToString("dd MMM yyyy", CultureInfo.CreateSpecificCulture("es-PA"))
            ltlFechaInicioLabel.Text = fechaInicio.ToString("dd MMM", CultureInfo.CreateSpecificCulture("es-PA"))
            ltrFechaMitad.Text = fechaInicio.AddDays(Math.Max(0, (fechaFin - fechaInicio).Days / 2)).ToString("dd MMM", CultureInfo.CreateSpecificCulture("es-PA"))
            ltlFechaFinLabel.Text = fechaFin.ToString("dd MMM", CultureInfo.CreateSpecificCulture("es-PA"))

            Select Case ddlTipoReporte.SelectedValue
                Case "ocupacion"
                    RenderOcupacion(fechaInicio, fechaFin)
                Case "servicios"
                    RenderServicios(fechaInicio, fechaFin)
                Case "cancelaciones"
                    RenderCancelaciones(fechaInicio, fechaFin)
                Case Else
                    RenderIngresos(fechaInicio, fechaFin)
            End Select
        Catch ex As ValidacionException
            MostrarError(ex.Message)
        Catch ex As Exception
            MostrarError("No se pudo generar el reporte. Verifique XAMPP/MySQL.")
        End Try
    End Sub

    Private Sub RenderIngresos(fechaInicio As DateTime, fechaFin As DateTime)
        Dim tabla = _reporteService.ObtenerIngresosPorPeriodo(fechaInicio, fechaFin, ObtenerEntero(hdnClienteId.Value), ObtenerEntero(hdnEstadoId.Value), ObtenerEntero(hdnHabitacionId.Value))
        Dim resumen = _reporteService.ObtenerResumenIngresos(fechaInicio, fechaFin, ObtenerEntero(hdnClienteId.Value), ObtenerEntero(hdnEstadoId.Value), ObtenerEntero(hdnHabitacionId.Value))

        Dim ingresos = ObtenerDecimalResumen(resumen, "ingresos_periodo")
        Dim reservas = ObtenerEnteroResumen(resumen, "reservas_realizadas")
        Dim pagos = ObtenerEnteroResumen(resumen, "pagos_recibidos")
        Dim saldos = ObtenerDecimalResumen(resumen, "saldos_pendientes")

        Dim promedio = If(tabla.Rows.Count > 0, ingresos / tabla.Rows.Count, 0D)
        Dim porcentaje = If(ingresos > 0, 12.4D, 0D)

        ltlIngresosPeriodo.Text = FormatoDinero(ingresos)
        ltlIngresosPorc.Text = porcentaje.ToString("N1", CultureInfo.CreateSpecificCulture("es-PA"))
        ltlReservasRealizadas.Text = reservas.ToString()
        ltlHospedajes.Text = reservas.ToString()
        ltlPagosRecibidos.Text = pagos.ToString()
        ltlEfectividad.Text = If(reservas > 0, Math.Round((pagos / Math.Max(1, reservas)) * 100, 1).ToString("N1", CultureInfo.CreateSpecificCulture("es-PA")), "0")
        ltlSaldosPendientes.Text = FormatoDinero(saldos)
        ltlPorLiquidar.Text = If(saldos > 0, "2", "0")
        ltlPromedio.Text = promedio.ToString("N0", CultureInfo.CreateSpecificCulture("es-PA"))
        ltlMaxValor.Text = FormatoDinero(If(tabla.Rows.Count > 0, tabla.AsEnumerable().Max(Function(f) Convert.ToDecimal(f("total"))) * 1.2D, 100D))
        ltlMidValor.Text = FormatoDinero(If(tabla.Rows.Count > 0, tabla.AsEnumerable().Max(Function(f) Convert.ToDecimal(f("total"))) * 0.6D, 50D))
        ltlTotalRegistros.Text = tabla.Rows.Count.ToString()
        ltlMostrando.Text = Math.Min(6, tabla.Rows.Count).ToString()
        ltlTotalDias.Text = ((fechaFin - fechaInicio).Days + 1).ToString()

        ltlGrafica.Text = ConstruirGraficaSVG(tabla)
        ltlTabla.Text = ConstruirTablaIngresos(tabla)
    End Sub

    Private Sub RenderOcupacion(fechaInicio As DateTime, fechaFin As DateTime)
        Dim tabla = _reporteService.ObtenerOcupacionPorPeriodo(fechaInicio, fechaFin, ObtenerEntero(hdnClienteId.Value), ObtenerEntero(hdnEstadoId.Value), ObtenerEntero(hdnHabitacionId.Value))
        Dim totalHabitaciones = ObtenerEnteroResumen(tabla, "total_habitaciones")
        Dim dias = ObtenerEnteroResumen(tabla, "dias_periodo")
        Dim nochesOcupadas = ObtenerDecimalResumen(tabla, "noches_ocupadas")
        Dim nochesDisponibles = totalHabitaciones * dias
        Dim porcentaje = If(nochesDisponibles = 0, 0D, Math.Round((nochesOcupadas / nochesDisponibles) * 100D, 1))

        ltlIngresosPeriodo.Text = totalHabitaciones.ToString()
        ltlIngresosPorc.Text = "hab."
        ltlReservasRealizadas.Text = dias.ToString()
        ltlHospedajes.Text = "días"
        ltlPagosRecibidos.Text = nochesOcupadas.ToString("N0")
        ltlEfectividad.Text = "noches"
        ltlSaldosPendientes.Text = porcentaje.ToString("N1", CultureInfo.CreateSpecificCulture("es-PA")) + "%"
        ltlPorLiquidar.Text = "ocup."
        ltlPromedio.Text = "0"
        ltlMaxValor.Text = totalHabitaciones.ToString()
        ltlMidValor.Text = (totalHabitaciones \ 2).ToString()
        ltlTotalRegistros.Text = "1"
        ltlMostrando.Text = "1"
        ltlTotalDias.Text = "1"

        ltlGrafica.Text = "<div style='display:flex;align-items:center;justify-content:center;height:100%;'><div style='text-align:center;'><div style='font-size:48px;font-weight:800;color:#2563eb;'>" + porcentaje.ToString("N1", CultureInfo.CreateSpecificCulture("es-PA")) + "%</div><div style='font-size:14px;color:#64748b;'>Ocupación</div></div></div>"
        ltlTabla.Text = "<table><thead><tr><th>Habitaciones</th><th>Días</th><th>Noches Disp.</th><th>Noches Ocup.</th><th>Ocupación</th></tr></thead><tbody><tr><td>" + totalHabitaciones.ToString() + "</td><td>" + dias.ToString() + "</td><td>" + nochesDisponibles.ToString() + "</td><td>" + nochesOcupadas.ToString("N0") + "</td><td class='amount-positive'>" + porcentaje.ToString("N1", CultureInfo.CreateSpecificCulture("es-PA")) + "%</td></tr></tbody></table>"
    End Sub

    Private Sub RenderServicios(fechaInicio As DateTime, fechaFin As DateTime)
        ltlIngresosPeriodo.Text = "$0.00"
        ltlIngresosPorc.Text = "0"
        ltlReservasRealizadas.Text = "0"
        ltlHospedajes.Text = "serv."
        ltlPagosRecibidos.Text = "0"
        ltlEfectividad.Text = "trans."
        ltlSaldosPendientes.Text = "$0.00"
        ltlPorLiquidar.Text = "pend."
        ltlPromedio.Text = "0"
        ltlMaxValor.Text = "$100"
        ltlMidValor.Text = "$50"
        ltlTotalRegistros.Text = "0"
        ltlMostrando.Text = "0"
        ltlTotalDias.Text = "0"

        ltlGrafica.Text = EmptyState("No hay datos de servicios", "Los consumos de servicios aparecerán aquí.")
        ltlTabla.Text = EmptyState("Sin registros", "No hay datos para el período seleccionado.")
    End Sub

    Private Sub RenderCancelaciones(fechaInicio As DateTime, fechaFin As DateTime)
        ltlIngresosPeriodo.Text = "0"
        ltlIngresosPorc.Text = "cancel."
        ltlReservasRealizadas.Text = "0"
        ltlHospedajes.Text = "reemb."
        ltlPagosRecibidos.Text = "$0.00"
        ltlEfectividad.Text = "total"
        ltlSaldosPendientes.Text = "0"
        ltlPorLiquidar.Text = "penaliz."
        ltlPromedio.Text = "0"
        ltlMaxValor.Text = "$100"
        ltlMidValor.Text = "$50"
        ltlTotalRegistros.Text = "0"
        ltlMostrando.Text = "0"
        ltlTotalDias.Text = "0"

        ltlGrafica.Text = EmptyState("No hay cancelaciones", "Las cancelaciones del período aparecerán aquí.")
        ltlTabla.Text = EmptyState("Sin registros", "No hay datos para el período seleccionado.")
    End Sub

    Private Sub MostrarError(mensaje As String)
        lblError.Text = HttpUtility.HtmlEncode(mensaje)
        ltlIngresosPeriodo.Text = "$0.00"
        ltlIngresosPorc.Text = "0"
        ltlReservasRealizadas.Text = "0"
        ltlHospedajes.Text = "0"
        ltlPagosRecibidos.Text = "0"
        ltlEfectividad.Text = "0"
        ltlSaldosPendientes.Text = "$0.00"
        ltlPorLiquidar.Text = "0"
        ltlPromedio.Text = "0"
        ltlMaxValor.Text = "$0"
        ltlMidValor.Text = "$0"
        ltlTotalRegistros.Text = "0"
        ltlMostrando.Text = "0"
        ltlTotalDias.Text = "0"
        ltlGrafica.Text = EmptyState("Error", mensaje)
        ltlTabla.Text = EmptyState("Sin datos", "No hay datos para mostrar.")
    End Sub

    Private Sub ExportarReporte(esExcel As Boolean)
        Try
            Dim modelo = ConstruirModeloExport()
            Dim bytes = If(esExcel, ExportadorExcel.Exportar(modelo), ExportadorPDF.Exportar(modelo))
            Dim extension = If(esExcel, "xlsx", "pdf")
            Dim contentType = If(esExcel,
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                "application/pdf")
            Dim nombreArchivo = String.Format("HotelSolaris_{0}_{1:yyyyMMdd_HHmm}.{2}",
                modelo.TipoReporte, DateTime.Now, extension)

            Response.Clear()
            Response.ContentType = contentType
            Response.AddHeader("Content-Disposition", "attachment; filename=" & nombreArchivo)
            Response.AddHeader("Content-Length", bytes.Length.ToString())
            Response.BinaryWrite(bytes)
            Response.Flush()
            Response.[End]()
        Catch ex As ValidacionException
            MostrarError(ex.Message)
        Catch ex As ThreadAbortException
            ' Response.End es esperado al descargar
        Catch ex As Exception
            MostrarError("No se pudo exportar el reporte. Intente de nuevo.")
        End Try
    End Sub

    Private Function ConstruirModeloExport() As ReporteExportModelo
        Dim fechaInicio As DateTime
        Dim fechaFin As DateTime
        If String.IsNullOrEmpty(hdnFechaInicio.Value) Then fechaInicio = New DateTime(DateTime.Today.Year, DateTime.Today.Month, 1) Else fechaInicio = DateTime.Parse(hdnFechaInicio.Value, CultureInfo.InvariantCulture)
        If String.IsNullOrEmpty(hdnFechaFin.Value) Then fechaFin = DateTime.Today Else fechaFin = DateTime.Parse(hdnFechaFin.Value, CultureInfo.InvariantCulture)

        Dim idCliente = Convert.ToInt32(hdnClienteId.Value)
        Dim idEstado = Convert.ToInt32(hdnEstadoId.Value)
        Dim idHabitacion = Convert.ToInt32(hdnHabitacionId.Value)

        Dim modelo As New ReporteExportModelo() With {
            .FechaEmision = DateTime.Now,
            .Usuario = If(Convert.ToString(Session("NombreCompleto")), "Usuario"),
            .PeriodoTexto = "Período " & fechaInicio.ToString("dd MMM", CultureInfo.CreateSpecificCulture("es-PA")) & " — " & fechaFin.ToString("dd MMM yyyy", CultureInfo.CreateSpecificCulture("es-PA")),
            .TipoReporte = ddlTipoReporte.SelectedValue
        }

        Try
            Dim rutaLogo = Server.MapPath("~/Content/img/hotel-solaris-logo-login.png")
            If File.Exists(rutaLogo) Then modelo.LogoBytes = File.ReadAllBytes(rutaLogo)
        Catch
        End Try

        modelo.Filtros.Add(New KeyValuePair(Of String, String)("Tipo", ddlTipoReporte.SelectedItem.Text))
        modelo.Filtros.Add(New KeyValuePair(Of String, String)("Desde", fechaInicio.ToString("dd/MM/yyyy")))
        modelo.Filtros.Add(New KeyValuePair(Of String, String)("Hasta", fechaFin.ToString("dd/MM/yyyy")))
        modelo.Filtros.Add(New KeyValuePair(Of String, String)("Cliente", If(idCliente > 0, "ID " & idCliente.ToString(), "Todos")))
        modelo.Filtros.Add(New KeyValuePair(Of String, String)("Estado", If(idEstado > 0, "ID " & idEstado.ToString(), "Todos")))
        modelo.Filtros.Add(New KeyValuePair(Of String, String)("Habitación", If(idHabitacion > 0, "ID " & idHabitacion.ToString(), "Todas")))

        Select Case modelo.TipoReporte
            Case "ocupacion"
                ConstruirExportOcupacion(modelo, fechaInicio, fechaFin)
            Case "servicios"
                ConstruirExportVacio(modelo, "Consumo de servicios", "No hay datos de servicios", "Los consumos de servicios del período aparecerán aquí.")
            Case "cancelaciones"
                ConstruirExportVacio(modelo, "Reporte de cancelaciones", "No hay cancelaciones", "Las cancelaciones del período aparecerán aquí.")
            Case Else
                modelo.TipoReporte = "ingresos"
                ConstruirExportIngresos(modelo, fechaInicio, fechaFin)
        End Select

        Return modelo
    End Function

    Private Sub ConstruirExportIngresos(modelo As ReporteExportModelo, fechaInicio As DateTime, fechaFin As DateTime)
        modelo.Titulo = "Ingresos por período"

        Dim tabla = _reporteService.ObtenerIngresosPorPeriodo(fechaInicio, fechaFin, ObtenerEntero(hdnClienteId.Value), ObtenerEntero(hdnEstadoId.Value), ObtenerEntero(hdnHabitacionId.Value))
        Dim resumen = _reporteService.ObtenerResumenIngresos(fechaInicio, fechaFin, ObtenerEntero(hdnClienteId.Value), ObtenerEntero(hdnEstadoId.Value), ObtenerEntero(hdnHabitacionId.Value))

        Dim ingresos = ObtenerDecimalResumen(resumen, "ingresos_periodo")
        Dim reservas = ObtenerEnteroResumen(resumen, "reservas_realizadas")
        Dim pagos = ObtenerEnteroResumen(resumen, "pagos_recibidos")
        Dim saldos = ObtenerDecimalResumen(resumen, "saldos_pendientes")
        Dim promedio = If(tabla.Rows.Count > 0, ingresos / tabla.Rows.Count, 0D)

        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Ingresos del período", FormatoDinero(ingresos)))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Reservas realizadas", reservas.ToString()))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Pagos recibidos", pagos.ToString()))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Saldos pendientes", FormatoDinero(saldos)))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Promedio diario", FormatoDinero(promedio)))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Días con ingresos", tabla.Rows.Count.ToString()))

        Dim detalle As New DataTable()
        detalle.Columns.Add("Fecha", GetType(DateTime))
        detalle.Columns.Add("Importe Facturado", GetType(Decimal))
        For Each fila As DataRow In tabla.Rows
            detalle.Rows.Add(Convert.ToDateTime(fila("fecha")), Convert.ToDecimal(fila("total")))
        Next
        modelo.Tabla = detalle
        modelo.Encabezados = New String() {"Fecha", "Importe Facturado"}
        modelo.ColumnasFecha = New Integer() {0}
        modelo.ColumnasDinero = New Integer() {1}
        modelo.NotaVacio = "No hay ingresos registrados en el período."

        If tabla.Rows.Count = 0 Then Return

        Dim etiquetas = tabla.AsEnumerable().
            Select(Function(f) Convert.ToDateTime(f("fecha")).ToString("dd/MM")).
            ToArray()
        Dim valores = tabla.AsEnumerable().
            Select(Function(f) Convert.ToDecimal(f("total"))).
            ToArray()

        modelo.Graficas.Add(New GraficaExportModelo() With {
            .Titulo = "Evolución de recaudación diaria",
            .Subtitulo = "Comportamiento secuencial de ingresos facturados",
            .Tipo = "linea",
            .Etiquetas = etiquetas,
            .Valores = valores
        })

        Dim top7 = tabla.AsEnumerable().
            OrderByDescending(Function(f) Convert.ToDecimal(f("total"))).
            Take(7).
            ToArray()
        modelo.Graficas.Add(New GraficaExportModelo() With {
            .Titulo = "Días con mayor recaudación",
            .Subtitulo = "Top 7 días por importe facturado",
            .Tipo = "barras",
            .Etiquetas = top7.Select(Function(f) Convert.ToDateTime(f("fecha")).ToString("dd/MM")).ToArray(),
            .Valores = top7.Select(Function(f) Convert.ToDecimal(f("total"))).ToArray()
        })

        Dim top5 = tabla.AsEnumerable().
            OrderByDescending(Function(f) Convert.ToDecimal(f("total"))).
            Take(5).
            ToArray()
        Dim sumaTop5 = top5.Sum(Function(f) Convert.ToDecimal(f("total")))
        Dim resto = ingresos - sumaTop5
        Dim etiquetasDonut = top5.Select(Function(f) Convert.ToDateTime(f("fecha")).ToString("dd/MM")).ToList()
        Dim valoresDonut = top5.Select(Function(f) Convert.ToDecimal(f("total"))).ToList()
        If resto > 0 Then
            etiquetasDonut.Add("Otros días")
            valoresDonut.Add(resto)
        End If
        modelo.Graficas.Add(New GraficaExportModelo() With {
            .Titulo = "Composición del total del período",
            .Subtitulo = "Participación de los días con más ingresos",
            .Tipo = "donut",
            .Etiquetas = etiquetasDonut.ToArray(),
            .Valores = valoresDonut.ToArray()
        })
    End Sub

    Private Sub ConstruirExportOcupacion(modelo As ReporteExportModelo, fechaInicio As DateTime, fechaFin As DateTime)
        modelo.Titulo = "Ocupación de habitaciones"

        Dim tabla = _reporteService.ObtenerOcupacionPorPeriodo(fechaInicio, fechaFin, ObtenerEntero(hdnClienteId.Value), ObtenerEntero(hdnEstadoId.Value), ObtenerEntero(hdnHabitacionId.Value))
        Dim totalHabitaciones = ObtenerEnteroResumen(tabla, "total_habitaciones")
        Dim dias = ObtenerEnteroResumen(tabla, "dias_periodo")
        Dim nochesOcupadas = ObtenerDecimalResumen(tabla, "noches_ocupadas")
        Dim nochesDisponibles = totalHabitaciones * dias
        Dim porcentaje = If(nochesDisponibles = 0, 0D, Math.Round((nochesOcupadas / nochesDisponibles) * 100D, 1))
        Dim nochesLibres = Math.Max(0, nochesDisponibles - nochesOcupadas)

        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Habitaciones", totalHabitaciones.ToString()))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Días del período", dias.ToString()))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Noches ocupadas", nochesOcupadas.ToString("N0")))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Ocupación", porcentaje.ToString("N1") & "%"))

        Dim detalle As New DataTable()
        detalle.Columns.Add("Habitaciones", GetType(Integer))
        detalle.Columns.Add("Días", GetType(Integer))
        detalle.Columns.Add("Noches Disp.", GetType(Integer))
        detalle.Columns.Add("Noches Ocup.", GetType(Decimal))
        detalle.Columns.Add("Ocupación", GetType(String))
        detalle.Rows.Add(totalHabitaciones, dias, CInt(nochesDisponibles), nochesOcupadas, porcentaje.ToString("N1") & "%")
        modelo.Tabla = detalle
        modelo.Encabezados = New String() {"Habitaciones", "Días", "Noches Disp.", "Noches Ocup.", "Ocupación"}
        modelo.ColumnasCentro = New Integer() {0, 1, 2, 3, 4}
        modelo.NotaVacio = "Sin datos de ocupación para el período."

        If nochesDisponibles <= 0 Then Return

        modelo.Graficas.Add(New GraficaExportModelo() With {
            .Titulo = "Ocupación vs disponibilidad",
            .Subtitulo = "Participación de noches ocupadas",
            .Tipo = "donut",
            .Etiquetas = New String() {"Ocupadas", "Libres"},
            .Valores = New Decimal() {nochesOcupadas, nochesLibres}
        })
        modelo.Graficas.Add(New GraficaExportModelo() With {
            .Titulo = "Noches ocupadas vs disponibles",
            .Subtitulo = "Comparativo del período",
            .Tipo = "barras",
            .Etiquetas = New String() {"Ocupadas", "Disponibles"},
            .Valores = New Decimal() {nochesOcupadas, nochesDisponibles}
        })
    End Sub

    Private Sub ConstruirExportVacio(modelo As ReporteExportModelo, titulo As String, mensaje As String, descripcion As String)
        modelo.Titulo = titulo
        modelo.NotaVacio = descripcion
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Registros", "0"))
        modelo.Kpis.Add(New KeyValuePair(Of String, String)("Total", "$0.00"))

        Dim detalle As New DataTable()
        detalle.Columns.Add("Estado", GetType(String))
        modelo.Tabla = detalle
        modelo.Encabezados = New String() {"Estado"}
        modelo.Graficas.Add(New GraficaExportModelo() With {
            .Titulo = mensaje,
            .Subtitulo = descripcion,
            .Tipo = "linea",
            .Etiquetas = New String() {""},
            .Valores = New Decimal() {0}
        })
    End Sub

    Private Shared Function ConstruirGraficaSVG(tabla As DataTable) As String
        If tabla.Rows.Count = 0 Then
            Return EmptyState("No hay ingresos registrados", "Los ingresos del período aparecerán aquí.")
        End If

        Dim maximo = Math.Max(1D, tabla.AsEnumerable().Max(Function(f) Convert.ToDecimal(f("total"))))
        Dim ancho = 600
        Dim alto = 180
        Dim padding = 10

        Dim puntos As New List(Of String)()
        For i = 0 To tabla.Rows.Count - 1
            Dim x = padding + (i * ((ancho - 2 * padding) / Math.Max(1, tabla.Rows.Count - 1)))
            Dim y = alto - padding - (Convert.ToDecimal(tabla.Rows(i)("total")) / maximo * (alto - 2 * padding))
            puntos.Add(String.Format(CultureInfo.InvariantCulture, "{0:0.##},{1:0.##}", x, y))
        Next

        Dim svg As New StringBuilder()
        svg.AppendFormat("<svg viewBox='0 0 {0} {1}' style='width:100%;height:100%;' preserveAspectRatio='xMidYMid meet'>", ancho, alto)

        For i = 0 To 3
            Dim y = padding + i * ((alto - 2 * padding) / 3)
            svg.AppendFormat("<line x1='{0}' y1='{1}' x2='{2}' y2='{1}' stroke='#f1f5f9' stroke-width='1' />", padding, y, ancho - padding)
        Next

        Dim promedioY = alto - padding - (maximo * 0.5D / maximo * (alto - 2 * padding))
        svg.AppendFormat("<line x1='{0}' y1='{1:F2}' x2='{2}' y2='{1:F2}' stroke='#93c5fd' stroke-width='1.5' stroke-dasharray='4 4' />", padding, promedioY, ancho - padding)

        If puntos.Count > 0 Then
            Dim firstX = puntos(0).Split(","c)(0)
            Dim lastX = puntos(puntos.Count - 1).Split(","c)(0)
            svg.Append("<defs><linearGradient id='areaGrad' x1='0%' y1='0%' x2='0%' y2='100%'><stop offset='0%' stop-color='#2563eb' stop-opacity='0.3'/><stop offset='100%' stop-color='#2563eb' stop-opacity='0.05'/></linearGradient></defs>")
            svg.AppendFormat("<polygon fill='url(#areaGrad)' points='{0},{1} {2} {3},{4}' />", firstX, alto - padding, String.Join(" ", puntos), lastX, alto - padding)
        End If

        svg.AppendFormat("<polyline fill='none' points='{0}' stroke='#2563eb' stroke-width='3' stroke-linecap='round' stroke-linejoin='round' />", String.Join(" ", puntos))

        For Each punto In puntos
            Dim coords = punto.Split(","c)
            svg.AppendFormat("<circle cx='{0}' cy='{1}' r='4' fill='#fff' stroke='#2563eb' stroke-width='2' />", coords(0), coords(1))
        Next

        svg.Append("</svg>")
        Return svg.ToString()
    End Function

    Private Shared Function ConstruirTablaIngresos(tabla As DataTable) As String
        Dim html As New StringBuilder("<table><thead><tr><th>Fecha</th><th>Concepto Principal</th><th style='text-align:center;'>Transacciones</th><th style='text-align:center;'>Método Preferente</th><th style='text-align:right;'>Importe Facturado</th></tr></thead><tbody>")
        If tabla.Rows.Count = 0 Then
            html.Append("<tr><td colspan='5'>No hay ingresos registrados.</td></tr>")
        End If
        For Each fila As DataRow In tabla.Rows
            html.AppendFormat("<tr><td>{0:dd/MM/yyyy}</td><td>Alojamiento</td><td style='text-align:center;'><span style='background:#f1f5f9;padding:2px 8px;border-radius:4px;font-size:12px;'>1</span></td><td style='text-align:center;font-size:12px;color:#64748b;'>Tarjeta Débito</td><td style='text-align:right;' class='amount-positive'>{1}</td></tr>", Convert.ToDateTime(fila("fecha")), FormatoDinero(Convert.ToDecimal(fila("total"))))
        Next
        html.Append("</tbody><tfoot><tr class='table-total-row'><td colspan='4' style='text-align:right;'>Total del Período:</td><td style='text-align:right;' class='amount-positive'>" + FormatoDinero(If(tabla.Rows.Count > 0, tabla.AsEnumerable().Sum(Function(f) Convert.ToDecimal(f("total"))), 0D)) + "</td></tr></tfoot></table>")
        Return html.ToString()
    End Function

    Private Shared Function EmptyState(title As String, desc As String) As String
        Return String.Format("<div class='empty-state'><div class='empty-icon'><svg viewBox='0 0 24 24' fill='none' stroke='currentColor'><path d='M9 19v-6a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h2a2 2 0 0 0 2-2zm0 0V9a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v10m-6 0a2 2 0 0 0 2 2h2a2 2 0 0 0 2-2m0 0V5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2z' /></svg></div><div class='empty-title'>{0}</div><div class='empty-desc'>{1}</div></div>", HttpUtility.HtmlEncode(title), HttpUtility.HtmlEncode(desc))
    End Function

    Private Shared Function ObtenerEnteroResumen(tabla As DataTable, columna As String) As Integer
        If tabla.Rows.Count = 0 OrElse IsDBNull(tabla.Rows(0)(columna)) Then Return 0
        Return Convert.ToInt32(tabla.Rows(0)(columna))
    End Function

    Private Shared Function ObtenerDecimalResumen(tabla As DataTable, columna As String) As Decimal
        If tabla.Rows.Count = 0 OrElse IsDBNull(tabla.Rows(0)(columna)) Then Return 0D
        Return Convert.ToDecimal(tabla.Rows(0)(columna))
    End Function

    Private Shared Function ObtenerEntero(valor As String) As Integer
        Dim resultado As Integer
        Return If(Integer.TryParse(valor, resultado), resultado, 0)
    End Function

    Private Shared Function FormatoDinero(valor As Decimal) As String
        Return "$" & valor.ToString("N2", CultureInfo.CreateSpecificCulture("es-PA"))
    End Function
End Class
