"""Casos TC-RES-11 a TC-RES-20: fechas y duración de la estadía.

Responsable: Jose Matos.
Los escenarios se implementarán con Page Objects en una fase posterior.
"""

import pytest


pytestmark = [pytest.mark.persona_josem, pytest.mark.ciclo1]

@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_11_entrada_hoy_salida_manana(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_12_fecha_entrada_pasada(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_13_entrada_y_salida_mismo_dia(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_14_salida_anterior_a_entrada(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_15_estadia_dos_noches(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_16_estadia_varias_noches(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_17_rango_cruza_fin_de_mes(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_18_rango_ano_bisiesto(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_19_cancelar_seleccion_fechas(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jose Matos")
def test_tc_res_20_guardar_sin_rango_completo(login_recepcion, bd_limpia):
	pass
