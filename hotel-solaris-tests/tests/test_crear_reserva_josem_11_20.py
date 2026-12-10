"""Casos TC-RES-11 a TC-RES-20: fechas y duración de la estadía.

Responsable: Jose Matos.
Estos son marcadores de trabajo, no pruebas implementadas; el skip evita que
se reporten falsos aprobados hasta que exista una automatización real.
"""

import pytest


pytestmark = [
	pytest.mark.cu02_crear_reserva,
	pytest.mark.persona_josem,
	pytest.mark.ciclo1,
]

@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_11_entrada_hoy_salida_manana(login_recepcion, bd_limpia):
	"""TC-RES-11: acepta una noche desde hoy hasta mañana."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_12_fecha_entrada_pasada(login_recepcion, bd_limpia):
	"""TC-RES-12: impide seleccionar una fecha de entrada pasada."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_13_entrada_y_salida_mismo_dia(login_recepcion, bd_limpia):
	"""TC-RES-13: rechaza una estadía sin noches."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_14_salida_anterior_a_entrada(login_recepcion, bd_limpia):
	"""TC-RES-14: rechaza o corrige un rango invertido."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_15_estadia_dos_noches(login_recepcion, bd_limpia):
	"""TC-RES-15: calcula el subtotal para dos noches."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_16_estadia_varias_noches(login_recepcion, bd_limpia):
	"""TC-RES-16: calcula el subtotal para cinco noches."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_17_rango_cruza_fin_de_mes(login_recepcion, bd_limpia):
	"""TC-RES-17: calcula noches correctamente al cambiar de mes."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_18_rango_ano_bisiesto(login_recepcion, bd_limpia):
	"""TC-RES-18: calcula correctamente el rango del año bisiesto 2028."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_19_cancelar_seleccion_fechas(login_recepcion, bd_limpia):
	"""TC-RES-19: verifica la ruta alterna de cancelar el calendario."""
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_20_guardar_sin_rango_completo(login_recepcion, bd_limpia):
	"""TC-RES-20: impide guardar fechas sin aplicar un rango completo."""
	pass
