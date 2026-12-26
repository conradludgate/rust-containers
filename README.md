# Rust container cheat sheets

An editable [Typst](https://typst.app/) redraw of Raph Levien’s [Rust container cheat sheet, version 0.0.4](https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit). Both pages use [CeTZ](https://typst.app/universe/package/cetz/) for the memory cells, arrows and braces.

## 01 · Core containers and pointers

[![Memory layouts of Rust containers, references, trait objects and enums](rust-containers.svg)](rust-containers.svg)

The redraw shows the inline lock used by [`Mutex<T>` on Linux](https://doc.rust-lang.org/src/std/sys/sync/mutex/futex.rs.html) and compares `Option<u8>` with [`Option<NonZeroU8>`](https://doc.rust-lang.org/std/option/index.html#representation). Treat it as a visual guide. Rust does not guarantee all the field orders and layouts shown here.

## 02 · Collections and allocation

[![Arrays, boxed arrays, shared slices and vectors, Cow, LinkedList, VecDeque and BinaryHeap](rust-collections.svg)](rust-collections.svg)

Compare the allocations behind `Arc<[T]>` and `Arc<Vec<T>>`, follow a wrapped deque in logical order and see how a nine-element max-heap fits in a vector.

## Render the sheets

Each page compiles independently. [Page one](rust-containers.typ) and [page two](rust-collections.typ) both import [drawing.typ](drawing.typ). Keep all three files together, [install Typst](https://github.com/typst/typst#installation) and run these commands from the repository root.

```sh
# Generate both PDFs and refresh the README previews
for page in rust-containers rust-collections; do
  typst compile "$page.typ"
  typst compile "$page.typ" "$page.svg"
done

# Export page two as a 3072 × 1710 PNG
typst compile --ppi 144 rust-collections.typ rust-collections.png
```

Typst downloads CeTZ 0.4.2 on the first build. The reference render used Typst 0.15.2 with Liberation Sans, DejaVu Sans Mono and Z003 (URW Base 35). Other fonts may shift the labels.

For a live preview, run `typst watch rust-containers.typ` and open the PDF in a viewer that reloads on change. Regenerate both SVGs after changing shared drawing helpers. The drawing helpers take coordinates in points measured from the top left.

## History

Raph Levien dated the original sheet 21 April 2017. Four days later, [This Week in Rust #179](https://this-week-in-rust.org/blog/2017/04/25/this-week-in-rust-179/) linked to the Google Slides document that still hosts it.

The trait object labels tell part of the revision history. A [preserved copy of 0.0.3](https://cs140e.sergio.bz/notes/lec3/cheat-sheet.pdf) shows `Box<Trait>` and `&Trait`. Version 0.0.4 uses `Box<dyn Trait>` and `&dyn Trait`. [RFC 2113](https://rust-lang.github.io/rfcs/2113-dyn-trait-syntax.html) dates from August 2017, and [Rust 1.27](https://blog.rust-lang.org/2018/06/21/Rust-1.27.html) stabilised the syntax on 21 June 2018. Both sheets carry the same April 2017 date, so the footer alone cannot tell us when 0.0.4 appeared.

## Attribution and licence

Original *Rust container cheat sheet* by Raph Levien, copyright 2017 Google Inc. The [original slide](https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit) states “Creative Commons BY” without specifying a version.

This adaptation redraws the diagram as Typst code with substitute fonts and recreated connectors. The adaptation is licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). See [LICENSE](LICENSE) for the full text.
