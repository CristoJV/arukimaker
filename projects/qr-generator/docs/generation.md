# Generate QR bit strings

From `projects/qr-generator`, activate the environment described in the [README](../README.md).

```sh
source .venv/bin/activate
```

| Input | Command |
| --- | --- |
| Wi-Fi | `python scripts/generate.py wifi --ssid 'Guest Wi-Fi' -o guests.json` |
| Text | `python scripts/generate.py text 'Hello, world'` |
| URL | `python scripts/generate.py url 'https://example.org/qr'` |
| Binary | `python scripts/generate.py binary data.bin` |
| Image | `python scripts/generate.py image my-qr.png` |

Each run saves a JSON file in `output/` with a single key, `qr_bits`.
The default filename matches the subcommand, such as `text.json`.
Use `-o name.json` to choose another name. If the file exists, the generator
adds a suffix such as `-2` or `-3`. Copy the string into `qr_bits` in [main.scad](../main.scad).

## Input options

- **Wi-Fi**. Use `--ssid NAME` or `--interface wlan0` to read the SSID from a connected Linux adapter using `iw`. Choose `--security wpa` (default), `wpa2`, `wpa3`, `wep`, or `open`. For protected networks, enter the password when prompted or use `--password-stdin`. Add `--hidden` for a hidden network. Anyone with the bit string can recover the password.
- **Text**. Put the text in quotes or use `text --file message.txt` to read a UTF-8 file.
- **URL**. Supply a full address starting with `http://` or `https://`.
- **Binary**. The generator encodes the original bytes. A QR code holds up to 2,331 bytes at error correction level M and 2,953 bytes at level L.
- **Image**. Use an upright QR code with dark modules on a light background and no logos. Set `--threshold` to a value from 1 to 255 (default: 128) to adjust the brightness cutoff. The generator preserves the original grid.

## Error correction and size

For every subcommand except `image`, choose `--error L`, `M` (default), `Q`,
or `H`. These levels can recover approximately 7%, 15%, 25%, or 30% of
damaged codewords, respectively. Higher error correction may require more modules.

The generator selects the smallest version that fits the data. To set it
explicitly, use `--version` from 1 to 40 or `--modules` with 21, 25, 29, 33,
and so on up to 177. The formula is `modules per side = 17 + 4 × version`.
OpenSCAD adds the white margin.

```sh
python scripts/generate.py url 'https://example.org/qr' --error H --modules 33 -o web.json
```

Run `python scripts/generate.py wifi --help` to see the available Wi-Fi options.
