"""Casos de Jonathan Briceño para CU-03: Registrar pago.

La suite comprueba resultados visibles y persistidos; no se mezcla con CU-02.
"""

from decimal import Decimal

import pytest

from db.database import connection, fetch_one, restore_database
from pages.registrar_pago_page import RegistrarPagoPage


pytestmark = [
	pytest.mark.cu03_registrar_pago,
	pytest.mark.persona_jonathanb,
	pytest.mark.ciclo1,
	pytest.mark.ciclo2,
]

RESERVATION_ID = 900001
BALANCE = Decimal("96.30")


def _payment_totals() -> dict:
	"""Devuelve el conteo e importe total de pagos de la reserva de prueba."""
	result = fetch_one(
		"SELECT COUNT(*) AS cantidad, COALESCE(SUM(monto), 0) AS total "
		"FROM pagos WHERE id_reserva = %s",
		(RESERVATION_ID,),
	)
	assert result is not None
	return result


def _balance() -> Decimal:
	"""Consulta el saldo calculado de la reserva de prueba."""
	result = fetch_one(
		"SELECT saldo_pendiente FROM vista_saldo_reservas WHERE id_reserva = %s",
		(RESERVATION_ID,),
	)
	assert result is not None
	return Decimal(str(result["saldo_pendiente"]))


def _assert_recorded_payment(
	page: RegistrarPagoPage,
	expected_amount: Decimal,
	expected_method: int,
	voucher_prefix: str,
	justification: str | None = None,
) -> dict:
	"""Comprueba el pago, su auditoría y el voucher visible en la página."""
	payment = fetch_one(
		"SELECT id_pago, monto, id_metodo_pago, id_usuario_registro, "
		"justificacion_excedente FROM pagos WHERE id_reserva = %s "
		"ORDER BY id_pago DESC LIMIT 1",
		(RESERVATION_ID,),
	)
	assert payment is not None
	assert Decimal(str(payment["monto"])) == expected_amount
	assert int(payment["id_metodo_pago"]) == expected_method
	assert int(payment["id_usuario_registro"]) > 0
	if justification is not None:
		assert payment["justificacion_excedente"] == justification

	audit = fetch_one(
		"SELECT id_usuario FROM auditoria WHERE accion = 'Registrar pago' "
		"AND tabla_afectada = 'pagos' AND id_registro_afectado = %s",
		(int(payment["id_pago"]),),
	)
	assert audit is not None
	assert int(audit["id_usuario"]) == int(payment["id_usuario_registro"])

	voucher = f"{voucher_prefix}-{payment['id_pago']}"
	assert voucher in page.message()
	assert voucher in page.voucher_values()
	return payment


def _payment(page: RegistrarPagoPage) -> None:
	"""Abre el formulario de pago y selecciona la reserva base de la fixture."""
	page.load()
	page.open_modal()
	page.select_reservation()


def _record_full_payment(method_id: int = 1) -> None:
	"""Prepara directamente una reserva sin saldo para probar el selector."""
	with connection() as conn:
		with conn.cursor() as cursor:
			cursor.execute(
				"INSERT INTO pagos (id_reserva, monto, id_metodo_pago, "
				"id_usuario_registro, justificacion_excedente) "
				"VALUES (%s, %s, %s, %s, NULL)",
				(RESERVATION_ID, BALANCE, method_id, 2),
			)
		conn.commit()


def test_tc_pag_01_registrar_abono_parcial(login_recepcion, bd_limpia, app_url):
	"""TC-PAG-01: persiste un abono parcial y recalcula el saldo."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	_payment(page)
	assert page.find(page.AMOUNT).get_attribute("readonly") is None, (
		"CU-03 permite abonos parciales, pero el monto está bloqueado en la interfaz."
	)
	page.set_amount("40.00")
	page.confirm()
	_assert_recorded_payment(page, Decimal("40.00"), 1, "efect")
	assert _balance() == Decimal("56.30")


def test_tc_pag_02_liquidar_saldo_exacto(login_recepcion, bd_limpia, app_url):
	"""TC-PAG-02: liquida exactamente el saldo disponible."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	_payment(page)
	page.confirm()
	_assert_recorded_payment(page, BALANCE, 1, "efect")
	assert _balance() == Decimal("0.00")


