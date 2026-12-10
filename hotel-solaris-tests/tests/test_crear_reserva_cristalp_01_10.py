"""Casos TC-RES-01 a TC-RES-10: datos del formulario y observaciones.

Responsable: Cristal Pinilla.
Estos son marcadores de trabajo, no pruebas implementadas; el skip evita que
se reporten falsos aprobados hasta que exista una automatización real.
"""

import pytest


pytestmark = [
	pytest.mark.cu02_crear_reserva,
	pytest.mark.persona_cristalp,
	pytest.mark.ciclo1,
]

@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_01_crear_reserva_valida(login_recepcion, bd_limpia):
	"""TC-RES-01: flujo válido de creación de reserva."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_02_cliente_sin_seleccionar(login_recepcion, bd_limpia):
	"""TC-RES-02: valida que el cliente sea obligatorio."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_03_habitacion_sin_seleccionar(login_recepcion, bd_limpia):
	"""TC-RES-03: valida que la habitación sea obligatoria."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_04_falta_fecha_salida(login_recepcion, bd_limpia):
	"""TC-RES-04: rechaza el formulario sin fecha de salida."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_05_huespedes_vacios(login_recepcion, bd_limpia):
	"""TC-RES-05: valida que la cantidad de huéspedes no esté vacía."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_06_descuento_vacio(login_recepcion, bd_limpia):
	"""TC-RES-06: valida que el descuento tenga un valor numérico."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_07_observaciones_vacias(login_recepcion, bd_limpia):
	"""TC-RES-07: requiere observaciones no vacías."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_08_observaciones_con_espacios(login_recepcion, bd_limpia):
	"""TC-RES-08: trata observaciones compuestas por espacios como vacías."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_09_observaciones_200_caracteres(login_recepcion, bd_limpia):
	"""TC-RES-09: acepta el límite permitido de 200 caracteres."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_10_observaciones_201_caracteres(login_recepcion, bd_limpia):
	"""TC-RES-10: impide guardar observaciones que superan el límite."""
	pass
