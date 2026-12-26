// CC BY 4.0. Compile with typst compile rust-btree.typ
// https://doc.rust-lang.org/src/alloc/collections/btree/node.rs.html
// https://doc.rust-lang.org/src/alloc/collections/btree/map.rs.html
#import "drawing.typ": *
#set document(title: "Rust container cheat sheet — BTreeMap")

// B = 6 in the illustrated implementation. The root can have fewer
// keys than its children. Non-root nodes here each hold six entries.
#let capacity = 11
#let separators = (30, 70)
#let leaves = (
  (3, 7, 11, 14, 18, 26),
  (32, 38, 42, 51, 58, 63),
  (71, 75, 80, 86, 91, 99),
)
#let query = 42
#let total = separators.len() + leaves.flatten().len()
#let note(x, y, body) = label(x, y, small(body))
#let heading(x, y, body) = label(x, y, text(size: 20pt, weight: "bold", body))
#let key-value(k, is-key) = if is-key {str(k)} else {"v" + str(k)}

// Each row represents a separate contiguous array. Exactly len slots
// are initialised in keys and vals, and len + 1 in an internal node's edges.
#let entries(keys, pitch, start) = {
  for (y, name) in ((0, "keys"), (31, "vals")) {
    label(0, y + 13, mono(name))
    for i in range(capacity) {
      let key = keys.at(i, default: none)
      let body = if key == none {""} else {key-value(key, y == 0)}
      field(start + i * pitch, y, body,
        if key == none {white} else if key == query {focus} else {value}, width: pitch)
    }
  }
}

#let root() = {
  title(88, -19, "InternalNode", arg: "<K, V>")
  allocation(-14, 0, 815, height: 170)
  row(0, 15, (("no parent", pointer, 106), ("parent_idx", white, 117), ("len 2", count, 80)))
  note(330, 28, [The root stores two entries.])
  panel(0, 56, entries(separators, 58, 95))
  label(0, 140, mono("edges"))
  for i in range(capacity + 1) {
    let used = i <= separators.len()
    field(66 + i * 58, 127, if used {"e" + str(i)} else {""},
      if i == 1 {focus} else if used {pointer} else {white}, width: 58)
  }
}

// The incoming edge tells us exactly which slot in the parent to record.
// No child pointers are allocated for a leaf.
#let leaf(i, keys) = {
  title(85, -18, "LeafNode", arg: "<K, V>")
  allocation(-12, 0, 463, height: 131)
  row(0, 14, (("parent", pointer, 87), ("parent_idx " + str(i), count, 135),
    ("len " + str(keys.len()), count, 78)))
  panel(0, 57, entries(keys, 35, 53))
  if query in keys {
    let x = 53 + 35 * keys.position(k => k == query)
    rect((x - 1, -56), (x + 36, -115), stroke: 2.5pt + focus)
  }
}

#sheet({
  heading(50, 41, [#blue("BTreeMap")#code("<K, V>")])
  label(50, 72, [Ordered entries in a balanced tree])
  row(50, 110, (("root", pointer, 83), ("height 1", count, 103), ("len " + str(total), count, 85)))
  arrow((92, 136), (92, 197))
  panel(50, 197, root())

  heading(965, 42, [Inside a node])
  label(965, 78, [Keys and values occupy separate contiguous arrays.])
  label(965, 105, [#code("keys[i]") and #code("vals[i]") form one entry.])
  label(965, 153, [Each node has room for 11 entries. An internal node])
  label(965, 179, [with #code("n") keys uses #code("n + 1") of its 12 child pointers.])
  label(965, 227, [A leaf stores the same fields except the child array.])
  label(965, 253, [All leaves sit at the same depth.])
  for (i, (color, description)) in (
    (heap, "allocation"), (value, "key or value"), (white, "unused slot"),
    (pointer, "pointer"), (count, "count or index"), (focus, "lookup path"),
  ).enumerate() {
    let x = 965 + calc.rem(i, 3) * 180
    let y = 296 + calc.floor(i / 3) * 38
    rect((x, -y), (x + 22, -y - 16), fill: color, stroke: 1pt + black)
    note(x + 31, y + 8, description)
  }

  // Align the edge labels with the three disjoint key ranges.
  for (i, keys) in leaves.enumerate() {
    let x = 50 + i * 493
    let hit = query in keys
    let edge = 145 + i * 58
    let range-label = ("k < 30", "30 < k < 70", "k > 70").at(i)
    let pen = if hit {3.4pt + focus} else {1.4pt + connector}
    line((edge, -350), (edge, -404 + i * 11), (x + 42, -404 + i * 11), (x + 42, -456), stroke: pen,
      mark: (end: "stealth", length: 10pt, width: 8pt, fill: if hit {focus} else {connector}))
    label(x + 260, 438, code(if hit {text(weight: "bold", blue(range-label))} else {range-label}))
    panel(x, 456, leaf(i, keys))
  }

  heading(50, 646, code(blue("get(&42)")))
  label(50, 684, [#code("30 < 42 < 70") selects edge #code("e1").])
  label(50, 711, [Follow it to the middle leaf.])
  heading(543, 646, code(blue("keys[2] = 42")))
  label(543, 684, [Use the same index in the value array.])
  label(543, 711, [The result is #code("Some(&v42)").])
  heading(1036, 646, code(blue("get(&30)")))
  label(1036, 684, [The root holds the matching value #code("v30").])
  label(1036, 711, [The lookup ends there.])

  label(36, 816, [Rust container cheat sheet · 03   BTreeMap])
  label(624, 816, small([Node capacities reflect the Rust implementation. White slots are uninitialised.]))
  label(1395, 816, link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0])
})
