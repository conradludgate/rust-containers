// Typst adaptation licensed under CC BY 4.0 https://creativecommons.org/licenses/by/4.0/
// Redrawn with CeTZ from Raph Levien's CC BY sheet, v0.0.4.
// https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit
//
// Compile with "typst compile rust-containers.typ". The page layout is at
// the end. Each panel uses local coordinates in points, with y growing down.
// Dimensions follow the original drawing. Field widths are illustrative,
// and the order shown for Rust types is not generally an ABI guarantee.

#import "@preview/cetz:0.4.2"
#import cetz.draw: rect, content, line, bezier, scope, translate

#let page-width = 1536
#let page-height = 855
#set page(width: page-width * 1pt, height: page-height * 1pt, margin: 0pt, fill: white)
#set document(title: "Rust container cheat sheet — CeTZ reconstruction")
#set text(font: ("Liberation Sans", "Libertinus Serif"), size: 16.7pt)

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

#let allocation(x, y, width) = rect(
  (x, -y), (x + width, -y - 52),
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

// Box<T> owns its pointee. Dropping the box drops T and releases any
// allocation. A borrowed &T only grants access for the borrow's lifetime.
// For sized T both handles are thin, even when T occupies zero bytes.
#let sized-pointer(owned: false) = {
  label(1, -13, code(if owned {blue("Box") + "<T>"} else {"&T"}))
  field(0, 0, "ptr", pointer)
  if owned { allocation(-13, 52, 142) }
  field(0, 65, "T", value, width: 116)
  arrow((32, 26), (58, 64))
  label(if owned {-11} else {-24}, if owned {116} else {102}, [where #mono("T: " + blue("Sized"))])
}

// Vec owns a contiguous buffer. Only the first len elements are live.
// A push can use spare capacity without moving the existing elements.
// String adds the invariant that the live bytes form valid UTF-8.
#let vector() = {
  title(1, -13, "Vec")
  row(0, 0, (("ptr", pointer), ("cap", count), ("len", count)))
  allocation(-12, 52, 218)
  elements(0, 65, 3, spare: 2)
  arrow((39, 26), (20, 64))
  brace(0, 104, 116)
  brace(0, 130, 194)
  label(15, 127, [len])
  label(105, 154, [cap])
  label(-3, 179, small([Note: #mono(blue("String")) has same]))
  label(-3, 197, small([memory layout as #mono("Vec<u8>")]))
}

// Both slice pointers carry a length because [T] has no compile-time size.
// Box<[T]> owns exactly len elements. &[T] can start inside a larger array.
// The length of &str counts UTF-8 bytes, not Unicode scalar values.
#let slice-header() = row(0, 0, (("ptr", pointer), ("len", count)))
#let boxed-slice() = {
  title(1, -13, "Box", arg: "<[T]>")
  slice-header()
  allocation(-13, 52, 141)
  elements(0, 65, 3)
  arrow((39, 26), (20, 64))
  brace(0, 107, 116)
  label(15, 132, [len])
}

#let borrowed-slice() = {
  label(0, -13, code(blue("&[T]")))
  slice-header()
  elements(-38, 64, 5, borrowed: range(1, 4))
  arrow((33, 26), (20, 63))
  brace(0, 94, 116)
  label(15, 119, [len])
  label(-28, 144, small([Note: #mono(blue("&str")) has same]))
  label(-28, 162, small([memory layout as #mono("&[u8]")]))
}

// Converting Vec to Box<[T]> discards excess capacity and may reallocate.
// The reverse conversion reuses the boxed slice's storage.
#let conversions() = {
  let style = (
    stroke: (paint: rgb("#555555"), thickness: 1.3pt, dash: (6pt, 5pt)),
    mark: (end: "stealth", fill: rgb("#666666"), length: 10pt, width: 8pt),
  )
  bezier((364, -36), (556, -36), (420, -10), (512, -10), ..style)
  bezier((600, -228), (427, -228), (560, -255), (470, -254), ..style)
  for (x, y, name) in ((403, 34, "into_boxed_slice"), (481, 235, "into_vec")) {
    label(x, y, text(font: "DejaVu Sans Mono", size: 12.5pt, fill: gray, name))
  }
}

// Dynamic dispatch pairs the address of a concrete value with metadata
// identifying how to call its trait methods. Here two values of the same
// type use the same vtable. Only the boxed handle owns its value.
// The table is schematic. The drop slot can be null when no drop is needed.
#let trait-objects() = {
  label(1, -13, code("Box<dyn " + blue("Trait") + ">"))
  label(207, -13, code("&dyn " + blue("Trait")))
  for x in (0, 206) {
    row(x, 0, (("data", pointer), ("vtable", pointer)))
  }
  deref((142, 13), (194, 13))
  allocation(-12, 50, 116)
  for x in (0, 181) { field(x, 65, "T", value, width: 91) }
  arrow((38, 26), (46, 64))
  arrow((240, 26), (227, 64))
  arrow((98, 26), (207, 166), dark: true)
  arrow((304, 26), (258, 166), dark: true)

  let entries = (
    (blue("destructor"), function), ("size", count), ("align", count),
    ("method1", function), ("method2", function),
  )
  for (i, (name, color)) in entries.enumerate() {
    field(168, 166 + i * 25.7, name, color, width: 141)
  }
}

// Cloning an Rc or Arc increments the strong count and shares the same T.
// Arc uses atomic counters so different threads can manage ownership.
// The strong owners collectively hold one implicit weak reference. When
// the last strong owner drops, T is dropped, but outstanding Weak handles
// keep the backing allocation alive until the last of them is gone.
#let shared-owner(name, counter-color) = {
  title(0, -13, name)
  field(0, 0, "ptr", pointer)
  allocation(-13, 50, 270)
  row(0, 63, (("strong", counter-color), ("weak", counter-color), ("T", value, 115)))
  arrow((32, 26), (49, 63))
}

// A Weak made by downgrade points into the same allocation as its
// strong counterpart. It keeps the storage alive without keeping T alive.
#let weak-handle(module) = {
  label(77, 13, code(module + "::" + blue("Weak") + "<T>"))
  field(0, 0, "ptr", pointer)
  arrow((32, 0), (49, -37))
}

// A MutexGuard grants exclusive access to T and unlocks on drop.
// Poisoning warns later callers that a panic may have interrupted an update.
// Linux stores the futex word inline. Uncontended locking uses atomics,
// and a waiting thread can sleep on the same word via the kernel.
#let mutex() = {
  title(0, -13, "Mutex")
  row(0, 0, (("lock", atomic), ("poison", atomic), ("T", value, 115)), gap: 0.5)
  label(0, 45, small([Lock state is inline on Linux.]))
  label(0, 64, small([No separate heap allocation.]))
}

// Cell allows replacement through a shared reference without lending out
// a reference to the old value. RefCell instead tracks borrows at runtime.
// Its counter is zero when free, positive for shared guards and negative
// for exclusive guards, including guards split over disjoint subfields.
#let cells() = {
  title(1, -13, "Cell")
  title(169, -13, "RefCell")
  field(0, 0, "T", value, width: 116)
  row(169, 0, (("borrow", count), ("T", value, 116)), gap: 0.5)
}

// Each row is an alternative state of the same storage. In this example
// a separate discriminant selects which payload is live. The white tail
// is unused by that variant. Real layouts also depend on alignment.
#let tagged-enum() = {
  title(-5, -12, "enum", arg: " {A, B, C}")
  let variants = (("A", 81), ("B", 115), ("C", 50))
  for (i, (name, width)) in variants.enumerate() {
    let y = i * 37
    field(0, y, "tag", count)
    field(65, y, "", white, width: 115)
    field(65, y, name, value, width: width)
    if i + 1 < variants.len() { label(-19, y + 31, small("or")) }
  }
  label(-5, 111, small([Also basis of #blue("Result"), #blue("Cow"), etc.]))
}

// All 256 byte values are valid u8 payloads, so distinguishing None
// requires more space. NonZeroU8 leaves zero available as a niche.
// Both examples show the same two alternatives. The tag values on
// the left illustrate a common encoding rather than a fixed ABI.
#let options() = {
  title(0, -13, "Option", arg: "<u8>")
  title(178, -13, "Option", arg: "<NonZeroU8>")
  label(-85, 13, mono("Some(42)"))
  label(-85, 49, mono("None"))

  row(0, 0, (("1", count), ("42", value)))
  row(0, 36, (("0", count), ("", white)))
  field(178, 0, "42", value)
  field(178, 36, "0", white)

  label(0, 80, small([Tag + value (2 bytes)]))
  label(178, 80, small([Zero encodes None (1 byte)]))
  label(0, 105, small([A #blue("niche") is a bit pattern the payload can’t use.]))
}

#let legend() = {
  label(1, -45, text(font: ("Z003", "Caveat", "Libertinus Serif"), size: 51pt, [Legend]))
  let samples = (
    (0, "ptr", pointer, "4/8 bytes (usize)"),
    (53, "size", count, "size, count or tag"),
    (106, "atomic", atomic, "atomic state"),
    (158, "fn", function, "4/8 bytes"),
  )
  for (y, name, color, description) in samples {
    field(0, y, blue(name), color)
    label(80, y + 14, description)
  }
  allocation(-25, 207, 115)
  label(-10, 234, code("allocation"))
  label(97, 223, [#blue("heap") allocation,])
  label(97, 244, [implies ownership])
  field(-13, 284, "T", value, width: 91)
  label(92, 297, [user defined type])
  deref((1, 342), (67, 342))
  label(80, 342, blue("deref"))
}

// Page layout. A panel's origin is the top left of its first field.
// Arrows spanning two panels use page coordinates.
#place(top + left, cetz.canvas(length: 1pt, {
  rect((0, 0), (page-width, -page-height), stroke: none)

  panel(86, 74, sized-pointer(owned: true))
  panel(99, 299, sized-pointer())
  deref((151, 209), (158, 267))

  panel(266, 74, vector())
  panel(524, 74, boxed-slice())
  conversions()
  deref((390, 285), (463, 371))
  deref((633, 220), (641, 278))
  panel(518, 299, borrowed-slice())
  panel(741, 73, trait-objects())

  panel(86, 504, shared-owner("Rc", count))
  panel(394, 504, shared-owner("Arc", atomic))
  deref((208, 530), (179, 427))
  deref((373, 517), (249, 427))
  panel(86, 630, weak-handle("rc"))
  panel(394, 630, weak-handle("sync"))
  panel(724, 504, mutex())
  panel(556, 719, cells())

  panel(1054, 498, tagged-enum())
  panel(1090, 677, options())
  panel(1269, 137, legend())
  let original = "https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit"
  label(31, 818, link(original)[Adapted from Raph Levien’s Rust container cheat sheet v0.0.4, © 2017 Google Inc. (CC BY)])
  label(1269, 818, link("https://creativecommons.org/licenses/by/4.0/")[Adaptation · CC BY 4.0])
}))
