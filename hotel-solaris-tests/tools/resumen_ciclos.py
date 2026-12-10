"""Resume resultados JUnit de CU-02 en una tabla CSV por caso.

Los casos omitidos no participan en el promedio y el delta solo se calcula
cuando ambos ciclos ejecutaron exactamente el mismo conjunto de escenarios.
"""

from __future__ import annotations

import argparse
import csv
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


CASE_ID = re.compile(r"tc_res_(\d+)", re.IGNORECASE)


def read_cycle(path: Path) -> dict[str, tuple[str, float | None]]:
	"""Lee estados y puntajes de casos TC-RES desde un reporte JUnit."""
	if not path.is_file():
		raise FileNotFoundError(f"No existe el reporte JUnit: {path}")

	root = ET.parse(path).getroot()
	results: dict[str, tuple[str, float | None]] = {}
	for testcase in root.iter("testcase"):
		match = CASE_ID.search(testcase.attrib.get("name", ""))
		if match is None:
			continue

		case_id = f"TC-RES-{int(match.group(1)):02d}"
		if testcase.find("skipped") is not None:
			status, score = "OMITIDA", None
		elif testcase.find("failure") is not None or testcase.find("error") is not None:
			status, score = "FALLIDA", 0.0
		else:
			status, score = "APROBADA", 100.0
		results[case_id] = (status, score)

	if not results:
		raise ValueError(f"No se encontraron casos TC-RES en {path}")
	return results


def approval(results: dict[str, tuple[str, float | None]]) -> float | None:
	"""Calcula el promedio solo con los escenarios que sí se ejecutaron."""
	executed = [score for _, score in results.values() if score is not None]
	if not executed:
		return None
	return sum(executed) / len(executed)


def formatted(value: float | None) -> str:
	"""Formatea porcentajes y conserva vacíos para casos no ejecutados."""
	return "" if value is None else f"{value:.2f}"


def write_summary(cycle1: dict, cycle2: dict, output: Path) -> tuple[float | None, float | None, float | None]:
	"""Escribe estados, promedios y delta; devuelve los tres cálculos."""
	case_ids = sorted(
		set(cycle1) | set(cycle2),
		key=lambda case_id: int(case_id.rsplit("-", 1)[1]),
	)
	average1 = approval(cycle1)
	average2 = approval(cycle2)
	executed1 = {case_id for case_id, (_, score) in cycle1.items() if score is not None}
	executed2 = {case_id for case_id, (_, score) in cycle2.items() if score is not None}
	delta = (
		average2 - average1
		if average1 is not None and average2 is not None and executed1 == executed2
		else None
	)

	output.parent.mkdir(parents=True, exist_ok=True)
	with output.open("w", newline="", encoding="utf-8-sig") as file:
		writer = csv.writer(file)
		writer.writerow(
			[
				"ID",
				"Estado ciclo 1",
				"% aprobación ciclo 1",
				"Estado ciclo 2",
				"% aprobación ciclo 2",
				"Delta (puntos porcentuales)",
			]
		)
		for case_id in case_ids:
			status1, score1 = cycle1.get(case_id, ("NO EJECUTADA", None))
			status2, score2 = cycle2.get(case_id, ("NO EJECUTADA", None))
			case_delta = (
				score2 - score1
				if score1 is not None and score2 is not None
				else None
			)
			writer.writerow(
				[
					case_id,
					status1,
					formatted(score1),
					status2,
					formatted(score2),
					formatted(case_delta),
				]
			)
		writer.writerow(
			[
				"PROMEDIO ESCENARIOS EJECUTADOS",
				"",
				formatted(average1),
				"",
				formatted(average2),
				"",
			]
		)
		writer.writerow(["DELTA", "", "", "", "", formatted(delta)])
	return average1, average2, delta


def main() -> int:
	"""Valida argumentos, genera el CSV y reporta errores de lectura."""
	parser = argparse.ArgumentParser(
		description="Calcula aprobaciones por escenario y promedio desde dos reportes JUnit."
	)
	parser.add_argument("ciclo1", type=Path, help="Reporte JUnit del ciclo 1")
	parser.add_argument("ciclo2", type=Path, help="Reporte JUnit del ciclo 2")
	parser.add_argument(
		"--csv",
		type=Path,
		default=Path("reports/resumen_jonathanb.csv"),
		help="Ruta para guardar la tabla de resultados",
	)
	args = parser.parse_args()

	try:
		cycle1 = read_cycle(args.ciclo1)
		cycle2 = read_cycle(args.ciclo2)
		average1, average2, delta = write_summary(cycle1, cycle2, args.csv)
	except (ET.ParseError, OSError, ValueError) as error:
		print(f"Error al generar el resumen: {error}", file=sys.stderr)
		return 1

	print(f"Promedio ciclo 1: {formatted(average1)}%")
	print(f"Promedio ciclo 2: {formatted(average2)}%")
	if delta is None:
		print("Delta: no calculable; los ciclos no tienen los mismos casos ejecutados.")
	else:
		print(f"Delta: {formatted(delta)} puntos porcentuales")
	print(f"Tabla guardada en: {args.csv}")
	return 0


if __name__ == "__main__":
	raise SystemExit(main())
