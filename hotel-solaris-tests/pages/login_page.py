from __future__ import annotations

from selenium.webdriver.common.by import By
from selenium.webdriver.remote.webdriver import WebDriver

from .base_page import BasePage


class LoginPage(BasePage):
	"""Acciones y verificaciones de la pantalla de inicio de sesión."""

	URL_PATH = "Modulos/Seguridad/Login.aspx"

	USERNAME = None
	PASSWORD = None
	SUBMIT = None
	MESSAGE = None

	def __init__(self, driver: WebDriver, base_url: str, timeout: int = 15) -> None:
		super().__init__(driver, base_url, timeout)
		self.USERNAME = self.by_id("txtUsuario")
		self.PASSWORD = self.by_id("txtContrasena")
		self.SUBMIT = self.by_id("btnLogin")
		self.MESSAGE = self.by_id("lblMensaje")

	def load(self) -> None:
		"""Abre el formulario de acceso y espera el campo de usuario."""
		self.open(self.URL_PATH)
		self.visible(self.USERNAME)

	def login(self, username: str, password: str) -> None:
		"""Envía las credenciales de prueba y espera el cambio de página."""
		self.set_value(self.USERNAME, username)
		self.set_value(self.PASSWORD, password)
		old_url = self.driver.current_url
		self.click(self.SUBMIT)
		self.wait_for_redirect(old_url)

	def error_message(self) -> str:
		"""Lee el mensaje de autenticación cuando está presente."""
		if not self.exists(self.MESSAGE):
			return ""
		return self.text(self.MESSAGE)

	def is_logged_in(self) -> bool:
		"""Indica si la URL actual corresponde al panel autenticado."""
		return "dashboard" in self.driver.current_url.lower()
