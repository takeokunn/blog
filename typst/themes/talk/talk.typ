// talk.typ — Dracula / Alucard 配色の typstage テーマ
//
//   #import "@preview/typstage:0.4.0": *
//   #import "talk.typ": *
//
//   #show: talk-style                       // presentation より「前」に書く
//   #show: presentation.with(
//     theme: talk(palette: "dracula", event: [Meetup \#1], date: [2026.12.17]),
//     title: [*Typst* で発表する],
//     author: [takeokunn],
//     margin: talk-margin,
//   )
//
// palette は "dracula" (既定) / "alucard" (ライト)。
// 同じフォルダに dracula.tmTheme と alucard.tmTheme を置く (コードの色付け)。

#import "@preview/typstage:0.4.0": theme, info, contents
#import "@preview/typstage:0.4.0" as ts

// ═══════════════════════════════════════════════════════════════════════════
//  デザインの決めごと
// ═══════════════════════════════════════════════════════════════════════════

// 色。Dracula の公式の 8 色と、Alucard (ライト版) の対応色
// https://draculatheme.com/spec
#let talk-palettes = (
  dracula: (
    base: (paper: rgb("#282A36"), ink: rgb("#F8F8F2"), strong: rgb("#F8F8F2"),
           accent: rgb("#BD93F9"), muted: rgb("#BAC0D6"), surface: rgb("#343746"),
           border: rgb("#44475A"), inverted: true),
    sw: (pink: rgb("#FF79C6"), purple: rgb("#BD93F9"), cyan: rgb("#8BE9FD"),
         green: rgb("#50FA7B"), orange: rgb("#FFB86C"), yellow: rgb("#F1FA8C"),
         red: rgb("#FF5555"), comment: rgb("#6272A4"), line: rgb("#44475A"),
         deep: rgb("#21222C"), on: rgb("#282A36")),
  ),
  alucard: (
    base: (paper: rgb("#FFFBEB"), ink: rgb("#1F1F1F"), strong: rgb("#1F1F1F"),
           accent: rgb("#644AC9"), muted: rgb("#635D45"), surface: rgb("#F5EFDA"),
           border: rgb("#E3DBC2"), inverted: false),
    sw: (pink: rgb("#A3144D"), purple: rgb("#644AC9"), cyan: rgb("#036A96"),
         green: rgb("#14710A"), orange: rgb("#A34D14"), yellow: rgb("#846E15"),
         red: rgb("#CB3A2A"), comment: rgb("#6C664B"), line: rgb("#CFCFDE"),
         deep: rgb("#F5EFDA"), on: rgb("#FFFFFF")),
  ),
)

// 項目ごとに順に回す色
#let cycle(sw, i) = (sw.pink, sw.cyan, sw.green, sw.orange, sw.purple, sw.yellow).at(calc.rem(i, 6))

// 書体。和欧とも Noto Sans JP 1 書体 (palt でかなを詰める)
#let talk-sans = ("Noto Sans JP", "Noto Sans CJK JP", "Hiragino Sans")
#let talk-mono = ("JetBrains Mono", "HackGen Console NF", "Noto Sans Mono CJK JP", "DejaVu Sans Mono")

// 余白。presentation(margin: talk-margin) に渡す
#let talk-margin = (x: 56pt, top: 30pt, bottom: 46pt)

// ── トーン＆マナー ──────────────────────────────────────────────────────
// 色   構造 (見出しの印・枠・番号・進捗) はパープル、本文の強調はピンクだけ。
//      意味のある色: 緑 = 良い・正常 / オレンジ = 注意 / 赤 = 障害。
//      章を見分ける色 (章番号) だけは、章ごとに Dracula の色を回す。
// 形   角丸は大 8pt (パネル) と小 4pt (部品・ラベル)。線は枠 1pt、帯 3pt。
//      パネルの地は一段沈めた色 (Dracula の #21222C)。
// 文字 見出しは Black、ラベルは Bold、本文は Medium。ラベルは日本語で書く。
// 言葉 リード文は「〜する」で終わる 1 文。見出しは体言止め。

