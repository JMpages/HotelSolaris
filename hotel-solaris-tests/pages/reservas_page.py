from __future__ import annotations

from selenium.webdriver.common.by import By
from selenium.common.exceptions import TimeoutException
from selenium.webdriver.remote.webdriver import WebDriver

from .base_page import BasePage


class ReservasPage(BasePage):
	"""Operaciones de consulta usadas para comprobar reservas creadas."""

	URL_PATH = "Modulos/Reservas/ConsultarReservas.aspx"

	def __init__(self, driver: WebDriver, base_url: str, timeout: int = 15) -> None:
		super().__init__(driver, base_url, timeout)
		self.table = (By.ID, "tablaReservas")
		self.rows = (By.CSS_SELECTOR, "#tablaReservas tbody tr")
		self.summary = self.by_id("ltlResumenReservas")
		self.search = (By.ID, "txtBuscarReserva")
		self.new_reservation = (By.CSS_SELECTOR, "a.btn-nueva[href*='CrearReserva.aspx']")

	def load(self) -> None:
		"""Abre la consulta de reservas y espera su tabla."""
		self.open(self.URL_PATH)
		self.visible(self.table)

	def open_new_reservation(self) -> None:
		"""Navega desde la consulta al formulario de creación."""
		self.click(self.new_reservation)

	def reservation_rows(self) -> list[dict[str, str]]:
		"""Extrae las celdas relevantes de cada fila de la tabla."""
		result: list[dict[str, str]] = []
		for row in self.driver.find_elements(*self.rows):
			cells = row.find_elements(By.TAG_NAME, "td")
			if len(cells) < 8:
				continue
			result.append(
				{
					"client": cells[0].text.strip(),
					"room": cells[1].text.strip(),
					"check_in": cells[2].text.strip(),
					"check_out": cells[3].text.strip(),
					"guests": cells[4].text.strip(),
					"total": cells[5].text.strip(),
					"status": cells[6].text.strip(),
					"row_state": row.get_attribute("data-estado") or "",
				}
			)
		return result

	def wait_for_reservation(self, client: str, room: str | None = None) -> dict[str, str]:
		"""Espera hasta encontrar en la tabla una reserva del cliente y habitación."""
		def locate(_: WebDriver) -> dict[str, str] | bool:
			for row in self.reservation_rows():
				if client.lower() not in row["client"].lower():
					continue
				if room is not None and room.lower() not in row["room"].lower():
					continue
				return row
			return False

		return self.wait.until(locate)

	def search_reservations(self, text: str) -> None:
		"""Filtra la tabla usando el texto indicado."""
		self.set_value(self.search, text)

	def summary_text(self) -> str:
		"""Devuelve el resumen visible de la consulta."""
		return self.text(self.summary)

	def contains_reservation(self, client: str, room: str | None = None) -> bool:
		"""Indica si la tabla contiene la reserva, sin ocultar fallos de Selenium."""
		try:
			self.wait_for_reservation(client, room)
			return True
		except TimeoutException:
			return False
