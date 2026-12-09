Imports HotelSolaris.Entidades

Public Interface IRepositorio(Of T As IEntidad)
    Function ObtenerTodos() As List(Of T)
    Function ObtenerPorId(id As Integer) As T
    Function Insertar(entidad As T) As Integer
    Sub Actualizar(entidad As T)
    Sub Eliminar(id As Integer)
End Interface
