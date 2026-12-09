Imports System.Text.RegularExpressions

Public Class RegexValidator
    Public Shared Function EsCorreoValido(correo As String) As Boolean
        If String.IsNullOrWhiteSpace(correo) Then
            Return True
        End If

        Return Regex.IsMatch(correo, "^[^@\s]+@[^@\s]+\.[^@\s]+$")
    End Function

    Public Shared Function EsTelefonoValido(telefono As String) As Boolean
        If String.IsNullOrWhiteSpace(telefono) Then
            Return True
        End If

        Return Regex.IsMatch(telefono, "^[0-9+()\-\s]{7,20}$")
    End Function
End Class
