from __future__ import annotations

from datetime import date

from selenium.webdriver.common.by import By
from selenium.webdriver.remote.webdriver import WebDriver

from .base_page import BasePage


class CrearReservaPage(BasePage):
	URL_PATH = "Modulos/Reservas/CrearReserva.aspx"
	RESERVAS_PATH = "ConsultarReservas.aspx"

	def __init__(self, driver: WebDriver, base_url: str, timeout: int = 15) -> None:
		super().__init__(driver, base_url, timeout)
		self.client = self.by_id("ddlCliente")
		self.room = self.by_id("ddlHabitacion")
		self.check_in = self.by_id("txtFechaEntrada")
		self.check_out = self.by_id("txtFechaSalida")
		self.guests = self.by_id("txtHuespedes")
		self.discount = self.by_id("txtDescuento")
		self.observations = self.by_id("txtObservaciones")
		self.status = self.by_id("ddlEstado")
		self.selected_services = self.by_id("hdnServiciosSeleccionados")
		self.message = self.by_id("lblMensaje")
		self.save_button = self.by_id("btnGuardar")
		self.date_picker_button = (By.CSS_SELECTOR, ".rango-fechas-boton")
		self.date_picker_cancel = (By.CSS_SELECTOR, ".rango-fechas-cancelar")
		self.date_picker_apply = (By.CSS_SELECTOR, ".rango-fechas-aplicar")

	def load(self) -> None:
		self.open(self.URL_PATH)
		self.visible(self.client)

	def select_client(self, value: str) -> None:
		self.select_value(self.client, value)

	def select_room(self, value: str) -> None:
		self.select_value(self.room, value)

	def select_status(self, value: str | None = None, text: str | None = None) -> None:
		if value is not None:
			self.select_value(self.status, value)
		elif text is not None:
			self.select_text(self.status, text)
		else:
			raise ValueError("Debe indicar value o text para el estado de la reserva.")

	def options(self, locator: tuple[str, str]) -> list[dict[str, str]]:
		select = self.find(locator)
		return [
			{
				"value": option.get_attribute("value") or "",
				"text": option.text.strip(),
			}
			for option in select.find_elements(By.TAG_NAME, "option")
		]

	def client_options(self) -> list[dict[str, str]]:
		return self.options(self.client)

	def room_options(self) -> list[dict[str, str]]:
		return self.options(self.room)

	def status_options(self) -> list[dict[str, str]]:
		return self.options(self.status)

	def set_dates(self, check_in: date, check_out: date) -> None:
		self.set_input_value(self.check_in, check_in.isoformat())
		self.set_input_value(self.check_out, check_out.isoformat())

	def open_date_picker(self) -> None:
		self.click(self.date_picker_button)

	def cancel_date_picker(self) -> None:
		self.click(self.date_picker_cancel)

	def apply_date_picker(self) -> None:
		self.click(self.date_picker_apply)

	def set_guests(self, value: int | str) -> None:
		self.set_value(self.guests, str(value), dispatch_change=True)

	def set_discount(self, value: int | str) -> None:
		self.set_value(self.discount, str(value), dispatch_change=True)

	def set_observations(self, value: str) -> None:
		self.set_value(self.observations, value)

	def service_cards(self) -> list:
		return self.driver.find_elements(By.CSS_SELECTOR, ".servicio-card")

	def select_service(self, service_id: int | str) -> None:
		locator = (By.CSS_SELECTOR, f".servicio-card[data-id='{service_id}']")
		self.click(locator)

	def selected_service_ids(self) -> list[str]:
		value = self.value(self.selected_services)
		return [item.strip() for item in value.split(",") if item.strip()]

	def summary(self, item_id: str) -> str:
		return self.text((By.ID, item_id))

	def save(self) -> None:
		old_url = self.driver.current_url
		self.click(self.save_button)
		self.wait.until(
			lambda driver: driver.current_url != old_url or self.exists(self.message, timeout=0.2)
		)

	def error_message(self) -> str:
		if not self.exists(self.message):
			return ""
		return self.text(self.message)

	def is_on_reservations_page(self) -> bool:
		return self.RESERVAS_PATH.lower() in self.driver.current_url.lower()