#let _r = 8pt          // パネルの角丸
#let _rs = 4pt         // 部品の角丸
#let _bar = 3pt        // アクセントの帯

// 文字の段階 (本文 20pt を 1em として)
//   display 2.6em  大きな一言・表紙
//   title   24pt   スライドの見出し (ヘッダー)
//   lead    1.2em  リード文
//   body    1em    本文
//   small   0.8em  カードの本文・説明
//   note    0.66em 補足・出典
#let _lead = 1.2em
#let _small = 0.8em
#let _note = 0.66em

// ── 内部の小物 ─────────────────────────────────────────────────────────────

#let theme-now() = state("typstage-theme").get()
#let _sw() = theme-now().swatch
#let two-digits(n) = if n < 10 { "0" + str(n) } else { str(n) }

#let edges(geo) = {
  let m = geo.margin
  if type(m) != dictionary { return (left: m, right: m, top: m, bottom: m) }
  let at(n, a) = m.at(n, default: m.at(a, default: 0pt))
  (left: at("left", "x"), right: at("right", "x"), top: at("top", "y"), bottom: at("bottom", "y"))
}

#let dots(sw, r, gap) = for c in (sw.pink, sw.purple, sw.cyan, sw.green, sw.orange, sw.yellow) {
  box(circle(radius: r, fill: c)); h(gap)
}

// ═══════════════════════════════════════════════════════════════════════════
//  スライドの骨組み
// ═══════════════════════════════════════════════════════════════════════════

// ── 表紙 ───────────────────────────────────────────────────────────────────

#let make-title-slide(event, date, venue, avatar) = (t, s, geo) => {
  let k = geo.scale
  let m = edges(geo)
  let sw = t.swatch
  place(rect(width: geo.width, height: geo.height, fill: sw.deep, stroke: none))
  // 右下に大きな輪を 1 つ (装飾)
  let r = geo.height * 0.62
  place(dx: geo.width - r * 1.05, dy: geo.height - r * 0.9,
    circle(radius: r, stroke: 1.4pt * k + t.accent.transparentize(78%)))
  place(dx: geo.width - r * 0.62, dy: geo.height - r * 0.42,
    circle(radius: r * 0.42, stroke: 1.4pt * k + sw.pink.transparentize(82%)))

  show strong: set text(fill: sw.pink)
  show emph: it => text(fill: sw.green, style: "normal", it.body)

  place(dx: m.left, dy: m.top + 6pt * k, dots(sw, 4.5pt * k, 5pt * k))

  place(left + horizon, dx: m.left, dy: -geo.height * 0.05,
    block(width: geo.width * 0.78, {
      set par(leading: 0.32em, spacing: 0pt, justify: false)
      text(size: 52pt * k, weight: "black", fill: t.ink, features: ("palt",),
           tracking: 0.02em, s.title)
      if s.subtitle != [] and s.subtitle != none {
        v(22pt * k)
        text(size: 16pt * k, weight: "bold", fill: t.muted, s.subtitle)
      }
      v(30pt * k)
      grid(columns: 2, column-gutter: 12pt * k, align: horizon,
        if avatar != none {
          box(width: 32pt * k, height: 32pt * k, radius: 50%, clip: true, avatar)
        } else {
          circle(radius: 16pt * k, fill: sw.deep, stroke: 2.5pt * k + t.accent)
        },
        text(size: 17pt * k, weight: "bold", fill: t.ink, s.author),
      )
    }))

  if event != none {
    place(bottom + left, dx: m.left, dy: -m.bottom * 0.8, {
      set par(leading: 0.4em, spacing: 0pt)
      text(size: 15pt * k, weight: "black", fill: t.accent, event)
      let sub = (date, venue).filter(x => x != none)
      if sub.len() > 0 {
        linebreak()
        text(size: 11pt * k, weight: "bold", fill: t.muted, sub.join[ · ])
      }
    })
  }
}

// ── 章扉: 大きな番号を左に、章の一覧を下に ───────────────────────────────

