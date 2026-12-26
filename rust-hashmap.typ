// CC BY 4.0. Compile with typst compile rust-hashmap.typ
// https://docs.rs/hashbrown/latest/src/hashbrown/raw.rs.html
// https://docs.rs/hashbrown/latest/src/hashbrown/map.rs.html
#import "drawing.typ": *
#set document(title: "Rust container cheat sheet — HashMap")

// A 64-bit example with 16-byte SIMD groups. For 32 buckets hashbrown
// permits 28 occupied or deleted slots before exhausting growth_left.
// Eight empty slots and one tombstone leave 23 live pairs.
#let tags = (
  "41", "13", "20", "80", "38", "57", "25", "4d",
  "11", "3c", "76", "09", "45", "0c", "3a", "ff",
  "ff", "2e", "ff", "ff", "03", "ff", "ff", "12",
  "ff", "ff", "72", "4f", "1c", "72", "3a", "06",
)
#let width = 16
#let start = 28
#let fingerprint = "3a"
#let buckets = tags.len()
#let live = tags.filter(t => t != "ff" and t != "80").len()
#let growth = buckets * 7 / 8 - live - tags.filter(t => t == "80").len()
#let deleted = rgb("#b6bcc5")

#let note(x, y, body) = label(x, y, small(body))
#let heading(x, y, body) = label(x, y, text(size: 20pt, weight: "bold", body))

// Bucket i lies i+1 tuple widths before ctrl. Each occupied bucket holds
// the whole (K,V) pair. Control bytes begin at ctrl and run forwards.
#let layout() = {
  label(0, -21, code("HashMap"))
  label(101, -21, code(blue("RawTable<(K, V)>")))
  row(0, 0, (
    ("hasher", value, 95), ("mask 31", count, 112), ("ctrl", pointer, 90),
    ("growth_left " + str(int(growth)), count, 160), ("items " + str(live), count, 114),
  ))
  note(595, 13, [32 buckets · 23 live entries · 1 deleted · 8 empty])
  allocation(-12, 77, 1268, height: 61)
  row(0, 94, (
    ("B31", value, 82), ("B30", value, 82), ("…", white, 100),
    ("B2", value, 82), ("B1", value, 82), ("B0", value, 82),
    ("C0", count, 70), ("C1", count, 70), ("C2", count, 70),
    ("…", count, 137), ("C31", count, 87),
  ))
  // Outline the whole suffix once. It duplicates C0..C15 in order.
  rect((944, -94), (1244, -120), stroke: 1.7pt + black)
  content((1094, -107), code("C0    C1    …    C15"))
  arrow((252, 26), (510, 94))
  brace(0, 141, 510)
  brace(510, 141, 434)
  brace(944, 141, 300)
  note(62, 184, [Buckets run backwards. Occupied slots hold #mono("(K, V)").])
  note(585, 184, [One control byte per bucket])
  note(1000, 184, [Copy of control bytes 0–15])
}

// The trailing copy lets a load at C28 read C28..C31 and C0..C11 in
// one operation. Neither the buckets nor their payloads are duplicated.
#let group(first, y, candidate, name, result) = {
  let pitch = 55
  for j in range(width) {
    let index = calc.rem(first + j, buckets)
    let tag = tags.at(index)
    let x = pitch * j
    let color = if tag == fingerprint {focus}
      else if tag == "ff" {white} else if tag == "80" {deleted}
      else {count}
    content((x + pitch / 2, -y + 16), mono(str(index)))
    field(x, y, tag, color, width: pitch)
  }
  assert(tags.at(calc.rem(first + candidate, buckets)) == fingerprint)
  let match-x = candidate * pitch + pitch / 2
  arrow((match-x, y + 26), (match-x, y + 49))
  field(match-x - 60, y + 49, name, value, width: 120)
  label(match-x + 82, y + 62, small(result))
}

#sheet({
  heading(55, 40, [#blue("HashMap")#code("<K, V>")])
  label(257, 40, [hashbrown · SwissTable on a 64-bit target with 16-byte groups])
  panel(146, 112, layout())

  heading(55, 372, [Lookup   #code(blue("get(&42)"))])
  label(55, 410, [Low hash bits select the starting bucket.])
  label(55, 439, code("hash & 31 = 28"))
  label(55, 488, [The top seven bits give the fingerprint.])
  label(55, 517, code("hash >> 57 = 0x3a"))

  for (i, (tag, color, meaning)) in (
    ("1c", count, "Other fingerprint"),
    ("3a", focus, "Matching fingerprint"),
    ("80", deleted, "Deleted · keep probing"),
    ("ff", white, "Empty · stop after checking matches"),
  ).enumerate() {
    let y = 558 + i * 44
    field(55, y, tag, color)
    note(133, y + 13, meaning)
  }
  note(55, 761, [Control bytes are hexadecimal. Bucket indices are decimal.])

  heading(535, 372, [1   Probe from bucket 28])
  note(535, 405, [Compare 16 control bytes in parallel, wrapping from bucket 31 to bucket 0.])
  panel(535, 0, group(start, 462, 2, "(17, v17)", [Bucket 30 has the right fingerprint but the wrong key.]))
  note(535, 563, [No empty byte in this group. Advance by 16 buckets and wrap to bucket 12.])

  heading(535, 612, [2   Probe from bucket 12])
  panel(535, 0, group(12, 663, 2, "(42, v42)", [Bucket 14 matches the key. Return #mono(blue("Some(&v42)")).]))

  label(36, 816, [Rust container cheat sheet · 04   HashMap])
  label(547, 816, small([Schematic allocation and example hashes. Group width depends on the target.]))
  label(1395, 816, link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0])
})
