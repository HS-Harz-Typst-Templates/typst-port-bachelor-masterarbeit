#import "template/lib.typ": *
#import "config.typ": *

// ---------------------------------------------------------------------------
// Meta
// ---------------------------------------------------------------------------

#show: thesis.with(
  german: german,
  // Omit the title page, the front matter and the declaration.
  draft: false,
  // Black links for the printed version.
  print: false,
  // Remove all TODOs.
  final: false,

  university: ifgerman(
    [Hochschule Harz -- Hochschule für angewandte Wissenschaften],
    [Hochschule Harz -- University of Applied Studies and Research],
  ),
  school: ifgerman(
    [Fachbereich Automatisierung und Informatik],
    [Automation and Computer Sciences],
  ),
  logo: image("pics/hsh-logo-blank.png", width: 416pt),
  advisors: (
    (
      name: [Prof. #todo[Name]],
      department: [#ifgerman[Fachbereich][Department of] #todots],
    ),
  ),
  kind: ifgerman[Masterarbeit][Master's Thesis],
  // kind: ifgerman[Bachelorarbeit][Bachelor Thesis],
  forename: ifgerman(todo[Vorname], todo[Forename]),
  surname: ifgerman(todo[Nachname], todo[Surname]),
  title: ifgerman(todo[Titel der Arbeit], todo[The Title of the Thesis]),
  date: ifgerman(todo[13\. Monat 2014], todo[Month 13, 2014]),
  year: todo[2014],
  pdf-title: ifgerman("Titel der Arbeit", "The Title of the Thesis"),
  pdf-author: ifgerman("Vorname Nachname", "Forename Surname"),

  declaration-place: [Wernigerode],

  abstract: include "chapters/abstract.typ",
  acknowledgements: ldots,
  appendix: include "chapters/appendix.typ",
  bibliography: bibliography("literature/literature.bib"),
)

// ---------------------------------------------------------------------------
// Chapters
// ---------------------------------------------------------------------------

#include "chapters/introduction.typ"
#include "chapters/background.typ"
#include "chapters/example.typ"
#include "chapters/evaluation.typ"
#include "chapters/relatedwork.typ"
#include "chapters/conclusion.typ"
#include "chapters/futurework.typ"