#let talk-section(t, s, geo) = {
  let k = geo.scale
  let m = edges(geo)
  let sw = t.swatch
  place(rect(width: geo.width, height: geo.height, fill: sw.deep, stroke: none))
  context {
    let d = info()
    let n = d.section.number
    let c = cycle(sw, n - 1)
    // 番号と見出し
    place(left + horizon, dx: m.left, dy: -geo.height * 0.06, grid(
      columns: 2, column-gutter: 26pt * k, align: horizon,
      text(size: 130pt * k, weight: "black", fill: c, features: ("palt",), two-digits(n)),
      block({
        set par(spacing: 0pt, leading: 0.35em)
        block(width: 40pt * k, height: _bar * k, fill: c)
        v(16pt * k)
        text(size: 40pt * k, weight: "black", fill: t.ink, features: ("palt",), s.title)
      }),
    ))
    // 章の一覧。今の章だけ色を付ける
    let secs = d.outline.filter(o => o.depth == 1)
    place(bottom + left, dx: m.left, dy: -m.bottom * 0.9, {
      set text(size: 12pt * k, weight: "bold")
      for o in secs {
        let here = o.number == n
        box(inset: (right: 22pt * k), {
          text(fill: if here { cycle(sw, o.number - 1) } else { t.muted.transparentize(30%) },
               two-digits(o.number))
          h(6pt * k)
          text(fill: if here { t.ink } else { t.muted.transparentize(30%) }, o.title)
        })
      }
    })
  }
}

// ── ヘッダー: 左端の丸と見出しだけ ────────────────────────────────────────

#let talk-header(t, title, geo, slide) = {
  let k = geo.scale
  let m = edges(geo)
  let cy = 40pt * k            // 見出しの縦の中心
  let r = 8pt * k
  place(top + left, dx: -r, dy: cy - r, circle(radius: r, fill: t.accent))
  place(top + left, dx: m.left, dy: cy, place(horizon + left, {
    show strong: set text(fill: t.swatch.pink)
    text(size: 23pt * k, weight: "black", fill: t.ink, features: ("palt",),
         tracking: 0.02em, title)
  }))
}

// ── フッター: 左に発表者とイベント、右にページ ────────────────────────────

#let make-footer(event) = (t, d, geo) => {
  let k = geo.scale
  let m = edges(geo)
  let y = -(m.bottom / 2) + 5pt * k
  set text(size: 9.5pt * k, weight: "bold", fill: t.muted.transparentize(15%))
  place(bottom + left, dx: m.left, dy: y, {
    d.author
    if event != none { h(8pt * k); text(fill: t.muted.transparentize(50%), "/"); h(8pt * k); event }
  })
  place(bottom + right, dx: -m.right, dy: y, {
    text(fill: t.ink, two-digits(d.slide.number))
    text(" / " + two-digits(d.slide.total))
  })
}

// ── テーマ本体 ─────────────────────────────────────────────────────────────

#let talk(
  palette: "dracula",
  event: none,
  date: none,
  venue: none,
  avatar: none,
) = {
  let p = talk-palettes.at(palette)
  theme(
    ..p.base,
    font: talk-sans,
    title-font: talk-sans,
    size: 20pt,
    title-size: 23pt,
    weight: "black",
    header: talk-header,
    title-fill: p => p.ink,
    band-height: 84pt,       // 本文はここから始まる
    head-gap: 22pt,
    footer: make-footer(event),
    progress: "bar",
    box: "bar",
    title-slide: make-title-slide(event, date, venue, avatar),
    section: talk-section,
  ) + (swatch: p.sw, flavor: palette)
}

// ── 本文の細部 ─────────────────────────────────────────────────────────────
// `#show: talk-style` を presentation の「前」に書く (後だと #pause の後ろの
// 段落が強調のところで改行される)

