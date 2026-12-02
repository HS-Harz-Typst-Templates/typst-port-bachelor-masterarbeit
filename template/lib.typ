// Thesis template, ported from the LaTeX class ttthesis (Thomas Thuem).

// ---------------------------------------------------------------------------
// Colors (colorscheme.tex)
// ---------------------------------------------------------------------------

#let colors = (
  blue1: rgb(0, 105, 180),
  blue2: rgb(40, 87, 121),
  blue3: rgb(0, 57, 97),
  blue4: rgb(76, 166, 230),
  blue5: rgb(136, 191, 230),
  orange1: rgb(255, 144, 0),
  orange2: rgb(171, 121, 56),
  orange3: rgb(137, 78, 0),
  orange4: rgb(255, 181, 84),
  orange5: rgb(255, 210, 151),
  green1: rgb(11, 215, 0),
  green2: rgb(52, 144, 48),
  green3: rgb(6, 116, 0),
  green4: rgb(88, 241, 80),
  green5: rgb(148, 241, 143),
  red1: rgb(253, 0, 6),
  red2: rgb(170, 56, 59),
  red3: rgb(136, 0, 3),
  red4: rgb(254, 84, 88),
  red5: rgb(254, 151, 154),
)
#let comment-color = colors.red3
#let link-color = colors.blue3
#let cite-color = colors.green3

// LaTeX font sizes for a 12pt document.
#let sizes = (
  footnotesize: 10pt,
  normal: 12pt,
  large: 14.4pt,
  Large: 17.28pt,
  LARGE: 20.74pt,
  huge: 24.88pt,
)

// Nimbus Mono PS is URW's Courier clone, matching `\fontfamily{pcr}` in the
// LaTeX listings. It is bundled in `fonts/`; compile with `--font-path fonts`.
#let fonts = (
  serif: "New Computer Modern",
  mono: ("Nimbus Mono PS", "DejaVu Sans Mono"),
)

// ---------------------------------------------------------------------------
// State shared with the chapters
// ---------------------------------------------------------------------------

#let _final = state("thesis-final", false)

// Marks a page whose following page is an intentionally empty page.
#let _blank-after = <thesis-blank-after>
// Marks a page that gets no header.
#let _no-header = <thesis-no-header>
// Marks the start of the appendix (chapter numbering switches to letters).
#let _appendix-start = <thesis-appendix-start>
// Placed after the heading of the table of contents.
#let _toc-start = <thesis-toc-start>

// ---------------------------------------------------------------------------
// Macros (macros.tex)
// ---------------------------------------------------------------------------

// A note that disappears in the final version.
#let todo(body) = context if not _final.get() {
  text(fill: comment-color, emph[\[#body\]])
}
// `\ldots`: three spaced dots.
#let ldots = [.#h(0.16em).#h(0.16em).]
#let todots = todo[#ldots#h(0.16em)]

// Propositional formulas.
#let pand = sym.and
#let por = sym.or
#let pnot = sym.not
#let pequals = sym.arrow.l.r.double
#let pimplies = sym.arrow.r.double
#let pnimplies = sym.arrow.r.double.not
#let patmostone = $italic("atmost1")$
#let pchooseone = $italic("choose1")$

// Rules for tables in the style of the booktabs package.
#let toprule = table.hline(stroke: 0.08em)
#let midrule = table.hline(stroke: 0.05em)
#let bottomrule = table.hline(stroke: 0.08em)

// Ends the current page and continues on the next right (odd) page. A page
// inserted for that stays completely empty (no header).
#let blankpage() = {
  [#metadata(none)#_blank-after]
  pagebreak(to: "odd", weak: true)
}

// Like `pagebreak(to: "odd")`, but an inserted page keeps its header.
#let cleardoublepage() = pagebreak(to: "odd", weak: true)

// ---------------------------------------------------------------------------
// Numbering helpers
// ---------------------------------------------------------------------------

#let _is-german() = text.lang == "de"

// The formatted number of the chapter that contains `loc` ("3" or "A").
#let _chapter-number(loc) = {
  let appendix = query(selector(_appendix-start).before(loc)).len() > 0
  let n = counter(heading).at(loc).first()
  numbering(if appendix { "A" } else { "1" }, n)
}

// The chapter-relative number of a figure or equation, e.g. "3.1".
#let _element-number(el) = {
  let loc = el.location()
  let c = if el.func() == figure { el.counter } else { counter(math.equation) }
  _chapter-number(loc) + "." + str(c.at(loc).first())
}

