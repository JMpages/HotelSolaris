Imports System.Drawing
Imports System.Drawing.Drawing2D
Imports System.Drawing.Imaging
Imports System.IO

Namespace Exportadores
    Public Class GraficasExport
        Private Shared ReadOnly ColorFondo As Color = Color.White
        Private Shared ReadOnly ColorTitulo As Color = Color.FromArgb(15, 23, 42)
        Private Shared ReadOnly ColorSubtitulo As Color = Color.FromArgb(100, 116, 139)
        Private Shared ReadOnly ColorEje As Color = Color.FromArgb(148, 163, 184)
        Private Shared ReadOnly ColorGrid As Color = Color.FromArgb(241, 245, 249)
        Private Shared ReadOnly ColorLinea As Color = Color.FromArgb(37, 99, 235)
        Private Shared ReadOnly ColorRelleno As Color = Color.FromArgb(37, 99, 235, 40)
        Private Shared ReadOnly ColorPromedio As Color = Color.FromArgb(147, 197, 253)
        Private Shared ReadOnly ColorTexto As Color = Color.FromArgb(71, 85, 105)

        Private Shared ReadOnly Paleta As Color() = {
            Color.FromArgb(37, 99, 235),
            Color.FromArgb(8, 35, 63),
            Color.FromArgb(56, 189, 248),
            Color.FromArgb(16, 185, 129),
            Color.FromArgb(245, 158, 11),
            Color.FromArgb(244, 63, 94),
            Color.FromArgb(139, 92, 246),
            Color.FromArgb(14, 165, 233)
        }

        Public Shared Function Generar(modelo As GraficaExportModelo) As Byte()
            If modelo Is Nothing OrElse modelo.Valores Is Nothing OrElse modelo.Valores.Length = 0 Then
                Dim titulo = If(modelo IsNot Nothing AndAlso Not String.IsNullOrEmpty(modelo.Titulo), modelo.Titulo, "Gráfica")
                Return Vacio(titulo, "Sin datos disponibles para el período")
            End If

            Select Case (modelo.Tipo & "").ToLowerInvariant()
                Case "barras"
                    Return Barras(modelo)
                Case "donut"
                    Return Donut(modelo)
                Case "barras_h"
                    Return BarrasHorizontales(modelo)
                Case Else
                    Return Linea(modelo)
            End Select
        End Function

        Public Shared Function Vacio(titulo As String, mensaje As String) As Byte()
            Const ancho As Integer = 760
            Const alto As Integer = 300
            Using bmp As New Bitmap(ancho, alto, PixelFormat.Format32bppArgb)
                Using g = Graphics.FromImage(bmp)
                    g.SmoothingMode = SmoothingMode.AntiAlias
                    g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit
                    g.Clear(ColorFondo)
                    Using borde As New Pen(Color.FromArgb(226, 232, 240), 1)
                        g.DrawRectangle(borde, 0, 0, ancho - 1, alto - 1)
                    End Using
                    Using fTitulo As New Font("Segoe UI", 14, FontStyle.Bold)
                        Dim sz = g.MeasureString(titulo, fTitulo)
                        g.DrawString(titulo, fTitulo, New SolidBrush(ColorTitulo), (ancho - sz.Width) / 2.0F, alto / 2.0F - 40)
                    End Using
                    Using fMsg As New Font("Segoe UI", 11, FontStyle.Regular)
                        Dim sz = g.MeasureString(mensaje, fMsg)
                        g.DrawString(mensaje, fMsg, New SolidBrush(ColorSubtitulo), (ancho - sz.Width) / 2.0F, alto / 2.0F + 5)
                    End Using
                End Using
                Return ABytes(bmp)
            End Using
        End Function

        Private Shared Function Linea(modelo As GraficaExportModelo) As Byte()
            Const ancho As Integer = 760
            Const alto As Integer = 320
            Dim padIzq As Integer = 64
            Dim padDer As Integer = 24
            Dim padSup As Integer = 56
            Dim padInf As Integer = 48

            Using bmp As New Bitmap(ancho, alto, PixelFormat.Format32bppArgb)
                Using g = Graphics.FromImage(bmp)
                    g.SmoothingMode = SmoothingMode.AntiAlias
                    g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit
                    g.Clear(ColorFondo)
                    DibujarMarco(g, ancho, alto, modelo)

                    Dim valores = modelo.Valores
                    Dim etiquetas = modelo.Etiquetas
                    Dim maximo = valores.Max()
                    If maximo <= 0 Then maximo = 1
                    maximo = maximo * 1.15D
                    Dim minimo As Decimal = 0
                    Dim areaW = ancho - padIzq - padDer
                    Dim areaH = alto - padSup - padInf

                    Using fEje As New Font("Segoe UI", 9)
                        For i = 0 To 4
                            Dim y = padSup + (areaH * i / 4.0F)
                            Using pen As New Pen(ColorGrid, 1)
                                g.DrawLine(pen, padIzq, y, ancho - padDer, y)
                            End Using
                            Dim val = maximo - (maximo - minimo) * i / 4.0D
                            Dim texto = FormatoCompacto(val)
                            Dim sz = g.MeasureString(texto, fEje)
                            g.DrawString(texto, fEje, New SolidBrush(ColorEje), padIzq - sz.Width - 8, y - sz.Height / 2)
                        Next

                        Dim promedio = valores.Average()
                        Dim yProm = padSup + areaH - CSng((promedio - minimo) / (maximo - minimo) * areaH)
                        Using penProm As New Pen(ColorPromedio, 1.5F)
                            penProm.DashStyle = DashStyle.Dash
                            g.DrawLine(penProm, padIzq, yProm, ancho - padDer, yProm)
                        End Using

                        Dim puntos As New List(Of PointF)()
                        For i = 0 To valores.Length - 1
                            Dim x = padIzq + If(valores.Length = 1, areaW / 2.0F, areaW * i / CSng(valores.Length - 1))
                            Dim y = padSup + areaH - CSng((valores(i) - minimo) / (maximo - minimo) * areaH)
                            puntos.Add(New PointF(x, y))
                        Next

                        If puntos.Count > 1 Then
                            Dim region As New GraphicsPath()
                            region.AddLine(puntos(0).X, padSup + areaH, puntos(0).X, puntos(0).Y)
                            For i = 1 To puntos.Count - 1
                                region.AddLine(puntos(i - 1), puntos(i))
                            Next
                            region.AddLine(puntos(puntos.Count - 1).X, puntos(puntos.Count - 1).Y, puntos(puntos.Count - 1).X, padSup + areaH)
                            region.CloseFigure()
                            Using brush As New SolidBrush(ColorRelleno)
                                g.FillPath(brush, region)
                            End Using
                            Using pen As New Pen(ColorLinea, 2.5F)
                                pen.StartCap = LineCap.Round
                                pen.EndCap = LineCap.Round
                                g.DrawLines(pen, puntos.ToArray())
                            End Using
                        End If

                        For Each p In puntos
                            Using brush As New SolidBrush(ColorFondo)
                                g.FillEllipse(brush, p.X - 3.5F, p.Y - 3.5F, 7, 7)
                            End Using
                            Using pen As New Pen(ColorLinea, 2)
                                g.DrawEllipse(pen, p.X - 3.5F, p.Y - 3.5F, 7, 7)
                            End Using
                        Next

                        Dim paso = Math.Max(1, CInt(Math.Ceiling(etiquetas.Length / 6.0)))
                        For i = 0 To etiquetas.Length - 1 Step paso
                            Dim x = padIzq + If(etiquetas.Length = 1, areaW / 2.0F, areaW * i / CSng(etiquetas.Length - 1))
                            Dim texto = etiquetas(i)
                            Dim sz = g.MeasureString(texto, fEje)
                            Dim fx = Math.Max(padIzq, Math.Min(ancho - padDer - sz.Width, x - sz.Width / 2))
                            g.DrawString(texto, fEje, New SolidBrush(ColorEje), fx, alto - padInf + 12)
                        Next
                    End Using
                End Using
                Return ABytes(bmp)
            End Using
        End Function

        Private Shared Function Barras(modelo As GraficaExportModelo) As Byte()
            Const ancho As Integer = 760
            Const alto As Integer = 320
            Dim padIzq As Integer = 64
            Dim padDer As Integer = 24
            Dim padSup As Integer = 56
            Dim padInf As Integer = 52

            Using bmp As New Bitmap(ancho, alto, PixelFormat.Format32bppArgb)
                Using g = Graphics.FromImage(bmp)
                    g.SmoothingMode = SmoothingMode.AntiAlias
                    g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit
                    g.Clear(ColorFondo)
                    DibujarMarco(g, ancho, alto, modelo)

                    Dim valores = modelo.Valores
                    Dim etiquetas = modelo.Etiquetas
                    Dim maximo = valores.Max()
                    If maximo <= 0 Then maximo = 1
                    Dim areaW = ancho - padIzq - padDer
                    Dim areaH = alto - padSup - padInf
                    Dim n = valores.Length
                    Dim espacio = areaW / CSng(n)
                    Dim anchoBarra = Math.Min(48, espacio * 0.55F)

                    Using fEje As New Font("Segoe UI", 9)
                        For i = 0 To 4
                            Dim y = padSup + (areaH * i / 4.0F)
                            Using pen As New Pen(ColorGrid, 1)
                                g.DrawLine(pen, padIzq, y, ancho - padDer, y)
                            End Using
                            Dim val = maximo * (4 - i) / 4.0D
                            Dim texto = FormatoCompacto(val)
                            Dim sz = g.MeasureString(texto, fEje)
                            g.DrawString(texto, fEje, New SolidBrush(ColorEje), padIzq - sz.Width - 8, y - sz.Height / 2)
                        Next

                        For i = 0 To n - 1
                            Dim xCentro = padIzq + espacio * i + espacio / 2.0F
                            Dim h = CSng(valores(i) / maximo * areaH)
                            Dim y = padSup + areaH - h
                            Dim rect As New RectangleF(xCentro - anchoBarra / 2, y, anchoBarra, Math.Max(h, 1))
                            Using brush As New LinearGradientBrush(rect, Paleta(i Mod Paleta.Length), Color.FromArgb(8, 35, 63), LinearGradientMode.Vertical)
                                g.FillRectangle(brush, rect)
                            End Using

                            Dim vt = FormatoCompacto(valores(i))
                            Dim szv = g.MeasureString(vt, fEje)
                            g.DrawString(vt, fEje, New SolidBrush(ColorTexto), xCentro - szv.Width / 2, y - szv.Height - 4)

                            Dim etiqueta = etiquetas(i)
                            Dim sz = g.MeasureString(etiqueta, fEje)
                            Dim fx = Math.Max(padIzq, Math.Min(ancho - padDer - sz.Width, xCentro - sz.Width / 2))
                            g.DrawString(etiqueta, fEje, New SolidBrush(ColorEje), fx, alto - padInf + 14)
                        Next
                    End Using
                End Using
                Return ABytes(bmp)
            End Using
        End Function

        Private Shared Function BarrasHorizontales(modelo As GraficaExportModelo) As Byte()
            Const ancho As Integer = 760
            Dim n = Math.Max(1, modelo.Valores.Length)
            Const padSup As Integer = 56
            Dim alto = padSup + 36 + n * 36
            Dim padIzq As Integer = 200
            Dim padDer As Integer = 80

            Using bmp As New Bitmap(ancho, alto, PixelFormat.Format32bppArgb)
                Using g = Graphics.FromImage(bmp)
                    g.SmoothingMode = SmoothingMode.AntiAlias
                    g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit
                    g.Clear(ColorFondo)
                    DibujarMarco(g, ancho, alto, modelo)

                    Dim valores = modelo.Valores
                    Dim etiquetas = modelo.Etiquetas
                    Dim maximo = valores.Max()
                    If maximo <= 0 Then maximo = 1
                    Dim areaW = ancho - padIzq - padDer

                    Using fEje As New Font("Segoe UI", 10)
                        For i = 0 To valores.Length - 1
                            Dim y = padSup + 8 + i * 36
                            Dim w = CSng(valores(i) / maximo * areaW)
                            Dim rect As New RectangleF(padIzq, y, Math.Max(w, 2), 22)
                            Using brush As New LinearGradientBrush(rect, Paleta(i Mod Paleta.Length), Color.FromArgb(37, 99, 235), LinearGradientMode.Horizontal)
                                g.FillRectangle(brush, rect)
                            End Using
                            Dim sz = g.MeasureString(etiquetas(i), fEje)
                            g.DrawString(etiquetas(i), fEje, New SolidBrush(ColorTexto), padIzq - sz.Width - 10, y + 1)
                            Dim vt = FormatoCompacto(valores(i))
                            g.DrawString(vt, fEje, New SolidBrush(ColorTexto), rect.Right + 8, y + 1)
                        Next
                    End Using
                End Using
                Return ABytes(bmp)
            End Using
        End Function

        Private Shared Function Donut(modelo As GraficaExportModelo) As Byte()
            Const ancho As Integer = 760
            Const alto As Integer = 320

            Using bmp As New Bitmap(ancho, alto, PixelFormat.Format32bppArgb)
                Using g = Graphics.FromImage(bmp)
                    g.SmoothingMode = SmoothingMode.AntiAlias
                    g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.ClearTypeGridFit
                    g.Clear(ColorFondo)
                    DibujarMarco(g, ancho, alto, modelo)

                    Dim valores = modelo.Valores
                    Dim etiquetas = modelo.Etiquetas
                    Dim total = valores.Sum()
                    If total <= 0 Then total = 1

                    Dim cx = 210.0F
                    Dim cy = alto / 2.0F + 10
                    Dim radio = 95.0F
                    Dim grosor = 34.0F

                    Dim angulo = -90.0F
                    For i = 0 To valores.Length - 1
                        Dim sweep = CSng(valores(i) / total * 360.0F)
                        Using brush As New SolidBrush(Paleta(i Mod Paleta.Length))
                            Using pen As New Pen(brush, grosor)
                                pen.StartCap = LineCap.Flat
                                pen.EndCap = LineCap.Flat
                                Using path As New GraphicsPath()
                                    path.AddArc(cx - radio, cy - radio, radio * 2, radio * 2, angulo, sweep)
                                End Using
                                Dim rect As New RectangleF(cx - radio, cy - radio, radio * 2, radio * 2)
                                Using pen2 As New Pen(Paleta(i Mod Paleta.Length), grosor)
                                    g.DrawArc(pen2, rect, angulo, Math.Max(sweep, 0.5F))
                                End Using
                            End Using
                        End Using
                        angulo += sweep
                    Next

                    Using fCentro As New Font("Segoe UI", 18, FontStyle.Bold)
                        Dim pct = valores(0) / total * 100.0D
                        Dim texto = pct.ToString("N1") & "%"
                        Dim sz = g.MeasureString(texto, fCentro)
                        g.DrawString(texto, fCentro, New SolidBrush(Color.FromArgb(8, 35, 63)), cx - sz.Width / 2, cy - sz.Height / 2 - 8)
                    End Using
                    Using fSub As New Font("Segoe UI", 9)
                        Dim sz = g.MeasureString(etiquetas(0), fSub)
                        g.DrawString(etiquetas(0), fSub, New SolidBrush(ColorSubtitulo), cx - sz.Width / 2, cy + 16)
                    End Using

                    Dim lx = 400.0F
                    Dim ly = alto / 2.0F - valores.Length * 14 + 10
                    Using fLey As New Font("Segoe UI", 11)
                        For i = 0 To valores.Length - 1
                            Dim y = ly + i * 28
                            Using brush As New SolidBrush(Paleta(i Mod Paleta.Length))
                                g.FillRectangle(brush, lx, y + 3, 14, 14)
                            End Using
                            Dim pct = valores(i) / total * 100.0D
                            Dim texto = String.Format("{0}  ·  {1}  ({2}%)", etiquetas(i), FormatoCompacto(valores(i)), pct.ToString("N1"))
                            g.DrawString(texto, fLey, New SolidBrush(ColorTexto), lx + 24, y)
                        Next
                    End Using
                End Using
                Return ABytes(bmp)
            End Using
        End Function

        Private Shared Sub DibujarMarco(g As Graphics, ancho As Integer, alto As Integer, modelo As GraficaExportModelo)
            Using fTitulo As New Font("Segoe UI", 13, FontStyle.Bold)
                g.DrawString(modelo.Titulo, fTitulo, New SolidBrush(ColorTitulo), 24, 14)
            End Using
            If Not String.IsNullOrEmpty(modelo.Subtitulo) Then
                Using fSub As New Font("Segoe UI", 9)
                    g.DrawString(modelo.Subtitulo, fSub, New SolidBrush(ColorSubtitulo), 24, 36)
                End Using
            End If
            Using pen As New Pen(ColorLinea, 3)
                g.DrawLine(pen, 24, 50, 72, 50)
            End Using
            Using pen As New Pen(Color.FromArgb(226, 232, 240), 1)
                g.DrawRectangle(pen, 0, 0, ancho - 1, alto - 1)
            End Using
        End Sub

        Private Shared Function FormatoCompacto(valor As Decimal) As String
            Dim abs = Math.Abs(valor)
            If abs >= 1000000D Then Return (valor / 1000000D).ToString("N1") & "M"
            If abs >= 1000D Then Return (valor / 1000D).ToString("N1") & "k"
            If valor = Math.Truncate(valor) AndAlso abs < 1000D Then Return valor.ToString("N0")
            Return valor.ToString("N2")
        End Function

        Private Shared Function ABytes(bmp As Bitmap) As Byte()
            Using ms As New MemoryStream()
                bmp.Save(ms, ImageFormat.Png)
                Return ms.ToArray()
            End Using
        End Function
    End Class
End Namespace