#let talk-style(body) = {
  set text(weight: "medium", features: ("palt",), tracking: 0.02em)
  set par(leading: 0.75em, spacing: 1.1em)
  show strong: it => context text(fill: _sw().pink, weight: "bold", it.body)
  // 和文の斜体は崩れるので、斜体にせず緑の太字にする
  show emph: it => context text(fill: _sw().green, weight: "bold", style: "normal", it.body)
  set list(
    marker: context text(fill: theme-now().accent, size: 0.55em, baseline: -0.2em, sym.circle.filled),
    body-indent: 0.65em, spacing: 0.9em, tight: false,
  )
  set enum(numbering: n => context text(fill: theme-now().accent, weight: "black", str(n) + "."),
           body-indent: 0.6em, spacing: 0.9em)
  show raw: set text(font: talk-mono, tracking: 0pt, weight: "regular", features: ())
  show raw.where(block: false): it => context box(
    fill: theme-now().surface, inset: (x: 0.3em), outset: (y: 0.28em), radius: _rs,
    text(size: 0.85em, fill: _sw().green, it))
  show raw.where(block: true): it => context {
    let t = theme-now()
    let tm = if t.inverted { "dracula.tmTheme" } else { "alucard.tmTheme" }
    block(width: 100%, fill: _sw().deep, inset: 1em, radius: _r, stroke: 1pt + t.border,
          text(size: 0.74em, raw(it.text, lang: it.lang, block: true, theme: tm)))
  }
  body
}

// ═══════════════════════════════════════════════════════════════════════════
//  テンプレート
// ═══════════════════════════════════════════════════════════════════════════

// 箇条書きの段階表示 (typstage の stagger の行間を広げたもの)
#let stagger = ts.stagger.with(spacing: 0.9em)

// 小さな補足
#let note(body) = context text(size: _note, weight: "medium", fill: theme-now().muted, body)

// リード文。スライドで言いたいことを 1 文で
#let lead(body) = block(below: 1em, text(size: _lead, weight: "bold", body))

// 小見出し (英字の小さなラベル)
#let eyebrow(body, color: none) = context text(size: 0.7em, weight: "bold", tracking: 0.06em,
  fill: if color == none { theme-now().accent } else { color }, body)

// 目次
#let agenda() = context {
  let t = theme-now()
  let secs = info().outline.filter(o => o.depth == 1)
  v(0.4em)
  grid(columns: (auto, 1fr), column-gutter: 1em, row-gutter: 0pt,
    ..secs.enumerate().map(((i, o)) => {
      let c = cycle(t.swatch, i)
      (
        block(inset: (y: 0.75em), text(size: 1.5em, weight: "black", fill: c, two-digits(o.number))),
        block(width: 100%, inset: (y: 0.75em), stroke: (bottom: 1pt + t.border),
              align(horizon, text(size: 1.25em, weight: "black", o.title))),
      )
    }).flatten())
}

// 用語と説明の表。左に用語、右に説明と補足
//   defs(([kube-scheduler], [Pod の置き場所を決める], [補足]), ...)
#let defs(reveal: false, ..items) = context {
  let t = theme-now()
  // 幅が狭いとき (図の横など) は、用語の下に説明を置く
  layout(size => {
    let narrow = size.width < 440pt
    let term(it) = text(weight: "bold", fill: t.accent, it.at(0))
    let desc(it) = {
      set par(spacing: 0.35em)
      it.at(1)
      if it.len() > 2 and it.at(2) != none { parbreak(); note(it.at(2)) }
    }
    let row(it) = block(width: 100%, inset: (y: 0.6em), stroke: (top: 1pt + t.border),
      if narrow { set par(spacing: 0.3em); term(it); parbreak(); desc(it) }
      else { grid(columns: (34%, 1fr), column-gutter: 1em, term(it), desc(it)) })
    let rows = items.pos().map(row)
    if reveal { ts.stagger(..rows, spacing: 0pt) } else { stack(..rows) }
  })
}

// 図と説明を左右に (紙芝居の基本の形)
#let figure-side(fig, side, ratio: (1.2fr, 1fr)) = grid(
  columns: ratio, column-gutter: 1.6em, align: top, fig, side)

// 2 段組み
#let two-cols(left, right, ratio: (1fr, 1fr), gutter: 2.2em) = grid(
  columns: ratio, column-gutter: gutter, left, right)

// 大きな一言 (スライドの中央)
#let message(body, sub: none) = block(width: 100%, height: 92%, align(center + horizon, {
  set par(leading: 0.42em, spacing: 0pt)
  text(size: 2.5em, weight: "black", features: ("palt",), tracking: 0.03em, body)
  if sub != none { v(1.1em); note(text(size: 1.4em, sub)) }
}))

