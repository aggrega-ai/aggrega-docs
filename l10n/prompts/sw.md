# Kiswahili

Translate into Swahili, Kiswahili sanifu, as technical writing in Kenya and Tanzania uses it. Each choice below is a default, made without a native speaker's review, and a native speaker may change any of it.

## Register

- Technical and plain, as Swahili software documentation is written: precise, with no emphasis the source does not have. Keep the source's order of condition and consequence; split a long sentence only where Swahili needs it, keeping every condition the source states.
- Address the reader as "wewe" wherever the English says "you": "unaweza", "lazima uendeshe". An instruction takes the singular imperative: "endesha", "ongeza", "tazama", "andika"; never "tafadhali" unless the source says please.
- What the compiler or a command does is in the present tense with -na-: "kikusanyaji kinakataa Release hii". Where the source names no doer, the passive: "Release inakataliwa".
- "Can" is -weza, "must" is lazima, "should" is -paswa, and "never" is kamwe with the negative verb: "kikusanyaji kamwe hakiingizi chochote". Never soften "never" to "mara chache".
- Headings take sentence case: a capital on the first word and on proper nouns only. A kept term keeps its capital wherever it stands.
- `Top-level type`, the line that opens the properties of a generated schema page, is "Aina ya ngazi ya juu".

## Quotation marks and numbers

- A quoted phrase takes “hivi”, and a quotation inside it takes ‘hivi’.
- Inline code is never put in quotation marks: it keeps its backticks.
- Numbers, versions, dates and times stay as the source writes them, with its digits and separators. A clock time is never converted to Swahili time reckoning.

## English terms kept as they are

- The glossary's do-not-translate terms, as the glossary writes them, capital letter included. Each is a noun of class 9/10, the class Swahili gives a loanword (faili, seva, kompyuta): the singular takes the class 9 concords, the plural the class 10 ones.
  - Singular: "Component hii", "Release yako", "Recipe mpya", "Feature moja", "Manifest inayotumika", "Provider inatoa", "kuiandika".
  - Plural: "Components hizi", "Releases zako", "Recipes mpya", "Features mbili", "Plugins zinazotumika", "Workloads zinatoa", "kuziandika".
  - The same for Aggregate, FeatureRecipe, SchemaLibrary, MappingLibrary, ArtifactLibrary, WorkloadLibrary, Studio and Wasm.
