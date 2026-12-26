// Typst adaptation licensed under CC BY 4.0 https://creativecommons.org/licenses/by/4.0/
// Redrawn with CeTZ from Raph Levien's CC BY sheet, v0.0.4.
// https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit
// Coordinates are in points, measured from the top left of each panel.
#import "@preview/cetz:0.4.2"
#import cetz.draw: rect, content, line, bezier, scope, translate

#let page-width = 1536
#let page-height = 855
// Drawing vocabulary shared by the panels and legend.
#let pointer = rgb("#d1e5f3")
#let count = rgb("#d9ead3")
#let atomic = rgb("#d9d2e9")
#let value = rgb("#f4cccc")
#let function = rgb("#dbcd9c")
#let heap = rgb("#fff2cc")
#let word = 64.5
#let field-height = 26
#let element-width = 38.6

#let code(body) = text(font: ("DejaVu Sans Mono", "DejaVu Sans"), size: 15.4pt, body)
#let mono(body) = text(font: "DejaVu Sans Mono", size: 13.4pt, body)
#let small(body) = text(size: 15pt, body)
#let blue(body) = text(fill: rgb("#252591"), body)
#let label(x, y, body) = content((x, -y), body, anchor: "west")
#let title(x, y, name, arg: "<T>") = label(x, y, code(blue(name) + arg))
#let panel(x, y, body) = scope({
  translate((x, -y))
  body
})

#let allocation(x, y, width, height: 52) = rect(
  (x, -y), (x + width, -y - height),
  fill: heap, stroke: 1.3pt + rgb("#494949"),
)

#let field(x, y, name, color, width: word) = {
  rect((x, -y), (x + width, -y - field-height), fill: color, stroke: 1.7pt + rgb("#161616"))
  content((x + width / 2, -y - 13.5), code(name))
}

// Fields are (label, colour) pairs with an optional width. The small
// gap between some fields preserves the hand-drawn spacing of the original.
#let row(x, y, fields, gap: 0) = {
  let cursor = x
  for entry in fields {
    let (name, color, ..widths) = entry
    let width = widths.at(0, default: word)
    field(cursor, y, name, color, width: width)
    cursor += width + gap
  }
}

// Initialisation determines which slots contain a T. A borrow only changes
// the highlight, so elements on either side of a subslice keep their labels.
#let elements(x, y, initialized, spare: 0, borrowed: none) = {
  for i in range(initialized + spare) {
    let live = i < initialized
    let highlighted = live and (borrowed == none or i in borrowed)
    field(x + i * element-width, y, if live {"T"} else {""},
      if highlighted {value} else {white}, width: element-width)
  }
}

#let arrow(from, to, dotted: false, dark: false) = {
  let pen = if dotted {
    (paint: gray, thickness: 1.2pt, dash: (1.5pt, 4.5pt))
  } else if dark { 1.6pt + black } else { 1.2pt + rgb("#555555") }
  let head = (end: "stealth", fill: if dark {black} else {rgb("#666666")}, length: 9pt, width: 7pt)
  line((from.first(), -from.last()), (to.first(), -to.last()), stroke: pen, mark: head)
}

#let deref(from, to) = arrow(from, to, dotted: true)

// Mirror one half of the brace around its midpoint.
#let brace(x, y, width) = {
  let middle = x + width / 2
  for side in (-1, 1) {
    let edge = middle + side * width / 2
    let shoulder = edge - side * 12
    let inner = middle + side * 12
    bezier((edge, -y), (shoulder, -y - 12), (edge, -y - 6), (edge, -y - 12), stroke: 1.6pt)
    line((shoulder, -y - 12), (inner, -y - 12), stroke: 1.6pt)
    bezier((inner, -y - 12), (middle, -y - 24), (middle, -y - 12), (middle, -y - 18), stroke: 1.6pt)
  }
}

// Use the same page geometry and font defaults for each standalone sheet.
#let sheet(body) = {
  set page(width: page-width * 1pt, height: page-height * 1pt, margin: 0pt, fill: white)
  set text(font: ("Liberation Sans", "Libertinus Serif"), size: 16.7pt)
  place(top + left, cetz.canvas(length: 1pt, {
    rect((0, 0), (page-width, -page-height), stroke: none)
    body
  }))
}
