"""Casos TC-RES-31 a TC-RES-40: descuentos, estados y servicios.

Responsable: Kelvin Atencio.
Estos son marcadores de trabajo, no pruebas implementadas; el skip evita que
se reporten falsos aprobados hasta que exista una automatización real.
"""

import pytest


pytestmark = [
	pytest.mark.cu02_crear_reserva,
	pytest.mark.persona_kelvina,
	pytest.mark.ciclo1,
]

@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_31_descuento_cero(login_recepcion, bd_limpia):
	"""TC-RES-31: comprueba que un descuento de cero reste $0.00."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_32_descuento_uno(login_recepcion, bd_limpia):
	"""TC-RES-32: comprueba el cálculo del descuento mínimo de 1%."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_33_descuento_99(login_recepcion, bd_limpia):
	"""TC-RES-33: comprueba el descuento máximo de dos dígitos."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_34_descuento_no_numerico(login_recepcion, bd_limpia):
	"""TC-RES-34: rechaza letras o valores negativos en el descuento."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_35_estado_pendiente(login_recepcion, bd_limpia):
	"""TC-RES-35: guarda una reserva con estado Pendiente."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_36_estado_confirmada(login_recepcion, bd_limpia):
	"""TC-RES-36: guarda una reserva con estado Confirmada."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_37_estado_cancelada(login_recepcion, bd_limpia):
	"""TC-RES-37: verifica si se permite crear directamente Cancelada."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_38_estado_en_curso(login_recepcion, bd_limpia):
	"""TC-RES-38: impide iniciar una reserva directamente En curso."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_39_estado_finalizada(login_recepcion, bd_limpia):
	"""TC-RES-39: impide crear directamente una reserva Finalizada."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_40_dos_servicios_activos(login_recepcion, bd_limpia):
	"""TC-RES-40: verifica asociación e importe de dos servicios activos."""
	pass
