"""Casos TC-RES-01 a TC-RES-10: datos del formulario y observaciones.

Responsable: Cristal Pinilla.
Los escenarios se implementarán con Page Objects en una fase posterior.
"""

import pytest


pytestmark = [pytest.mark.persona_cristalp, pytest.mark.ciclo1]

@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_01_crear_reserva_valida(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_02_cliente_sin_seleccionar(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_03_habitacion_sin_seleccionar(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_04_falta_fecha_salida(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_05_huespedes_vacios(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_06_descuento_vacio(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_07_observaciones_vacias(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_08_observaciones_con_espacios(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_09_observaciones_200_caracteres(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Cristal Pinilla")
def test_tc_res_10_observaciones_201_caracteres(login_recepcion, bd_limpia):
	pass
