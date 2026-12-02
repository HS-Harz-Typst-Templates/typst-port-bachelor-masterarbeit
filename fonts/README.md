# Fonts

Nimbus Mono PS, URW's Courier clone, used for source code listings. It matches `\fontfamily{pcr}` in the LaTeX template, which uses URW's Nimbus Mono as its Courier.

- Source: [urw-base35-fonts](https://github.com/ArtifexSoftware/urw-base35-fonts), tag `20200910`, directory `fonts/`
- License: AGPL-3 with a font exception that allows embedding the fonts in PDF documents regardless of the document's license, see `LICENSE` and `COPYING`

Typst only finds these fonts when given the directory:

```sh
typst compile --font-path fonts thesis.typ
```

Alternatively, set `TYPST_FONT_PATHS=fonts`.
