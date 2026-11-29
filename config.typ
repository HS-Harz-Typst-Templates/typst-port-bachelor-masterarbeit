// Settings shared by thesis.typ and the chapters.

// Fixed texts in German and A4 paper; English and US letter otherwise.
#let german = true

// Picks the German or English variant.
#let ifgerman(de, en) = if german { de } else { en }
