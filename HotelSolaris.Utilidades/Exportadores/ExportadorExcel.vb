Imports System.Data
Imports System.Drawing
Imports System.Globalization
Imports OfficeOpenXml
Imports OfficeOpenXml.Style
Imports OfficeOpenXml.Drawing
Imports OfficeOpenXml.Drawing.Chart

Namespace Exportadores
    Public Class ExportadorExcel
        Private Shared _licenciaLista As Boolean = False
        Private Shared ReadOnly BloqueoLicencia As New Object()

        Private Shared ReadOnly ColorTextoSuave As Color = Color.FromArgb(100, 116, 139)
        Private Shared ReadOnly ColorBorde As Color = Color.FromArgb(226, 232, 240)

        Public Shared Function Exportar(modelo As ReporteExportModelo) As Byte()
            If modelo Is Nothing Then Throw New ArgumentNullException(NameOf(modelo))
            AsegurarLicencia()

            Using paquete As New ExcelPackage()
                Dim hoja = paquete.Workbook.Worksheets.Add("Reporte")
                hoja.View.ShowGridLines = False

                EscribirEncabezado(hoja, modelo)
                EscribirMeta(hoja, modelo)
                Dim filaSiguiente = EscribirKpis(hoja, modelo, 10)
                filaSiguiente = EscribirTabla(hoja, modelo, filaSiguiente + 2)

                If modelo.Graficas IsNot Nothing AndAlso modelo.Graficas.Count > 0 Then
                    EscribirGraficas(hoja, modelo, filaSiguiente + 2)
                End If

                paquete.Workbook.Properties.Title = modelo.Titulo
                paquete.Workbook.Properties.Company = "Hotel Solaris"
                Return paquete.GetAsByteArray()
            End Using
        End Function

        Private Shared Sub AsegurarLicencia()
            If _licenciaLista Then Return
            SyncLock BloqueoLicencia
                If _licenciaLista Then Return
                ExcelPackage.License.SetNonCommercialOrganization("HotelSolaris")
                _licenciaLista = True
            End SyncLock
        End Sub

        Private Shared Sub EscribirEncabezado(hoja As ExcelWorksheet, modelo As ReporteExportModelo)
            hoja.Cells(1, 1, 1, 8).Merge = True
            Dim celda = hoja.Cells(1, 1)
            celda.Value = "HOTEL SOLARIS"
            celda.Style.Font.Bold = True
            celda.Style.Font.Size = 18
            celda.Style.Font.Color.SetColor(Color.White)
            celda.Style.Fill.PatternType = ExcelFillStyle.Solid
            celda.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(8, 35, 63))
            celda.Style.HorizontalAlignment = ExcelHorizontalAlignment.Left
            celda.Style.VerticalAlignment = ExcelVerticalAlignment.Center
            hoja.Row(1).Height = 32

            hoja.Cells(2, 1, 2, 8).Merge = True
            Dim celdaSub = hoja.Cells(2, 1)
            celdaSub.Value = modelo.Titulo
            celdaSub.Style.Font.Bold = True
            celdaSub.Style.Font.Size = 13
            celdaSub.Style.Font.Color.SetColor(Color.White)
            celdaSub.Style.Fill.PatternType = ExcelFillStyle.Solid
            celdaSub.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(37, 99, 235))
            celdaSub.Style.HorizontalAlignment = ExcelHorizontalAlignment.Left
            hoja.Row(2).Height = 24

            hoja.Cells(3, 1, 3, 8).Merge = True
            Dim per = hoja.Cells(3, 1)
            per.Value = modelo.PeriodoTexto
            per.Style.Font.Size = 11
            per.Style.Font.Color.SetColor(Color.FromArgb(8, 35, 63))
            per.Style.Fill.PatternType = ExcelFillStyle.Solid
            per.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(239, 246, 255))
            hoja.Row(3).Height = 20

            If modelo.LogoBytes IsNot Nothing AndAlso modelo.LogoBytes.Length > 0 Then
                Try
                    Dim imagen = hoja.Drawings.AddPicture("logo", New IO.MemoryStream(modelo.LogoBytes))
                    imagen.SetPosition(0, 2, 7, 0)
                    imagen.SetSize(72, 40)
                Catch
                End Try
            End If
        End Sub

        Private Shared Sub EscribirMeta(hoja As ExcelWorksheet, modelo As ReporteExportModelo)
            hoja.Cells(5, 1).Value = "Metadatos del reporte"
            hoja.Cells(5, 1).Style.Font.Bold = True
            hoja.Cells(5, 1).Style.Font.Color.SetColor(Color.FromArgb(8, 35, 63))

            Dim fila As Integer = 6
            hoja.Cells(fila, 1).Value = "Tipo"
            hoja.Cells(fila, 2).Value = modelo.TipoReporte
            fila += 1
            hoja.Cells(fila, 1).Value = "Período"
            hoja.Cells(fila, 2).Value = modelo.PeriodoTexto
            fila += 1
            hoja.Cells(fila, 1).Value = "Emitido"
            hoja.Cells(fila, 2).Value = modelo.FechaEmision.ToString("dd/MM/yyyy HH:mm", CultureInfo.InvariantCulture)
            fila += 1
            hoja.Cells(fila, 1).Value = "Usuario"
            hoja.Cells(fila, 2).Value = modelo.Usuario

            If modelo.Filtros IsNot Nothing Then
                fila += 1
                hoja.Cells(fila, 1).Value = "Filtros"
                Dim texto = String.Join(" | ", modelo.Filtros.Select(Function(f) f.Key & ": " & f.Value))
                hoja.Cells(fila, 2).Value = texto
            End If

            For r = 6 To fila
                hoja.Cells(r, 1).Style.Font.Bold = True
                hoja.Cells(r, 1).Style.Font.Color.SetColor(Color.FromArgb(100, 116, 139))
                hoja.Cells(r, 2).Style.Font.Color.SetColor(Color.FromArgb(15, 23, 42))
            Next
        End Sub

        Private Shared Function EscribirKpis(hoja As ExcelWorksheet, modelo As ReporteExportModelo, filaInicio As Integer) As Integer
            If modelo.Kpis Is Nothing OrElse modelo.Kpis.Count = 0 Then Return filaInicio

            hoja.Cells(filaInicio, 1, filaInicio, Math.Min(8, modelo.Kpis.Count * 2)).Merge = True
            Dim titulo = hoja.Cells(filaInicio, 1)
            titulo.Value = "INDICADORES CLAVE"
            titulo.Style.Font.Bold = True
            titulo.Style.Font.Size = 11
            titulo.Style.Font.Color.SetColor(Color.White)
            titulo.Style.Fill.PatternType = ExcelFillStyle.Solid
            titulo.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(8, 35, 63))

            Dim fila = filaInicio + 1
            Dim col As Integer = 1
            For Each kpi In modelo.Kpis
                hoja.Cells(fila, col).Value = kpi.Key
                hoja.Cells(fila, col).Style.Font.Size = 9
                hoja.Cells(fila, col).Style.Font.Color.SetColor(ColorTextoSuave)
                hoja.Cells(fila + 1, col).Value = kpi.Value
                hoja.Cells(fila + 1, col).Style.Font.Bold = True
                hoja.Cells(fila + 1, col).Style.Font.Size = 14
                hoja.Cells(fila + 1, col).Style.Font.Color.SetColor(Color.FromArgb(37, 99, 235))
                hoja.Column(col).Width = Math.Max(hoja.Column(col).Width, 16)
                col += 2
                If col > 8 Then Exit For
            Next

            Return fila + 2
        End Function

        Private Shared Function EscribirTabla(hoja As ExcelWorksheet, modelo As ReporteExportModelo, filaInicio As Integer) As Integer
            hoja.Cells(filaInicio, 1, filaInicio, Math.Max(1, modelo.Encabezados.Length)).Merge = True
            Dim t = hoja.Cells(filaInicio, 1)
            t.Value = "DETALLE DEL REPORTE"
            t.Style.Font.Bold = True
            t.Style.Font.Color.SetColor(Color.FromArgb(8, 35, 63))

            Dim filaHeader = filaInicio + 1
            Dim encabezados = If(modelo.Encabezados, New String() {})
            If modelo.Tabla Is Nothing Then
                modelo.Tabla = New DataTable()
            End If

            If encabezados.Length = 0 AndAlso modelo.Tabla.Columns.Count > 0 Then
                encabezados = modelo.Tabla.Columns.Cast(Of DataColumn)().Select(Function(c) c.ColumnName).ToArray()
            End If

            If encabezados.Length = 0 Then
                hoja.Cells(filaHeader, 1).Value = If(modelo.NotaVacio, modelo.NotaVacio, "Sin datos")
                Return filaHeader + 1
            End If

            For c = 0 To encabezados.Length - 1
                Dim cell = hoja.Cells(filaHeader, c + 1)
                cell.Value = encabezados(c)
                cell.Style.Font.Bold = True
                cell.Style.Font.Color.SetColor(Color.White)
                cell.Style.Fill.PatternType = ExcelFillStyle.Solid
                cell.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(37, 99, 235))
                cell.Style.HorizontalAlignment = ExcelHorizontalAlignment.Center
                cell.Style.Border.Bottom.Style = ExcelBorderStyle.Thin
                cell.Style.Border.Bottom.Color.SetColor(Color.FromArgb(8, 35, 63))
                hoja.Column(c + 1).Width = 18
            Next

            Dim dinero = If(modelo.ColumnasDinero, New Integer() {})
            Dim fechas = If(modelo.ColumnasFecha, New Integer() {})
            Dim centro = If(modelo.ColumnasCentro, New Integer() {})
            Dim cultura = CultureInfo.GetCultureInfo("es-PA")

            Dim filaDatos = filaHeader + 1
            If modelo.Tabla.Rows.Count = 0 Then
                hoja.Cells(filaDatos, 1).Value = If(modelo.NotaVacio, modelo.NotaVacio, "No hay registros para el período seleccionado.")
                hoja.Cells(filaDatos, 1).Style.Font.Italic = True
                hoja.Cells(filaDatos, 1).Style.Font.Color.SetColor(ColorTextoSuave)
                Return filaDatos + 1
            End If

            For i = 0 To modelo.Tabla.Rows.Count - 1
                Dim fila = modelo.Tabla.Rows(i)
                Dim esPar = (i Mod 2) = 0
                For c = 0 To encabezados.Length - 1
                    If c >= fila.Table.Columns.Count Then Exit For
                    Dim valor = fila(c)
                    Dim cell = hoja.Cells(filaDatos + i, c + 1)

                    If TypeOf valor Is Decimal OrElse TypeOf valor Is Double OrElse TypeOf valor Is Single Then
                        cell.Value = Convert.ToDecimal(valor)
                        cell.Style.Numberformat.Format = "#,##0.00"
                    ElseIf TypeOf valor Is DateTime Then
                        cell.Value = Convert.ToDateTime(valor)
                        cell.Style.Numberformat.Format = "dd/mm/yyyy"
                    ElseIf TypeOf valor Is Integer OrElse TypeOf valor Is Long Then
                        cell.Value = Convert.ToInt64(valor)
                        cell.Style.Numberformat.Format = "#,##0"
                    Else
                        cell.Value = If(valor Is Nothing OrElse valor Is DBNull.Value, String.Empty, valor.ToString())
                    End If

                    If Array.IndexOf(dinero, c) >= 0 AndAlso (TypeOf cell.Value Is Decimal OrElse TypeOf cell.Value Is Double) Then
                        cell.Style.Numberformat.Format = "$#,##0.00"
                        cell.Style.Font.Color.SetColor(Color.FromArgb(5, 150, 105))
                    End If
                    If Array.IndexOf(fechas, c) >= 0 AndAlso TypeOf cell.Value Is DateTime Then
                        cell.Style.Numberformat.Format = "dd/mm/yyyy"
                    End If
                    If Array.IndexOf(centro, c) >= 0 Then
                        cell.Style.HorizontalAlignment = ExcelHorizontalAlignment.Center
                    End If

                    cell.Style.Border.Bottom.Style = ExcelBorderStyle.Thin
                    cell.Style.Border.Bottom.Color.SetColor(ColorBorde)
                    If esPar Then
                        cell.Style.Fill.PatternType = ExcelFillStyle.Solid
                        cell.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(248, 250, 252))
                    End If
                Next
            Next

            Dim filaTotal = filaDatos + modelo.Tabla.Rows.Count
            hoja.Cells(filaTotal, 1).Value = "TOTAL"
            hoja.Cells(filaTotal, 1).Style.Font.Bold = True
            hoja.Cells(filaTotal, 1).Style.Fill.PatternType = ExcelFillStyle.Solid
            hoja.Cells(filaTotal, 1).Style.Fill.BackgroundColor.SetColor(Color.FromArgb(226, 232, 240))

            For Each idx In dinero
                If idx >= encabezados.Length Then Continue For
                Dim col = idx + 1
                Dim suma As Decimal = 0D
                For Each fila In modelo.Tabla.Rows
                    Try
                        suma += Convert.ToDecimal(fila(idx))
                    Catch
                    End Try
                Next
                Dim cell = hoja.Cells(filaTotal, col)
                cell.Value = suma
                cell.Style.Numberformat.Format = "$#,##0.00"
                cell.Style.Font.Bold = True
                cell.Style.Fill.PatternType = ExcelFillStyle.Solid
                cell.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(226, 232, 240))
            Next

            Return filaTotal + 1
        End Function

        Private Shared Sub EscribirGraficas(hoja As ExcelWorksheet, modelo As ReporteExportModelo, filaInicio As Integer)
            Dim filaTitulo = filaInicio
            hoja.Cells(filaTitulo, 1, filaTitulo, 8).Merge = True
            Dim t = hoja.Cells(filaTitulo, 1)
            t.Value = "RESUMEN GRÁFICO"
            t.Style.Font.Bold = True
            t.Style.Font.Color.SetColor(Color.White)
            t.Style.Fill.PatternType = ExcelFillStyle.Solid
            t.Style.Fill.BackgroundColor.SetColor(Color.FromArgb(8, 35, 63))

            Dim filaDatos = filaTitulo + 2
            Dim colDatos = 12
            Dim indice = 0

            For Each graf In modelo.Graficas
                If graf.Valores Is Nothing OrElse graf.Valores.Length = 0 Then Continue For

                Dim bloqueFilas = graf.Valores.Length
                hoja.Cells(filaDatos - 1, colDatos).Value = "Serie"
                hoja.Cells(filaDatos - 1, colDatos + 1).Value = "Valor"
                hoja.Cells(filaDatos - 1, colDatos).Style.Font.Bold = True
                hoja.Cells(filaDatos - 1, colDatos + 1).Style.Font.Bold = True

                For i = 0 To graf.Valores.Length - 1
                    hoja.Cells(filaDatos + i, colDatos).Value = If(i < graf.Etiquetas.Length, graf.Etiquetas(i), (i + 1).ToString())
                    hoja.Cells(filaDatos + i, colDatos + 1).Value = graf.Valores(i)
                    hoja.Cells(filaDatos + i, colDatos + 1).Style.Numberformat.Format = "#,##0.00"
                Next

                Dim rangoCats = hoja.Cells(filaDatos, colDatos, filaDatos + bloqueFilas - 1, colDatos)
                Dim rangoVals = hoja.Cells(filaDatos, colDatos + 1, filaDatos + bloqueFilas - 1, colDatos + 1)

                Dim tipoGrafica As eChartType
                Select Case (graf.Tipo & "").ToLowerInvariant()
                    Case "donut"
                        tipoGrafica = eChartType.Doughnut
                    Case "barras"
                        tipoGrafica = eChartType.ColumnClustered
                    Case "barras_h"
                        tipoGrafica = eChartType.BarClustered
                    Case Else
                        tipoGrafica = eChartType.Line
                End Select

                Dim chart = hoja.Drawings.AddChart("grafica_" & indice.ToString(), tipoGrafica)
                chart.Title.Text = graf.Titulo
                chart.Title.Font.Size = 12
                chart.Title.Font.Bold = True
                chart.SetPosition(filaTitulo + 1, 2, indice * 6, 0)
                chart.SetSize(480, 280)
                chart.Style = eChartStyle.Style2

                Dim serie = chart.Series.Add(rangoVals, rangoCats)
                serie.Header = graf.Titulo
                If tipoGrafica = eChartType.Line Then
                    Try
                        serie.Border.Width = 2.5
                        serie.Border.Fill.Color = Color.FromArgb(37, 99, 235)
                    Catch
                    End Try
                End If

                hoja.Column(colDatos).Hidden = True
                hoja.Column(colDatos + 1).Hidden = True
                colDatos += 3
                indice += 1
            Next
        End Sub
    End Class
End Namespace
