Imports System.Globalization
Imports System.Text.RegularExpressions

Public NotInheritable Class ValidacionCampos
    Private Sub New()
    End Sub

    Private Shared ReadOnly LetrasRegex As New Regex("^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]+$", RegexOptions.Compiled)
    Private Shared ReadOnly TelefonoRegex As New Regex("^\d{4}-\d{4}$", RegexOptions.Compiled)
    Private Shared ReadOnly CorreoRegex As New Regex("^[A-Za-z0-9.]+@[A-Za-z0-9.]+$", RegexOptions.Compiled)
    Private Shared ReadOnly NumeroConComaRegex As New Regex("^(\d{1,3}(,\d{3})?|\d{1,5}(\.\d{1,2})?)$", RegexOptions.Compiled)
    Private Shared ReadOnly DecimalCortoRegex As New Regex("^\d{1,2}(\.\d{1,2})?$", RegexOptions.Compiled)

    Public Shared Sub Requerido(valor As String, campo As String)
        If String.IsNullOrWhiteSpace(valor) Then
            Throw New Exception("Debe ingresar " & campo & ".")
        End If
    End Sub

    Public Shared Sub SoloLetras(valor As String, campo As String, maximo As Integer)
        Requerido(valor, campo)
        If valor.Trim().Length > maximo OrElse Not LetrasRegex.IsMatch(valor.Trim()) Then
            Throw New Exception(campo & " solo permite letras y máximo " & maximo & " caracteres.")
        End If
    End Sub

    Public Shared Sub LongitudMaxima(valor As String, campo As String, maximo As Integer)
        If Not String.IsNullOrEmpty(valor) AndAlso valor.Trim().Length > maximo Then
            Throw New Exception(campo & " permite máximo " & maximo & " caracteres.")
        End If
    End Sub

    Public Shared Sub Telefono(valor As String)
        Requerido(valor, "teléfono")
        If Not TelefonoRegex.IsMatch(valor.Trim()) Then
            Throw New Exception("El teléfono debe tener el formato 0000-0000.")
        End If
    End Sub

    Public Shared Sub Correo(valor As String, Optional requerido As Boolean = True)
        If String.IsNullOrWhiteSpace(valor) Then
            If requerido Then Throw New Exception("Debe ingresar correo electrónico.")
            Return
        End If

        If valor.Trim().Length > 65 OrElse Not CorreoRegex.IsMatch(valor.Trim()) Then
            Throw New Exception("El correo solo permite letras, números, punto y @, con máximo 65 caracteres.")
        End If
    End Sub

    Public Shared Function EnteroCorto(valor As String, campo As String, maximo As Integer) As Integer
        Requerido(valor, campo)
        If valor.Trim().Length > maximo OrElse Not Regex.IsMatch(valor.Trim(), "^\d+$") Then
            Throw New Exception(campo & " solo permite números y máximo " & maximo & " caracteres.")
        End If
        Return Convert.ToInt32(valor.Trim())
    End Function

    Public Shared Function EnteroSinLimite(valor As String, campo As String) As Integer
        Requerido(valor, campo)
        If Not Regex.IsMatch(valor.Trim(), "^\d+$") Then
            Throw New Exception(campo & " solo permite números.")
        End If
        Return Convert.ToInt32(valor.Trim())
    End Function

    Public Shared Function PrecioConComa(valor As String, campo As String) As Decimal
        Requerido(valor, campo)
        If valor.Trim().Length > 7 OrElse Not NumeroConComaRegex.IsMatch(valor.Trim()) Then
            Throw New Exception(campo & " solo permite números y coma, con máximo 7 caracteres.")
        End If
        Return Decimal.Parse(valor.Trim().Replace(",", ""), CultureInfo.InvariantCulture)
    End Function

    Public Shared Function DecimalCorto(valor As String, campo As String) As Decimal
        Requerido(valor, campo)
        If valor.Trim().Length > 5 OrElse Not DecimalCortoRegex.IsMatch(valor.Trim()) Then
            Throw New Exception(campo & " debe tener máximo 5 caracteres, por ejemplo 00.00.")
        End If
        Return Decimal.Parse(valor.Trim(), CultureInfo.InvariantCulture)
    End Function

    Public Shared Function DecimalLimitado(valor As String, campo As String, maxEnteros As Integer, maxDecimales As Integer) As Decimal
        Requerido(valor, campo)
        Dim patron = "^\d{1," & maxEnteros & "}(\.\d{1," & maxDecimales & "})?$"
        If Not Regex.IsMatch(valor.Trim(), patron) Then
            Throw New Exception(campo & " solo permite números y punto, con máximo " & maxEnteros & " enteros y " & maxDecimales & " decimales.")
        End If
        Return Decimal.Parse(valor.Trim(), CultureInfo.InvariantCulture)
    End Function

    Public Shared Function DecimalSinLimite(valor As String, campo As String, maxDecimales As Integer) As Decimal
        Requerido(valor, campo)
        Dim patron = "^\d+(\.\d{1," & maxDecimales & "})?$"
        If Not Regex.IsMatch(valor.Trim(), patron) Then
            Throw New Exception(campo & " solo permite números y punto, con máximo " & maxDecimales & " decimales.")
        End If
        Return Decimal.Parse(valor.Trim(), CultureInfo.InvariantCulture)
    End Function
End Class
