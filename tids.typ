#import "@preview/cetz:0.4.2": canvas
#import "@preview/cetz-plot:0.1.3": plot, chart

#let tids(ds_metadata: (
        title: [YourDSTitle],
        product: [YourProductName],
        product_url: "https://github.com/oldrev/tids",
        revision: [CurrentRevision],
        publish_date: [PublishedOn],
        company_info: (
            name: [YourCompanyName],
            logo: "company_asset.svg",
            website_url: "company.com",
        ),
    ), features: none, applications: none, desc: [], rev_list: array(()), doc: [], backcover: none) = {

    let fonts = (
        serif:          ("Spectral Regular", "Times New Roman", "Noto Serif", "Liberation Serif"),
        sans:           ("Dejavu Sans", "Arial", "Noto Sans"),
        mono:           ("Consolas", "Noto Sans Mono"),
        text:           ("Arial", "Dejavu Sans"),
        text_strong:    ("Arial", "Dejavu Sans"),
        headings:       ("Arial", "Dejavu Sans"),
        code:           ("Consolas", "Noto Sans Mono"),
    )

    set text(font: fonts.text, size: 8.5pt, weight: 400)
    show strong: it => text(font: fonts.text_strong, weight: 500, it)
    show link: it => text(fill: rgb("#0000FF"))[#it]
    set page(paper: "a4", margin: (left: 19mm, right: 19mm))

    // Figure styles
    show figure.caption: set text(
        weight: "semibold",
        font: fonts.headings
    )

    // table styles
    show figure.where(
        kind: table
    ): set figure.caption(position: top)

    set table(
        stroke: 0.5pt,
        fill: (_, y) => if y == 0 { gray.lighten(75%) },
        align: (_, y) => if y == 0 { center } else {left},
    )
    show table.header: strong
    show table.cell.where(y: 0): set text(weight: "semibold")


    let outline_page() = {
        [
            #block(height: 40%, [
                #columns(2, gutter: 30pt)[
                    = Contents
                    <Directory>
                    #outline(title: none, depth: 3)
                ]
            ])

            #line(length: 100%, stroke: 1pt)

            #if rev_list.len() > 0 [
            = Revisions

            <Revisions>

            #v(1em)

            #block({
                for r in rev_list {
                    text(font: fonts.sans, weight: "semibold", [#r.rev - #r.date])
                    v(-0.65em)
                    line(length: 100%, stroke: 0.3pt)
                    v(-0.65em)
                    block(r.body)
                    v(-0.65em)
                    line(length: 100%, stroke: 0.65pt)
                    v(0.65em)
                }
            })
            ]
        ]
    }

    let page_footer(company_info) = {
        line(length: 100%, stroke: 1pt)
        v(-0.65em)
        set text(10pt, baseline: 0pt)
        context {
            if calc.odd(here().page()) {
                grid(
                    columns: (5fr, 1fr),
                    rows: (auto),
                    gutter: 0pt,
                    [Copyright © #link(company_info.website_url)[#company_info.name]],
                    [
                        #set align(right)
                        #counter(page).display("1 / 1", both: true)
                    ],
                )
            } else {
                grid(
                    columns: (1fr, 5fr),
                    rows: (auto),
                    gutter: 0pt,
                    [
                        #set align(left)
                        #counter(page).display("1 / 1", both: true)
                    ],
                    [
                        #set align(right)
                        Copyright © #link(company_info.website_url)[#company_info.name]],
                )
            }
        }
    }

    let current_chapter() = context {
        let elems = query(
            heading.where(level:2).before(loc),
            loc,
        )
        if elems != () {
            let elem = elems.last()
            h(1fr) + emph(counter(heading).at(loc).map(str).join(".") + h(.75em) + elem.body) + h(1fr)
        }
    }

    let afterwords_page() = {
        [
            = Indexing

            #box(height: auto, [
                #columns(2, gutter: 30pt)[
                    == Figures
                    #outline(
                        title: none,
                        target: figure.where(kind: image),
                    )
                    #colbreak()

                    == Tables
                    #outline(
                        title: none,
                        target: figure.where(kind: table),
                    )
                ]
            ])
        ]

    }

    let backcover_page(body) = [
        #counter(page).update(n => n - 1)
        #set page(
            numbering: none,
            header: none,
            footer: none,
        )
        #show heading: it => it.body

        #v(2.5cm)

        #align(center)[
            #heading(level: 1, outlined: false)[IMPORTANT NOTICE AND DISCLAIMER]
        ]

        #body
    ]

    set par(leading: 0.55em)

    let lastest_rev = rev_list.first(default: (
        rev: [],
        date: datetime.today().display(),
    ))
    set page(
        numbering: "(1 / 1)",
        footer-descent: 2em,
        header: [
            #set text(10pt)
            #context {
                if calc.odd(here().page()) {
                    grid(
                        columns: (1fr, 1fr),
                        rows: (100%),
                        gutter: 3pt,
                        [
                            #set align(left)
                            #link(ds_metadata.company_info.website_url)[#image(ds_metadata.company_info.logo, height: 28pt)]
                        ],
                        [
                            #set align(right)
                            #link(ds_metadata.product_url)[#ds_metadata.product]
                            #linebreak()
                            #lastest_rev.rev - #lastest_rev.date
                        ],
                    )
                } else {
                    grid(
                        columns: (1fr, 1fr),
                        rows: (100%),
                        gutter: 3pt,
                        [
                            #set align(left)
                            #link(ds_metadata.product_url)[#ds_metadata.product]
                            #linebreak()
                            #lastest_rev.rev - #lastest_rev.date
                        ],
                        [
                            #set align(right)
                            #link(ds_metadata.company_info.website_url)[#image(ds_metadata.company_info.logo, height: 28pt)]
                        ],
                    )
                }
            }
            #v(-0.65em)
            #line(length: 100%, stroke: 1pt)
        ],
        footer: page_footer(ds_metadata.company_info),
        // background: rotate(45deg,
        //    text(80pt, fill: rgb("FFCBC4"))[
        //  *CONFIDENTIAL*
        // ])
    )

    set heading(numbering: "1.")

    show heading: it => block([
        #v(0.3em)
        #text(weight: "bold", font: fonts.headings, [#counter(heading).display() #it.body])
        #v(0.8em)
    ])

    show heading.where(level: 1): it => {
        block([
            #text( weight: "bold", font: fonts.headings, [#counter(heading).display() #it.body])
            #v(0.3em)
        ])
    }

    v(-0.65em)
    align(center, block({
        set text(16pt, font: fonts.headings, weight: "medium")
        ds_metadata.title
        v(-0.5em)
        line(length: 100%, stroke: 1pt)
        v(0.3em)
    }))

    box(height: auto,
        columns(2, gutter: 30pt)[

#show figure.where(
  kind: auto
): set figure.caption(position: top)


#if features != none [
= Features
<TitlePageFeatures>

#features
]

#if applications != none [
= Applications
<TitlePageApplications>

#applications
]

#colbreak()

= Description
<Description>

#desc
])

    pagebreak()

    outline_page()

    pagebreak()

    // document-body
    doc

    pagebreak()

    afterwords_page()

    if backcover != none {
        pagebreak() 
        backcover_page(backcover)
    }
}
