// Rust container cheat sheet, page two. CC BY 4.0.
// Compile independently with typst compile rust-collections.typ
#import "drawing.typ": *
#set document(title: "Rust container cheat sheet — Collections and allocation")

#let note(x, y, body) = label(x, y, small(body))
#let ptr = ("ptr", pointer)
#let length = ("len", count)
#let capacity = ("cap", count)
#let vec-fields = (ptr, capacity, length)
#let counters = (("strong", atomic), ("weak", atomic))

// A sequence of named slots. An empty string is unused storage.
#let slots(x, y, items, width: element-width, color: value) = {
  for (i, item) in items.enumerate() {
    field(x + i * width, y, item, if item == "" {white} else {color}, width: width)
  }
}

// The array length is part of its type, so neither the inline array nor
// the pointer to the boxed array needs to carry it at runtime.
#let arrays() = {
  label(0, -16, code("[T; 3]"))
  elements(0, 0, 3)
  title(167, -16, "Box", arg: "<[T; 3]>")
  field(167, 0, "ptr", pointer)
  allocation(154, 64, 142)
  elements(167, 77, 3)
  arrow((199, 26), (221, 77))
  note(0, 51, [Inline storage])
  note(0, 145, [Length is part of both types.])
}

// Unsizing an Arc to a slice moves length metadata into the handle.
// Arc<Vec<T>> points at a sized Vec whose buffer lives elsewhere.
#let shared-slice() = {
  title(0, -16, "Arc", arg: "<[T]>")
  row(0, 0, (ptr, length))
  allocation(-13, 64, 271)
  row(0, 77, counters)
  elements(129, 77, 3)
  arrow((32, 26), (49, 77))
  note(0, 145, [One allocation])
}

#let shared-vector() = {
  title(0, -16, "Arc", arg: "<Vec<T>>")
  field(0, 0, "ptr", pointer)
  allocation(-13, 64, 349)
  row(0, 77, counters + vec-fields)
  arrow((32, 26), (49, 77))
  allocation(129, 138, 181)
  elements(142, 151, 3, spare: 1)
  arrow((161, 103), (161, 151))
  note(0, 146, [Two allocations])
}

// Borrowed and owned are alternatives. to_mut clones the borrowed text
// on first mutation, then subsequent calls reuse the owned String.
#let cow() = {
  title(0, -16, "Cow", arg: "<'a, str>")
  label(0, 13, mono("Borrowed"))
  row(96, 0, (ptr, length))
  label(242, 13, code("&str"))
  label(0, 102, mono("Owned"))
  row(96, 89, vec-fields)
  label(302, 102, code("String"))
  arrow((159, 33), (159, 82), dotted: true)
  label(174, 57, mono(blue("to_mut()")))
  note(0, 145, [Clones only when mutable access is requested.])
}

// Six live elements span the end and start of an eight-slot buffer.
// as_slices returns the two runs in logical order without moving them.
#let deque() = {
  title(0, -16, "VecDeque")
  row(0, 0, (ptr, ("cap 8", count), ("head 5", count), ("len 6", count)))
  allocation(-13, 55, 370)
  slots(0, 68, ("D", "E", "F", "", "", "A", "B", "C"), width: 43)
  arrow((32, 26), (21, 68))
  brace(0, 108, 129)
  brace(215, 108, 129)
  label(12, 145, mono("second slice"))
  label(234, 145, mono("first slice"))
  note(0, 181, [#mono(blue("as_slices()")) returns #mono("[A, B, C]") then #mono("[D, E, F]")])
}

// A BinaryHeap is a Vec in heap order. The tree at right is a logical
// view of the same slots, with no per-node allocations. The final level
// fills from the left, so indices 7 and 8 both belong under index 3.
#let heap-tree(items) = {
  let positions = (
    (590, 5),
    (478, 61), (702, 61),
    (422, 117), (534, 117), (646, 117), (758, 117),
    (394, 173), (450, 173),
  )
  for i in range(1, items.len()) {
    let parent = calc.floor((i - 1) / 2)
    let (px, py) = positions.at(parent)
    let (x, y) = positions.at(i)
    line((px, -py), (x, -y), stroke: 1.4pt + connector)
  }
  for (i, item) in items.enumerate() {
    let (x, y) = positions.at(i)
    content((x, -y), box(fill: white, inset: 3pt, code(item)))
  }
}

#let binary-heap() = {
  let items = ("9", "7", "8", "6", "4", "5", "1", "2", "3")
  title(0, -16, "BinaryHeap")
  row(0, 0, vec-fields)
  allocation(-13, 55, items.len() * element-width + 26)
  slots(0, 68, items)
  arrow((32, 26), (element-width / 2, 68))
  note(0, 145, [Max-heap stored in a Vec])
  heap-tree(items)
}

// Each list node owns space for an element and two links. The arrows
// connect adjacent nodes in both directions. The outer links are null.
#let linked-list() = {
  title(0, -16, "LinkedList")
  row(0, 0, (("head", pointer), ("tail", pointer), length))
  for (i, item) in ("A", "B", "C").enumerate() {
    let x = i * 189
    allocation(x - 10, 84, 157)
    row(x, 97, (
      (if i == 0 {"null"} else {"prev"}, pointer, 49),
      (item, value, 39),
      (if i == 2 {"null"} else {"next"}, pointer, 49),
    ))
  }
  // Draw links over the allocation borders so both arrowheads stay visible.
  for x in (0, 189) {
    arrow((x + 137, 104), (x + 189, 104))
    arrow((x + 189, 116), (x + 137, 116))
  }
  arrow((32, 26), (70, 96))
  arrow((97, 26), (445, 96))
  note(0, 165, [One allocation per node])
}

#let key() = {
  label(0, 0, text(font: ("Z003", "Caveat", "Libertinus Serif"), size: 44pt, [Legend]))
  for (i, (name, color, meaning)) in (
    ("ptr", pointer, "pointer"), ("size", count, "size, count or tag"),
    ("atomic", atomic, "atomic counter"), ("T", value, "stored value"),
    ("", white, "unused slot"),
  ).enumerate() {
    let y = 29 + i * 32
    field(0, y, name, color)
    label(80, y + 13, meaning)
  }
  allocation(0, 189, word, height: 26)
  label(80, 202, "heap allocation")
}

#sheet({
  panel(88, 70, arrays())
  panel(490, 70, shared-slice())
  panel(843, 70, shared-vector())
  panel(1260, 60, key())

  panel(122, 337, cow())
  panel(658, 337, linked-list())

  panel(122, 582, deque())
  panel(658, 582, binary-heap())

  label(32, 822, [Rust container cheat sheet · 02   Collections and allocation])
  label(711, 822, small([Based on Raph Levien’s original, © 2017 Google Inc. (CC BY)]))
  label(1275, 822, link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0])
})
