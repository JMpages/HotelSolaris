Public Class HashHelper
    Public Shared Function Generar(textoPlano As String) As String
        If String.IsNullOrWhiteSpace(textoPlano) Then
            Throw New ArgumentException("La contraseña no puede estar vacía.")
        End If

        Return BCrypt.Net.BCrypt.HashPassword(textoPlano)
    End Function

    Public Shared Function Verificar(textoPlano As String, hashGuardado As String) As Boolean
        If String.IsNullOrWhiteSpace(textoPlano) OrElse String.IsNullOrWhiteSpace(hashGuardado) Then
            Return False
        End If

        Try
            Return BCrypt.Net.BCrypt.Verify(textoPlano, hashGuardado)
        Catch ex As Exception
            Return False
        End Try
    End Function
End Class
