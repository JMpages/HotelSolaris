"""Casos de Jonathan Briceño para CU-02: Crear reserva."""

from datetime import date, timedelta
from decimal import Decimal

import pytest

from db.database import (
	count_reservations_by_observation,
	fetch_one,
	find_reservation_by_observation,
)
from pages.crear_reserva_page import CrearReservaPage


pytestmark = [
	pytest.mark.cu02_crear_reserva,
	pytest.mark.persona_jonathanb,
	pytest.mark.ciclo1,
	pytest.mark.ciclo2,
]


def _room(room_number: str) -> dict:
	"""Obtiene los datos actuales de una habitación activa de la fixture."""
	room = fetch_one(
		"SELECT id_habitacion, capacidad, precio_noche, id_estado_habitacion "
		"FROM habitaciones WHERE numero_habitacion = %s AND activo = 1",
		(room_number,),
	)
	assert room is not None, f"No se encontró la habitación de prueba {room_number}."
	return room


def _reservation_form(
	driver,
	app_url: str,
	case_id: str,
	room_number: str,
	guests: str,
	*,
	check_in_offset: int = 20,
	check_out_offset: int = 21,
) -> tuple[CrearReservaPage, str]:
	"""Abre el formulario con datos válidos y un identificador de observación único."""
	room = _room(room_number)
	observation = f"AUTO-TEST-JB-{case_id}"
	page = CrearReservaPage(driver, app_url)
	page.load()
	page.select_client("1")
	page.select_room(str(room["id_habitacion"]))
	page.set_dates(
		date.today() + timedelta(days=check_in_offset),
		date.today() + timedelta(days=check_out_offset),
	)
	page.set_guests(guests)
	page.set_discount("0")
	page.set_observations(observation)
	return page, observation


def _assert_reservation_saved(page: CrearReservaPage, observation: str) -> dict:
	"""Confirma el guardado en la interfaz y exactamente una fila en MySQL."""
	page.save()
	assert page.is_on_reservations_page(), page.error_message()
	reservation = find_reservation_by_observation(observation)
	assert reservation is not None, "La reserva aprobada no se encontró en la base de pruebas."
	assert count_reservations_by_observation(observation) == 1
	return reservation


def _assert_reservation_rejected(
	page: CrearReservaPage,
	observation: str,
	expected_message: str,
) -> None:
	"""Confirma el mensaje esperado y que la reserva rechazada no se persistió."""
	page.save()
	assert expected_message.lower() in page.error_message().lower()
	assert find_reservation_by_observation(observation) is None


def test_tc_res_21_un_huesped(login_recepcion, bd_limpia, app_url):
	"""TC-RES-21: permite un huésped en una habitación con capacidad disponible."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-21", "101", "1")

	reservation = _assert_reservation_saved(page, observation)
	assert reservation["cantidad_huespedes"] == 1
	assert Decimal(reservation["subtotal"]) == Decimal("45.00")


def test_tc_res_22_huespedes_igual_a_capacidad(login_recepcion, bd_limpia, app_url):
	"""TC-RES-22: acepta exactamente la capacidad sin recargo adicional."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-22", "201", "4")

	reservation = _assert_reservation_saved(page, observation)
	assert reservation["cantidad_huespedes"] == 4
	assert Decimal(reservation["subtotal"]) == Decimal("120.00")


def test_tc_res_23_un_huesped_extra_muestra_recargo(login_recepcion, bd_limpia, app_url):
	"""TC-RES-23: calcula y persiste el recargo del huésped extra."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-23", "201", "5")

	assert page.summary("resSubtotal") == "$130.00"
	assert "cargo adicional de $10.00" in page.guest_hint_text()
	reservation = _assert_reservation_saved(page, observation)
	assert reservation["cantidad_huespedes"] == 5
	assert Decimal(reservation["subtotal"]) == Decimal("130.00")
	assert Decimal(reservation["impuestos"]) == Decimal("9.10")
	assert Decimal(reservation["total"]) == Decimal("139.10")


def test_tc_res_24_dos_huespedes_extra_durante_dos_noches(
	login_recepcion, bd_limpia, app_url
):
	"""TC-RES-24: calcula dos huéspedes extra durante una estadía de dos noches."""
	page, observation = _reservation_form(
		login_recepcion,
		app_url,
		"TC-RES-24",
		"201",
		"6",
		check_out_offset=22,
	)

	assert page.summary("resSubtotal") == "$280.00"
	assert "cargo adicional de $40.00" in page.guest_hint_text()
	reservation = _assert_reservation_saved(page, observation)
	assert reservation["cantidad_huespedes"] == 6
	assert Decimal(reservation["subtotal"]) == Decimal("280.00")
	assert Decimal(reservation["impuestos"]) == Decimal("19.60")
	assert Decimal(reservation["total"]) == Decimal("299.60")


def test_tc_res_25_supera_capacidad_mas_dos_extras(login_recepcion, bd_limpia, app_url):
	"""TC-RES-25: rechaza superar el límite de dos huéspedes adicionales."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-25", "201", "7")

	_assert_reservation_rejected(page, observation, "supera la capacidad")


def test_tc_res_26_cero_huespedes(login_recepcion, bd_limpia, app_url):
	"""TC-RES-26: rechaza cero huéspedes."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-26", "201", "0")

	_assert_reservation_rejected(page, observation, "mayor que cero")


def test_tc_res_27_texto_en_cantidad_de_huespedes(login_recepcion, bd_limpia, app_url):
	"""TC-RES-27: verifica que el input numérico descarte texto y no guarde."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-27", "201", "abc")

	assert page.value(page.guests) == ""
	page.save()
	assert page.required_summary_text() == "Todos los campos son obligatorios."
	assert find_reservation_by_observation(observation) is None


def test_tc_res_28_habitacion_ocupada(login_recepcion, bd_limpia, app_url):
	"""TC-RES-28: rechaza una habitación que está ocupada."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-28", "202", "1")

	_assert_reservation_rejected(page, observation, "habitación ocupada")


def test_tc_res_29_habitacion_en_mantenimiento(login_recepcion, bd_limpia, app_url):
	"""TC-RES-29: rechaza una habitación en mantenimiento."""
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-29", "301", "1")

	_assert_reservation_rejected(page, observation, "mantenimiento")


def test_tc_res_30_reserva_solapada_es_rechazada(login_recepcion, bd_limpia, app_url):
	"""TC-RES-30: impide una reserva que solapa la reserva activa de la fixture."""
	page, observation = _reservation_form(
		login_recepcion,
		app_url,
		"TC-RES-30",
		"101",
		"1",
		check_in_offset=11,
		check_out_offset=13,
	)

	_assert_reservation_rejected(page, observation, "reserva activa en ese rango de fechas")