// Numbering for figures and equations. Typst evaluates numbering functions
// where the number is displayed, so this is only correct at the element
// itself; references and outlines use `_element-number` instead.
#let _here-number(n) = context _chapter-number(here()) + "." + str(n)

// ---------------------------------------------------------------------------
// Cross references (varioref)
// ---------------------------------------------------------------------------

// A reference that, like `\vref`, mentions the page when the target is not on
// the current page.
#let vref(target) = context {
  let el = query(target).first()
  let there = el.location().page()
  let here-page = here().page()
  let de = _is-german()
  let suffix = if there == here-page {
    none
  } else if there == here-page + 1 {
    if de [auf der nächsten Seite] else [on the next page]
  } else if there == here-page - 1 {
    if de [auf der vorherigen Seite] else [on the previous page]
  } else {
    let page-numbering = el.location().page-numbering()
    let n = numbering(
      if page-numbering == none { "1" } else { page-numbering },
      ..counter(page).at(el.location()),
    )
    if de [auf Seite #n] else [on page #n]
  }
  ref(target)
  if suffix != none {
    [ ]
    link(el.location(), suffix)
  }
}

// ---------------------------------------------------------------------------
// Theorem-like environments (amsthm "plain" style)
// ---------------------------------------------------------------------------

#let _theorem-kinds = ("definition", "theorem", "lemma")

#let _theorem(kind, name) = (body, title: none) => figure(
  kind: kind,
  supplement: name,
  numbering: _here-number,
  outlined: false,
  {
    if title != none { metadata(title) }
    body
  },
)

#let definition = _theorem("definition", [Definition])
#let theorem = _theorem("theorem", [Theorem])
#let lemma = _theorem("lemma", [Lemma])

// ---------------------------------------------------------------------------
// Header (fancyhdr)
// ---------------------------------------------------------------------------

#let _slanted(body) = skew(ax: -12deg, reflow: true, body)

#let _header-mark(h, level) = {
  if h.numbering == none {
    h.body
  } else {
    let nums = counter(heading).at(h.location()).slice(0, level)
    let num = _chapter-number(h.location())
    if level > 1 {
      num += "." + nums.slice(1).map(str).join(".")
    }
    [#num. #h.body]
  }
}

#let _header() = context {
  let p = here().page()
  let on-page(sel) = query(sel).filter(el => el.location().page() == p)
  // Chapter pages use the "plain" style, which is empty.
  if on-page(heading.where(level: 1)).len() > 0 { return }
  if on-page(_no-header).len() > 0 { return }
  let blank = query(_blank-after).any(el => {
    let q = el.location().page()
    q == p - 1 and calc.odd(q)
  })
  if blank { return }

  let chapters = query(heading.where(level: 1).before(here()))
  if chapters.len() == 0 { return }
  let chapter = chapters.last()
  let number = counter(page).display()

  let content = if calc.even(p) {
    (number, _header-mark(chapter, 1))
  } else {
    // \rightmark: the first section on this page, else the current one.
    let sections = query(
      heading.where(level: 2).after(chapter.location()),
    ).filter(s => s.location().page() <= p)
    let first-here = sections.filter(s => s.location().page() == p)
    let section = if first-here.len() > 0 {
      first-here.first()
    } else if sections.len() > 0 {
      sections.last()
    }
    (if section != none { _header-mark(section, 2) }, number)
  }
  set text(size: sizes.normal)
  block(
    width: 100%,
    stroke: (bottom: 0.5pt),
    inset: (bottom: 3pt),
    grid(
      columns: (auto, 1fr, auto),
      _slanted(content.at(0)), [], _slanted(content.at(1)),
    ),
  )
}

// ---------------------------------------------------------------------------
// Outlines
// ---------------------------------------------------------------------------

#let _dots = box(width: 1fr, repeat(box(width: 0.5em, align(center)[.])))

#let _toc-line(el, indent, num-width, number, body, page, bold: false) = {
  let line = {
    h(indent)
    if number != none {
      box(width: num-width, number)
    }
    body
    if bold { h(1fr) } else { [ ]; _dots }
    box(width: 1.55em, align(right, text(fill: black, page)))
  }
  set text(weight: "bold") if bold
  link(el.location(), line)
}

