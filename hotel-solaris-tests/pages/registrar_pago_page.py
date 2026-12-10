from __future__ import annotations

from selenium.webdriver.common.by import By
from selenium.webdriver.remote.webdriver import WebDriver
from selenium.webdriver.support import expected_conditions as EC

from .base_page import BasePage


class RegistrarPagoPage(BasePage):
	"""Acciones del modal de pagos y lectura del comprobante mostrado."""

	URL_PATH = "Modulos/Pagos/RegistrarPago.aspx"

	MODAL = (By.ID, "payment-modal")
	OPEN_MODAL = (By.CSS_SELECTOR, "button[onclick='openPaymentModal()']")
	RESERVATION = (By.CSS_SELECTOR, "select[id$='ddlReserva']")
	AMOUNT = (By.CSS_SELECTOR, "input[id$='txtMonto']")
	METHOD = (By.CSS_SELECTOR, "input[id$='hdnMetodoPago']")
	JUSTIFICATION = (By.CSS_SELECTOR, "input[id$='txtJustificacion'], textarea[id$='txtJustificacion']")
	CONFIRM = (By.ID, "btnConfirmarPago")
	MESSAGE = (By.CSS_SELECTOR, "[id$='lblMensaje']")
	POS_MODAL = (By.ID, "pos-modal")

	def __init__(self, driver: WebDriver, base_url: str, timeout: int = 15) -> None:
		super().__init__(driver, base_url, timeout)

	def load(self) -> None:
		"""Abre Registrar pago y espera el botón que muestra el modal."""
		self.open(self.URL_PATH)
		self.visible(self.OPEN_MODAL)

	def open_modal(self) -> None:
		"""Abre el modal mediante su manejador JavaScript de la página."""
		self.driver.execute_script("openPaymentModal();")
		self.wait.until(lambda driver: "visible" in driver.find_element(*self.MODAL).get_attribute("class").split())

	def select_reservation(self, reservation_id: str = "900001") -> None:
		"""Selecciona una reserva y espera a que el modal siga visible."""
		self.select_value(self.RESERVATION, reservation_id)
		self.wait.until(lambda driver: "visible" in driver.find_element(*self.MODAL).get_attribute("class").split())

	def set_amount(self, amount: str) -> None:
		"""Usa el setter nativo para disparar input/change en el campo de monto."""
		element = self.find(self.AMOUNT)
		self.driver.execute_script(
			"""
			const input = arguments[0];
			const value = arguments[1];
			const setter = Object.getOwnPropertyDescriptor(
				HTMLInputElement.prototype, 'value'
			).set;
			setter.call(input, value);
			input.dispatchEvent(new Event('input', { bubbles: true }));
			input.dispatchEvent(new Event('change', { bubbles: true }));
			""",
			element,
			amount,
		)

	def select_method(self, method: str) -> None:
		"""Selecciona un método y espera el cierre de la simulación POS si aplica."""
		button = self.find((By.CSS_SELECTOR, f".method-card[data-method='{method}']"))
		self.driver.execute_script("arguments[0].click();", button)
		if method in {"card_credit", "card_debit"}:
			self.wait.until(
				lambda driver: "visible" not in driver.find_element(*self.POS_MODAL).get_attribute("class").split()
			)

	def set_justification(self, justification: str) -> None:
		"""Establece la justificación y emite eventos observables por la página."""
		element = self.find(self.JUSTIFICATION)
		self.driver.execute_script(
			"""
			const input = arguments[0];
			const setter = Object.getOwnPropertyDescriptor(
				HTMLInputElement.prototype, 'value'
			).set;
			setter.call(input, arguments[1]);
			input.dispatchEvent(new Event('input', { bubbles: true }));
			input.dispatchEvent(new Event('change', { bubbles: true }));
			""",
			element,
			justification,
		)

	def confirm(self) -> None:
		"""Confirma el pago y espera una respuesta no vacía del servidor."""
		self.driver.execute_script("arguments[0].click();", self.find(self.CONFIRM))
		self.wait.until(lambda driver: self.text(self.MESSAGE) != "")

	def cancel(self) -> None:
		"""Cierra el modal sin confirmar el pago."""
		button = self.find((By.CSS_SELECTOR, "button.btn-cancel"))
		self.driver.execute_script("arguments[0].click();", button)
		self.wait_for_payment_modal_closed()

	def message(self) -> str:
		"""Devuelve el mensaje visible de resultado del pago."""
		return self.text(self.MESSAGE)

	def reservation_values(self) -> list[str]:
		"""Lista los IDs de las reservas que aún tienen saldo cobrable."""
		return [
			option.get_attribute("value") or ""
			for option in self.find(self.RESERVATION).find_elements(By.TAG_NAME, "option")
		]

	def voucher_values(self) -> list[str]:
		"""Lista los vouchers asociados a filas de pagos visibles."""
		return [
			row.get_attribute("data-voucher") or ""
			for row in self.driver.find_elements(
				By.CSS_SELECTOR, "#tablaPagos tbody tr[data-voucher]"
			)
		]

	def wait_for_payment_modal_closed(self) -> None:
		"""Espera hasta que el modal de pago deje de estar visible."""
		self.wait.until(
			EC.invisibility_of_element_located(self.MODAL)
		)
