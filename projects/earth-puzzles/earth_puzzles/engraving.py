"""Small, nozzle-width lettering for the bed-facing surface of a puzzle."""

import unicodedata

import numpy as np
from scipy import ndimage
from scipy.signal import fftconvolve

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
    words = name.replace("/", "/ ").split()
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
    if "/" in name:
        # A line break can separate the two official names on narrow parts.
        first, second = [lettering(word, pixels) for word in name.split("/")]
        for offset in (0, 5 * pixels, -5 * pixels):
            width = max(first.shape[1], second.shape[1]) + abs(offset)
            result = np.zeros((first.shape[0] + pixels + second.shape[0], width), dtype=bool)
            left, right = max(0, offset), max(0, -offset)
            result[:first.shape[0], left:left + first.shape[1]] = first
            result[-second.shape[0]:, right:right + second.shape[1]] = second
            yield result


def label_positions(available, name, pitch, centre, *, tight=False):
    """Prefer horizontal lettering when viewing the back with north at the top."""
    safe = ndimage.distance_transform_edt(available) * pitch >= 0.6
    integral = np.pad(safe.astype(np.int32), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    minimum = int(np.ceil(0.4 / pitch))
    preferred = int(np.ceil(0.8 / pitch))
    for angle in (0, 15, -15, 30, -30, 45, -45):
        for pixels in range(preferred, minimum - 1, -1):
            for label in labels(name, pixels):
                bitmap = label if not angle else ndimage.rotate(
                    label, angle, reshape=True, order=0, prefilter=False)
                # Reflect the artwork so it reads correctly when the part is flipped over.
                bitmap = bitmap[:, ::-1]
                h, w = bitmap.shape
                if h > safe.shape[0] or w > safe.shape[1]:
                    continue
                if tight:
                    # At irregular edges only the engraved strokes need
                    # clearance. Blank corners may extend into empty space.
                    blocked = fftconvolve(~safe, bitmap[::-1, ::-1], mode="valid")
                    y, x = np.nonzero(blocked < 0.5)
                else:
                    area = integral[h:, w:] - integral[:-h, w:] - integral[h:, :-w] + integral[:-h, :-w]
                    y, x = np.nonzero(area == h * w)
                if len(x):
                    scores = (y + h / 2 - centre[0])**2 + (x + w / 2 - centre[1])**2
                    for i in np.argsort(scores):
                        region = (slice(y[i], y[i] + h), slice(x[i], x[i] + w))
                        yield region, bitmap, angle


def place_label(available, name, pitch, centre, *, tight=False):
    return next(label_positions(available, name, pitch, centre, tight=tight), None)