#let _outline-entry(it) = {
  let el = it.element
  let loc = el.location()
  let page = {
    let page-numbering = loc.page-numbering()
    numbering(
      if page-numbering == none { "1" } else { page-numbering },
      ..counter(page).at(loc),
    )
  }
  if el.func() == heading {
    let number = if el.numbering != none {
      let nums = counter(heading).at(loc).slice(0, el.level)
      (_chapter-number(loc), ..nums.slice(1).map(str)).join(".")
    }
    let (indent, width) = (
      (0em, 1.5em),
      (1.5em, 2.3em),
      (3.8em, 3.2em),
      (7.0em, 4.1em),
    ).at(el.level - 1, default: (7.0em, 4.1em))
    if el.level == 1 {
      block(above: 1.5em, below: 0pt, _toc-line(
        el,
        indent,
        width,
        number,
        el.body,
        page,
        bold: true,
      ))
    } else {
      block(above: 0.52em, below: 0pt, _toc-line(
        el,
        indent,
        width,
        number,
        el.body,
        page,
      ))
    }
  } else {
    let caption = if el.caption != none { el.caption.body }
    block(above: 0.52em, below: 0pt, _toc-line(
      el,
      1.5em,
      2.3em,
      _element-number(el),
      caption,
      page,
    ))
  }
}

// ---------------------------------------------------------------------------
// Title page, title back, declaration
// ---------------------------------------------------------------------------

