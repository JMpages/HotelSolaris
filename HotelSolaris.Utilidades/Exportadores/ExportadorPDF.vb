Imports System.Globalization
Imports System.IO
Imports System.Linq
Imports iTextSharp.text
Imports iTextSharp.text.pdf

Namespace Exportadores
    Public Class ExportadorPDF
        Private Shared ReadOnly ColorEncabezado As BaseColor = New BaseColor(8, 35, 63)
        Private Shared ReadOnly ColorAcento As BaseColor = New BaseColor(37, 99, 235)
        Private Shared ReadOnly ColorTexto As BaseColor = New BaseColor(15, 23, 42)
        Private Shared ReadOnly ColorSuave As BaseColor = New BaseColor(100, 116, 139)
        Private Shared ReadOnly ColorBorde As BaseColor = New BaseColor(226, 232, 240)
        Private Shared ReadOnly ColorFilaPar As BaseColor = New BaseColor(248, 250, 252)
        Private Shared ReadOnly ColorKpiFondo As BaseColor = New BaseColor(239, 246, 255)

        Public Shared Function Exportar(modelo As ReporteExportModelo) As Byte()
            If modelo Is Nothing Then Throw New ArgumentNullException(NameOf(modelo))

            Using salida As New MemoryStream()
                Dim documento As New Document(PageSize.A4, 36, 36, 48, 42)
                Dim escritor = PdfWriter.GetInstance(documento, salida)
                documento.Open()

                EscribirEncabezado(documento, modelo)
                EscribirMeta(documento, modelo)
                EscribirKpis(documento, modelo)
                EscribirGraficas(documento, modelo)
                EscribirTabla(documento, modelo)
                EscribirPie(documento, modelo, escritor)

                documento.Close()
                Return salida.ToArray()
            End Using
        End Function

        Private Shared Function Espaciado(texto As String, font As Font, despues As Single, antes As Single) As Paragraph
            Dim p As New Paragraph(texto, font)
            p.SpacingAfter = despues
            p.SpacingBefore = antes
            Return p
        End Function

        Private Shared Function Espaciado(texto As String, font As Font, despues As Single) As Paragraph
            Return Espaciado(texto, font, despues, 0)
        End Function

        Private Shared Sub EscribirEncabezado(documento As Document, modelo As ReporteExportModelo)
            Dim tabla As New PdfPTable(2)
            tabla.WidthPercentage = 100
            tabla.SetWidths(New Single() {18, 82})

            Dim celdaLogo As New PdfPCell()
            If modelo.LogoBytes IsNot Nothing AndAlso modelo.LogoBytes.Length > 0 Then
                Try
                    Dim logo = Image.GetInstance(modelo.LogoBytes)
                    logo.ScaleToFit(70, 48)
                    celdaLogo.AddElement(logo)
                Catch
                    celdaLogo.AddElement(New Phrase("HS", FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 18, BaseColor.White)))
                End Try
            Else
                celdaLogo.AddElement(New Phrase("HS", FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 18, BaseColor.White)))
            End If
            celdaLogo.BackgroundColor = ColorEncabezado
            celdaLogo.Border = Rectangle.NO_BORDER
            celdaLogo.PaddingTop = 8
            celdaLogo.PaddingBottom = 8
            celdaLogo.PaddingLeft = 8
            celdaLogo.VerticalAlignment = Element.ALIGN_MIDDLE

            Dim celdaTexto As New PdfPCell()
            celdaTexto.BackgroundColor = ColorEncabezado
            celdaTexto.Border = Rectangle.NO_BORDER
            celdaTexto.PaddingTop = 10
            celdaTexto.PaddingBottom = 10
            celdaTexto.PaddingLeft = 12

            Dim fMarca = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 16, BaseColor.White)
            Dim fTitulo = FontFactory.GetFont(FontFactory.HELVETICA, 11, New BaseColor(147, 197, 253))
            Dim fPeriodo = FontFactory.GetFont(FontFactory.HELVETICA, 9, New BaseColor(191, 219, 254))

            celdaTexto.AddElement(Espaciado("HOTEL SOLARIS", fMarca, 2))
            celdaTexto.AddElement(Espaciado(modelo.Titulo, fTitulo, 2))
            celdaTexto.AddElement(Espaciado(modelo.PeriodoTexto, fPeriodo, 0))

            tabla.AddCell(celdaLogo)
            tabla.AddCell(celdaTexto)
            documento.Add(tabla)
            documento.Add(Espaciado(" ", fPeriodo, 6))
        End Sub

        Private Shared Sub EscribirMeta(documento As Document, modelo As ReporteExportModelo)
            Dim fLabel = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 8, ColorSuave)
            Dim fValor = FontFactory.GetFont(FontFactory.HELVETICA, 9, ColorTexto)

            Dim tabla As New PdfPTable(2)
            tabla.WidthPercentage = 100
            tabla.SetWidths(New Single() {22, 78})
            tabla.DefaultCell.Border = Rectangle.NO_BORDER
            tabla.DefaultCell.PaddingBottom = 3

            AgregarPar(tabla, "Tipo de reporte", modelo.TipoReporte, fLabel, fValor)
            AgregarPar(tabla, "Período", modelo.PeriodoTexto, fLabel, fValor)
            AgregarPar(tabla, "Emitido", modelo.FechaEmision.ToString("dd/MM/yyyy HH:mm"), fLabel, fValor)
            AgregarPar(tabla, "Usuario", modelo.Usuario, fLabel, fValor)
            If modelo.Filtros IsNot Nothing AndAlso modelo.Filtros.Count > 0 Then
                Dim filtros = String.Join("  |  ", modelo.Filtros.Select(Function(f) f.Key & ": " & f.Value))
                AgregarPar(tabla, "Filtros", filtros, fLabel, fValor)
            End If

            documento.Add(tabla)
            documento.Add(Espaciado(" ", fValor, 4))
        End Sub

        Private Shared Sub AgregarPar(tabla As PdfPTable, etiqueta As String, valor As String, fLabel As Font, fValor As Font)
            Dim c1 As New PdfPCell(New Paragraph(etiqueta, fLabel))
            Dim c2 As New PdfPCell(New Paragraph(valor, fValor))
            c1.Border = Rectangle.NO_BORDER
            c2.Border = Rectangle.NO_BORDER
            c1.PaddingBottom = 2
            c2.PaddingBottom = 2
            tabla.AddCell(c1)
            tabla.AddCell(c2)
        End Sub

        Private Shared Sub EscribirKpis(documento As Document, modelo As ReporteExportModelo)
            If modelo.Kpis Is Nothing OrElse modelo.Kpis.Count = 0 Then Return

            AgregarSeccion(documento, "INDICADORES CLAVE")

            Dim columnas = Math.Min(4, modelo.Kpis.Count)
            Dim filas = CInt(Math.Ceiling(modelo.Kpis.Count / CDbl(columnas)))
            Dim tabla As New PdfPTable(columnas)
            tabla.WidthPercentage = 100

            Dim fLabel = FontFactory.GetFont(FontFactory.HELVETICA, 7.5F, ColorSuave)
            Dim fValor = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 13, ColorAcento)

            For i = 0 To (filas * columnas) - 1
                Dim celda As New PdfPCell()
                celda.BackgroundColor = ColorKpiFondo
                celda.Border = Rectangle.BOX
                celda.BorderColor = ColorBorde
                celda.HorizontalAlignment = Element.ALIGN_CENTER
                celda.PaddingTop = 8
                celda.PaddingBottom = 8

                If i < modelo.Kpis.Count Then
                    Dim kpi = modelo.Kpis(i)
                    Dim pLabel = New Paragraph(kpi.Key.ToUpperInvariant(), fLabel)
                    pLabel.Alignment = Element.ALIGN_CENTER
                    pLabel.SpacingAfter = 3
                    Dim pValor = New Paragraph(kpi.Value, fValor)
                    pValor.Alignment = Element.ALIGN_CENTER
                    celda.AddElement(pLabel)
                    celda.AddElement(pValor)
                Else
                    celda.AddElement(New Paragraph(" ", fLabel))
                End If
                tabla.AddCell(celda)
            Next

            documento.Add(tabla)
            documento.Add(Espaciado(" ", fLabel, 8))
        End Sub

        Private Shared Sub EscribirGraficas(documento As Document, modelo As ReporteExportModelo)
            If modelo.Graficas Is Nothing OrElse modelo.Graficas.Count = 0 Then
                If Not String.IsNullOrEmpty(modelo.NotaVacio) Then
                    AgregarSeccion(documento, "RESUMEN GRÁFICO")
                    Dim f = FontFactory.GetFont(FontFactory.HELVETICA_OBLIQUE, 10, ColorSuave)
                    documento.Add(New Paragraph(modelo.NotaVacio, f))
                    documento.Add(Espaciado(" ", f, 6))
                End If
                Return
            End If

            AgregarSeccion(documento, "RESUMEN GRÁFICO")
            Dim fTitulo = FontFactory.GetFont(FontFactory.HELVETICA, 9, ColorSuave)

            For Each graf In modelo.Graficas
                documento.Add(Espaciado(graf.Titulo, FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 10, ColorTexto), 4, 4))

                Dim bytes As Byte() = Nothing
                Try
                    bytes = GraficasExport.Generar(graf)
                Catch
                    bytes = GraficasExport.Vacio(graf.Titulo, "No se pudo generar la gráfica")
                End Try

                If bytes IsNot Nothing AndAlso bytes.Length > 0 Then
                    Dim img = Image.GetInstance(bytes)
                    img.Alignment = Element.ALIGN_CENTER
                    img.ScaleToFit(500, 220)
                    documento.Add(img)
                End If
                documento.Add(Espaciado(" ", fTitulo, 6))
            Next
        End Sub

        Private Shared Sub EscribirTabla(documento As Document, modelo As ReporteExportModelo)
            AgregarSeccion(documento, "DETALLE DEL REPORTE")

            Dim encabezados = If(modelo.Encabezados, New String() {})
            If modelo.Tabla Is Nothing Then modelo.Tabla = New DataTable()
            If encabezados.Length = 0 AndAlso modelo.Tabla.Columns.Count > 0 Then
                encabezados = modelo.Tabla.Columns.Cast(Of DataColumn)().Select(Function(c) c.ColumnName).ToArray()
            End If

            Dim fCeldaBase = FontFactory.GetFont(FontFactory.HELVETICA, 8.5F, ColorTexto)
            If encabezados.Length = 0 Then
                Dim f = FontFactory.GetFont(FontFactory.HELVETICA_OBLIQUE, 10, ColorSuave)
                documento.Add(New Paragraph(If(modelo.NotaVacio, modelo.NotaVacio, "Sin datos disponibles."), f))
                Return
            End If

            Dim fHeader = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 8.5F, BaseColor.White)
            Dim fCelda = fCeldaBase
            Dim tabla As New PdfPTable(encabezados.Length)
            tabla.WidthPercentage = 100

            For Each enc In encabezados
                Dim celda As New PdfPCell(New Paragraph(enc, fHeader))
                celda.BackgroundColor = ColorAcento
                celda.HorizontalAlignment = Element.ALIGN_CENTER
                celda.Border = Rectangle.BOX
                celda.BorderColor = ColorEncabezado
                celda.PaddingTop = 5
                celda.PaddingBottom = 5
                tabla.AddCell(celda)
            Next

            Dim dinero = If(modelo.ColumnasDinero, New Integer() {})
            Dim cultura = CultureInfo.GetCultureInfo("es-PA")

            If modelo.Tabla.Rows.Count = 0 Then
                Dim celda = New PdfPCell(New Paragraph(If(modelo.NotaVacio, modelo.NotaVacio, "No hay registros."), fCelda))
                celda.Colspan = encabezados.Length
                celda.HorizontalAlignment = Element.ALIGN_CENTER
                celda.PaddingTop = 10
                celda.PaddingBottom = 10
                tabla.AddCell(celda)
            Else
                Dim indiceFila = 0
                For Each fila As DataRow In modelo.Tabla.Rows
                    Dim fondo = (indiceFila Mod 2) = 1
                    For c = 0 To encabezados.Length - 1
                        If c >= fila.Table.Columns.Count Then Exit For
                        Dim texto As String
                        Dim valor = fila(c)
                        If Array.IndexOf(dinero, c) >= 0 Then
                            Dim dec = 0D
                            Try
                                dec = Convert.ToDecimal(valor)
                            Catch
                            End Try
                            texto = dec.ToString("C2", cultura)
                        ElseIf TypeOf valor Is DateTime Then
                            texto = Convert.ToDateTime(valor).ToString("dd/MM/yyyy")
                        ElseIf valor Is Nothing OrElse valor Is DBNull.Value Then
                            texto = String.Empty
                        Else
                            texto = valor.ToString()
                        End If

                        Dim celda As New PdfPCell(New Paragraph(texto, fCelda))
                        celda.Border = Rectangle.BOX
                        celda.BorderColor = ColorBorde
                        celda.PaddingTop = 3
                        celda.PaddingBottom = 3
                        celda.PaddingLeft = 4
                        celda.PaddingRight = 4
                        If fondo Then celda.BackgroundColor = ColorFilaPar
                        If Array.IndexOf(dinero, c) >= 0 Then
                            celda.HorizontalAlignment = Element.ALIGN_RIGHT
                        End If
                        tabla.AddCell(celda)
                    Next
                    indiceFila += 1
                Next
            End If

            If dinero.Length > 0 AndAlso modelo.Tabla.Rows.Count > 0 Then
                Dim fTotal = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 8.5F, ColorTexto)
                Dim primeraCelda = True
                For c = 0 To encabezados.Length - 1
                    Dim texto = String.Empty
                    Dim alinear = Element.ALIGN_LEFT
                    If Array.IndexOf(dinero, c) >= 0 Then
                        Dim suma As Decimal = 0D
                        For Each fila As DataRow In modelo.Tabla.Rows
                            Try
                                suma += Convert.ToDecimal(fila(c))
                            Catch
                            End Try
                        Next
                        texto = suma.ToString("C2", cultura)
                        alinear = Element.ALIGN_RIGHT
                    ElseIf primeraCelda Then
                        texto = "TOTAL"
                    End If
                    primeraCelda = False

                    Dim celda As New PdfPCell(New Paragraph(texto, fTotal))
                    celda.BackgroundColor = ColorBorde
                    celda.Border = Rectangle.BOX
                    celda.BorderColor = ColorSuave
                    celda.HorizontalAlignment = alinear
                    celda.PaddingTop = 4
                    celda.PaddingBottom = 4
                    tabla.AddCell(celda)
                Next
            End If

            documento.Add(tabla)
        End Sub

        Private Shared Sub EscribirPie(documento As Document, modelo As ReporteExportModelo, escritor As PdfWriter)
            Dim f = FontFactory.GetFont(FontFactory.HELVETICA, 7.5F, ColorSuave)
            Dim texto = String.Format(
                "Documento generado por Hotel Solaris PMS  ·  {0}  ·  Usuario: {1}  ·  Página {2}",
                modelo.FechaEmision.ToString("dd/MM/yyyy HH:mm"),
                modelo.Usuario,
                escritor.PageNumber)
            Dim parrafo As New Paragraph(texto, f)
            parrafo.Alignment = Element.ALIGN_CENTER
            parrafo.SpacingBefore = 12
            documento.Add(parrafo)
        End Sub

        Private Shared Sub AgregarSeccion(documento As Document, texto As String)
            Dim f = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 10, BaseColor.White)
            Dim tabla As New PdfPTable(1)
            tabla.WidthPercentage = 100
            Dim celda As New PdfPCell(New Paragraph(texto, f))
            celda.BackgroundColor = ColorEncabezado
            celda.PaddingTop = 6
            celda.PaddingBottom = 6
            celda.PaddingLeft = 8
            celda.Border = Rectangle.NO_BORDER
            tabla.AddCell(celda)
            documento.Add(tabla)
            documento.Add(Espaciado(" ", f, 4))
        End Sub
    End Class
End Namespace
