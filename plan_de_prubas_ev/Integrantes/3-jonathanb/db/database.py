from __future__ import annotations

import os
from pathlib import Path
from typing import Any

import pymysql
from pymysql.connections import Connection


ROOT_DIR = Path(__file__).resolve().parents[1]
RESTORE_SCRIPT = ROOT_DIR / "db" / "restaurar.sql"


def _required(name: str) -> str:
	value = os.getenv(name, "").strip()
	if not value:
		raise RuntimeError(f"Falta configurar {name} en .env")
	return value


def _allow_reset() -> None:
	if os.getenv("DB_ALLOW_RESET", "false").strip().lower() not in {"1", "true", "yes", "si", "sí"}:
		raise RuntimeError(
			"La restauración está bloqueada. Configure DB_ALLOW_RESET=true "
			"únicamente para una base de datos exclusiva de pruebas."
		)


def connection() -> Connection:
	return pymysql.connect(
		host=_required("DB_HOST"),
		port=int(os.getenv("DB_PORT", "3306")),
		user=_required("DB_USER"),
		password=os.getenv("DB_PASSWORD", ""),
		database=_required("DB_NAME"),
		charset="utf8mb4",
		autocommit=False,
		cursorclass=pymysql.cursors.DictCursor,
	)


def restore_database() -> None:
	_allow_reset()
	if not RESTORE_SCRIPT.exists():
		raise FileNotFoundError(f"No existe el script de restauración: {RESTORE_SCRIPT}")

	script = RESTORE_SCRIPT.read_text(encoding="utf-8")
	statements = [statement.strip() for statement in script.split(";") if statement.strip()]
	with connection() as conn:
		try:
			with conn.cursor() as cursor:
				for statement in statements:
					cursor.execute(statement)
			conn.commit()
		except Exception:
			conn.rollback()
			raise


def fetch_one(sql: str, params: tuple[Any, ...] = ()) -> dict[str, Any] | None:
	with connection() as conn:
		with conn.cursor() as cursor:
			cursor.execute(sql, params)
			return cursor.fetchone()


def fetch_all(sql: str, params: tuple[Any, ...] = ()) -> list[dict[str, Any]]:
	with connection() as conn:
		with conn.cursor() as cursor:
			cursor.execute(sql, params)
			return list(cursor.fetchall())


def count_reservations_by_observation(prefix: str = "AUTO-TEST-") -> int:
	result = fetch_one(
		"SELECT COUNT(*) AS total FROM reservas WHERE observaciones LIKE %s",
		(f"{prefix}%",),
	)
	return int(result["total"]) if result else 0


def find_reservation_by_observation(observation: str) -> dict[str, Any] | None:
	return fetch_one(
		"SELECT id_reserva, id_cliente, fecha_entrada, fecha_salida, "
		"cantidad_huespedes, descuento, impuestos, subtotal, total, "
		"id_estado_reserva, observaciones "
		"FROM reservas WHERE observaciones = %s ORDER BY id_reserva DESC LIMIT 1",
		(observation,),
	)