def test_tc_pag_03_pagos_con_tarjeta_credito_y_debito(
	login_recepcion, bd_limpia, app_url
):
	"""TC-PAG-03: verifica pago, método, voucher y auditoría para ambas tarjetas."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	for index, (method, method_id) in enumerate(
		(("card_credit", 2), ("card_debit", 3))
	):
		if index:
			restore_database()
		_payment(page)
		page.select_method(method)
		page.confirm()
		prefix = "cred" if method_id == 2 else "deb"
		_assert_recorded_payment(page, BALANCE, method_id, prefix)
		assert _balance() == Decimal("0.00")


def test_tc_pag_04_pago_por_transferencia(login_recepcion, bd_limpia, app_url):
	"""TC-PAG-04: verifica una liquidación mediante transferencia."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	_payment(page)
	page.select_method("transfer")
	page.confirm()
	_assert_recorded_payment(page, BALANCE, 4, "trans")
	assert _balance() == Decimal("0.00")


def test_tc_pag_05_cancelar_no_registra_pago(login_recepcion, bd_limpia, app_url):
	"""TC-PAG-05: confirma que cancelar no inserta pagos ni cambia el saldo."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	_payment(page)
	page.cancel()
	assert _payment_totals()["cantidad"] == 0
	assert _balance() == BALANCE


def test_tc_pag_06_reserva_sin_saldo_no_es_cobrable(
	login_recepcion, bd_limpia, app_url
):
	"""TC-PAG-06: oculta del selector una reserva que ya no tiene saldo."""
	_record_full_payment()
	page = RegistrarPagoPage(login_recepcion, app_url)
	page.load()
	page.open_modal()
	assert str(RESERVATION_ID) not in page.reservation_values()
	assert _balance() == Decimal("0.00")


def test_tc_pag_07_reserva_no_seleccionada_muestra_validacion(
	login_recepcion, bd_limpia, app_url
):
	"""TC-PAG-07: requiere seleccionar una reserva antes de validar el monto."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	page.load()
	page.open_modal()
	page.confirm()
	assert "seleccionar una reserva" in page.message().lower()
	assert _payment_totals()["cantidad"] == 0
	assert _balance() == BALANCE


def test_tc_pag_08_rechazar_montos_invalidos_y_metodo_ausente(
	login_recepcion, bd_limpia, app_url
):
	"""TC-PAG-08: rechaza montos inválidos y la ausencia del método de pago."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	invalid_values = ("", "abc", "0", "-0.01")
	for index, amount in enumerate(invalid_values):
		if index:
			restore_database()
		_payment(page)
		assert page.find(page.AMOUNT).get_attribute("readonly") is None
		page.set_amount(amount)
		page.confirm()
		assert _payment_totals()["cantidad"] == 0
		assert _balance() == BALANCE

	restore_database()
	_payment(page)
	page.set_amount("1.00")
	page.driver.execute_script("arguments[0].value = '';", page.find(page.METHOD))
	page.confirm()
	assert "método de pago" in page.message().lower()
	assert _payment_totals()["cantidad"] == 0
	assert _balance() == BALANCE


def test_tc_pag_09_rechazar_excedente_sin_justificacion(
	login_recepcion, bd_limpia, app_url
):
	"""TC-PAG-09: rechaza un excedente si falta una justificación."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	_payment(page)
	assert page.find(page.AMOUNT).get_attribute("readonly") is None
	page.set_amount("96.31")
	page.confirm()
	assert "supera el saldo pendiente" in page.message().lower()
	assert _payment_totals()["cantidad"] == 0
	assert _balance() == BALANCE


def test_tc_pag_10_aceptar_excedente_justificado(
	login_recepcion, bd_limpia, app_url
):
	"""TC-PAG-10: registra un excedente justificado y su saldo resultante."""
	page = RegistrarPagoPage(login_recepcion, app_url)
	_payment(page)
	assert page.find(page.AMOUNT).get_attribute("readonly") is None
	page.set_amount("96.31")
	page.set_justification("Ajuste autorizado para prueba")
	page.confirm()
	_assert_recorded_payment(
		page,
		Decimal("96.31"),
		1,
		"efect",
		"Ajuste autorizado para prueba",
	)
	assert _balance() == Decimal("-0.01")
