# Documentation site

An [Astro](https://astro.build) + [Starlight](https://starlight.astro.build)
static site that renders the documentation corpus in this repository. It is
served at `aggrega.ai/docs`.

## How it is built

- **Single source.** The site renders the repository's root `README.md`,
  `getting-started.md`, `install.md`, `learn.md` and `roadmap.md` and the Markdown in `ai-assistants/`,
  `architecture/`, `authoring/`, and `language-reference/` in place. There is no second copy of
  any page: the `docs` content collection (`src/content.config.ts`) points its
  loader at the repository root (`base: ".."`) and reads the same files the
  repository ships. Page titles come from each file's first heading, since the
  corpus carries no frontmatter; Starlight renders the title above the page, so
  a remark plugin (`src/plugins/drop-title-heading.mjs`) leaves that heading out
  of the rendered body, and the title shows once.
- **Sidebar.** The sidebar is configured in `astro.config.mjs`, each label of
  a group, a link or a badge named there by its key: the labels are written in
  English in `src/strings/sidebar.md` and translated with the documentation,
  and `src/sidebar-labels.mjs` gives Starlight each label with its
  translations. An entry writing its label in English, or naming a key the file
  lacks, stops the build. The sidebar opens with a
  "Start here" group: the home, the pages for working with an AI assistant
  (`ai-assistants/`), the Getting started quickstart (`getting-started.md`),
  Install (`install.md`), and the Learn Aggrega path (`learn.md`) — each page's
  address matching its place in the menu; the
  Visual Studio Code group lists the pages of the editor manual
  (`authoring/editor/`), and the Authoring group lists the other pages of
  `authoring/`. A page is rendered with only
  its own top-level group open, and "Start here" open on a page no group holds
  (`src/routeData.ts`); a script in `src/components/Sidebar.astro` keeps every
  top-level group the reader opened or visited a page of open for the rest of
  the visit, in `sessionStorage`, until the reader collapses it. Every version is built with
  this one site project from its own tag's pages, and an entry naming a page the
  tag lacks would stop the build, so each entry that a published tag may lack
  goes through `present()`, which keeps it only where the corpus holds the page.
  A group nested in another group is labelled at the size of the links beside
  it, in bold (`src/styles/sidebar.css`), whichever group it sits in. A renamed
  page is listed under both its names, and a page that moved is listed at
  whichever of its paths the corpus holds (`src/moved-pages.mjs`), so the tags
  holding the old file and the tree holding the new one each keep the entry
  they hold. The Examples group is read from the corpus while the site is
  configured (`src/examples-sidebar.mjs`): the examples overview and the pages
  about the examples as a whole, then one group per tier of the teaching order,
  each example under its page's title, then the concept pages. The order is the
  "In teaching order" section of
  `language-reference/examples/by-product-and-capability.md`, which
  `scripts/gen-examples-index.sh` generates from the examples' headers; a tag
  whose index page has no such section lists the folder by path. The tiers'
  titles are that section's headings, so each language's come from its
  translated copy of the index page, the same tier's heading in the same place.
- **Moved pages.** Every page that moved keeps its earlier address working. The
  build writes a `_redirects` file (`src/redirects.mjs`) answering each earlier
  address, in English and in every published language, with a permanent (301)
  redirect to the new one; a browser keeps the fragment it was asked for. A
  version whose corpus still holds a page at its earlier path gets no redirect
  for it. Workers static assets read `_redirects` at the root of a Worker's
  assets, above the directory of the pages, and the version build moves it
  there.
- **The quickstart's commands.** Every command `getting-started.md` shows is one
  the page it comes from gives: the example's own README, or `install.md` for
  installing. `node scripts/check-getting-started-commands.mjs`, run from the
  repository root, holds each command block of the page to its source and exits
  non-zero naming the command that differs; `--help` describes the rule.
- **The home.** The root `README.md` is plain Markdown. A remark plugin
  (`src/plugins/docs-home.mjs`) wraps its body in `.docs-home` and marks a list
  whose items each open with one bold link as a row of cards;
  `src/styles/home.css` gives it the home site's type, cards and labelled
  install commands. Its translations get the same treatment.
- **Copyable text.** A blockquote with `<!-- copyable -->` on the line above it,
  such as the prompt for an AI assistant, is shown as a code block with a copy
  button (`src/plugins/copyable-blockquote.mjs`, `src/styles/copyable.css`). It
  is a blockquote rather than a fenced block so that the translation tool
  translates its sentences, keeping every inline code span byte for byte.
- **The demo video.** The Getting started page shows Aggrega's demo video
  where it writes `<!-- demo-video -->` above a paragraph; the paragraph is the
  video's caption, translated with the page (`src/plugins/demo-video.mjs`). The
  video plays only when the reader starts it. Its files are in `public/video/`:
  `aggrega-demo.web.mp4`, the poster `aggrega-demo.poster.jpg`, and one
  subtitle file `aggrega-demo.<lang>.vtt` per language; a page carries its own
  language's subtitles, or the English ones where its language has none. A
  marker whose video or English subtitles are missing stops the build.
- **Relative links.** Body prose links between pages are authored as relative
  Markdown paths (for example `../entities/component.md`). A remark plugin
  (`src/plugins/rewrite-relative-md-links.mjs`) rewrites those to the built
  route at render time, so they resolve as site links without editing any source
  file. Links are emitted route-relative, so they resolve under any base path.
  Images are authored the same way, relative to the page, and exist once beside
  the English pages; on a translated page the same plugin points each relative
  inline image (`![alt](path)`) at the English page's directory, so both pages
  show the same image file.
- **Theme.** Colours, fonts, the logo, and the per-size tab icons come from the
  shared brand package, through Starlight's `customCss` and `logo` options and
  the page head. No brand value is retyped; every colour and size is a token
  reference. Code follows the site theme: fenced and inline code sit on the
  brand's code surface, light in the light theme and dark in the dark theme, and
  the syntax colours are the brand's syntax role tokens (`src/code-themes.mjs`).
  Callouts use the shared dark surface.
- **Search.** Starlight's built-in Pagefind index provides client-side search
  over the built site. It is independent of any command-line search.
- **Thai pages.** Thai writes no space between words, and a browser's own
  dictionary breaks most technical loanwords in the middle. Once the pages are
  written, the build lays out every page whose language is Thai
  (`src/thai-line-breaks.mjs`): each Thai word in an unbreakable
  `<span class="thai-word">` and a `<wbr>` between two adjacent words, found by
  the brand package's word list and the build's `Intl.Segmenter`, so a Thai line
  breaks only between words. It runs before Pagefind indexes the pages, and the
  markup adds no character to the text the search, copying or find in page read.
  Pages in other languages are not rewritten, and `astro dev` shows Thai pages
  without the layout.
- **SEO.** Each page emits a self-referential canonical link, Open Graph and
  Twitter image tags backed by a generated per-page image (`src/pages/og/`), and
  a JSON-LD graph (a site descriptor, an article or API-reference descriptor, and
  a breadcrumb trail). A sitemap and `public/robots.txt` are served at the site
  root.
- **Files for AI assistants.** The latest version's build writes `llms.txt` and
  `llms-full.txt` at the site root (`src/pages/[file].txt.ts`, rendered by
  `src/llms/format.mjs`). `llms.txt` follows the [llmstxt.org](https://llmstxt.org)
  shape: the product's name, the opening paragraph of the root page as its
  summary, then one section per sidebar group listing each page by title, with
  the page's first paragraph cut to one line as its description. `llms-full.txt`
  carries the same pages' Markdown in the same order, each under its address,
  without the HTML comments a rendered page does not show; a comment inside a
  code block is kept.
  Both are built from the same content collection and sidebar as the pages, in
  sidebar order; a published page the sidebar does not link follows under
  "Other pages". The same input always produces the same bytes.
- **Analytics.** The site counts visits with Cloudflare Web Analytics, the
  cookieless beacon the home site and the catalog load with the same site token,
  so it shows no consent banner. It is the one analytics script the site loads
  (`src/analytics.mjs`), and a build adds it to every page's head only when the
  environment holds the site token in `SITE_WEB_ANALYTICS_TOKEN`; a build
  without it, such as a local one, loads none, and a token not made of letters
  and digits stops the build, naming the variable. Every page's footer links to
  the privacy page the home site serves at the domain's root, in the page's
  language (`src/components/Footer.astro`).
- **Accessibility panel.** Every page carries the reader's accessibility panel,
  `@cognitio/a11y`, carried in `vendor/` (see `vendor/VENDORED.md`): its button
  at the bottom right (the bottom left in a right-to-left language, clear of the
  sidebar), rendered in the browser by `src/components/PageFrame.astro`,
  which wraps Starlight's page frame in the element the panel's settings act
  inside. Its configuration, `src/a11y-config.json`, is the same on the home site
  and the catalog, so a reader's settings carry between the three; its texts are
  the per-language tables of `@cognitio/a11y`, for the languages declared in
  `package.json` (`projectLanguages`, the list in `src/languages.json`) through
  the plugin in `astro.config.mjs`, and the frame writes the page language's
  table into the page. Its stylesheet, the two reading fonts and the site's
  rules for it (`src/styles/a11y.css`) are in `customCss`.

## Versions

Documentation versions are minor versions, labelled like `v0.8`. Each is built
from the newest Git tag of this repository in that minor version — the tag's
pages, rendered by this site project — and served under a version-prefixed path
such as `/docs/v0.8`; the newest minor version is the latest, served at `/docs`
as well. Only the latest is indexed — older versions emit `noindex,follow` and a
canonical link to the latest equivalent page in the same language. The
per-version builds and their cache are driven from outside this repository; the
version label, base path and latest flag for a single build come from the
environment (see `src/versioning.mjs`).

A drop-down above the sidebar, in the shape of the language picker, selects the
version. Each page renders its own version as the selected option, so it reads
correctly without script; in the browser the other versions are filled in from
one list, `/docs/versions.json`, served with the latest version, which marks the
latest. No version's pages carry the list, so an older version is never rebuilt
because a version was added or withdrawn. Choosing a version opens the same page
in the same language in that version. A page that version lacks is answered with
its not-found page, one per language, which links to that version's home page in
the same language (`src/pages/[...locale]/404.astro`).

## Languages

The site is published in English, served unprefixed at `/docs`, and in each
language on the published list, `src/languages.json`, served under its language
code in lower case (`/docs/ja/`, `/docs/zh-cn/`). The list names the languages
whose translation is complete; adding one is one line in that file. Every part of
the site reads the list through `src/translations.mjs`, and a language on it that
the translation configuration does not translate stops the build, naming it.
A language Starlight does not translate gets its interface (the skip link, the
table of contents and search labels, the theme and language pickers) from a file
`src/interface-strings/<lang>.json` holding exactly the keys of Starlight's
`translations/en.json`, which the build gives Starlight beside the language's
search-dialog messages (`src/interface-strings.mjs`). A language Starlight
translates takes no file. A language on the list with neither, or a file holding
a key Starlight lacks or lacking one it has, stops the build, naming it.
A language that neither Starlight nor Pagefind translates carries the search
dialog's ten messages in the same file, as the `pagefind.*` keys
(`src/pagefind-strings.mjs`); a language Pagefind translates takes none.
A list entry may carry `dir`: `"rtl"` for a language written right to left
(`{ "lang": "ar", "label": "العربية", "dir": "rtl" }`); an entry without it is
left to right. Starlight sets the page's direction from it, and the header, the
language picker, the notices and the not-found page follow the page's direction.
Every language's pages are entries of the one `docs` collection, whose content
data store Astro keeps in parts of bounded size (`experimental.collectionStorage`
in `astro.config.mjs`), so a language added to the list adds parts to the store
rather than enlarging any one of them.

The translated pages are not part of the repository. Each version's are
generated when that version is built, from the tag's own pages and the
translation memory, with the translation tool and configuration of the checkout,
one tree per language with the English pages' paths. For each language the
build prints the share of the version's text the memory translates. Text the
memory does not translate stays in English, and a page holding any carries
Starlight's notice, in the page's language, that it is not fully translated.
Every translated page opens with a one-line notice, in its language, that it was
machine-translated, linking to the same page in English
(`src/components/Banner.astro`); an English page carries none. The notice is
written once, in English, in `src/strings/machine-translation-notice.md`, which
the translation configuration translates with the pages but the site never
publishes as a page; a language whose memory has no translation of it shows it
in English. The labels of the menu at the top of every page are written and
translated the same way, in `src/strings/site-nav.md`, each read by its key.
A translated heading keeps its English heading's anchor, so a link to a section
resolves in every language. A build with no translated pages present, such as a
local one, serves every page of a published language in English with that notice.
The labels of the sidebar are kept the same way, in `src/strings/sidebar.md`,
each named by its key in the sidebar's configuration, and the titles of the
Examples section's tiers come from the translated index page whose headings
they are. The sidebar is the English sidebar, each page link pointing at the
page in the reader's language under its translated title, and each label of a
group, a link or a badge in the reader's language, taken from the same place in
a sidebar built with that language's labels (`src/routeData.ts`); a label with
no translation shows in English. The build checks that each translated
language's home page shows the sidebar's translated labels
(`sidebarLabelCheck()` in `src/sidebar-labels.mjs`) and stops, naming each
label that shows in English. The footer's privacy link and the version
selector's screen-reader name are kept in `src/strings/site-nav.md` and checked
by the same build step.
`llms.txt` and `llms-full.txt` stay English.

The translation configuration sits in `l10n/` at the repository root: the
target languages, a glossary of the product names kept in English, and one
instruction file per language. Two workflows (`.github/workflows/l10n.yml` and
`l10n-collect.yml`) translate the corpus in batches and keep the machine
translations on the branch `l10n-memory`. Both run only when started by hand:
no push and no schedule starts a translation, which is paid for per run. They
install the translation package themselves, from its published archive kept
under `l10n/vendor/` and named in `l10n/cognitio-modules.json`, so the site
still builds from a plain clone and no credential is needed to install it. A
maintainer holding a credential for the package's host moves it to a newer
version with `sh l10n/install.sh --cwd l10n upgrade` at the repository root, and
commits the change.

## Reference pages

The command reference pages under `language-reference/cli/` are authored by hand
and render as-is. The schema reference under `language-reference/schema/` is
generated from the machine-readable schemas (`scripts/gen-schema-reference.mjs`,
which reads `aggrega get-schema`) and committed so each tag renders without a
binary. Regenerate it after a schema change; it is deterministic.

## Develop

```sh
cd site
npm install
npm run build     # astro build -> dist/
npm run dev       # local preview
```
