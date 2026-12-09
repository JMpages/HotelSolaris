Imports System.Configuration
Imports MySql.Data.MySqlClient

Public Class ConexionDB
    Public Shared Function CrearConexion() As MySqlConnection
        Dim configurada = ConfigurationManager.ConnectionStrings("HotelSolarisConnectionString")
        If configurada Is Nothing OrElse String.IsNullOrWhiteSpace(configurada.ConnectionString) Then
            Throw New InvalidOperationException("No se encontró la cadena de conexión 'HotelSolarisConnectionString' en la configuración.")
        End If
        Return New MySqlConnection(configurada.ConnectionString)
    End Function
End Class
