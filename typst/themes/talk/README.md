# typst-talk-theme

[typstage](https://typst.app/universe/package/typstage) 用のスライドテーマ。
Dracula / Alucard 配色。1 つの `.typ` から、動く HTML（発表用）と PDF（配布用）を書き出す。

## 中身

```
talk.typ                テーマ本体 (テンプレート・紙芝居・コマ送りを含む)
dracula.tmTheme         コードの色付け (Dracula 公式, MIT)
alucard.tmTheme         コードの色付け (Dracula を Alucard の色に置き換えたもの)
LICENSE-dracula-tmTheme
```

見本デッキは `typst/org/example-slide-talk-theme/article.org` にある。

## ビルド

`typst/flake.nix` の `buildTalkDeck` が、org を ox-typst で Typst に変換し、PDF と HTML を書き出す。
既存の polylux のデッキとは別に、Typst 0.15 と GitHub 版の typstage 0.4.0 (Typst Universe 未公開) を使う。

```sh
cd typst && nix build .#example-slide-talk-theme
# result/example-slide-talk-theme.pdf  (配布用)
# result/example-slide-talk-theme.html (発表用。ブラウザで開いて ← → で操作)
```

デッキを足すときは、`org/<name>/article.org` を書き、`flake.nix` の `packages` に
`<name> = buildTalkDeck { name = "<name>"; };` を加える。

## 使い方

```typ
#import "@preview/typstage:0.4.0": *
#import "./talk.typ": *

#show: talk-style                 // presentation より「前」に書く
#show: presentation.with(
  theme: talk(palette: "dracula", event: [Meetup \#1], date: [2026.12.17], venue: [\@Online]),
  title: [*Typst* で発表する],
  author: [takeokunn],
  margin: talk-margin,
  section-back: none,
)

= 章 (章扉になる)

== スライドの見出し

#lead[言いたいことを 1 文で書く]
- 箇条書き
```

## テンプレート一覧

| 関数 | 用途 |
| --- | --- |
| `lead[...]` | リード文 |
| `defs(reveal: true, ([用語], [説明], [補足]), ...)` | 用語と説明の表。狭い場所では縦積みになる |
| `message([...], sub: [...])` | 大きな一言 |
| `two-cols(左, 右)` / `figure-side(図, 説明)` | 2 段組み / 図と説明 |
| `compare(before: [...], after: [...])` | これまで / これから |
| `steps(([題], [説明]), ...)` | 手順 |
| `timeline(([年], [出来事], [補足]), ...)` | 年表 |
| `cards(([題], [本文]), ...)` | カード |
| `numbers(([値], [説明]), ...)` | 大きな数字 |
| `quote-block([...], by: [...])` | 引用 |
| `image-side(img: image("x.png"))[...]` | 画像と本文 |
| `checklist([...], ...)` / `pros-cons(pros: (...), cons: (...))` | チェックリスト / 良い点と気になる点 |
| `glossary(([分類], (([用語], [説明]), ...)), ...)` | 用語集 |
| `profile(name:, affiliation:, items: ((ラベル, 値), ...))` | 自己紹介 |
| `agenda()` | 目次 (章から自動生成) |
| `bubble[...]` / `terminal(title: "zsh")[```...```]` / `note[...]` | 吹き出し / ターミナル / 補足 |
| `#untitled()` + `thanks()` / `qa()` | 見出しなしのスライド / 締め |

### 紙芝居（同じ図をスライドをまたいで育てる）

```typ
#let fig(step) = stage(380pt, 250pt, {
  piece(<app>, x: if step < 2 { 0pt } else { 200pt }, y: 0pt, w: 90pt, h: 30pt,
        kind: if step == 2 { "new" } else { "accent" })[app]
})
== 図 1
#kami()
#fig(1)
== 図 2
#kami()
#fig(2)       // app が右へ移動する
```

`kind`: `"box"` / `"accent"` (主役・緑) / `"new"` (新しく出たもの) / `"danger"` / `"frame"` / `"dim"` / `"ghost"`

### コマ送り（クリックごとに図がなめらかに変わる）

```typ
#motion(steps: 2, width: 640pt, height: 200pt, t => {
  let p = phase(t, 1)                          // 1 回目のクリックの進み具合 0〜1
  place(dx: mix(0pt, 200pt, p), box[...])      // 動かす
  let q = phase(t, 2)
  place(box(fill: red.transparentize(fade(q))))  // 消す
})
```

## 守ること

- `#show: talk-style` は `presentation` より前に書く。後に書くと、`#pause` の後ろの段落が強調 (`*...*`) のところで改行されて崩れる
- 見出しのないスライドは `#untitled()` で始める。見出し (`==`) で書くデッキの中で `#slide[...]` を使うと崩れる
- 紙芝居の部品は `piece` で置く。素の `morph` だと、スライドをまたいで動く途中に部品が消える
- `motion` の `width` / `height` は長さ (pt) で渡す。% にすると途中のコマの位置がぶれる
- Typst のマークアップ中で `@` は参照になるので `\@Online` のようにエスケープする
- PDF には各スライドの最後の状態だけが出る。動きの確認は HTML で行う
- org では、見出し (`*` / `**`) が章とスライドになる。本文は `#+begin_export typst` の中に書く。スライド用の ox-typst は段落や箇条書きを出力しない

## トーン＆マナー

- 色: 構造はパープル、本文の強調はピンクだけ。緑 = 良い・正常 / オレンジ = 注意 / 赤 = 障害。章番号だけ章ごとに色を回す
- 形: 角丸はパネル 8pt / 部品 4pt。線は枠 1pt、帯 3pt
- 文字: 見出し Black / ラベル Bold / 本文 Medium。ラベルは日本語
- 言葉: リード文は「〜する」で終わる 1 文、見出しは体言止め
