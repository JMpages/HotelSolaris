Imports HotelSolaris.Datos
Imports HotelSolaris.Entidades
Imports HotelSolaris.Utilidades
Imports System.Data

Public Class ClienteService
    Private ReadOnly _clienteRepositorio As ClienteRepositorio
    Private ReadOnly _auditoriaService As AuditoriaService

    Public Sub New()
        Me.New(New ClienteRepositorio(), New AuditoriaService())
    End Sub

    Public Sub New(clienteRepositorio As ClienteRepositorio)
        Me.New(clienteRepositorio, New AuditoriaService())
    End Sub

    Public Sub New(clienteRepositorio As ClienteRepositorio, auditoriaService As AuditoriaService)
        _clienteRepositorio = clienteRepositorio
        _auditoriaService = auditoriaService
    End Sub

    Public Function ObtenerClientes() As List(Of Cliente)
        Return _clienteRepositorio.ObtenerTodos()
    End Function

    Public Function ObtenerIdsHospedadosHoy() As HashSet(Of Integer)
        Return _clienteRepositorio.ObtenerIdsHospedadosHoy()
    End Function

    Public Function ObtenerPaises() As DataTable
        Return _clienteRepositorio.ObtenerPaises()
    End Function

    Public Function ObtenerClientePorId(idCliente As Integer) As Cliente
        If idCliente <= 0 Then
            Throw New ValidacionException("Debe seleccionar un cliente valido.")
        End If

        Return _clienteRepositorio.ObtenerPorId(idCliente)
    End Function

    Public Function RegistrarCliente(cliente As Cliente, Optional idUsuario As Integer = 0) As Integer
        ValidarCliente(cliente)
        cliente.Activo = True
        Dim idCliente = _clienteRepositorio.Insertar(cliente)
        If idUsuario > 0 Then
            _auditoriaService.Registrar(idUsuario, "Registrar cliente", "clientes", idCliente, "Cliente creado: " & cliente.NombreCompleto & ".")
        End If
        Return idCliente
    End Function

    Public Sub ActualizarCliente(cliente As Cliente, Optional idUsuario As Integer = 0)
        If cliente Is Nothing OrElse cliente.IdCliente <= 0 Then
            Throw New ValidacionException("Debe seleccionar un cliente valido para actualizar.")
        End If

        ValidarCliente(cliente)
        _clienteRepositorio.Actualizar(cliente)
        If idUsuario > 0 Then
            _auditoriaService.Registrar(idUsuario, "Actualizar cliente", "clientes", cliente.IdCliente, "Cliente actualizado: " & cliente.NombreCompleto & ".")
        End If
    End Sub

    Public Sub EliminarCliente(idCliente As Integer, Optional idUsuario As Integer = 0)
        If idCliente <= 0 Then
            Throw New ValidacionException("Debe seleccionar un cliente valido para eliminar.")
        End If

        _clienteRepositorio.Eliminar(idCliente)
        If idUsuario > 0 Then
            _auditoriaService.Registrar(idUsuario, "Eliminar cliente", "clientes", idCliente, "Cliente marcado como inactivo.")
        End If
    End Sub

    Private Shared Sub ValidarCliente(cliente As Cliente)
        If cliente Is Nothing Then
            Throw New ValidacionException("Los datos del cliente son obligatorios.")
        End If

        If String.IsNullOrWhiteSpace(cliente.Nombre) Then
            Throw New ValidacionException("El nombre del cliente es obligatorio.")
        End If

        If String.IsNullOrWhiteSpace(cliente.Apellido) Then
            Throw New ValidacionException("El apellido del cliente es obligatorio.")
        End If

        If String.IsNullOrWhiteSpace(cliente.DocumentoIdentidad) Then
            Throw New ValidacionException("El documento de identidad es obligatorio.")
        End If

        If Not RegexValidator.EsCorreoValido(cliente.CorreoElectronico) Then
            Throw New ValidacionException("El correo electronico no tiene un formato valido.")
        End If

        If Not RegexValidator.EsTelefonoValido(cliente.Telefono) Then
            Throw New ValidacionException("El telefono no tiene un formato valido.")
        End If
    End Sub
End Class
