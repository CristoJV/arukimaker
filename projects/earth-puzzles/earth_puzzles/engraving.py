"""Small, nozzle-width lettering for the bed-facing surface of a puzzle."""

import unicodedata

import numpy as np
from scipy import ndimage

# Five rows of three bits per capital. Each bit is at least one extrusion wide.
GLYPHS = {
    "A": "25755", "B": "65656", "C": "34443", "D": "65556",
    "E": "74647", "F": "74644", "G": "34553", "H": "55755",
    "I": "72227", "J": "11152", "K": "55655", "L": "44447",
    "M": "57755", "N": "57775", "O": "25552", "P": "65644",
    "Q": "25573", "R": "65655", "S": "34216", "T": "72222",
    "U": "55557", "V": "55552", "W": "55775", "X": "55255",
    "Y": "55222", "Z": "71247", " ": "00000", "/": "11244",
}
ACCENTS = {"\u0301": (1, 2), "\u0300": (4, 2), "\u0303": (3, 6), "\u0308": (5, 0)}


def lettering(text, pixels):
    """Render the capitals, including Spanish and Catalan diacritics."""
    letters = []
    for character in unicodedata.normalize("NFD", text.upper()):
        if character in ACCENTS:
            letters[-1][:2] = ACCENTS[character]
        else:
            letters.append([0, 0, *map(int, GLYPHS[character])])
    rows = np.array(letters).T
    bitmap = (rows[:, :, None] & [4, 2, 1, 0]) != 0
    bitmap = bitmap.reshape(7, -1)[:, :-1]
    bitmap = bitmap[bitmap.any(axis=1)]
    return np.repeat(np.repeat(bitmap, pixels, axis=0), pixels, axis=1)


def labels(name, pixels):
    words = name.split()
    yield lettering(name, pixels)
    if len(words) > 1:
        split = min(range(1, len(words)), key=lambda n: abs(len(" ".join(words[:n])) - len(" ".join(words[n:]))))
        lines = [lettering(" ".join(line), pixels) for line in (words[:split], words[split:])]
        width = max(line.shape[1] for line in lines)
        result = np.zeros((sum(line.shape[0] for line in lines) + pixels * 2, width), dtype=bool)
        row = 0
        for line in lines:
            x = (width - line.shape[1]) // 2
            result[row:row + line.shape[0], x:x + line.shape[1]] = line
            row += line.shape[0] + pixels * 2
        yield result


def place_label(available, name, pitch, centre):
    """Find the nearest clear rectangle, allowing a quarter turn on narrow pieces."""
    pixels = int(np.ceil(0.4 / pitch))
    safe = ndimage.distance_transform_edt(available) * pitch >= 0.6
    integral = np.pad(safe.astype(np.int32), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    for label in labels(name, pixels):
        for bitmap in (label, np.rot90(label)):
            # Reflect the artwork so it reads correctly when the part is flipped over.
            bitmap = bitmap[:, ::-1]
            h, w = bitmap.shape
            if h > safe.shape[0] or w > safe.shape[1]:
                continue
            area = integral[h:, w:] - integral[:-h, w:] - integral[h:, :-w] + integral[:-h, :-w]
            y, x = np.nonzero(area == h * w)
            if len(x):
                i = np.argmin((y + h / 2 - centre[0])**2 + (x + w / 2 - centre[1])**2)
                region = (slice(y[i], y[i] + h), slice(x[i], x[i] + w))
                return region, bitmap
    return None