// 比べる (左: 前 / 右: 後)
#let compare(before: [], after: [], labels: ([これまで], [これから])) = context {
  let t = theme-now()
  let sw = t.swatch
  let pane(label, body, strong) = block(width: 100%, height: 11.5em, inset: 1.2em, radius: _r,
    fill: sw.deep, stroke: 1pt + if strong { t.accent } else { t.border }, {
      set par(spacing: 0.7em)
      eyebrow(label, color: if strong { t.accent } else { t.muted })
      v(0.5em)
      body
    })
  grid(columns: (1fr, auto, 1fr), column-gutter: 1em, align: horizon,
    pane(labels.at(0), before, false),
    text(size: 1.4em, weight: "black", fill: t.accent, sym.arrow.r),
    pane(labels.at(1), after, true))
}

// 手順。番号付きの縦長カードを矢印でつなぐ
//   steps(([書く], [deck.typ に本文を書く]), ...)
#let steps(..items) = context {
  let t = theme-now()
  let xs = items.pos()
  let cells = ()
  for (i, it) in xs.enumerate() {
    let c = t.accent
    cells.push(block(width: 100%, height: 10em, inset: 1em, radius: _r, fill: t.swatch.deep,
                     stroke: 1pt + t.border, {
      place(top + left, dx: -1em, dy: -1em, block(width: 2.2em, height: _bar, fill: c))
      set align(top + left)
      set par(spacing: 0.45em, leading: 0.6em)
      text(size: 1.7em, weight: "black", fill: c, two-digits(i + 1))
      v(0.2em)
      text(size: 1.05em, weight: "black", it.at(0))
      if it.len() > 1 { parbreak(); text(size: _small, fill: t.muted, it.at(1)) }
    }))
    if i < xs.len() - 1 {
      cells.push(align(horizon, text(size: 1em, weight: "black", fill: t.muted, sym.arrow.r)))
    }
  }
  let cols = range(xs.len()).map(i => if i < xs.len() - 1 { (1fr, auto) } else { (1fr,) }).flatten()
  grid(columns: cols, column-gutter: 0.5em, align: horizon, ..cells)
}

// 年表
//   timeline(([2024], [はじめた], [補足]), ...)
#let timeline(..items) = context {
  let t = theme-now()
  let xs = items.pos()
  block(width: 100%, inset: (top: 1.2em), {
    place(dy: 0.5em, line(length: 100%, stroke: 2pt + t.border))
    grid(columns: (1fr,) * xs.len(), column-gutter: 1em, ..xs.enumerate().map(((i, it)) => {
      let c = if i == xs.len() - 1 { t.swatch.pink } else { t.accent }
      set par(spacing: 0.4em, leading: 0.6em)
      circle(radius: 0.5em, fill: c, stroke: 4pt + t.paper)
      v(0.8em)
      text(size: 1.15em, weight: "black", fill: c, it.at(0))
      parbreak()
      text(size: 1em, weight: "black", it.at(1))
      if it.len() > 2 { parbreak(); text(size: _small, fill: t.muted, it.at(2)) }
    }))
  })
}

// カードの並び
//   cards(([題], [本文]), ...)
#let cards(columns: 3, height: 10.5em, ..items) = context {
  let t = theme-now()
  grid(columns: (1fr,) * columns, column-gutter: 1em, row-gutter: 1em,
    ..items.pos().enumerate().map(((i, it)) => {
      block(width: 100%, height: height, inset: 1.2em, radius: _r, fill: t.swatch.deep,
            stroke: 1pt + t.border, {
        set par(spacing: 0.55em, leading: 0.62em)
        text(size: 0.75em, weight: "bold", fill: t.accent, two-digits(i + 1))
        v(0.4em)
        text(size: 1.05em, weight: "black", it.at(0))
        parbreak()
        text(size: _small, fill: t.muted, it.at(1))
      })
    }))
}

