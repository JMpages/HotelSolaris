"""Fixtures compartidas de navegador, autenticación, MySQL y capturas de fallo.

La configuración se lee desde .env. La fixture bd_limpia ejecuta una
restauración destructiva, protegida por DB_ALLOW_RESET.
"""

from __future__ import annotations

import os
import re
from pathlib import Path
from typing import Iterator

import pytest
from dotenv import load_dotenv
from selenium import webdriver
from selenium.webdriver.chrome.options import Options as ChromeOptions
from selenium.webdriver.edge.options import Options as EdgeOptions
from selenium.webdriver.remote.webdriver import WebDriver

from db.database import restore_database
from pages.login_page import LoginPage


ROOT_DIR = Path(__file__).resolve().parent
load_dotenv(ROOT_DIR / ".env")


def _required_setting(name: str) -> str:
	"""Obtiene una variable de entorno obligatoria para ejecutar las pruebas."""
	value = os.getenv(name, "").strip()
	if not value:
		raise pytest.UsageError(f"Falta configurar {name} en el archivo .env")
	return value


def _as_bool(value: str, default: bool = False) -> bool:
	"""Convierte valores comunes de .env a booleanos."""
	if not value:
		return default
	return value.strip().lower() in {"1", "true", "yes", "si", "sí"}


def _chrome_driver(headless: bool) -> WebDriver:
	"""Construye Chrome con la configuración visual solicitada."""
	options = ChromeOptions()
	if headless:
		options.add_argument("--headless=new")
	options.add_argument("--window-size=1440,1000")
	options.add_argument("--disable-notifications")
	return webdriver.Chrome(options=options)


def _edge_driver(headless: bool) -> WebDriver:
	"""Construye Edge con la configuración visual solicitada."""
	options = EdgeOptions()
	if headless:
		options.add_argument("--headless=new")
	options.add_argument("--window-size=1440,1000")
	options.add_argument("--disable-notifications")
	return webdriver.Edge(options=options)


def _create_driver(browser: str, headless: bool) -> WebDriver:
	"""Inicia el navegador pedido o prueba Chrome y Edge en modo automático."""
	browser = browser.lower().strip()
	if browser == "chrome":
		return _chrome_driver(headless)
	if browser == "edge":
		return _edge_driver(headless)
	if browser != "auto":
		raise pytest.UsageError("BROWSER debe ser auto, chrome o edge")

	errors: list[str] = []
	for name, factory in (("Chrome", _chrome_driver), ("Edge", _edge_driver)):
		try:
			return factory(headless)
		except Exception as exc:
			errors.append(f"{name}: {exc}")
	raise pytest.UsageError(
		"No se pudo iniciar Chrome ni Edge mediante Selenium Manager. "
		+ " | ".join(errors)
	)


@pytest.fixture
def app_url() -> str:
	"""Expone la URL local configurada de IIS Express."""
	return _required_setting("APP_URL")


@pytest.fixture
def driver() -> Iterator[WebDriver]:
	"""Entrega un WebDriver por prueba y lo cierra al terminar."""
	browser = os.getenv("BROWSER", "auto")
	headless = _as_bool(os.getenv("HEADLESS", "false"))
	browser_driver = _create_driver(browser, headless)
	yield browser_driver
	browser_driver.quit()


@pytest.fixture
def login_recepcion(driver: WebDriver, app_url: str) -> WebDriver:
	"""Inicia sesión con el usuario de recepción configurado en el .env."""
	username = _required_setting("TEST_USERNAME")
	password = _required_setting("TEST_PASSWORD")
	login_page = LoginPage(driver, app_url)
	login_page.load()
	login_page.login(username, password)
	if not login_page.is_logged_in():
		message = login_page.error_message()
		raise AssertionError(f"No se pudo iniciar sesión como recepción. {message}")
	return driver


@pytest.fixture
def bd_limpia() -> None:
	"""Prepara datos semilla; requiere DB_ALLOW_RESET y una BD desechable."""
	restore_database()


def _safe_filename(value: str) -> str:
	"""Normaliza nombres de prueba para crear rutas de captura seguras."""
	return re.sub(r"[^A-Za-z0-9_.-]+", "_", value).strip("_")


@pytest.hookimpl(hookwrapper=True)
def pytest_runtest_makereport(item: pytest.Item, call: pytest.CallInfo[None]):
	"""Adjunta una captura cuando falla la fase de ejecución de un caso."""
	outcome = yield
	report = outcome.get_result()
	if report.when != "call" or not report.failed:
		return

	driver = item.funcargs.get("driver")
	if driver is None:
		return

	screenshots_dir = ROOT_DIR / "screenshots"
	screenshots_dir.mkdir(parents=True, exist_ok=True)
	cycle = os.getenv("PYTEST_CYCLE", "sin_ciclo")
	filename = "{}_{}_{}.png".format(
		_safe_filename(item.module.__name__),
		_safe_filename(item.name),
		_safe_filename(cycle),
	)
	screenshot_path = screenshots_dir / filename
	if not driver.save_screenshot(str(screenshot_path)):
		return

	try:
		from pytest_html import extras

		report.extras = getattr(report, "extras", [])
		report.extras.append(extras.image(str(screenshot_path)))
	except ImportError:
		pass
