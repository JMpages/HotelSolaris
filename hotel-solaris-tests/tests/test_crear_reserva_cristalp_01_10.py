"""Pruebas automatizadas del CU-02: Crear reserva (TC-RES-01 a TC-RES-10).

Responsable: Cristal Pinilla.

Propósito: comprobar el registro válido y las validaciones de los datos
obligatorios y de observaciones.

Cobertura: se verifica que una reserva pueda guardarse con datos válidos y que
el sistema impida guardarla si falta seleccionar cliente o habitación, ingresar
la fecha de salida, la cantidad de huéspedes o el descuento. También se valida
que las observaciones no estén vacías ni contengan solo espacios, que acepte
200 caracteres y que la interfaz limite el ingreso a ese máximo cuando se
intentan escribir 201 caracteres.

Las pruebas interactúan con la aplicación mediante Selenium y verifican
la respuesta visible y, cuando corresponde, la persistencia en la base
exclusiva de pruebas configurada en .env.
"""

# Se usan fechas relativas al día de ejecución para evitar rangos vencidos.
from datetime import date, timedelta

# pytest proporciona las fixtures y los marcadores de esta suite.
import pytest

# Consultas de lectura para verificar reservas creadas o rechazadas.
from db.database import count_reservations_by_observation, fetch_one, find_reservation_by_observation
# Page Object que reúne las acciones disponibles en el formulario de reserva.
from pages.crear_reserva_page import CrearReservaPage


# Estos marcadores permiten filtrar la suite por caso de uso, responsable y ciclo.
pytestmark = [
	pytest.mark.cu02_crear_reserva,
	pytest.mark.persona_cristalp,
	pytest.mark.ciclo1,
	pytest.mark.ciclo2,
]


def _reservation_form(driver, app_url: str, case_id: str):
	"""Abre el formulario y completa los datos válidos comunes del escenario."""
	page = CrearReservaPage(driver, app_url)
	page.load()
	page.select_client("1")
	page.select_room("2")  # Habitación disponible del conjunto semilla.
	# Las fechas se calculan desde el día de ejecución para mantenerlas vigentes.
	page.set_dates(date.today() + timedelta(days=20), date.today() + timedelta(days=21))
	page.set_guests("1")
	page.set_discount("0")
	# El identificador de observación distingue los registros creados por cada prueba.
	observation = f"AUTO-TEST-CP-{case_id}"
	page.set_observations(observation)
	return page, observation


def _reservation_count() -> int:
	"""Devuelve el total para comprobar que una validación no insertó datos."""
	# Guarda el total previo al intento para compararlo después del envío.
	row = fetch_one("SELECT COUNT(*) AS total FROM reservas")
	assert row is not None
	# El helper devuelve un entero, listo para comparar en cada prueba.
	return int(row["total"])


def _assert_required_rejection(page: CrearReservaPage, before_count: int) -> None:
	"""Confirma la validación visual de requerido y ausencia de inserción."""
	# Envía el formulario incompleto para observar la respuesta de validación.
	page.save()
	message = page.required_summary_text()
	assert "Todos los campos son obligatorios." in message or page.error_message(), (
		"No apareció la validación de campo requerido."
	)
	# La validación debe impedir que aumente el número de reservas.
	assert _reservation_count() == before_count, "Se insertó una reserva con datos incompletos."


def _assert_saved(page: CrearReservaPage, observation: str) -> dict:
	"""Comprueba el éxito en pantalla y la persistencia única del caso."""
	# Envía el formulario y confirma que regrese al listado de reservas.
	page.save()
	assert page.is_on_reservations_page(), page.error_message()
	# La observación única permite localizar exactamente el registro del caso.
	reservation = find_reservation_by_observation(observation)
	assert reservation is not None, "No se encontró la reserva creada en la base de pruebas."
	# También se descarta que el mismo envío haya insertado filas duplicadas.
	assert count_reservations_by_observation(observation) == 1
	return reservation


# Flujo positivo: comprueba los datos principales de una reserva guardada.
def test_tc_res_01_crear_reserva_valida(login_recepcion, bd_limpia, app_url):
	"""TC-RES-01: guarda una reserva con datos válidos."""
	# Comprueba datos representativos del registro confirmado en la base.
	page, observation = _reservation_form(login_recepcion, app_url, "TC-RES-01")
	reservation = _assert_saved(page, observation)
	assert reservation["id_cliente"] == 1
	assert reservation["cantidad_huespedes"] == 1
	assert reservation["observaciones"] == observation