// 大きな数字
//   numbers(([[00]%], [説明]), ...)
#let numbers(..items) = context {
  let t = theme-now()
  grid(columns: (1fr,) * items.pos().len(), column-gutter: 1.4em,
    ..items.pos().enumerate().map(((i, it)) => {
      block(width: 100%, inset: (left: 1em, y: 0.4em), stroke: (left: _bar + t.accent), {
        set par(spacing: 0.5em)
        text(size: 2.7em, weight: "black", fill: t.swatch.pink, features: ("palt",), it.at(0))
        parbreak()
        text(size: 0.9em, weight: "bold", it.at(1))
      })
    }))
}

// 引用
#let quote-block(body, by: none) = context {
  let t = theme-now()
  block(width: 100%, height: 92%, align(horizon, grid(columns: (auto, 1fr), column-gutter: 1.2em,
    block(width: _bar, height: 5.5em, fill: t.accent),
    {
      set par(leading: 0.5em, spacing: 0pt)
      text(size: 1.75em, weight: "black", features: ("palt",), body)
      if by != none { v(1em); text(size: 0.9em, weight: "bold", fill: t.muted, [— #by]) }
    })))
}

// 画像と本文を左右に。画像がなければ置き場所の枠を出す
#let image-side(img: none, side: left, ratio: 1.1fr, height: 15.5em, body) = context {
  let t = theme-now()
  let pic = if img != none { block(width: 100%, height: 100%, radius: _r, clip: true, img) } else {
    block(width: 100%, height: 100%, radius: _r, fill: t.swatch.deep,
          stroke: (paint: t.border, thickness: 1pt, dash: "dashed"),
          align(center + horizon, note[画像]))
  }
  let cols = if side == left { (ratio, 1fr) } else { (1fr, ratio) }
  let cells = if side == left { (pic, align(horizon, body)) } else { (align(horizon, body), pic) }
  grid(columns: cols, rows: height, column-gutter: 1.8em, ..cells)
}

// チェックリスト
#let checklist(..items) = context {
  let t = theme-now()
  for it in items.pos() {
    block(below: 0.85em, grid(columns: (auto, 1fr), column-gutter: 0.65em, align: horizon,
      box(width: 1.15em, height: 1.15em, radius: _rs, fill: t.swatch.green,
          align(center + horizon, text(fill: t.swatch.on, size: 0.78em, weight: "black", sym.checkmark))),
      it))
  }
}

// 良い点 / 気になる点
#let pros-cons(pros: (), cons: (), labels: ([良い点], [気になる点])) = context {
  let t = theme-now()
  let sw = t.swatch
  let pane(label, xs, mark, c) = block(width: 100%, height: 12em, inset: 1.2em, radius: _r,
    fill: sw.deep, stroke: 1pt + t.border, {
      place(top + left, dx: -1.2em, dy: -1.2em, block(width: 2.2em, height: _bar, fill: c))
      text(size: 1.05em, weight: "bold", fill: c, label)
      v(0.5em)
      for x in xs {
        block(below: 0.7em, grid(columns: (1em, 1fr), column-gutter: 0.4em,
          text(weight: "black", fill: c, mark), x))
      }
    })
  grid(columns: (1fr, 1fr), column-gutter: 1.2em,
    pane(labels.at(0), pros, "+", sw.green), pane(labels.at(1), cons, "−", sw.orange))
}

// 用語集。グループごとに列を立てる
//   glossary(([全体], (([Cluster], [説明]), ...)), ...)
#let glossary(..groups) = context {
  let t = theme-now()
  grid(columns: (1fr,) * groups.pos().len(), column-gutter: 1.4em,
    ..groups.pos().enumerate().map(((i, g)) => {
      let c = t.accent
      set par(spacing: 0.3em, leading: 0.55em)
      block(width: 100%, below: 0.8em, inset: (bottom: 0.4em), stroke: (bottom: 1pt + t.border),
            text(size: 0.9em, weight: "bold", fill: c, g.at(0)))
      for (term, desc) in g.at(1) {
        block(below: 0.75em, { text(size: 0.85em, weight: "bold", term); parbreak(); text(size: 0.72em, fill: t.muted, desc) })
      }
    }))
}

