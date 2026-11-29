#import "../template/lib.typ": *
#import "../config.typ": *

= Example Chapter <example>

// In diesem Kapitel beschreiben Sie Ihren eigenen Beitrag
// - Es muss klar sein, worin die eigentliche Innovation besteht

This chapter gives you some examples how to include graphics, create tables, or
include code listings. But first, we start with a short description how you can
efficiently cite in Typst. The following footnote shows you how to reference
URLs and where this document is available online.#footnote[
  #link("http://www.ovgu.de/tthuem")
]

== Citation

There are several types of literature. The most citations are workshop and
conference papers. Please use the inproceedings-tag for those citations (e.g.,
@KAK:GPCE09). You should have short-hands for workshop and conference names to
be sure the naming is consistent and uniform (see our BibTeX files how to do
that).

Slightly different are articles published in journals (e.g., @KG:SME06). Make
sure you that the volume and number-tags are present and that no inproceeding
is tagged as article or vice versa.

You might want to take a look at the example BibTeX file to find out how to
cite books~@CE:BOOK00, technical reports~@KCHNP:TR90, websites~@Coq:website,
PhD theses, or master theses~@B:PHD03 @R:MT09.

== Formulas

There are different types of mathematical environments to set formulas. The
equation $E = m dot c^2$ is an inline formula. But you can also have formulas
at a separate line (see #vref(<eq:ex>)).

$
  P = lr(
    (cal(A) pimplies (cal(B) pequals cal(C)) pand (cal(B) pequals cal(D))),
    size: #120%,
  ) pand (cal(B) pimplies cal(A)) pand (cal(C) pimplies cal(A))
  pand (cal(D) pimplies cal(A))
$ <eq:ex>

If you need multiple lines that are aligned to each other, you might want to
use the following code.

#{
  let fG = "GraphLibrary"
  let fE = "Edges"
  let fA = "Algorithms"
  let fD = "Directed"
  let fU = "Undirected"
  let fN = "Number"
  let fC = "Cycle"
  math.equation(block: true, numbering: none, $
    & fG \
    pand #h(10pt) & (fG pimplies fE) pand (fE por fA pimplies fG) \
    pand #h(10pt) & (fE pequals fD por fU) pand (pnot fD por pnot fU) \
    pand #h(10pt) & (fA pequals fN por fC) \
    pand #h(10pt) & (fC pimplies fD).
  $)
}

== Graphics

In #vref(<fig:ex>), we give a small example how to insert and reference a
figure.

#figure(
  image("../pics/model.pdf", width: 1.25 * 173.76pt),
  caption: [A feature model representing a graph product line],
) <fig:ex>

== Tables

#vref(<tab:ex>) shows the result of a simple table.

#figure(
  table(
    columns: 2,
    align: center,
    toprule,
    [Group Type], [Propositional Formula],
    midrule,
    [And],
    // Escaped parentheses keep their normal size.
    $\(P pimplies C_(k_1) and dots and C_(k_m)\) pand (C_1 or dots or C_n pimplies P)$,
    [Or], $P pequals C_1 or dots or C_n$,
    [Alternative],
    $\(P pequals C_1 or dots or C_n\) pand "atmost"1(C_1, dots, C_n)$,
    bottomrule,
  ),
  caption: [Mapping a feature model to a propositional formula],
) <tab:ex>

== Code Listings

In #vref(<lst:ex>), we give an example of a source code listing.

#figure(
  placement: auto,
  caption: [Java source code],
  ```java
  class A extends Object {
  	A() { super(); }
  }
  class B extends Object {
  	B() { super(); }
  }
  class Pair extends Object {
  	Object fst;
  	Object snd;
  	Pair(Object fst, Object snd) {
  		super(); this.fst=fst; this.snd=snd;
  	}
  	Pair setfst(Object newfst) {
  		return new Pair(newfst, this.snd);
  	}
  }
  ```,
) <lst:ex>
