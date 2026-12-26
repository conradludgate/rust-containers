# Rust container cheat sheets

Four illustrated guides to how Rust containers store and share data. The first page adapts Raph Levien’s [original cheat sheet](https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit). All four pages are editable [Typst](https://typst.app/) documents drawn with [CeTZ](https://typst.app/universe/package/cetz/).

[Core containers](rust-containers.svg) · [Collections](rust-collections.svg) · [BTreeMap](rust-btree.svg) · [HashMap](rust-hashmap.svg)

The diagrams show example layouts. Field order, node capacities and probing details can vary by implementation or target. The high-contrast palette pairs colours with labels, arrows and line weights so you can follow lookups without relying on colour alone.

## 01 · Core containers and pointers

[![Memory layouts of Rust containers, references, trait objects and enums](rust-containers.svg)](rust-containers.svg)

The redraw shows the inline lock used by [`Mutex<T>` on Linux](https://doc.rust-lang.org/src/std/sys/sync/mutex/futex.rs.html) and compares `Option<u8>` with [`Option<NonZeroU8>`](https://doc.rust-lang.org/std/option/index.html#representation).

## 02 · Collections and allocation

[![Arrays, boxed arrays, shared slices and vectors, Cow, LinkedList, VecDeque and BinaryHeap](rust-collections.svg)](rust-collections.svg)

Compare the allocations behind `Arc<[T]>` and `Arc<Vec<T>>`, follow a wrapped deque in logical order and see how a nine-element max-heap fits in a vector.

## 03 · BTreeMap

[![BTreeMap lookup from the root through edge 1 to key 42 in the middle leaf](rust-btree.svg)](rust-btree.svg)

Follow `get(&42)` into a leaf and compare it with `get(&30)`, which finds its value in the root. Each [node](https://doc.rust-lang.org/src/alloc/collections/btree/node.rs.html) stores keys and values in separate arrays. The same index pairs a key with its value.

## 04 · HashMap

[![Hashbrown allocation and two probe groups showing a fingerprint collision followed by a key match](rust-hashmap.svg)](rust-hashmap.svg)

See how [hashbrown](https://docs.rs/hashbrown/latest/src/hashbrown/raw.rs.html) stores buckets and control bytes in one allocation. The outlined copy of the first 16 control bytes lets a probe wrap around in a single load. In the example, bucket 30 matches the fingerprint, but only bucket 14 matches the key.

## Render the sheets

Each page compiles independently. Keep its source beside [drawing.typ](drawing.typ), which defines the palette and shared drawing helpers. [Install Typst](https://github.com/typst/typst#installation) and run these commands from the repository root.

| Page | Typst source |
| --- | --- |
| 01 · Core containers and pointers | [rust-containers.typ](rust-containers.typ) |
| 02 · Collections and allocation | [rust-collections.typ](rust-collections.typ) |
| 03 · BTreeMap | [rust-btree.typ](rust-btree.typ) |
| 04 · HashMap | [rust-hashmap.typ](rust-hashmap.typ) |

```sh
# Generate the PDFs and refresh the README previews
for page in rust-containers rust-collections rust-btree rust-hashmap; do
  typst compile "$page.typ"
  typst compile "$page.typ" "$page.svg"
done

# Export page two as a 3072 × 1710 PNG
typst compile --ppi 144 rust-collections.typ rust-collections.png
```

Typst downloads CeTZ 0.4.2 on the first build. The reference render used Typst 0.15.2 with Liberation Sans, DejaVu Sans Mono and Z003 (URW Base 35). Other fonts may shift the labels.

For a live preview, run `typst watch rust-containers.typ` and open the PDF in a viewer that reloads on change. Regenerate all four SVGs after changing shared drawing helpers. The drawing helpers take coordinates in points measured from the top left.

## History

Raph Levien dated the original sheet 21 April 2017. Four days later, [This Week in Rust #179](https://this-week-in-rust.org/blog/2017/04/25/this-week-in-rust-179/) linked to the Google Slides document that still hosts it.

The trait object labels tell part of the revision history. A [preserved copy of 0.0.3](https://cs140e.sergio.bz/notes/lec3/cheat-sheet.pdf) shows `Box<Trait>` and `&Trait`. Version 0.0.4 uses `Box<dyn Trait>` and `&dyn Trait`. [RFC 2113](https://rust-lang.github.io/rfcs/2113-dyn-trait-syntax.html) dates from August 2017, and [Rust 1.27](https://blog.rust-lang.org/2018/06/21/Rust-1.27.html) stabilised the syntax on 21 June 2018. Both sheets carry the same April 2017 date, so the footer alone cannot tell us when 0.0.4 appeared.

## Attribution and licence

Original *Rust container cheat sheet* by Raph Levien, copyright 2017 Google Inc. The [original slide](https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit) states “Creative Commons BY” without specifying a version.

This adaptation redraws the diagram as Typst code with substitute fonts and recreated connectors. The adaptation is licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). See [LICENSE](LICENSE) for the full text.
