# fantasymap
![Preview of map](/dist/oogle.webp)

Display Map
`make`

Image builds require ImageMagick 7, librsvg (`rsvg-convert`), and the DejaVu
Sans Mono font. The build dependencies are listed in `build.sh`.
Raster cells use ImageMagick's font metrics to center each line box vertically,
keeping glyphs on a shared baseline without font-specific positioning constants.