// 自己紹介
#let profile(name: [], affiliation: none, avatar: none, items: ()) = context {
  let t = theme-now()
  let sw = t.swatch
  grid(columns: (1fr, 1.8fr), column-gutter: 2.4em, align: horizon,
    align(center, {
      if avatar != none {
        box(width: 6.5em, height: 6.5em, radius: 50%, clip: true, stroke: _bar + t.accent, avatar)
      } else {
        circle(radius: 3.25em, fill: sw.deep, stroke: _bar + t.accent)
      }
      v(0.5em)
      text(size: 1.35em, weight: "black", name)
      if affiliation != none { linebreak(); note(affiliation) }
    }),
    stack(..items.enumerate().map(((i, (k, v))) => block(width: 100%, inset: (y: 0.55em),
      stroke: (top: 1pt + t.border), grid(columns: (8em, 1fr), column-gutter: 1em, align: horizon,
        text(size: 0.85em, weight: "bold", fill: t.accent, k), v)))))
}

// ── 吹き出し ───────────────────────────────────────────────────────────────

#let bubble(body) = context block(width: 100%, inset: (x: 1.1em, y: 0.7em), radius: 999pt,
  fill: _sw().deep, stroke: 1pt + theme-now().accent, text(size: 0.9em, body))

// ── ターミナル (どの配色でも Dracula の黒地) ─────────────────────────────

#let terminal(title: "zsh", body) = block(width: 100%, radius: _r, clip: true,
  fill: rgb("#21222C"), stroke: 1pt + rgb("#44475A"), {
    set block(spacing: 0pt)
    block(width: 100%, fill: rgb("#191A21"), inset: (x: 0.9em, y: 0.6em), {
      for c in ("#FF5555", "#F1FA8C", "#50FA7B") { box(circle(radius: 0.26em, fill: rgb(c))); h(0.34em) }
      h(0.5em)
      text(size: 0.6em, fill: rgb("#6272A4"), font: talk-mono, tracking: 0pt, title)
    })
    block(inset: (x: 1.1em, y: 1em), {
      set text(fill: rgb("#F8F8F2"), size: 0.74em)
      set par(spacing: 0pt, leading: 0.72em)
      set raw(theme: "dracula.tmTheme")
      show raw: it => text(font: talk-mono, fill: rgb("#F8F8F2"), tracking: 0pt,
        it.lines.map(l => l.body).join(linebreak()))
      let parts = if body.has("children") {
        body.children.filter(c => c != [ ] and c.func() != parbreak)
      } else { (body,) }
      parts.join()
    })
  })

// ── 見出しのないスライドと、終わりのスライド ─────────────────────────────

// 見出しのないスライドを始める。#untitled() の後に本文を書く
#let untitled() = heading(level: 2, metadata("talk-untitled"))

#let thanks(message: [ありがとうございました], sub: none) = context {
  let t = theme-now()
  block(width: 100%, height: 100%, align(center + horizon, {
    set par(spacing: 0pt)
    dots(t.swatch, 5pt, 6pt)
    v(1.2em)
    text(size: 2.4em, weight: "black", features: ("palt",), tracking: 0.03em, message)
    if sub != none { v(1em); text(size: 0.9em, weight: "bold", fill: t.muted, sub) }
  }))
}

#let qa(sub: none) = thanks(message: [Q & A], sub: sub)

// ═══════════════════════════════════════════════════════════════════════════
//  紙芝居 — 同じ図をスライドをまたいで育てる
// ═══════════════════════════════════════════════════════════════════════════
//
// 1. 図を「step を受け取る関数」として書く
// 2. 部品は piece(<名前>, ...) で置く。同じ名前の部品は、次のスライドへ
//    移動・変形しながらつながる (typstage の morph)
// 3. 続くスライドにそれぞれ #kami() を書く (トランジションを切って、
//    部品の動きだけを見せる)

#let kami() = ts.transition("none")

// 図を置く台。この中で piece を座標で置く
#let stage(w, h, body) = block(width: w, height: h, body)

