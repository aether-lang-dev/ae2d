# tests/gpl: test data under the GPL, not part of the package

What is in this directory is here to test ae2d with and is **not** covered by
the MIT licence in `LICENSE`. Nothing under `ae2d/` imports it, and a program
that depends on ae2d does not get it: `aether.toml` exports the `ae2d`
modules, and these are reached only as `tests.gpl.*` by the tests.

## tiger.ae

The Ghostscript tiger, as 305 scene records. Baked on 2026-12-26 by
aether-ui's `apps/svg_bake` from `Ghostscript_Tiger.svg`, at 800 pixels:

    svg_bake Ghostscript_Tiger.svg tiger tiger.ae 800

- Source: https://commons.wikimedia.org/wiki/File:Ghostscript_Tiger.svg
- Licence, as that page gives it: GNU General Public License. The artwork
  comes with Ghostscript (`examples/tiger.eps`).
- `tiger.ae` is that picture in another form, a derivative of it, and is
  under the same licence.

It is the picture every 2D renderer is tried on: 240 paths, most of them
filled and stroked, hair-thin strokes, overlapping fills in a strict order.
`tests/test_tiger.ae` draws it and holds the result to numbers.

To leave it out of a copy of this repository, delete this directory and
`tests/test_tiger.ae`; nothing else names them.
