"""Nominal print scale for a projected map, in millimetres per metre."""

from dataclasses import dataclass
from math import isfinite


@dataclass(frozen=True)
class PrintScale:
    mm_per_metre: float
    layer_mm: float
    stratum_m: float

    def __post_init__(self):
        if any(not isfinite(x) or x <= 0 for x in vars(self).values()):
            raise ValueError("Scale, layer height and vertical resolution must be positive and finite")

    @property
    def denominator(self):
        return 1000 / self.mm_per_metre

    @property
    def layers_per_stratum(self):
        return self.stratum_m * self.mm_per_metre / self.layer_mm

    @property
    def metres_per_layer(self):
        return self.layer_mm / self.mm_per_metre

    def canvas(self, size_mm, layers):
        """Scale a reference canvas until a stratum spans the requested layers."""
        if layers is None or layers <= 0:
            raise ValueError("Automatic canvas size requires a positive --layers-per-stratum")
        return size_mm * layers / self.layers_per_stratum
