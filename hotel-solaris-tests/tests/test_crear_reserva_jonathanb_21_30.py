"""Casos TC-RES-21 a TC-RES-30: huéspedes, capacidad y disponibilidad.

Responsable: Jonathan Briceño.
Los escenarios se implementarán con Page Objects en una fase posterior.
"""

import pytest


pytestmark = [pytest.mark.persona_jonathanb, pytest.mark.ciclo1]

@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_21_un_huesped(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_22_huespedes_igual_capacidad(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_23_un_huesped_extra(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_24_dos_huespedes_extra(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_25_excede_capacidad_maxima(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_26_cero_huespedes(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_27_texto_en_huespedes(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_28_habitacion_ocupada(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_29_habitacion_mantenimiento(login_recepcion, bd_limpia):
	pass


@pytest.mark.skip(reason="Pendiente de implementación por Jonathan Briceño")
def test_tc_res_30_reserva_solapada(login_recepcion, bd_limpia):
	pass