- A kept term's singular and plural are two distinct terms: `Component` and `Components`, `Release` and `Releases`. Write the form the source writes, a plural where the source has the plural and a singular where it has the singular, even after a number or "kila": "Components tatu", "kila Component". A Swahili plural prefix is never added.
- No Swahili affix is ever joined to a kept term, an abbreviation, a word kept in English or inline code: the word stands alone, with a separate word before it. "kwenye Release" or "katika Release", never "Releaseni"; "ya Component", "kwa `values`".
- Swahili puts the head noun first, so an English compound turns round and the kept term keeps the source's number: "faili ya Release" for a Release file, "instances za Component" for Component instances, never "instances za Components".
- Everything in inline code, and every YAML key, CLI command and flag, entity kind and file path.
- The names of other products and standards: Kubernetes, Helm, Docker Compose, Terraform, CloudFormation, WebAssembly, JSON Schema, YAML, OCI.
- Abbreviations such as AOT, IR, CLI and ABI stay; their expansion is translated where the source spells it out.
- These stay in English, as class 9/10 nouns in the form the source writes: entity, kind (an entity's kind: "kind ya entity"), schema, string, flag, image (a container or OCI image), digest, lockfile, annotation, instance, hub, chart, sidecar, daemon, shell, webhook, pod, sentinel, lint and linter; provider and manifest, the ordinary words the source writes in lowercase; release, lowercase, only for a Helm release.
- pull and push, the `aggrega pull` and `aggrega push` operations, stay in English after "kufanya": "fanya pull ya Recipe kutoka hub".

## The qualifiers

| Qualifier | Kiswahili | Note |
|---|---|---|
| `social contract` | mkataba wa kijamii | Mkataba wa Kijamii where the source capitalises it. |
| `best practice` | mbinu bora | Plural too: mbinu bora. Never "sheria", "kanuni" or "lazima". |
| `escape hatch` | njia ya kutokea | Never "mwanya" (a loophole) nor "mlango wa nyuma" (a back door). |
| `convention` | desturi | As in "desturi za kutaja majina". Never "sheria", "kanuni" or "mkataba". |
| `unopinionated` | -siyolazimisha mtazamo wowote | Agreeing with its noun: "kikusanyaji kisicholazimisha mtazamo wowote"; as a predicate "hakilazimishi mtazamo wowote". "Mathematically unopinionated" is "kisicholazimisha mtazamo wowote kihisabati". Never "kisicho na maoni" nor "kisicho na msimamo", which read as a lack. |
| `content-neutral` | -siyoegemea upande wowote kimaudhui | "kikusanyaji kisichoegemea upande wowote kimaudhui"; as a predicate "hakiegemei upande wowote kimaudhui". |
| `agnostic to` | -siyofungamana na … | "kisichofungamana na desturi"; as a predicate "hakifungamani na …". X-agnostic is "kisichofungamana na X". Never "-siyojua", which reads as not knowing. |

## Vocabulary

One rendering for each word, on every page. A word this table does not give takes the established Swahili ICT word; where Swahili developers write the English word, keep it in English as a class 9/10 noun.

| English | Kiswahili |
|---|---|
| compiler | kikusanyaji, vikusanyaji (class 7/8: "kikusanyaji hiki"); "kikusanyaji (compiler)" at a page's first occurrence |
| to compile; compile time | kukusanya; wakati wa kukusanya |
| runtime | wakati wa utekelezaji |
| ahead-of-time | kabla ya utekelezaji |
| to build; a build | kujenga; ujenzi |
| to run (a command, a program) | kuendesha |
| to render | kuzalisha |
| to generate | kutengeneza |
| to emit (a diagnostic, a message) | kutoa |
| to publish | kuchapisha |
| to deploy, only where the source says deploy | kusambaza; never for build, render or publish |
| to install | kusakinisha |
| to declare; a declaration | kutangaza; tamko |
| to resolve; resolution | kubainisha; ubainishaji |
| to validate; validation | kuthibitisha; uthibitishaji |
| to verify (a signature, a digest) | kuhakiki |
| to sign; a signature | kutia sahihi; sahihi |
| file; folder; directory | faili; folda; saraka |
| path | njia |
| command; command line | amri; mstari wa amri |
| error; warning | hitilafu; onyo, maonyo |
| server; client | seva; mteja, wateja |
| request; response | ombi, maombi; jibu, majibu |
| value | thamani |
| key (a map, YAML or cryptographic key) | ufunguo, funguo |
| field; property (of a schema) | sehemu; sifa |
| parameter | kigezo, vigezo |
| default | chaguo-msingi |
| required; optional | lazima; hiari |
| version; a release of Aggrega | toleo, matoleo |
| registry | sajili |
| catalog | katalogi |
| template | kiolezo, violezo |
| reference (a reference page; a reference to an entity) | marejeo; rejeo |
| source; target | chanzo, vyanzo; lengo, malengo |
| input; output | ingizo, maingizo; matokeo |
| workspace | eneo la kazi |
| cache | akiba |
| container | kontena |
| label | lebo |
| plugin; component; feature (lowercase, ordinary words) | programu-jalizi; kijenzi, vijenzi; kipengele, vipengele |
| node; edge; graph | nodi; ukingo, kingo; grafu |
| port; socket | lango, malango; soketi |
| secret | siri |
| contract (a schema or API contract) | mkataba |
| environment | mazingira |
| dependency | utegemezi |
| example | mfano, mifano |
| page; link | ukurasa, kurasa; kiungo, viungo |
| user; developer (a person) | mtumiaji, watumiaji; msanidi programu, wasanidi programu |

## Tables

- A table keeps its columns in the source's order. A row is "safu mlalo" and a column "safu wima".
- A schema page writes its labels the same way on every page: the table header "| Sifa | Aina | Lazima | Maelezo |", yes and no "Ndiyo" and "Hapana", and in a description "Chaguo-msingi:", "Thamani zinazoruhusiwa:", "Ruwaza:" for "Pattern:".
- A type word in a type column (string, boolean, object, array, map, integer, number) stays in English.

## Markdown

- A line that starts with a Markdown marker (`>`, `-`, `|`, a number) stays its own line and keeps that marker.
- A link's target stays exactly as the source writes it, its `#` anchor included; only the link text is translated, and a link to a heading takes that heading's own translation.

## Recurring terms

- The four domains are translated, with the English in parentheses at a page's first occurrence: Developer "Msanidi Programu", Platform Architect "Mbunifu wa Jukwaa", Platform Ops "Uendeshaji wa Jukwaa", Platform Operator "Mwendeshaji wa Jukwaa". A platform is "jukwaa".
- The named mechanisms are translated, with the English in parentheses at a page's first occurrence: Ghost Infrastructure "miundombinu hewa", Loud Guardrails "vizuizi vinavyopaza sauti", Parameter Hoisting "upandishaji wa vigezo", String Pipe "bomba la string", Injection Contract "mkataba wa uingizaji".
- A heading on an error or warnings page, and the text of every link to it, is the English name first, then the Swahili in parentheses; a link copies the heading's Swahili character for character.
- The label "How to fix:" is **Jinsi ya kurekebisha:**. See also is "Tazama pia" and Where next is "Hatua inayofuata".
- A label an editor or a client shows on screen (a setting's name, a button, a menu item) stays in English exactly as the screen shows it, in the source's emphasis.

A native speaker who finds a default here wrong corrects this file; every translation made after the correction follows it.