#let _titlepage(meta, de) = {
  [#metadata(none)#_no-header]
  set align(center)
  set par(justify: false, spacing: 6.6pt)
  v(1.3mm)
  meta.university
  v(0.4cm)
  meta.school
  v(2.0cm)
  meta.logo
  // `\ \\[0.4cm]`: an empty line and the extra space.
  v(14.5pt + 0.4cm + 3.6mm)
  // The LaTeX template prints thesis kind and title twice.
  for (above, below) in ((1cm, 1cm), (1.6cm, 1.6cm)) {
    text(size: sizes.large, meta.kind)
    v(above + 2.2mm)
    text(size: sizes.huge, weight: "bold", meta.title)
    v(below)
  }
  if de [Autor:] else [Author:]
  v(0.4cm - 1.5mm)
  text(size: sizes.huge, [#meta.forename #meta.surname])
  v(0.8cm)
  text(size: sizes.large, meta.date)
  v(0.8cm)
  if de [Betreuer:] else [Advisors:]
  for (i, advisor) in meta.advisors.enumerate() {
    if i > 0 { v(0.8cm) } else { v(0.4cm) }
    text(size: sizes.large, advisor.name)
    v(0.2cm)
    advisor.department
  }
}

#let _titleback(meta) = {
  [#metadata(none)#_no-header]
  v(1fr)
  set par(justify: false, spacing: 0.55em)
  block(width: 15cm)[
    *#meta.surname, #meta.forename:* \
    _#meta.title _ \
    #meta.kind, #meta.university, #meta.year.
  ]
}

#let _german-months = (
  "Januar",
  "Februar",
  "März",
  "April",
  "Mai",
  "Juni",
  "Juli",
  "August",
  "September",
  "Oktober",
  "November",
  "Dezember",
)

#let _format-date(date, de) = if de {
  [#date.day(). #_german-months.at(date.month() - 1) #date.year()]
} else {
  date.display("[month repr:long] [day padding:none], [year]")
}

#let _declaration(place, date, de) = {
  [#metadata(none)#_no-header]
  text(size: sizes.LARGE, weight: "bold")[Eigenständigkeitserklärung]
  v(24pt)
  [
    Hiermit versichere ich, dass ich die vorliegende Arbeit bisher bei keiner
    anderen Prüfungsbehörde eingereicht, sie selbstständig verfasst und keine
    anderen als die angegebenen Quellen und Hilfsmittel benutzt sowie Zitate
    kenntlich gemacht habe.
  ]
  v(36pt)
  [#place, #_format-date(date, de)]
}

// ---------------------------------------------------------------------------
// The document
// ---------------------------------------------------------------------------

// Unnumbered chapter that appears neither in the table of contents nor in the
// PDF bookmarks (like `\chapter*`).
#let _chapter-star(body) = heading(
  level: 1,
  numbering: none,
  outlined: false,
  body,
)
// Unnumbered chapter listed in the table of contents.
#let _chapter-toc(body) = heading(level: 1, numbering: none, body)

#let thesis(
  // Language of the fixed texts; German also selects A4 paper, English US
  // letter.
  german: true,
  // Omit the title page, the front matter and the declaration.
  draft: false,
  // Black links for the printed version.
  print: false,
  // Remove all TODOs.
  final: false,
  university: none,
  school: none,
  logo: none,
  // List of dictionaries with keys `name` and `department`.
  advisors: (),
  kind: none,
  forename: none,
  surname: none,
  title: none,
  date: none,
  year: none,
  // Plain-text title and author for the PDF metadata.
  pdf-title: none,
  pdf-author: none,
  abstract: none,
  acknowledgements: none,
  appendix: none,
  bibliography: none,
  // Place and date of the declaration of authorship.
  declaration-place: none,
  declaration-date: datetime.today(),
  body,
) = {
  let de = german
  let meta = (
    university: university,
    school: school,
    logo: logo,
    advisors: advisors,
    kind: kind,
    forename: forename,
    surname: surname,
    title: title,
    date: date,
    year: year,
  )

  set document(
    title: pdf-title,
    author: if pdf-author != none { pdf-author } else { () },
  )
  set page(
    paper: if de { "a4" } else { "us-letter" },
    margin: (left: 30mm, right: 30mm, top: 30mm, bottom: 25mm),
    header-ascent: 22pt,
    header: _header(),
    footer: none,
    numbering: "i",
  )
  set text(
    font: fonts.serif,
    size: sizes.normal,
    lang: if de { "de" } else { "en" },
    hyphenate: true,
  )
  set par(justify: true, leading: 0.525em, spacing: 1.13em, first-line-indent: 0pt)
  set raw(theme: "listing.tmTheme")
  show raw: set text(font: fonts.mono, size: sizes.footnotesize)
  set list(indent: 1em)
  set enum(indent: 1em)

  _final.update(final)

  // Links, references and citations (hyperref with colorlinks).
  show link: set text(fill: link-color) if not print
  show footnote: set text(fill: link-color) if not print
  show cite: set text(fill: cite-color) if not print

  // Footnotes.
  set footnote.entry(
    separator: line(length: 2in, stroke: 0.4pt),
    indent: 1.3em,
    gap: 0.4em,
  )
  show footnote.entry: set text(size: sizes.footnotesize)
  show footnote.entry: set par(leading: 0.5em)

  // Headings.
  set heading(numbering: "1.1")
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): it => {
    cleardoublepage()
    // Per-chapter numbering of figures, equations and footnotes.
    for kind in (image, table, raw, .._theorem-kinds) {
      counter(figure.where(kind: kind)).update(0)
    }
    counter(math.equation).update(0)
    counter(footnote).update(0)
    set par(justify: false)
    set text(size: sizes.huge)
    if it.numbering != none {
      v(0.2 * (page.height - 55mm) + 35pt)
      block(
        below: 54pt,
        grid(
          columns: (auto, 1fr),
          column-gutter: 0.45em,
          [#_chapter-number(it.location()).], it.body,
        ),
      )
    } else {
      // The table of contents is set without paragraph skip.
      let toc = query(selector(_toc-start).before(it.location())).len() == 0
      v(if toc { 74pt } else { 82pt })
      block(below: if toc { 58pt } else { 64pt }, it.body)
    }
  }
  let section-heading(it, size, above, below) = {
    set text(size: size)
    set par(justify: false)
    block(above: above, below: below, sticky: true, {
      if it.numbering != none and it.level <= 4 {
        let nums = counter(heading).at(it.location()).slice(1, it.level)
        box((_chapter-number(it.location()), ..nums.map(str)).join("."))
        h(1em)
      }
      it.body
    })
  }
  show heading.where(level: 2): it => section-heading(it, sizes.Large, 24pt, 15.7pt)
  show heading.where(level: 3): it => section-heading(it, sizes.large, 21pt, 14pt)
  show heading.where(level: 4): it => section-heading(it, sizes.normal, 20pt, 14pt)
  // `\paragraph`: never numbered and not in the table of contents.
  show heading.where(level: 5): it => block(
    above: 24pt,
    below: 15pt,
    sticky: true,
    text(size: sizes.normal, it.body),
  )

  // Figures, tables and listings.
  set figure(numbering: _here-number, gap: 1em)
  set figure.caption(separator: [: ])
  show figure.caption: set par(justify: false)
  show figure.where(kind: raw): set figure(
    supplement: if de [Quelltext] else [Listing],
  )
  show figure: set block(above: 1.5em, below: 1.5em)
  show figure: it => {
    if it.kind in _theorem-kinds {
      let title = it.body.children.find(c => c.func() == metadata)
      block(width: 100%, above: 1.2em, below: 1.2em, align(left, {
        strong[#it.supplement #it.counter.display(it.numbering)]
        if title != none [ (#title.value)]
        strong[.]
        [ ]
        emph(it.body)
      }))
    } else {
      it
    }
  }
  set table(stroke: none, inset: (x: 6pt, y: 5pt))
  show table: set text(bottom-edge: "descender")

  // Code listings in the style of the "java" listings style.
  show raw.where(block: true): it => {
    // Line numbers to the left of the frame (xleftmargin + framesep).
    show raw.line: line => {
      h(-4pt - 3pt - 2.5em)
      box(width: 2em, align(right, text(
        font: fonts.serif,
        size: sizes.footnotesize,
        str(line.number),
      )))
      h(0.5em + 4pt + 3pt)
      line.body
    }
    set par(justify: false)
    pad(x: 4pt, block(
      width: 100%,
      stroke: 0.4pt,
      inset: 3pt,
      align(left, it),
    ))
  }
  set raw(tab-size: 4)

  // Equations.
  set math.equation(numbering: n => [(#_here-number(n))])

  // References.
  show ref: it => {
    let el = it.element
    if el == none { return it }
    let supplement(default) = if it.supplement == auto { default } else {
      it.supplement
    }
    if el.func() == heading and el.numbering != none {
      let nums = counter(heading).at(el.location()).slice(1, el.level)
      let number = (_chapter-number(el.location()), ..nums.map(str)).join(".")
      let name = if el.level == 1 {
        if de [Kapitel] else [Chapter]
      } else {
        if de [Abschnitt] else [Section]
      }
      link(el.location(), [#supplement(name)~#number])
    } else if el.func() == figure {
      link(el.location(), [#supplement(el.supplement)~#_element-number(el)])
    } else if el.func() == math.equation {
      let name = if de [Formel] else [Equation]
      link(el.location(), [#supplement(name)~#_element-number(el)])
    } else {
      it
    }
  }
  show ref: set text(fill: link-color) if not print

  // Outlines.
  set outline(depth: 4, indent: 0pt)
  show outline.entry: _outline-entry

  // Bibliography.
  set std.bibliography(style: "alpha.csl", title: none)
  show std.bibliography: set par(justify: true)

  // --- Front matter ---------------------------------------------------------

  if not draft {
    _titlepage(meta, de)
    blankpage()
    _titleback(meta)
    blankpage()

    _chapter-star(if de [Inhaltsangabe] else [Abstract])
    abstract
    blankpage()

    _chapter-star(if de [Danksagung] else [Acknowledgements])
    acknowledgements
    blankpage()

    {
      _chapter-star(if de [Inhaltsverzeichnis] else [Contents])
      [#metadata(none)#_toc-start]
      set par(spacing: 0pt)
      outline(title: none)
    }
    blankpage()

    _chapter-toc(if de [Abbildungsverzeichnis] else [List of Figures])
    outline(title: none, target: figure.where(kind: image))

    _chapter-toc(if de [Tabellenverzeichnis] else [List of Tables])
    outline(title: none, target: figure.where(kind: table))
    blankpage()

    _chapter-toc(if de [Quelltextverzeichnis] else [List of Code Listings])
    outline(title: none, target: figure.where(kind: raw))
  }

  // --- Main matter ----------------------------------------------------------

  cleardoublepage()
  set page(numbering: "1")
  counter(page).update(1)

  body

  if appendix != none {
    [#metadata(none)#_appendix-start]
    counter(heading).update(0)
    appendix
  }

  if bibliography != none {
    _chapter-toc(if de [Literaturverzeichnis] else [Bibliography])
    bibliography
  }

  if not draft {
    cleardoublepage()
    _declaration(declaration-place, declaration-date, de)
  }
}
