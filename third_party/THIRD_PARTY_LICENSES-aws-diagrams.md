# Third-party licenses

aws-diagram-design is MIT-licensed (see [`LICENSE-aws-diagram-design`](LICENSE-aws-diagram-design)). It is a derivative of
[cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) (MIT, © Cathryn Lavery),
re-skinned to the AWS brand with the official AWS Architecture Icons bundled. It redistributes
content from the following third-party sources under their respective licenses.

## diagram-design (upstream base)

- **License:** MIT
- **Upstream:** https://github.com/cathrynlavery/diagram-design (first taken at version 2.3.2; `scripts/upstream-skills.json` records the commit and the version the skill is rebuilt from)
- **Used in:** the entire skill structure — `skills/aws-diagram-design/` (SKILL.md, references, templates, examples, scripts), `commands/`, and `scripts/`.

## AWS Architecture Icons

- **License / terms:** AWS Architecture Icons terms — https://aws.amazon.com/architecture/icons/
- **Copyright:** © Amazon Web Services, Inc. or its affiliates.
- **Release:** Icon package 07312026.
- **Used in:** `skills/aws-diagram-design/assets/aws-icons/` (812 SVGs: 305 service, 466 resource, 15 group, 26 category), the gallery `assets/aws-icons.html`, and `references/primitive-aws-icons.md`.
- **Also in:** the icon bundle `skills/aws-diagram/assets/icons.json` (sets `service` 318, `resource` 466, `group` 15,
  `category` 25), which aws-diagram, aws-infographic and aws-ppt-skills read. The 11 service icons and 419 resource
  icons added to the bundle on 2026-12-08 are copied unchanged from the release above by
  `skills/aws-diagram/scripts/build_bundle.py --official`.

Provided by AWS for use in architecture diagrams per the terms above. The icons must not be
altered, recolored, or used to imply AWS sponsorship of non-AWS products.

## AWS pictograms and concept icons

- **Copyright:** © Amazon Web Services, Inc. or its affiliates.
- **License / terms:** none ships with the icons. The source set (`aws-icon-kit`, put together by the repository's
  author from AWS presentation asset packages) holds no license file. These icons are **not** covered by the MIT
  license of this repository and stay the property of AWS; they are bundled for drawing diagrams, infographics and
  slides about AWS, the purpose the asset packages were made for.
- **Source, as the kit's README states it:** pictograms from the AWS deck assets (`Deck_Assets_2021`, 221 icons, and 6
  icons found only in the 2019 set); concept icons from the "Category Icons" of the asset packages by topic.
- **Used in:** `skills/aws-diagram/assets/icons.json`, sets `pictogram` and `pictogram-dark` (227 names each) and
  `concept` and `concept-dark` (159 names each, 11 topics: analytics, energy, genomics, healthcare, iot,
  life-sciences, machine-learning, migration, public-sector, storage, travel). The sets are written by
  `skills/aws-diagram/scripts/build_bundle.py --kit <folder>`; the kit itself is not in this repository.
- **Changes:** the shapes are the source's. A set named `-dark` holds the white icon for a dark background. Where the
  kit has an icon in one line color only (93 concept icons without a white file, 12 with a white file only), the
  other one is made by replacing the line color (`#232f3e` and its near values, or the gray of the public-sector
  icons, with `#fff`, and back); accent colors are kept. `embed.py --bold` and `Doc.icon(..., bold=)` multiply the
  `stroke-width` of these four sets in the output file, never in the bundle.
- **Other companies' marks:** eight pictograms carry a mark of another company (`facebook-desktop`, `facebook-mobile`,
  `facebook-screen`, `facebook-social`, `instagram-mobile`, `instagram-social`, `twitter`, `twitter-social`). Those
  marks stay the trademarks of their owners (see Trademarks below).

The official AWS Architecture Icons above are the icons of AWS services. A pictogram or a concept icon stands for
something that is not a service (a person, a device, data, security, cost, an industry) and never replaces a service
icon.

## Amazon Ember (font — bundled)

- **License / terms:** Amazon Ember Licensing Guidelines — shipped alongside the fonts at
  `skills/aws-diagram-design/assets/fonts/Amazon-Ember-Licensing-Guidelines.pdf`.
- **Copyright:** © Amazon Technologies, Inc.
- **Source:** Amazon's public typography download,
  https://developer.amazon.com/en-US/alexa/branding/echo-guidelines/identity-guidelines/typography
  (`Amazon_Typefaces_Complete_Font_Set_Mar2020.zip`), redistributed unmodified.
- **Used in:** `skills/aws-diagram-design/assets/fonts/` — woff2 webfonts (Amazon Ember
  300/400/400i/600/700/800, Amazon Ember Mono 400/700) referenced by generated diagrams via
  `@font-face`, and desktop TTFs installable with `./install.sh fonts`.

Diagrams always declare the full fallback stack
(`'Amazon Ember', 'Helvetica Neue', Helvetica, Arial, sans-serif`); environments that cannot
load the bundled files render the fallbacks. Review the licensing guidelines PDF before
reusing the fonts outside this skill.

## Geist Mono

- **License:** SIL Open Font License 1.1
- **Upstream:** https://vercel.com/font (loaded at render time from Google Fonts)
- **Used in:** legacy pre-baked example assets only (`skills/aws-diagram-design/assets/example-*.html`, built under earlier skins) and the opt-in terminal variant — loaded via `fonts.googleapis.com` at render time, not bundled. Newly generated diagrams use the bundled **Amazon Ember Mono** for all mono roles instead.

## Tabler Icons

- **License:** MIT
- **Upstream:** https://github.com/tabler/tabler-icons
- **Used in:** stroked icons embedded in `skills/aws-diagram-design/references/primitive-icons.md` and `skills/aws-diagram-design/assets/icons.html` (categories: Compute, People, Network, Data, Kubernetes, Action, DevOps, plus the stroked Brand outlines for Docker, Terraform, AWS, Azure, GitHub).

## Simple Icons

- **License:** CC0 1.0 Universal (Public Domain Dedication)
- **Upstream:** https://github.com/simple-icons/simple-icons
- **Used in:** filled brand silhouettes embedded in `skills/aws-diagram-design/references/primitive-icons.md` and `skills/aws-diagram-design/assets/icons.html` (Kubernetes, Google Cloud, PostgreSQL, Nginx, Gitea, Keycloak, MinIO, Apache NiFi, Apache Airflow, Trino, Apache Superset, Jupyter, Python, R).

## log-z/logos

- **License:** MIT
- **Upstream:** https://github.com/log-z/logos/tree/main/website-logos
- **Used in:** filled brand silhouettes embedded in the same generic icon set — MySQL, Redis, StarRocks.

## Devicon

- **License:** MIT
- **Upstream:** https://github.com/devicons/devicon
- **Used in:** the RStudio and SPSS icons embedded in the generic icon set.

## One-off sourced icons

The generic icon set embeds one-off sourced icons for SAS, from [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:SAS_logo_horiz.svg) (public domain), and Stata, from the [IcePanel Technology Icons collection](https://icon.icepanel.io/Technology/svg/Stata.svg) published via techicons.dev.

## Trademarks

Brand logos remain the trademarks of their respective owners. Their inclusion in this icon set
is for documentation and illustrative use only. The presence of a brand mark in this repository
does not imply endorsement, sponsorship, or affiliation.
