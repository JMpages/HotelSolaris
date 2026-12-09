"""Casos TC-RES-31 a TC-RES-40: descuentos, estados y servicios.

Responsable: Kelvin Atencio.
Los escenarios se implementarán con Page Objects en una fase posterior.
"""

import pytest


pytestmark = [pytest.mark.persona_kelvina, pytest.mark.ciclo1]

@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_31_descuento_cero(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_32_descuento_uno(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_33_descuento_99(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_34_descuento_no_numerico(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_35_estado_pendiente(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_36_estado_confirmada(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_37_estado_cancelada(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_38_estado_en_curso(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_39_estado_finalizada(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Kelvin Atencio")
def test_tc_res_40_dos_servicios_activos(login_recepcion, bd_limpia):
	pass
