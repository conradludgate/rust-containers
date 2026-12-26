// Typst adaptation licensed under CC BY 4.0 https://creativecommons.org/licenses/by/4.0/
// Redrawn with CeTZ from Raph Levien's CC BY sheet, v0.0.4.
// https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit
// Coordinates use the supplied reference's top-left origin.
// Compile with typst compile rust-containers.typ
#import "@preview/cetz:0.4.2"
#set page(width: 1536pt, height: 855pt, margin: 0pt, fill: white)
#set document(title: "Rust container cheat sheet — CeTZ reconstruction")
#set text(font: ("Liberation Sans", "Libertinus Serif"), size: 16.7pt)
#let code(s) = text(font: ("DejaVu Sans Mono", "DejaVu Sans"), size: 15.4pt, s)
#let blue(s) = text(fill: rgb("#252591"), s)
#let ptr = rgb("#d1e5f3")
#let size = rgb("#d9ead3")
#let atom = rgb("#d9d2e9")
#let data = rgb("#f4cccc")
#let fn = rgb("#dbcd9c")
#let heap = rgb("#fff2cc")
#let ink = rgb("#161616")

#place(top + left, cetz.canvas(length: 1pt, {
  import cetz.draw: *
  rect((0,0), (1536,-855), stroke: none)
  let mono(s) = text(font:"DejaVu Sans Mono",size:13.4pt,s)
  let label(x,y,s) = content((x,-y), s, anchor: "west")
  let title(x,y,t,arg: "<T>") = label(x,y,code(blue(t) + arg))
  let allocation(x,y,w,h: 52) = rect((x,-y),(x+w,-y - h),fill: heap,stroke: 1.3pt + rgb("#494949"))
  let cell(x,y,s,c,w: 64.5) = {
    rect((x,-y),(x+w,-y - 26),fill: c,stroke: 1.7pt + ink)
    content((x+w/2,-y - 13.5),code(s))
  }
  let array(x,y,items, outside: ()) = {
    for (i,s) in items.enumerate() {
      cell(x+i*38.6,y,s,if s == "" or i in outside {white} else {data},w:38.6)
    }
  }
  let arrow(x,y,u,v,dotted: false, dark: false) = {
    let pen = if dotted { (paint: gray, thickness: 1.2pt, dash: (1.5pt,4.5pt)) }
      else if dark { 1.6pt + black } else { 1.2pt + rgb("#555555") }
    line((x,-y),(u,-v),stroke: pen,mark: (end: "stealth", fill: if dark {black} else {rgb("#666666")}, length: 9pt,width: 7pt))
  }
  let brace(x,y,w) = {
    let m = x+w/2
    for d in (-1,1) {
      let a = m+d*w/2
      let b = a - d*12
      let e = m+d*12
      bezier((a,-y),(b,-y - 12),(a,-y - 6),(a,-y - 12),stroke: 1.6pt)
      line((b,-y - 12),(e,-y - 12),stroke: 1.6pt)
      bezier((e,-y - 12),(m,-y - 24),(m,-y - 12),(m,-y - 18),stroke: 1.6pt)
    }
  }
  // Owned and borrowed values
  title(87,61,"Box")
  cell(86,74,"ptr",ptr)
  allocation(73,126,142)
  cell(86,139,"T",data,w:116)
  arrow(118,100,144,138)
  for y in (190,401) {
    label(75,y,[where #mono("T: " + blue("Sized"))])
  }
  arrow(151,209,158,267,dotted:true)
  label(100,286,code("&T"))
  cell(99,299,"ptr",ptr)
  cell(99,364,"T",data,w:116)
  arrow(131,325,157,363)

  // Vectors, boxed slices and borrowed slices
  title(267,61,"Vec")
  title(525,61,"Box",arg:"<[T]>")
  for (x,y) in ((266,74),(524,74),(518,299)) {
    cell(x,y,"ptr",ptr)
    if x == 266 {cell(x+64.5,y,"cap",size)}
    cell(x+ (if x == 266 {129} else {64.5}),y,"len",size)
  }
  allocation(254,126,218)
  allocation(511,126,141)
  array(266,139,("T","T","T","",""))
  array(524,139,("T","T","T"))
  arrow(305,100,286,138)
  arrow(563,100,544,138)
  brace(266,178,116)
  brace(266,204,194)
  brace(524,181,116)
  label(281,201,[len])
  label(371,228,[cap])
  label(539,206,[len])
  let conv = (stroke: (paint: rgb("#555555"), thickness: 1.3pt, dash: (6pt,5pt)),mark: (end:"stealth",fill:rgb("#666666"),length:10pt,width:8pt))
  bezier((364,-36),(556,-36),(420,-10),(512,-10),..conv)
  bezier((600,-228),(427,-228),(560,-255),(470,-254),..conv)
  for (x,y,s) in ((403,34,"into_boxed_slice"),(481,235,"into_vec")) {
    label(x,y,text(font:"DejaVu Sans Mono",size:12.5pt,fill:gray,s))
  }
  let small(s) = text(size:15pt,s)

  label(263,253,small([Note: #mono(blue("String")) has same]))
  label(263,271,small([memory layout as #mono("Vec<u8>")]))
  arrow(390,285,463,371,dotted:true)
  arrow(633,220,641,278,dotted:true)
  label(518,286,code(blue("&[T]")))
  array(480,363,("T","T","T","T","T"), outside: (0,4))
  arrow(551,325,538,362)
  brace(518,393,116)
  label(533,418,[len])
  label(490,443,small([Note: #mono(blue("&str")) has same]))
  label(490,461,small([memory layout as #mono("&[u8]")]))

  // Dynamic dispatch
  label(742,60,code("Box<dyn " + blue("Trait") + ">"))
  label(948,60,code("&dyn " + blue("Trait")))
  for x in (741,947) {
    cell(x,73,"data",ptr)
    cell(x+64.5,73,"vtable",ptr)
  }
  arrow(883,86,935,86,dotted:true)
  allocation(729,123,116)
  for x in (741,922) {cell(x,138,"T",data,w:91)}
  arrow(779,99,787,137)
  arrow(981,99,968,137)
  arrow(839,99,948,239,dark:true)
  arrow(1045,99,999,239,dark:true)
  for (i,s) in (blue("destructor"),"size","align","method1","method2").enumerate() {
    cell(909,239+i*25.7,s,if i in (1,2) {size} else {fn},w:141)
  }

  // Reference counts and interior mutability
  for (x,t,c) in ((86,"Rc",size),(394,"Arc",atom)) {
    title(x,491,t)
    cell(x,504,"ptr",ptr)
    allocation(x - 13,554,270)
    cell(x,567,"strong",c)
    cell(x+64.5,567,"weak",c)
    cell(x+129,567,"T",data,w:115)
    arrow(x+32,530,x+49,567)
  }
  arrow(208,530,179,427,dotted:true)
  arrow(373,517,249,427,dotted:true)
  title(724,491,"Mutex")
  cell(724,504,"inner",ptr)
  cell(789,504,"poison",size)
  cell(854,504,"T",data,w:115)
  allocation(725,555,116)
  cell(737,570,"mutex",atom,w:91)
  arrow(750,530,776,569)
  label(718,617,small([Consider using #blue("parking_lot"), which]))
  label(718,635,small([doesn’t allocate the raw mutex]))
  title(557,706,"Cell")
  title(725,706,"RefCell")
  cell(556,719,"T",data,w:116)
  cell(725,719,"borrow",size)
  cell(790,719,"T",data,w:116)

  // Discriminants and optional values
  title(1049,486,"enum",arg:" {A, B, C}")
  for (i,s,w) in ((0,"A",81),(1,"B",115),(2,"C",50)) {
    let y = 498+i*37
    cell(1054,y,"tag",size)
    cell(1119,y,"",white,w:115)
    cell(1119,y,s,data,w:w)
    if i < 2 {label(1035,y+31,small("or"))}
  }
  label(1049,609,small([Also basis of #blue("Result"), #blue("Cow"), etc.]))
  for x in (1054,1273) {
    title(x+1,664,"Option")
    label(x - 19,708,small("or"))
    for (i,s,c) in ((0,"T",data),(1,"",white)) {
      let y = 677+i*36
      if x == 1054 {cell(x,y,"tag",size)}
      cell(if x == 1054 {1119} else {x},y,s,c,w:115)
    }
  }
  label(1272,751,small([when T contains pointers]))
  label(1272,768,small([which #blue("can’t be null")]))

  // Key and original credit
  label(1270,92,text(font:("Z003","Caveat","Libertinus Serif"),size:51pt,[Legend]))
  for (y,s,c) in ((137,"ptr",ptr),(190,"size",size),(243,"atomic",atom),(295,"fn",fn)) {
    cell(1269,y,blue(s),c)
    label(1349,y+14,if s == "ptr" {[4/8 bytes (usize)]} else {[4/8 bytes]})
  }
  allocation(1244,344,115)
  label(1259,371,code("allocation"))
  label(1366,360,[#blue("heap") allocation,])
  label(1366,381,[implies ownership])
  cell(1256,421,"T",data,w:91)
  label(1361,434,[user defined type])
  arrow(1270,479,1336,479,dotted:true)
  label(1349,479,blue("deref"))
  label(31,818,link("https://docs.google.com/presentation/d/1q-c7UAyrUlM-eZyTo1pd8SZ0qwA_wYxmPZVOQkoDmH4/edit")[Rust container cheat sheet, by Raph Levien, Copyright 2017 Google Inc., released under Creative Commons BY, 2017-04-21, version 0.0.4])
}))
