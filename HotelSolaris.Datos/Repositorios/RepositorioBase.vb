Imports MySql.Data.MySqlClient

Public MustInherit Class RepositorioBase
    Protected Function CrearConexion() As MySqlConnection
        Return ConexionDB.CrearConexion()
    End Function
End Class