// 部品。kind で見た目を変える
//   "box"    地味な塗り (既定)      "accent" 緑の塗り (主役)
//   "new"    紫 + ピンクの太枠 (このスライドで新しく出たもの)
//   "danger" 赤の塗り (障害)        "frame"  枠だけ (入れ物)
//   "dim"    薄く (止まったもの)    "ghost"  点線 (これから置かれるもの)
#let piece(name, x: 0pt, y: 0pt, w: 80pt, h: 28pt, kind: "box", align-to: center + horizon,
           size: 0.66em, body) = place(dx: x, dy: y, ts.morph(name, match: "block", context {
  let t = theme-now()
  let sw = t.swatch
  let (fill, stroke, ink) = if kind == "accent" { (sw.green, none, sw.on) }
    else if kind == "new" { (sw.purple, 2.6pt + sw.pink, sw.on) }
    else if kind == "danger" { (sw.red, none, sw.on) }
    else if kind == "frame" { (sw.deep, 1.5pt + sw.comment, t.ink) }
    else if kind == "frame-new" { (sw.deep, 2.6pt + sw.pink, t.ink) }
    else if kind == "dim" { (t.surface, 1pt + t.border, t.muted.transparentize(45%)) }
    else if kind == "ghost" { (none, (paint: sw.pink, thickness: 1.2pt, dash: "dashed"), sw.pink) }
    else { (sw.line, none, t.ink) }
  box(width: w, height: h, fill: fill, stroke: stroke, radius: _rs, inset: 5pt,
      align(align-to, text(size: size, weight: "black", fill: ink, tracking: 0.02em, body)))
}))

// 止まった印 (×)
#let cross(name, x: 0pt, y: 0pt, size: 28pt) = place(dx: x, dy: y, ts.morph(name, match: "block",
  context box(width: size, height: size, {
    let c = _sw().red
    place(line(start: (0pt, 0pt), end: (size, size), stroke: 4pt + c))
    place(line(start: (size, 0pt), end: (0pt, size), stroke: 4pt + c))
  })))

// 部品をつなぐ線
#let wire(from, to, dashed: false) = place(context line(start: from, end: to,
  stroke: (paint: _sw().comment, thickness: 1.5pt, dash: if dashed { "dashed" } else { none })))

// ═══════════════════════════════════════════════════════════════════════════
//  コマ送りアニメーション — クリックごとに、図がなめらかに変わる
// ═══════════════════════════════════════════════════════════════════════════
//
// 図を「進み具合 t を受け取る関数」として書く。t は 0 から steps まで動き、
// クリック 1 回で 1 進む。途中のコマ (tween 枚) も Typst が描いて、ブラウザが
// 順に見せる (typstage の scene)。PDF には最後の状態だけが出る。
//
//   #motion(steps: 2, height: 200pt, t => {
//     let p = phase(t, 1)                    // 1 回目のクリックの進み具合 (0〜1)
//     place(dx: mix(0pt, 200pt, p), box(...))  // 右へ動く
//     place(box(fill: red.transparentize(fade(phase(t, 2)))))  // 2 回目で消える
//   })

// i 回目のクリックの進み具合 (0〜1)。ゆっくり始まりゆっくり止まる
#let phase(t, i) = {
  let p = calc.clamp(t - (i - 1), 0, 1)
  p * p * (3 - 2 * p)
}

// a から b へ、進み具合 p の位置
#let mix(a, b, p) = a + (b - a) * p

// 消えていく色の透明度 (p = 1 で見えなくなる)
#let fade(p) = p * 100%

// width と height は長さで渡す (コマの大きさをそろえて、位置がぶれないようにする)
#let motion(steps: 1, tween: 12, width: 640pt, height: 200pt, draw) = context {
  let bg = theme-now().paper
  let frame(t) = block(width: width, height: height, fill: bg, draw(t))
  block(width: width, height: height, {
    // 動き出す前の状態は、スライドを開いた時点から見せておく
    place(frame(0))
    // その上に、クリックで進むコマ送りを重ねる
    // (scene は最初のクリックで現れるので、1 回目は t = 0 → 1 を重ねて切り替え、
    //  2 回目からはコマを補間して動かす)
    place(ts.scene(frame, stops: range(1, steps + 1), tween: tween,
                   width: width, height: height, steady: false, enter: "fade"))
  })
}