# Casos de campos obligatorios: cada variante omite un dato y verifica que no se guarde.
def test_tc_res_02_cliente_sin_seleccionar(login_recepcion, bd_limpia, app_url):
	"""TC-RES-02: no permite guardar sin cliente."""
	# Mantiene los demás datos válidos y omite únicamente el cliente.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-02")
	page.select_client("")
	before_count = _reservation_count()
	# Se compara el total antes y después para confirmar que no se creó una reserva.
	_assert_required_rejection(page, before_count)


def test_tc_res_03_habitacion_sin_seleccionar(login_recepcion, bd_limpia, app_url):
	"""TC-RES-03: no permite guardar sin habitación."""
	# Mantiene los demás datos válidos y omite únicamente la habitación.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-03")
	page.select_room("")
	before_count = _reservation_count()
	_assert_required_rejection(page, before_count)


def test_tc_res_04_falta_fecha_salida(login_recepcion, bd_limpia, app_url):
	"""TC-RES-04: solicita la fecha de salida cuando está vacía."""
	# Conserva la fecha de entrada y deja vacía la fecha de salida.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-04")
	page.set_input_value(page.check_out, "")
	before_count = _reservation_count()
	_assert_required_rejection(page, before_count)


def test_tc_res_05_huespedes_vacios(login_recepcion, bd_limpia, app_url):
	"""TC-RES-05: no permite guardar sin cantidad de huéspedes."""
	# Omite la cantidad de huéspedes y verifica que no se cree la reserva.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-05")
	page.set_value(page.guests, "")
	before_count = _reservation_count()
	_assert_required_rejection(page, before_count)


def test_tc_res_06_descuento_vacio(login_recepcion, bd_limpia, app_url):
	"""TC-RES-06: no permite guardar con el descuento vacío."""
	# Comprueba el descuento como campo requerido con el resto completo.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-06")
	page.set_value(page.discount, "")
	before_count = _reservation_count()
	_assert_required_rejection(page, before_count)


# Observaciones vacías o compuestas solo por espacios deben rechazarse.
def test_tc_res_07_observaciones_vacias(login_recepcion, bd_limpia, app_url):
	"""TC-RES-07: solicita observaciones cuando el campo está vacío."""
	# Envía el formulario sin texto en observaciones.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-07")
	page.set_observations("")
	before_count = _reservation_count()
	_assert_required_rejection(page, before_count)


def test_tc_res_08_observaciones_con_espacios(login_recepcion, bd_limpia, app_url):
	"""TC-RES-08: trata una observación formada solo por espacios como vacía."""
	# Verifica que los espacios no se consideren contenido válido.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-08")
	page.set_observations("     ")
	before_count = _reservation_count()
	_assert_required_rejection(page, before_count)


# Límites del campo: 200 caracteres se aceptan y el control bloquea el 201.
def test_tc_res_09_observaciones_200_caracteres(login_recepcion, bd_limpia, app_url):
	"""TC-RES-09: acepta y persiste exactamente 200 caracteres."""
	# Usa el máximo permitido para comprobar su aceptación y persistencia íntegra.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-09")
	observation = "A" * 200
	page.set_observations(observation)
	# Se verifica que el valor permitido se guarde completo y sin cambios.
	assert len(page.value(page.observations)) == 200
	reservation = _assert_saved(page, observation)
	assert reservation["observaciones"] == observation


def test_tc_res_10_observaciones_bloqueadas_en_201(login_recepcion, bd_limpia, app_url):
	"""TC-RES-10: el maxlength de la interfaz impide ingresar el carácter 201."""
	# Intenta superar el límite y comprueba el valor que admite el control.
	page, _ = _reservation_form(login_recepcion, app_url, "TC-RES-10")
	page.set_observations("B" * 201)
	value = page.value(page.observations)
	# El navegador debe conservar 200 caracteres y bloquear el carácter adicional.
	assert page.find(page.observations).get_attribute("maxlength") == "200"
	assert len(value) == 200, "La interfaz permitió superar el máximo de 200 caracteres."
	# La aplicación guarda el valor que realmente quedó permitido en el control.
	reservation = _assert_saved(page, value)
	assert reservation["observaciones"] == value
