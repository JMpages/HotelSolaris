from __future__ import annotations

from datetime import date, timedelta
from dataclasses import dataclass


@dataclass(frozen=True)
class ReservationData:
	client_value: str = "1"
	room_value: str = "2"
	status_value: str = "1"
	guests: str = "1"
	discount: str = "0"
	observations: str = "AUTO-TEST-valid reservation"

	@property
	def check_in(self) -> date:
		return date.today()

	@property
	def check_out(self) -> date:
		return date.today() + timedelta(days=1)


def valid_reservation_data(**overrides: str) -> ReservationData:
	values = ReservationData().__dict__
	values.update(overrides)
	return ReservationData(**values)
