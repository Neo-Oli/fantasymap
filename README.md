# fantasymap
![Preview of map](/dist/oogle.webp)

Display Map
`make`

Image builds require ImageMagick 7, librsvg (`rsvg-convert`), and the DejaVu
Sans Mono font. The build dependencies are listed in `build.sh`.
Raster cells use an explicit baseline based on that font's ascent so glyphs
remain aligned across ImageMagick versions.
