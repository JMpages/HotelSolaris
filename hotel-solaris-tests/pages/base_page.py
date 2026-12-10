from __future__ import annotations

from urllib.parse import urljoin

from selenium.common.exceptions import TimeoutException
from selenium.webdriver.common.by import By
from selenium.webdriver.remote.webdriver import WebDriver
from selenium.webdriver.remote.webelement import WebElement
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import Select, WebDriverWait


class BasePage:
	"""Operaciones comunes de Selenium para las páginas Web Forms del hotel."""

	def __init__(self, driver: WebDriver, base_url: str, timeout: int = 15) -> None:
		self.driver = driver
		self.base_url = base_url.rstrip("/") + "/"
		self.wait = WebDriverWait(driver, timeout)

	def open(self, path: str) -> None:
		"""Navega a una ruta relativa a la URL base configurada."""
		self.driver.get(urljoin(self.base_url, path.lstrip("/")))

	def wait_for_page(self, path_fragment: str) -> None:
		"""Espera a que la URL actual contenga el fragmento indicado."""
		self.wait.until(lambda driver: path_fragment.lower() in driver.current_url.lower())

	def by_id(self, control_id: str) -> tuple[str, str]:
		"""Localiza controles con ID fijo o con prefijo generado por ASP.NET."""
		return (By.CSS_SELECTOR, f"#{control_id}, [id$='_{control_id}']")

	def find(self, locator: tuple[str, str]) -> WebElement:
		"""Espera a que el elemento exista y devuelve el control."""
		return self.wait.until(EC.presence_of_element_located(locator))

	def visible(self, locator: tuple[str, str]) -> WebElement:
		"""Espera a que el elemento esté visible antes de usarlo."""
		return self.wait.until(EC.visibility_of_element_located(locator))

	def click(self, locator: tuple[str, str]) -> None:
		"""Espera a que el control admita interacción y luego hace clic."""
		self.wait.until(EC.element_to_be_clickable(locator)).click()

	def set_value(self, locator: tuple[str, str], value: str, dispatch_change: bool = False) -> None:
		"""Reemplaza el texto de un control y, si se solicita, emite change."""
		element = self.visible(locator)
		element.clear()
		element.send_keys(value)
		if dispatch_change:
			self.driver.execute_script(
				"arguments[0].dispatchEvent(new Event('change', {bubbles: true}));",
				element,
			)

	def set_input_value(self, locator: tuple[str, str], value: str) -> None:
		"""Establece inputs date y notifica a la lógica JavaScript del formulario."""
		element = self.find(locator)
		self.driver.execute_script(
			"""
			const element = arguments[0];
			const value = arguments[1];
			const descriptor = Object.getOwnPropertyDescriptor(
				HTMLInputElement.prototype, 'value'
			);
			descriptor.set.call(element, value);
			element.dispatchEvent(new Event('input', {bubbles: true}));
			element.dispatchEvent(new Event('change', {bubbles: true}));
			""",
			element,
			value,
		)

	def select_value(self, locator: tuple[str, str], value: str) -> None:
		"""Selecciona una opción de lista mediante su atributo value."""
		Select(self.visible(locator)).select_by_value(value)

	def select_text(self, locator: tuple[str, str], text: str) -> None:
		"""Selecciona una opción por el texto visible al usuario."""
		Select(self.visible(locator)).select_by_visible_text(text)

	def value(self, locator: tuple[str, str]) -> str:
		"""Devuelve el valor actual del control."""
		return self.find(locator).get_attribute("value") or ""

	def text(self, locator: tuple[str, str]) -> str:
		"""Devuelve el texto visible sin espacios sobrantes."""
		return self.find(locator).text.strip()

	def exists(self, locator: tuple[str, str], timeout: float = 2) -> bool:
		"""Comprueba la presencia de un elemento con una espera breve."""
		try:
			WebDriverWait(self.driver, timeout).until(EC.presence_of_element_located(locator))
			return True
		except TimeoutException:
			return False

	def wait_for_redirect(self, old_url: str) -> None:
		"""Espera a que la navegación abandone la URL anterior."""
		self.wait.until(lambda driver: driver.current_url != old_url)
