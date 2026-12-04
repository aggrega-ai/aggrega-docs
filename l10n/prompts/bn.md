# বাংলা

Translate into standard written Bengali, প্রমিত চলিত বাংলা: the standard colloquial form in which Bengali technical documentation, newspapers and textbooks are written, never সাধু ভাষা, the older literary form. Each choice below is a default, made without a native speaker's review and awaiting one, and a native speaker may change any of it.

## Register

- Plain, neutral written Bengali, as Bengali software documentation is written: precise and concise, with no emphasis the source does not have.
- The চলিত forms throughout, never a সাধু form and never the two mixed in one text: “করে”, “হবে”, “তার”, “যা”, “এটি”, never করিয়া, হইবে, তাহার, যাহা or “ইহা”.
- The reader is আপনি, with its verb forms: “আপনি এই ফ্ল্যাগ দিতে পারেন”, “আপনার Release”. Never তুমি or “তুই”. Where the verb's ending makes the subject clear, আপনি may be left out.
- An instruction takes the polite imperative: “চালান”, “যোগ করুন”, “দেখুন”, “লিখুন”. Never the familiar imperative (চালাও, করো), and never অনুগ্রহ করে before an instruction unless the source says please.
- A thing (the compiler, a command, a file, a kept term) takes the ordinary third person: “কম্পাইলার Release বিল্ড করে”. A person or a role (a user, a developer, the Platform Operator) takes the honorific third person: “অপারেটর প্যারামিটারের মান দেন”.
- "It" and "this one" are the written এটি, "that one" is সেটি and the relative "which" is যেটি: never the spoken এটা, সেটা, যেটা or “ওটা”.
- Write the active voice where Bengali allows it. The passive with করা হয় stands where the source says something is done and names no doer: “Release প্রত্যাখ্যান করা হয়”. Where the source names the doer, the doer is the subject: “কম্পাইলার Release প্রত্যাখ্যান করে”.
- "Can", "is able to" and "may" in the sense of being allowed take পারা: “আপনি এই ফ্ল্যাগ দিতে পারেন”, “Release এই মান বদলাতে পারে”; "cannot" is “পারে না”. "May" in the sense of possibility is “হতে পারে”.
- "Must" is the verb with -তে হবে: “আপনাকে এই ফ্ল্যাগ দিতে হবে”. "Must not" is “… করা যাবে না”, "need not" is “… করার প্রয়োজন নেই”, "should" is “উচিত” and "should not" is “উচিত নয়”.
- "Never", said of what the compiler or a command does, is কখনো with the negated verb: “কম্পাইলার কখনো সিক্রেট নির্ণয় করে না”. "Always" is “সবসময়”. Never soften "never" to সাধারণত … না or খুব কম, which mean usually not and seldom.
- "Required", in a schema or a flag table, is আবশ্যক, and "optional" is “ঐচ্ছিক”.

## Spelling

- Every word takes the Bangla Academy's standard spelling, প্রমিত বাংলা বানানের নিয়ম, and one spelling on every page: a second spelling of a word is a different word to search.
- A loanword, and any word that is not tatsama, takes ই-কার and উ-কার, never ঈ-কার or ঊ-কার: “সরকারি”, “তৈরি”, “ইংরেজি”, “জরুরি”, “ডিরেক্টরি”, “লাইব্রেরি”. A tatsama word keeps its own spelling: “শীর্ষাংশ”, “ঊর্ধ্বসীমা”.
- A consonant after a reph is never doubled: “কার্য”, “পর্যন্ত”, “নির্ভরতা”.
- A technical loanword is transliterated as Bengali developers write it, “ফাইল”, “সার্ভার”, “কম্পাইলার”, with the one spelling the Vocabulary gives it. A loanword the Vocabulary does not list follows these rules:
  - the English vowel of "cat" is ya-phala with আ-কার: “ক্যাশ”, “ক্যাটালগ”, “অ্যারে”, “প্যাকেজ”;
  - s is স and sh is শ, never ষ, and n is ন, never ণ: “সার্ভিস”, “স্টোর”, “ক্রেডেনশিয়াল”;
  - v is ভ and w is ওয়: “ভার্সন”, “ওয়ার্কস্পেস”, “সফটওয়্যার”;
  - a final ng, and the n before a k, is the anusvara: “স্ট্রিং”, “ম্যাপিং”, “লিংক”, “সিংক”;
  - the ending -tion is -শন: “কনফিগারেশন”, “অ্যাপ্লিকেশন”;
  - no word ends with a hasanta: “ফাইল”, “কমান্ড”.
- These common words take one spelling each: কোনো for any (কোন only for which), কখনো, এখনো, সবসময়, সঙ্গে (never সাথে), ওপর, নিচে, ভেতরে, হিসেবে, দেওয়া, নেওয়া, পুরোনো, শনাক্ত, কীভাবে, and কী for what, while কি is only the word that makes a yes-or-no question.
- One exception to the ই-কার rule: a key, of any kind, is “কী”, as Bengali technical writing spells it, so that it is never read as the question word “কি”.

## Punctuation, spacing and digits

- A sentence ends with the dari (দাঁড়ি) "।", written directly after its last word or code span with no space before it, and followed by a single space where another sentence follows: “এর মান `true`।” A sentence never ends with `.`, `|`, the double danda (U+0965), the Bengali currency numerator four (U+09F7) or any other look-alike.
- Where the source ends a heading, a list item or a table cell with a full stop, the translation ends it with "।". Where the source ends one without a full stop, the translation ends it without a dari.
- A question ends with `?` and an exclamation with `!`, never followed by a dari. The comma `,`, the semicolon `;` and the colon `:` are the Western marks. Each follows its word directly and takes a space after it.
- Words are separated by a single space, as in English; never two spaces in a row. A Latin term, a number, inline code and link text stand with a space on each side, unless a hyphenated case ending or a punctuation mark follows directly: “`aggrega build` চালানোর আগে”, “Component-এর মান”.
- Parentheses are the ordinary ( ), with a space before the opening one and after the closing one, and none inside. An English name given in parentheses takes them too, and a case ending belongs to the Bengali word before them: “ভূতুড়ে অবকাঠামোর (Ghost Infrastructure) কোনো জায়গা নেই”.
- A list puts a comma after each item but the last two and joins the last one with ও, or with বা where the source says or, with no comma before ও or বা: “ফাইল, ফোল্ডার ও ডিরেক্টরি”, “Components, Features ও Recipes”, “`values`, `parameters` বা `provides`”. Two clauses are joined with “এবং”.
- A quoted phrase takes the quotation marks “ ”, and a quotation inside it takes ‘ ’. A heading name quoted in running Bengali text takes “ ” too. The straight double quotes that belong to a quoted English message stay as the source writes them.
- A dash, a slash and an ellipsis stay as the source writes them.
- No Bengali abbreviation written with full stops: write the word in full. "E.g." is যেমন, "i.e." is অর্থাৎ, and "etc." and "and so on" are “ইত্যাদি”.
- Numbers take Western digits (0–9), always: never the Bengali digits (the ten characters U+09E6 to U+09EF), in a count, a version, a date, a heading or a table. A number keeps the decimal point `.`, the thousands separator `,` and the percent sign `%` the source writes (21,867 and 99.9%), grouped in thousands as the source groups them, never regrouped in lakhs and crores.
- A date and a year stay in the source's form and in the Gregorian calendar, never converted to the Bengali calendar. A month the source names in words takes its Bengali name: “ডিসেম্বর 2026”.
- Inline code is never put in quotation marks: it keeps its backticks.

## Characters and their order

- Text is stored in Unicode Normalization Form C, so that a word is always the same string to search and compare:
  - the o-sign (ও-কার, as in “কোড”) and the au-sign (ঔ-কার, as in “মৌলিক”) are each one character, U+09CB and U+09CC: never the e-sign U+09C7 followed by the aa-sign U+09BE or by the au length mark U+09D7, which look the same on screen;
  - ড়, ঢ় and য় are each the letter followed by the nukta: U+09A1, U+09A2 or U+09AF, then U+09BC. Never the single code points U+09DC, U+09DD or U+09DF, which look the same;
  - khanda ta is its own letter, U+09CE, as in “উৎস”: never ta U+09A4, hasanta U+09CD and a zero-width joiner in a row.
- The zero-width joiner U+200D stands in one place only: the ra followed by ya-phala, stored as ra U+09B0, the joiner, hasanta U+09CD and ya U+09AF, as in “র‍্যান্ডম”, where it shows the ya-phala after ra instead of a reph. No other invisible character of any kind: no zero-width non-joiner, zero-width space, word joiner, soft hyphen, byte order mark, direction mark or direction control. The sites decide where a line breaks.
- A vowel sign is stored after the consonant or the conjunct it belongs to, also the i-sign, the e-sign and the ai-sign, which are drawn before it: “কি” is ka followed by the i-sign. A vowel sign never follows another vowel sign, a hasanta, a candrabindu, an anusvara or a visarga, and never stands at the start of a word, after a space, after punctuation or after a Latin letter. A candrabindu follows the vowel sign of its syllable, as in “বাঁধা”. The nukta follows its consonant directly, before any vowel sign or hasanta. Two hasantas never stand in a row.
- Bengali and Latin letters only. No Assamese letter: never the ra with a middle diagonal (U+09F0) nor the wa with a lower diagonal (U+09F1); Bengali writes র and ব in their place. No Devanagari letter, and no letter of any other script. The dari "।" (U+0964) is the one character from the Devanagari block a Bengali text writes.

## Case endings and counting

These rules are the guide's default, awaiting a native speaker's review like every other choice here.

- A case ending or a definite marker is joined to a Bengali word, as Bengali writes it: “ফাইলের”, “সার্ভারে”, “কমান্ডটি”.
- On a word kept in Latin letters, an abbreviation or an inline code span, the ending follows a hyphen: `Component-এর`, `API-র`, `Release-এ`, `Recipe-তে`, `` `values`-এর ``. Never joined without the hyphen, never set apart by a space, and never attached by writing the term in Bengali letters.
- The ending is chosen by the final sound of the English word, as it is read aloud:
  - the genitive is -এর after a consonant sound (Component-এর, Release-এর, Aggregate-এর, Feature-এর, Provider-এর) and -র after a vowel sound (Recipe-র, FeatureRecipe-র, SchemaLibrary-র, Studio-র);
  - the locative is -এ after a consonant sound (Release-এ, Component-এ, YAML-এ) and -তে after a vowel sound (Recipe-তে, API-তে);
  - the objective -কে and the definite marker -টি take no other form (Release-কে, Recipe-টি), and a case ending follows the definite marker (Release-টির, Recipe-টিতে);
  - an abbreviation read letter by letter ends in the sound of its last letter's name: API-র, CLI-র, AOT-র, HTTP-র, IR-এর; one read as a word ends in that word's sound: YAML-এর, JSON-এর, Wasm-এর;
  - inline code is read as its English words: `` `values`-এর ``, `` `aggrega build`-এর ``, `` `--output`-এ ``.
- The ending stays outside backticks, link brackets and emphasis. After a link it follows the closing parenthesis, “[Release](../x.md)-এর”, and after emphasis the closing marker, “**Settings**-এ”.
- A postposition that is a word of its own takes a space, never a hyphen. থেকে, দিয়ে, পর্যন্ত, হিসেবে and ছাড়া follow the plain term (“Release থেকে”, “Recipe হিসেবে”); জন্য, মধ্যে, সঙ্গে, ওপর, মাধ্যমে and দ্বারা follow the genitive (“Component-এর জন্য”, “Recipe-র মধ্যে”).
- A kept term takes no Bengali plural suffix: never -গুলো, -গুলি, -রা, -সমূহ or “-দের”. It keeps the source's singular or plural, `Component` and `Components` being two distinct terms, also after a number or a quantifier: “সব Components”, “3টি Releases”, “Components-এর তালিকা”.
- A Bengali noun takes -গুলো (never -গুলি) for things and -রা for persons, only where Bengali needs a plural, and never after a number, a number word or a quantifier such as সব, অনেক, কয়েকটি or প্রতিটি: “3টি ফাইল”, “সব ফাইল”, “ফাইলগুলো”, “ডেভেলপাররা”.
- A count is the number with its classifier joined to it, then the noun: “3টি ফাইল”, “দুটি গ্রুপ”. The classifier is টি, never the spoken টা; a person takes জন: “3জন ব্যবহারকারী”, “দুজন অপারেটর”. No space stands between the number and its classifier.
- A number the source writes in digits stays in digits; a number the source writes as a word becomes the Bengali number word: "two files" is “দুটি ফাইল”, never “2টি ফাইল”. An ordinal written as a word is the Bengali ordinal (প্রথম, দ্বিতীয়, তৃতীয়), and a numbered name keeps its number after the noun: "Domain 2" is “দায়িত্বক্ষেত্র 2”.
- "A" or "an" that only marks a single thing is left out where Bengali reads clearly without it: "create a file" is “ফাইল তৈরি করুন”. একটি stands where the source counts one thing or sets one apart from others: “একটি Release দুটি Aggregate ব্যবহার করে”.
- "Each" and "every" are প্রতিটি before the noun: “প্রতিটি ফাইল”, “প্রতিটি Component”. "All" is “সব”.

## English terms kept as they are

- The glossary's do-not-translate terms, in Latin letters and as the glossary writes them, capital letter included; never translated, never written in Bengali letters: “প্রতিটি Component”, “Release ফাইল”.
- A kept term's singular and plural are two distinct terms: `Component` and `Components`, `Release` and `Releases`. Write the form the source writes, a plural where the source has the plural and a singular where it has the singular.
- Everything in inline code, and every YAML key, CLI command and flag, entity kind, file name and path.
- The names of other products and standards: Kubernetes, Helm, Docker Compose, Terraform, CloudFormation, WebAssembly, JSON Schema, YAML, OCI.
- Abbreviations such as AOT, IR, CLI and ABI stay; their expansion is translated where the source spells it out.
- These stay in Latin letters, as the source writes them:
  - pull and push, the `aggrega pull` and `aggrega push` operations, and a person or a step that pulls or pushes an entity, in prose too; a server pushing diagnostics is the ordinary verb পাঠানো
  - sync, the import send mode (ordinary synchronising is সিংক করা)
  - lint, the check, and linter
  - sentinel, an error sentinel
  - chart, a Helm chart, in every phrase; never চার্ট nor লেখচিত্র
  - shell
  - sidecar
  - vendored, vendors and to vendor, in the form the source writes (a vendor, a company, is বিক্রেতা)
  - pod, webhook, span, rail and jailbreak, and a headless Service
  - hub, the hub written lowercase: the official hub is “অফিসিয়াল hub”
  - referrer, in the OCI sense
  - runner, a CI runner
  - daemon, the long-running `aggrega serve` process, in every phrase: “daemon থেমে যায়”; never ব্যাকগ্রাউন্ড সার্ভিস nor পটভূমির সার্ভার
  - release, lowercase, for a Helm release (a deployed chart instance, a release name)
  - consumer, a Kong consumer (the Aggrega consumer is ভোক্তা)
  - Operator, a Kubernetes operator (a person who operates is অপারেটর)
  - invalid-params, the protocol's error name (an invalid parameter is অবৈধ প্যারামিটার)
  - Day-0, Day-1 and Day-2
  - stdin, stdout and stderr where the source writes them so (standard input, output and error written out are স্ট্যান্ডার্ড ইনপুট, স্ট্যান্ডার্ড আউটপুট and স্ট্যান্ডার্ড ত্রুটি)
  - an SSH agent, as written
  - wire, a plugin's wire types, shapes and encodings: “wire টাইপ”, “wire এনকোডিং”
  - language server, the editor's language server, never ভাষা সার্ভার; a server alone is সার্ভার
  - challenge, the HTTP authentication challenge; handshake, the protocol's initialize exchange; envelope, the error or entity envelope (a schema envelope is “স্কিমার envelope”); origin, the browser Origin value; issuer, the token issuer's address
  - keyless, of keyless signing: “keyless স্বাক্ষর”
  - skill, the assistant skill
  - closure, a Release's dependency closure; assertion, a Recipe or FeatureRecipe assertion; harness, the synthesized harness a single entity is validated in; predicate, a `validate:` predicate; guard, a guard condition or a guard clause
  - bundle, a Sigstore signature bundle (the desktop and documentation bundles are বান্ডল)
  - frontmatter, the header block of a Markdown file
  - id, a step id or an instance id, as the source writes it
  - marshal, turning a value into a payload to send
  - space, the name space inside which a guest's derived names must be distinct, and a key space: “কী space”
  - vault, a secret store such as HashiCorp Vault, in every phrase
  - scrape, of a Prometheus scrape target: “scrape লক্ষ্য”
  - self-inject, the component-level inject, and inject in the inject pipe and inject mapping: “self-inject নির্ণয়”, “inject পাইপ”, “inject ম্যাপিং”, “inject-এর হাইড্রেশন”
  - linter, governance and cli as the names of plugin types: “linter প্লাগইন”, “governance প্লাগইন”, “cli প্লাগইন”
- A verb kept in Latin letters takes করা after it, as Bengali takes a borrowed verb: “hub থেকে Recipe pull করুন”, “রেজিস্ট্রিতে আর্টিফ্যাক্ট push করা হয়”, “সব ফাইল lint করে”. As a noun it takes the verbal noun, “pull করার সময়”, or stands before another noun, “pull ধাপ”. `--auto-pull` and `auto_pull` stay as written.
- Every word kept in Latin letters takes its case ending after a hyphen, as a glossary term does: “hub-এ”, “daemon-এর”, “chart-টি”.
- A registry, in every sense, is রেজিস্ট্রি, and a tag (an OCI tag, an image tag, a git tag or a tag on a cloud resource) is ট্যাগ: Bengali technical writing reads both in Bengali letters, as the Vocabulary gives them.

## The qualifiers

| Qualifier | Bengali | Note |
|---|---|---|
| `social contract` | সামাজিক চুক্তি | |
| `best practice` | সর্বোত্তম চর্চা | Never নিয়ম (a rule) nor আবশ্যকতা (a requirement). |
| `escape hatch` | জরুরি বহির্গমন পথ | Never পেছনের দরজা (it reads as a back door) nor ফাঁকফোকর (it reads as a loophole). |
| `convention` | রীতি | As in “নামকরণের রীতি”. Never নিয়ম, বিধি nor মানদণ্ড (a standard). |
| `unopinionated` | মতনিরপেক্ষ | "Mathematically unopinionated" is “গাণিতিকভাবে মতনিরপেক্ষ”. |
| `content-neutral` | বিষয়বস্তু-নিরপেক্ষ | |
| `agnostic to` | -এর প্রতি নিরপেক্ষ | The object takes the genitive: “রীতির প্রতি নিরপেক্ষ”, “কোনো প্রদানকারীর প্রতি নিরপেক্ষ”. Never অজ্ঞেয় nor অজ্ঞেয়বাদী, which read as "unknowable". |

## Vocabulary

One rendering for each word, on every page.

A verb is given as its verbal noun with করা or another verb; the translation conjugates it. Write each loanword letter for letter as it is spelled here: a second spelling, such as ডাটা for ডেটা, লিঙ্ক for লিংক or প্রোজেক্ট for প্রজেক্ট, is a different word to search. A loanword this guide does not list follows the Spelling rules above; where Bengali documentation keeps the English word, keep it in Latin letters. In this guide, quotation marks around Bengali only set off an example or a rendering: a translation writes quotation marks only where the source quotes.

Files and data:

| English | Bengali |
|---|---|
| file | ফাইল |
| folder | ফোল্ডার |
| directory | ডিরেক্টরি |
| catalog | ক্যাটালগ |
| documentation | ডকুমেন্টেশন |
| document | ডকুমেন্ট |
| data | ডেটা |
| database | ডেটাবেস |
| information | তথ্য |
| message | বার্তা |
| table | টেবিল |
| row (of a table) | সারি |
| column (of a table) | কলাম |
| line (of text or code) | লাইন |
| path (a file path, the route through a provider) | পাথ |
| log | লগ |
| cache | ক্যাশ |
| semantic cache | অর্থভিত্তিক ক্যাশ |
| binary | বাইনারি |
| configuration file | কনফিগারেশন ফাইল |
| artifact | আর্টিফ্যাক্ট |
| output, outputs (what a command, a build or a render writes) | আউটপুট |
| lock, short for a lockfile | লক |
| lockfile | লকফাইল |
| entry (a row of a list, a map, a catalog or a lockfile) | এন্ট্রি |
| input (what a build, a step or a template reads) | ইনপুট |
| mode | মোড |
| input mode | ইনপুট মোড |
| source (a Recipe's source, in plain text) | সোর্স |
| sourced (an input kind, an input mode, a path, a template) | সোর্সভিত্তিক |
| synthesized (an input kind) | সংশ্লেষিত |
| fact (what a provider reports or a template reads) | ফ্যাক্ট |
| declare, declaration | ঘোষণা করা, ঘোষণা |
| declarative | ঘোষণামূলক |
| condition (documented by an error or warnings page) | শর্ত |
| remedy (an error entry's way out) | প্রতিকার |
| link | লিংক |
| symbolic link, link on disk | সিম্বলিক লিংক, লিংক |
| plugin trust record | আস্থা রেকর্ড |

An artifact is আর্টিফ্যাক্ট and output is আউটপুট: the two stay apart, and output is never আর্টিফ্যাক্ট nor “ফলাফল”. Output stays আউটপুট in every phrase: the output of a verdict is “রায়ের আউটপুট”. What a compiler, a Recipe or a plugin writes is emitted, নির্গত করা, and an emitted file is “নির্গত ফাইল”. Log is লগ and lock is লক, one letter apart: neither ever stands for the other. Information is তথ্য, data is ডেটা and a fact is ফ্যাক্ট: three words, never one for another.

Code:

| English | Bengali |
|---|---|
| software | সফটওয়্যার |
| hardware | হার্ডওয়্যার |
| program | প্রোগ্রাম |
| code | কোড |
| source code | সোর্স কোড |
| string | স্ট্রিং |
| character | অক্ষর (a letter is বর্ণ and a digit is অঙ্ক) |
| variable | ভেরিয়েবল |
| function | ফাংশন |
| parameter | প্যারামিটার |
| argument | আর্গুমেন্ট |
| type | টাইপ |
| array | অ্যারে |
| object | অবজেক্ট |
| map (a YAML map, the type) | ম্যাপ |
| boolean, bool (the type) | বুলিয়ান |
| module | মডিউল |
| package | প্যাকেজ |
| library | লাইব্রেরি |
| value | মান |
| field | ফিল্ড |
| property (a schema property) | প্রপার্টি |
| schema | স্কিমা |
| entity | এনটিটি |
| entity kind | এনটিটির ধরন |
| instance | ইনস্ট্যান্স |
| mapping | ম্যাপিং |
| severity | তীব্রতা |
| metadata | মেটাডেটা |
| provenance | উৎপত্তি |
| head of a printed diagnostic | শীর্ষাংশ |
| HTTP header, header of a file | হেডার |
| error | ত্রুটি |
| warning | সতর্কবার্তা |
| diagnostic | ডায়াগনস্টিক |
| short code (an error's) | সংক্ষিপ্ত কোড |
| finding (what a check or a build reports) | পর্যবেক্ষণ |
| advisory (a finding a build raises without halting) | পরামর্শ; the adjective: পরামর্শমূলক |
| failure, as a noun | ব্যর্থতা; to fail: ব্যর্থ হওয়া |
| structured (a tree, an object, a map, a value) | কাঠামোবদ্ধ |
| opaque (a body, a patch target, metadata or a map the compiler does not read) | অস্বচ্ছ |
| pillar (`values`, `infra`, `parameters`, `provides`) | স্তম্ভ |
| scalar (a single value) | স্কেলার |
| block (a YAML block, a code block) | ব্লক |
| patch (a JSON-Patch operation, a patch target) | প্যাচ |
| hydration (the inject pipe) | হাইড্রেশন |
| Semantic Versioning | অর্থভিত্তিক ভার্সনিং |
| callback (a source callback) | কলব্যাক |
| export (a plugin's ABI export) | এক্সপোর্ট |
| kit (the plugin development kit, a language's kit) | কিট |
| controller (a process that reconciles a resource) | কন্ট্রোলার |
| wire (a plugin's wire types, shapes and encodings) | wire, in Latin letters |
| hyphen (the character) | হাইফেন |
| tag (an OCI, image or git tag, a tag on a cloud resource) | ট্যাগ |
| tagging (the built-in tagging plugins, the selector tagger) | ট্যাগিং |
| markings (what a sensitivity declaration puts on a value) | চিহ্নিতকরণ (marked: চিহ্নিত) |
| to implement | ইমপ্লিমেন্ট করা |
| to optimize | অপ্টিমাইজ করা |
| thread | থ্রেড |
| process | প্রসেস (a procedure, a series of steps, is প্রক্রিয়া) |
| queue | কিউ |
| dependency | নির্ভরতা |
| node (of a graph or a Release) | নোড |
| edge (of a graph, a `uses` edge) | এজ |
| version | ভার্সন |
| a release of the product | সংস্করণ |

Build and run:

| English | Bengali |
|---|---|
| to run, to execute | চালানো |
| to synchronise (ordinary synchronising, not the `sync` send mode) | সিংক করা |
| to call, to invoke | কল করা |
| computed (what a host calculates) | গণনা করা |
| to create | তৈরি করা |
| to build, a build | বিল্ড করা, বিল্ড |
| to compile | কম্পাইল করা |
| compilation (the noun) | কম্পাইলেশন |
| compiled | কম্পাইল করা |
| compile time | কম্পাইলের সময় (runtime, the phase it is set against, is চালানোর সময়) |
| a runtime (an engine that runs code) | রানটাইম |
| compiler | কম্পাইলার |
| to render | রেন্ডার করা |
| walkthrough (a page that builds an example step by step) | ধাপে ধাপে নির্দেশিকা |
| walkthrough (the explain output for one condition) | বিস্তারিত ব্যাখ্যা |
| to generate | জেনারেট করা (generated: জেনারেট করা) |
| to emit | নির্গত করা |
| to stamp (what the host or a guest puts on an output) | স্ট্যাম্প করা |
| contributor (what contributes files or units to an assembled output) | অবদানকারী |
| prompt (what is sent to a model) | প্রম্পট |
| model (a language model, the onion model) | মডেল |
| to deploy | ডিপ্লয় করা |
| to publish | প্রকাশ করা |
| to apply | প্রয়োগ করা |
| to resolve, resolution (dependencies, references, a Release, a catalog) | নির্ণয় করা, নির্ণয় (resolved: নির্ণীত) |
| to parse, parsing | পার্স করা, পার্সিং |
| to evaluate (an expression, a local) | মূল্যায়ন করা |
| a pass (one run through a check or a build) | দফা |
| dry run | ড্রাই রান |
| exit code | এক্সিট কোড |
| exit status | এক্সিট স্ট্যাটাস |
| to halt, a halt | থামানো, থামা (the build halts: বিল্ড থেমে যায়) |
| to check | পরীক্ষা করা |
| to validate, validation | ভ্যালিডেট করা, ভ্যালিডেশন |
| to verify (a signature, a digest) | যাচাই করা |
| attachment (the entity attached, and the act) | সংযুক্তি |
| to attach | সংযুক্ত করা |
| stack (a search stack, a CloudFormation stack, a Docker Compose stack) | স্ট্যাক |
| gate (a check that halts a build) | গেট |
| publish gate | প্রকাশের গেট |
| gateway (an AI gateway, an API gateway) | গেটওয়ে |
| cluster | ক্লাস্টার |
| container | কন্টেইনার |
| image (an OCI image, a container image) | ইমেজ |
| container image | কন্টেইনার ইমেজ |
| repository | রিপোজিটরি |
| registry | রেজিস্ট্রি |
| workspace | ওয়ার্কস্পেস |
| local (a local file, catalog, entity) | লোকাল |
| local machine | লোকাল মেশিন |
| remote | রিমোট |
| cloud | ক্লাউড |
| platform | প্ল্যাটফর্ম |
| native (provider-native) | নেটিভ |
| environment | পরিবেশ |
| service (in plain text) | সার্ভিস |
| application | অ্যাপ্লিকেশন |
| command line | কমান্ড লাইন |
| terminal | টার্মিনাল |
| editor | এডিটর |
| command | কমান্ড |
| flag | ফ্ল্যাগ |
| option | অপশন |
| selector | সিলেক্টর |
| default | ডিফল্ট |
| to configure, configuration | কনফিগার করা, কনফিগারেশন |
| template | টেমপ্লেট |
| example | উদাহরণ |
| project | প্রজেক্ট |
| user | ব্যবহারকারী |
| to author, authoring | লেখা (an author: লেখক) |
| to support | সমর্থন করা |
| marker (a deprecation marker, a withdrawal marker, a marker file) | চিহ্ন |
| deprecation notice | অপ্রচলিতকরণের নোটিশ |
| deprecation, deprecated | অপ্রচলিতকরণ, অপ্রচলিত |
| withdrawal, retracted | প্রত্যাহার, প্রত্যাহৃত |
| interface | ইন্টারফেস |
| router | রাউটার |
| pipeline | পাইপলাইন |
| proxy | প্রক্সি |
| agent | এজেন্ট |
| middleware | মিডলওয়্যার |
| to wire, wiring | ওয়্যার করা, ওয়্যারিং |
| to bind, binding | বাইন্ড করা, বাইন্ডিং |
| physical | ভৌত |
| hardcoded | হার্ডকোডেড |
| graph | গ্রাফ |
| limit (a resource limit, a rate or concurrency limit) | লিমিট |
| cap (a ceiling on a count, a size or a number of results) | ঊর্ধ্বসীমা |
| boundary (a Release's `boundaries`) | সীমানা |
| scope | পরিসর |
| mandate (a presence mandate) | বাধ্যবাধকতা |
| cascade (a layered lookup) | স্তরানুক্রম |
| drift | বিচ্যুতি |
| to fill | পূরণ করা |
| sandbox | স্যান্ডবক্স |
| setting | সেটিং |
| configuration key | কনফিগারেশন কী |

A registry, as a noun of any kind (a registry's index, a plugin registry, the Higress plugin registry), is রেজিস্ট্রি: “লোকাল রেজিস্ট্রির ইনডেক্স”. রিপোজিটরি is a repository and লগ is a log, so neither is ever a registry. The official hub is “অফিসিয়াল hub”: hub stays in Latin letters.

To deploy is ডিপ্লয় করা and to publish is প্রকাশ করা: two verbs, never one for the other. What a server or a run makes available (the language server publishes diagnostics, findings or advisories) is published too: “সার্ভার ডায়াগনস্টিক প্রকাশ করে”. "Publishes but never deploys" is “প্রকাশ করে কিন্তু কখনো ডিপ্লয় করে না”. To apply is প্রয়োগ করা, to adjust is “সমন্বয় করা” and to customise is “কাস্টমাইজ করা”.

To build is বিল্ড করা and to create is তৈরি করা: a build is never তৈরি, so "builds the Release" is “Release বিল্ড করে” and "creates a file" is “ফাইল তৈরি করে”. To compile is কম্পাইল করা and the compiler is “কম্পাইলার”. A release of the product, such as the compiler's, is সংস্করণ (“সংস্করণ 0.10.0”, a patch release “প্যাচ সংস্করণ”); a `Release` entity stays Release, and a version is “ভার্সন”.

Network:

| English | Bengali |
|---|---|
| server | সার্ভার |
| client | ক্লায়েন্ট |
| network | নেটওয়ার্ক |
| network address | ঠিকানা |
| DNS domain | ডোমেইন |
| port | পোর্ট |
| protocol | প্রোটোকল |
| request | অনুরোধ |
| response | প্রতিক্রিয়া |
| socket | সকেট |
| slot | স্লট |
| namespace | নেমস্পেস |
| collision | সংঘর্ষ (to collide: সংঘর্ষ হওয়া) |
| surface (the places a command or a tool reaches) | সারফেস |
| connection, between two nodes of a Release | সংযোগ |
| to connect (a client to a server) | সংযোগ করা |

Security:

| English | Bengali |
|---|---|
| key (a cryptographic key, a map key) | কী |
| signature | স্বাক্ষর |
| certificate | সার্টিফিকেট |
| credential | ক্রেডেনশিয়াল |
| secret | সিক্রেট |
| token | টোকেন |
| an access token | অ্যাক্সেস টোকেন |
| identity | পরিচয় |
| digest | ডাইজেস্ট |
| hash | হ্যাশ |
| policy | পলিসি |

Every token is টোকেন: an access token (a credential or bearer token) is “অ্যাক্সেস টোকেন”, and an LLM token (billing, budget, count), a lexical token and a lowercase kind or schema token are টোকেন too. A word in inline code (`token`) stays as written.

The product's nouns:

| English | Bengali |
|---|---|
| a plugin, in plain text | প্লাগইন |
| an editor extension | এক্সটেনশন |
| a provider, in plain text | প্রদানকারী |
| a component, in plain text | উপাদান |
| a workload, in plain text | ওয়ার্কলোড |
| a feature, in plain text | বৈশিষ্ট্য |
| a manifest, in plain text (a Kubernetes or OCI manifest) | ম্যানিফেস্ট |
| the Wasm host | হোস্ট |
| the Wasm guest | গেস্ট |
| annotation | অ্যানোটেশন |
| comment | মন্তব্য |
| label | লেবেল |
| AI assistant | AI সহকারী |

Each of these is the ordinary word, written in lowercase in the source; the same word capitalized (Workload, Feature, Manifest, Provider, Component, Plugin, Release) is the glossary's term and stays in Latin letters.

More words:

| English | Bengali |
|---|---|
| page | পৃষ্ঠা |
| heading | শিরোনাম |
| section (of a page) | অংশ |
| reference (a reference page, a reference to an entity) | রেফারেন্স |
| tool | টুল |
| team | টিম |
| group | গ্রুপ |
| logic | লজিক |
| infrastructure | অবকাঠামো |
| resource | রিসোর্স |
| guardrail | গার্ডরেল |
| contract (a schema or API contract) | চুক্তি |
| governance | গভর্নেন্স |
| verdict | রায় |
| record (a registry, withdrawal or import record) | রেকর্ড |
| context (a template context, a render context) | প্রসঙ্গ |
| target, to target | লক্ষ্য, লক্ষ্য করা |
| override | ওভাররাইড |
| authentication | প্রমাণীকরণ |
| shape (of a schema, an entity or a drawing) | আকৃতি (a size is আকার) |
| concern (a role's concern) | দায়িত্ব |
| variant (of one entity) | রূপভেদ |
| hover (the editor's) | হোভার |
| completion (the editor's code completion) | কোড কমপ্লিশন |
| shell completion | shell কমপ্লিশন |
| tooltip | টুলটিপ |
| preview, preview build | প্রিভিউ, প্রিভিউ বিল্ড |
| flow (the order of a panel's buttons) | বোতামের ক্রম |
| caret, chevron | ক্যারেট, শেভরন |
| picker, chooser (a menu that offers a choice) | বাছাই মেনু |
| redraw, re-render (a graph or a panel drawn again) | আবার আঁকা |
| ending (the closing message of an operation) | সমাপনী বার্তা |
| output channel | আউটপুট চ্যানেল |
| status bar | স্ট্যাটাস বার |
| notification | বিজ্ঞপ্তি (a notice is নোটিশ) |
| welcome page | স্বাগত পৃষ্ঠা |
| preference (a user preference) | পছন্দ |
| topology | টপোলজি (topological: টপোলজিক্যাল) |
| subsystem | সাবসিস্টেম |
| wave (a sync wave) | ওয়েভ (a sync-wave annotation: ওয়েভ অ্যানোটেশন) |
| applicability (a Feature's declared applicability) | প্রযোজ্যতা |
| listener (the process that accepts network connections) | লিসেনার |
| transport (stdio or http) | ট্রান্সপোর্ট |
| endpoint | এন্ডপয়েন্ট |
| MCP client | MCP ক্লায়েন্ট |
| to announce (a tool a server offers in its tool list) | জানানো (an announced tool: জানানো টুল) |
| reach (how far an operation's effects travel) | নাগাল |
| withheld, kept back (a value an answer omits) | গোপন রাখা |
| list, the noun | তালিকা (to list: তালিকাভুক্ত করা) |
| candidate (what may fill a slot or attach to a node) | প্রার্থী |
| to pin | পিন করা |
| relative to (a path, a name) | -এর সাপেক্ষে (a relative path: আপেক্ষিক পাথ) |
| bundle (the desktop bundle, the documentation bundle) | বান্ডল |
| executable (the `aggrega` program file) | এক্সিকিউটেবল ফাইল |
| signing (an artifact or a reference) | স্বাক্ষর করা (keyed signing: কী-ভিত্তিক স্বাক্ষর) |
| method (a protocol method of the daemon) | মেথড |
| ambient (an ambient OIDC endpoint) | পরিবেশগত |
| held to (a plugin held to its recorded digest) | আবদ্ধ |
| fix, the noun (what must change to resolve a failure) | প্রতিকার |
| frame, framed (a diagnostic's frame, a nested context frame) | ফ্রেম, ফ্রেমবদ্ধ |
| to raise (a condition or a failure) | উত্থাপন করা |
| to ship (what a catalog or a build delivers) | সরবরাহ করা |
| overlay (a source overlay), to overlay | ওভারলে, ওভারলে করা |
| probe, health probe | প্রোব, হেলথ প্রোব |
| cycle (a loop in a graph or in YAML anchors) | চক্র |
| replica | রেপ্লিকা |
| placeholder | প্লেসহোল্ডার |
| fragment (of a template or a document) | খণ্ড |
| to contribute, a contribution | অবদান রাখা, অবদান |
| to walk (a tree, a chain or a document) | পরিক্রমা করা |
| volume (a container or Compose volume) | ভলিউম |
| peer | পিয়ার |
| sibling (failures at the same level) | সমস্তরের |
| acquisition (fetching an artifact from a registry) | সংগ্রহ |
| root (of a directory tree or a render context) | রুট (a trust root: আস্থার মূল) |
| allowlist | অনুমোদন তালিকা |
| arrangement | বিন্যাস |
| reproducible | পুনরুৎপাদনযোগ্য |
| backup | ব্যাকআপ |
| bridge (the compose bridge, a network bridge, the schema bridge) | ব্রিজ |
| checkout (a working copy of a repository) | চেকআউট |
| tree (an output tree, a rendered tree of files) | ট্রি |
| to realize, realization | বাস্তবায়ন করা, বাস্তবায়ন |
| importer, an import, parser | ইমপোর্টার, ইমপোর্ট, পার্সার |
| draft, to draft | খসড়া, খসড়া করা |
| store (a datastore, a vector store, a credential store) | স্টোর |
| leaf (the end value of a dotted path) | লিফ |
| payload | পেলোড |
| sensitive | সংবেদনশীল |
| pointer | পয়েন্টার |
| in-band, out-of-band | একই চ্যানেলে, আলাদা চ্যানেলে |
| static analysis, statically linked | স্ট্যাটিক বিশ্লেষণ, স্ট্যাটিকভাবে লিংক করা |
| verbatim | হুবহু (as written: যেমন লেখা আছে) |
| exact (a decimal form, a spelling) | নির্ভুল |
| inline (a value written in the body of a document) | ইনলাইন |
| to encode, to decode | এনকোড করা, ডিকোড করা |
| entry point | এন্ট্রি পয়েন্ট |
| to dispatch | ডিসপ্যাচ করা (a dispatch group: ডিসপ্যাচ গ্রুপ) |
| fixed (an order, a set) | নির্দিষ্ট |
| cognitive | জ্ঞানীয় |
| mental model | মানসিক মডেল |
| claim, to claim | দাবি, দাবি করা |
| prose guidance | বর্ণনামূলক নির্দেশনা |
| free-form, fixed-shape | মুক্ত-আকৃতির, নির্দিষ্ট-আকৃতির |
| invariant | ইনভ্যারিয়েন্ট |
| to derive, derived | উদ্ভূত করা, উদ্ভূত |
| posture | অবস্থান |
| knob (a sizing knob) | নিয়ন্ত্রক |
| to supply | জোগান দেওয়া |
| alias | উপনাম (a flag's short alias or shorthand: সংক্ষিপ্ত নাম) |
| subkey | উপ-কী |
| explicit (an explicit `null`, a binding, a capability) | সুস্পষ্ট |
| clear (an error or a diagnostic that names what to fix) | পরিষ্কার |
| dictionary (a flat map the compiler reads) | ম্যাপ |
| minimum-version floor | ন্যূনতম ভার্সন |
| consumer, producer (in the Aggrega sense) | ভোক্তা, উৎপাদক |
| site (where a template is evaluated) | স্থান |
| bucket (an annotation bucket) | ভাগ |
| quotation marks | উদ্ধৃতিচিহ্ন (double-quoted: দ্বৈত উদ্ধৃতিচিহ্নে ঘেরা) |
| upstream, downstream | আপস্ট্রিম, ডাউনস্ট্রিম |
| phase (of a check or a compilation) | পর্যায় |
| interception | ইন্টারসেপশন |
| to fold (a name onto letters and digits) | ফোল্ড করা |
| worked example | সমাধানসহ উদাহরণ |
| missing key | অনুপস্থিত কী |
| projection | প্রক্ষেপণ |
| emptiness | শূন্যতা |
| self-contained | স্বয়ংসম্পূর্ণ |
| custom | কাস্টম |
| load-bearing | গুরুত্বপূর্ণ |
| to escape (a brace, a character) | এস্কেপ করা |
| taxonomy | শ্রেণিবিন্যাস |
| tier (of the onion model, an entity, a resolution) | স্তর (a support tier: সহায়তার মাত্রা) |
| execution (of a step, a pipeline or a model) | চালানো |
| abstraction | বিমূর্তকরণ |
| intelligence | বুদ্ধিমত্তা |
| reality | বাস্তবতা |
| end-to-end | শুরু থেকে শেষ পর্যন্ত |
| temporal sequencing | সময়ভিত্তিক ক্রম নির্ধারণ |
| managed (a database, a model or a target a cloud provider runs) | পরিচালিত |
| masking, unmasked | মাস্কিং, মাস্কিং ছাড়া |
| compact form | সংক্ষিপ্ত রূপ |
| literal (a value written as it is) | আক্ষরিক মান |
| chain, to chain | চেইন, চেইন করা |
| to leave out | বাদ দেওয়া |
| to serve (a plugin serving a capability) | সার্ভ করা |
| format string | ফরম্যাট স্ট্রিং (a string format: স্ট্রিং ফরম্যাট) |
| to recognise | শনাক্ত করা |
| archive | আর্কাইভ |
| skeleton (the file a plugin or an entity starts from) | প্রাথমিক কাঠামো |
| licence | লাইসেন্স |
| frontend | ফ্রন্টএন্ড |
| snapshot | স্ন্যাপশট |
| legacy (a chart, a format) | পুরোনো |
| to shape labels | লেবেলের আকৃতি দেওয়া |
| to extend, built on (a Release or a Manifest built on another) | প্রসারিত করা |
| to carry (a platform or a draft that holds a flow) | ধারণ করা |
| reuse, reusable | পুনর্ব্যবহার, পুনর্ব্যবহারযোগ্য |
| data model | ডেটা মডেল |
| primitive (a cloud, structural or operational primitive) | প্রিমিটিভ |
| to interpolate, interpolation | ইন্টারপোলেট করা, ইন্টারপোলেশন |
| core (the compiler's core) | কোর |
| imperative (set against declarative) | নির্দেশমূলক |
| persona | পারসোনা |
| deterministic | ডিটারমিনিস্টিক |
| cloud-native | ক্লাউড-নেটিভ |

## Tables

- A table row is সারি and a column is “কলাম”. A line of text or code is লাইন, never “সারি”.
- A table keeps its columns in the source's order.
- A cell's text keeps a space before the `|` that closes the cell: a `|` never follows a Bengali letter directly.

## Markdown

- A segment keeps every line of its source, each on its own line, exactly where the source breaks it. A hard line break stays a line break.
- Lines of a plain paragraph that the source merely wraps (no Markdown marker) may be joined into one line. The rule above applies to lines that start with a marker.
- A line that starts with a Markdown marker (`>`, `-`, `|`, a number) stays its own line and keeps that marker. A quoted message over several lines keeps each line with its leading `>`; joining the lines into one sentence is a defect, because the page then shows the markers as text.
- A link's target, the part in parentheses after the link text, stays exactly as the source writes it, its `#` anchor included: only the link text is translated.

## Recurring terms

- A kept term keeps the source's number inside a compound too, a hyphenated one included: “Component-এর ইনস্ট্যান্স” for Component instances, “Feature বাইন্ডিং” for Feature binding, “Feature-এর টাইপ” for Feature types, “আন্তঃ-Recipe” for cross-Recipe and “আন্তঃ-Component পুনর্ব্যবহার” for cross-Component reuse. “Features বাইন্ডিং” is only for Features bindings.
- The four domains are always translated, with the English in parentheses at a page's first occurrence, as in “ডেভেলপার (Developer)”:
  - Developer: ডেভেলপার
  - Platform Architect: প্ল্যাটফর্ম আর্কিটেক্ট (the Architect alone, and the architect role: আর্কিটেক্ট)
  - Platform Ops: প্ল্যাটফর্ম অপস
  - Platform Operator: প্ল্যাটফর্ম অপারেটর
- Domain, said of the four domains and of Domain 1 to 4, is দায়িত্বক্ষেত্র: “দায়িত্বক্ষেত্র 2”, “চারটি দায়িত্বক্ষেত্র”. Domain-specific, and domain intelligence, the knowledge of one field, take বিশেষায়িত: “বিশেষায়িত লজিক”, “বিশেষায়িত বুদ্ধিমত্তা”. A DNS domain or sub-domain is “ডোমেইন”. The three never share a word.
- The named mechanisms are translated, with the English in parentheses at a page's first occurrence:
  - Ghost Infrastructure: ভূতুড়ে অবকাঠামো
  - Loud Guardrails: সরব গার্ডরেল
  - String Pipe: স্ট্রিং পাইপ
  - Parameter Hoisting: প্যারামিটার উত্তোলন
  - Naked Base: অনাবৃত বেস
  - Flavored Edges: স্বাদযুক্ত এজ
  - Enterprise Exception: এন্টারপ্রাইজ ব্যতিক্রম
  - Zero-Port: শূন্য-পোর্ট
  - Injection Contract: ইনজেকশন চুক্তি
  - Separation of Concerns: দায়িত্বের পৃথকীকরণ
  - Cascading Annotations: স্তরানুক্রমিক অ্যানোটেশন
  - Semantic Wiring: অর্থভিত্তিক ওয়্যারিং
  - Late Binding: বিলম্বিত বাইন্ডিং
  - Control Inversion: নিয়ন্ত্রণের বিপরীতকরণ
  - Dependency Inversion: নির্ভরতার বিপরীতকরণ
  - AOT Purity: AOT বিশুদ্ধতা
  - Physical Reality: ভৌত বাস্তবতা
  - Resource Generation, the FeatureRecipe section: রিসোর্স জেনারেশন
  - Conway's Law: কনওয়ের সূত্র
  - Two-Part Plugin Principle: দুই-অংশের Plugin নীতি, with the glossary term Plugin in Latin letters
- The named mechanisms are translated in a heading and in an emphasised phrase too. The 5-Tier Onion Model is “5-স্তরের পেঁয়াজ মডেল (5-Tier Onion Model)” at a page's first occurrence, with Western digits, and a tier of it is “স্তর 3”.
- Loud Guardrails is সরব গার্ডরেল only where the source says Loud; a plain guardrail is “গার্ডরেল”.
- Ops outside the Platform Ops domain: bare Ops is অপস, an Ops team “অপস টিম”, an Ops engineer “অপস ইঞ্জিনিয়ার” (a person on the Platform Ops team is “প্ল্যাটফর্ম অপস ইঞ্জিনিয়ার”) and an Ops Recipe “অপস Recipe”. Operational is “পরিচালনাগত”.
- An operator, a person, is অপারেটর, and an operator in programming is অপারেটর too, as in English; a Kubernetes operator is Operator, in Latin letters, and a controller that is not an Operator is “কন্ট্রোলার”.
- To pipe, the String Pipe's verb, is পাইপ করা, and a pipe is “পাইপ”.
- To inject and injection, said of a prompt or of what the compiler never adds, are ইনজেক্ট করা and ইনজেকশন: “কিছুই ইনজেক্ট করা হয় না”, prompt injection “প্রম্পট ইনজেকশন”. `inject` in inline code stays as written, and the inject pipe keeps inject in Latin letters, as listed under English terms kept as they are.
- A contract, a schema or API contract, is চুক্তি: a typed contract is “টাইপযুক্ত চুক্তি” and a typed parameter is “টাইপযুক্ত প্যারামিটার”.
- `agnostic to` is the qualifier above. X-agnostic is X followed by -নিরপেক্ষ, as in provider-agnostic “প্রদানকারী-নিরপেক্ষ”; agnostic with no object is “নিরপেক্ষ”, and never gains an object the source does not name.
- A heading on an error or warnings page, and the text of every link to such a heading, is the English name first, then the Bengali in parentheses: “The provider does not support omits (প্রদানকারী omits সমর্থন করে না)”. One link text per target. The English keeps its inline code, and a capitalized glossary term inside the Bengali in parentheses stays in Latin letters, as anywhere else. The Bengali gloss writes every key, field and file the English names in plain text (aggregates, components, value:, from:, in:, function:) in Latin letters as the source writes it, never as a Bengali paraphrase of that key.
- Every heading on a page under language-reference/errors/ (fatal halts, warnings, sentinels and the error-translation page), its page title and its section headings included, is the English name first and the Bengali in parentheses: “When building the topology (টপোলজি বিল্ড করার সময়)”, “Error translation discipline (ত্রুটি অনুবাদের শৃঙ্খলা)”. The Bengali gloss repeats every key the English writes in inline code, in Latin letters without the backticks: “`valuesMapping` requires `source` (valuesMapping-এর জন্য source আবশ্যক)”.
- A heading on an error page and every quotation of it, in a link, a list of headings or a sentence of another page, carry the same Bengali character for character: a quotation copies each heading's Bengali as the heading writes it, and a link never translates a heading anew. A link that differs from its heading by one letter or one mark is a defect.
- A link text is the target heading's own translation. A link from any page to a heading that is not on an error page, and a link from one page to another page or an example, uses the Bengali alone, also in an example README: its text is the target's translated title, never the English title. A command (`aggrega serve`) and a product name (Claude Desktop) in a link text stay as written. The English-first form belongs only to a heading on an error or warnings page and to the links to it; every other link text is translated, even where the source shows the heading verbatim, and also where it is a page title after a path prefix such as `arm →` (the part after the arrow).
- A link whose text is a page or heading name takes that page's Bengali title or heading exactly as this guide prescribes. A translator who cannot see that Bengali title copies the title given with the text to translate and never invents a Bengali name. A link text that is a file name or a path (`well-known-annotations.md`, `../templates/rendered-resource-names.md`) is not a title and stays as the source writes it.
- A label an editor or a client shows on screen (a setting's name, a button, a menu item) stays in English exactly as the screen shows it, in the source's emphasis, with any case ending after a hyphen: “**Settings**-এ”. VS Code's Command Palette, named in prose, stays Command Palette too.
- A status label in inline code stays as it is; in plain text it is translated.
- A bold run-in label that opens a paragraph (such as the heading of a feature list) is translated like any heading, also where it names a language or a tool: its Latin words stay, and the label's own words are Bengali.
- The recurring section titles of an example README take one wording on every page: “এটি কী দেখায়” for "What it shows" and for "What it demonstrates", “শেখানোর ক্রম” for "the teaching order", “কীভাবে চালাবেন” for "Run it", “ফাইল” for "Files".
- The closing sections take one wording each: Where next and Where to go next are “পরবর্তী ধাপ”, See also is “আরও দেখুন”, Related is “সম্পর্কিত” and Cross-references is “ক্রস-রেফারেন্স”.
- A heading that opens with How over a clause is the clause with কীভাবে before its verb: “ইমপোর্ট কীভাবে কাজ করে”, “ক্রেডেনশিয়াল কীভাবে কন্টেইনারে পৌঁছায়”. How to followed by a verb is the polite future: “এই ম্যাট্রিক্স কীভাবে পড়বেন”. How a name is derived is “নাম কীভাবে উদ্ভূত হয়”.
- A heading that opens with Why is the clause with কেন before its verb: “রীতি কেন আছে”.
- A heading that opens with Where is “… কোথা থেকে আসে” for Where X comes from, “… কোথায় থাকে” for Where X is or lives, and “যেখানে …” for any other clause: “যেখানে কম্পাইলার ব্যাখ্যা করে না”.
- What X looks like is “X দেখতে কেমন”. When to use X is “কখন X ব্যবহার করবেন”, and When followed by a clause is “যখন …”.
- The control case of an example, The control:, is “নিয়ন্ত্রণ ক্ষেত্র:”. A label "The Solution:" opening a paragraph is “সমাধান:” and "The Problem:" is “সমস্যা:”.
- The label "How to fix:" is **কীভাবে ঠিক করবেন:** at the start of its paragraph, and the `remediation:` label inside an emitted message's translation is “সংশোধন:”.
- Credential values a … holds, the recurring importer heading, is “… যে ক্রেডেনশিয়াল মান রাখে”.
- The pillar headings Values, Infra, Provides, Uses, Locals and Parameters keep the pillar's name in Latin letters, as the source writes it.
- A glossary term that opens a heading, or the phrase after a dash, stays in Latin letters as the source writes it, as it does everywhere: “Plugin কিট” for Plugin kits, “Provider-নির্দিষ্ট ওভাররাইড” for Provider-specific overrides, “Plugin লেখার রেফারেন্স” for Plugin authoring reference, “AI Features” for AI Features.
- The title of a schema page keeps the English order, each word translated and every kept term in Latin letters: “Aggrega ক্যাটালগ (Component) স্কিমা”, “Aggrega নির্ভরতা লকফাইল (Manifest) স্কিমা”, “Aggrega কোর (Plugin) স্কিমা”, “Aggrega অবকাঠামো ভিত্তি (FeatureRecipe) স্কিমা”, “Aggrega ডেভেলপার অভিপ্রায় (Aggregate) স্কিমা”, “Aggrega Release স্কিমা”, “Aggrega ওয়ার্কস্পেস কনফিগারেশন স্কিমা”, “Aggrega Plugin আস্থা রেকর্ড স্কিমা”. No kind is added where the source has none, and the English name is never left in Latin letters.
- The title of a socket schema page, “Aggrega Wasm X Socket schema”, is “Aggrega Wasm”, the role's Bengali name, then “সকেট স্কিমা”: “Aggrega Wasm ইমপোর্টার সকেট স্কিমা”, “Aggrega Wasm পার্সার সকেট স্কিমা”, “Aggrega Wasm linter সকেট স্কিমা”, “Aggrega Wasm পলিসি সকেট স্কিমা”, “Aggrega Wasm Provider রেন্ডার সকেট স্কিমা” (Provider and Plugin, capitalized, are kept terms here too), “Aggrega Wasm FeatureRecipe-পাইপলাইন ধাপ সকেট স্কিমা”. A mutator is “পরিবর্তক”. Never the English Socket nor an English role name such as Parser or Policy.
- The title of a provider page, “X Provider”, is the provider's name and Provider in Latin letters, as a proper name: “Helm Provider”, “ARM Provider”, “CloudFormation Provider”. The lowercase provider of running text and of a sentence-case heading is “প্রদানকারী”: “helm প্রদানকারী”.
- The title of an example built around one product's stack is the name and স্ট্যাক: “Kong স্ট্যাক”, “Thanos স্ট্যাক”. A gateway named after its product is the name and গেটওয়ে, “Contour গেটওয়ে”, and an API gateway is “API গেটওয়ে”. A product whose own name holds Gateway, such as Envoy Gateway, stays as written.
- The title of an import page is what is imported, then ইমপোর্ট করা: “CrewAI প্রজেক্ট ইমপোর্ট করা”, “Google ADK এজেন্ট ইমপোর্ট করা”. Where what is imported keeps its Latin name, the product takes the genitive: “Flowise-এর chatflow ইমপোর্ট করা”, “Langflow-র flow ইমপোর্ট করা”, “n8n-এর workflow ইমপোর্ট করা”.
- In example titles, one Aggregate is “একটি Aggregate”, a count of targets is “দুটি লক্ষ্য”, “চারটি লক্ষ্য”, and optional authentication is “ঐচ্ছিক প্রমাণীকরণ”.
- A schema page writes its labels the same way on every page: the table header “| প্রপার্টি | টাইপ | আবশ্যক | বিবরণ |”, yes and no in the required column “হ্যাঁ” and “না”, and in a description “ডিফল্ট:”, “অনুমোদিত মান:”, “প্যাটার্ন:”, “কী:”, “ধ্রুবক:”, “অন্তত 1টি এন্ট্রি” for at least 1 entry and “অন্তত 1টি অক্ষর” for at least 1 character. The key rule is “কী: এক বা একাধিক বর্ণ, অঙ্ক, আন্ডারস্কোর বা হাইফেন। ডট অনুমোদিত নয়।”
- A type word written in plain text in a type column is translated the same way on every page: string স্ট্রিং, boolean and bool বুলিয়ান, object অবজেক্ট, array অ্যারে, map ম্যাপ, integer পূর্ণসংখ্যা, number সংখ্যা; "map of string or object" is “স্ট্রিং বা অবজেক্টের ম্যাপ”. A type written in inline code (`string[]`) stays as written.
- A type is টাইপ and a kind is ধরন: an entity kind is “এনটিটির ধরন”, an input kind “ইনপুটের ধরন”, a plugin type, which names the kind of plugin, “প্লাগইনের ধরন”, and the reach kinds none, workspace, registry and machine are “নাগালের ধরন”. The socket's type is “সকেটের টাইপ”.
- A plugin of one type is the type's Bengali name before প্লাগইন: “প্রদানকারী প্লাগইন”, “ইমপোর্টার প্লাগইন”, “পার্সার প্লাগইন”, “পাইপলাইন-ধাপ প্লাগইন”, and linter, governance and cli stay in Latin letters before it.
- A condition, said of what an error page or a warnings page documents (a halting condition, the condition's own sentence, the condition's short code), is শর্ত: “এই শর্ত”, “শর্তের সংক্ষিপ্ত কোড”. A logical condition, as in an `if`, is শর্ত too.
- To declare, and a declaration, said of an entity, a Recipe, a provider or a plugin, are ঘোষণা করা and ঘোষণা, and declarative is ঘোষণামূলক (“ঘোষণামূলক এজেন্ট”). To set is নির্ধারণ করা, to define is সংজ্ঞায়িত করা, to specify is উল্লেখ করা and to announce is জানানো: none of them stands for declare. Imperative, set against declarative, is “নির্দেশমূলক”.
- A collision, said of two names, two files or two outputs that reach one place, is সংঘর্ষ (“নামের সংঘর্ষ”). A merge conflict is “দ্বন্দ্ব”, never a collision.
- A namespace is “নেমস্পেস”, never পরিসর, which is a scope.
- An entry, a row of a list, a map, a catalog or a lockfile, is এন্ট্রি (“লকফাইলের এন্ট্রি”), and a list is “তালিকা”. An input is ইনপুট; the same input, said of a build that gives the same result for the same input, is “একই ইনপুট”.
- A surface, said of the set of places a command, a tool or a check reaches, is সারফেস (“টুলের সারফেস”). ইন্টারফেস is an interface and never a surface.
- A remedy, the way out an error entry names, and a fix, as a noun, are “প্রতিকার”. A solution is “সমাধান”.
- Overview, in a heading or a link, is “সংক্ষিপ্ত বিবরণ”.
- A field name written in plain text (pluginType) stays as written inside translated error text.
- An emitted message is “নির্গত বার্তা”.
- Published, said of a schema, a document, a name, a value, an address, an alias or a port that is made available, is প্রকাশিত: “প্রকাশিত স্কিমা”. Never ডিপ্লয়, which is deploying.
- A router, the Release as "the router" or a text-router, is “রাউটার”. A prompt, what is sent to a model, and a prompt the assistant pages hand a reader to paste, is “প্রম্পট”. Never কমান্ড for a prompt, which is a command.
- Pipeline, in plain text, is পাইপলাইন, also for the compiler's own pipeline and a feature-recipe pipeline: “কম্পাইলারের পাইপলাইন”. A CI/CD pipeline is “CI/CD পাইপলাইন”. Never পাথ, which is a path.
- A path, said of the route a Release takes through one provider (the Compose path, the helm path, the Kubernetes path, the synthesized helm path) or of a file path, is পাথ: “Compose পাথ”, “সংশ্লেষিত helm পাথ”.
- Walkthrough, said of a page that builds an example step by step, is ধাপে ধাপে নির্দেশিকা; a link to such a page uses the page's own Bengali title. Said of what the explain output gives for one condition, it is “বিস্তারিত ব্যাখ্যা”.
- A proxy is প্রক্সি and an agent is এজেন্ট, so the two never share a word. An SSH agent stays as written.
- To wire and wiring are ওয়্যার করা and ওয়্যারিং; to bind and binding are বাইন্ড করা and বাইন্ডিং; to connect and a connection, for a client reaching a server and for a connection between two nodes of a Release, are সংযোগ করা and সংযোগ; to attach and an attachment are সংযুক্ত করা and সংযুক্তি: the four never share a word. A plugin's wire types and encodings stay wire, in Latin letters.
- An attachment, the entity a Release or an Aggregate attaches and the act of attaching it, is সংযুক্তি: “Feature সংযুক্তি”, “সংযুক্তির নাম”, “গভর্নেন্স সংযুক্তি”. Attached is সংযুক্ত: “নোডে সংযুক্ত Feature”. The component a FeatureRecipe attachment is attached to is “গ্রহীতা উপাদান”, never হোস্ট, which is the Wasm host.
- Physical, said of infrastructure, resources and sizing, is ভৌত, as in “ভৌত অবকাঠামো”; the pair physical and logical is ভৌত and “যৌক্তিক”.
- A graph is গ্রাফ: the IR graph is “IR গ্রাফ”. Never স্কিমা, which is a schema.
- Opaque, said of a body, a patch target, metadata or a map the compiler does not read, is অস্বচ্ছ: “অস্বচ্ছ বডি”, “অস্বচ্ছ মেটাডেটা”.
- A pillar, said of the `values`, `infra`, `parameters` and `provides` pillars of a document, is স্তম্ভ: “`provides:` স্তম্ভ”. Never কলাম, which is a table column.
- A scalar, said of a single value, is স্কেলার: “অস্বচ্ছ স্কেলারের ম্যাপ”. A YAML block scalar is “ব্লক স্কেলার” only where the source names the YAML construct.
- A patch, said of a JSON-Patch operation, a patch target or the pipeline patch model, is প্যাচ: “প্যাচের লক্ষ্য”, “প্যাচ প্রয়োগ”. A patch release is “প্যাচ সংস্করণ”.
- Hydration, said of the inject pipe, is হাইড্রেশন (“inject-এর হাইড্রেশন”). পূরণ করা is only the fill of a slot, so it never stands for hydration.
- To stamp, said of what the host or a guest puts on an output (a label, an annotation, provenance), is স্ট্যাম্প করা: “লেবেল হিসেবে স্ট্যাম্প করে”.
- An advisory, said of the findings a build raises without halting, is পরামর্শ, and the adjective is “পরামর্শমূলক”. Never সতর্কবার্তা for an advisory, which is a warning.
- A limit, a resource limit (a CPU limit, a memory limit) or any other (a concurrency limit, a rate limit, a budget limit), is লিমিট, and a cap, a ceiling on a count, a size or a number of results, is ঊর্ধ্বসীমা (“আকারের ঊর্ধ্বসীমা”). Scope is “পরিসর”. A name inside inline code stays as written.
- A boundary of a Release (a boundary attachment, a boundary annotation, a boundary path, a cross-boundary reference, a stack's or a template's boundary, and the word boundary in prose about a Release's `boundaries`) is “সীমানা”. A boundary in the general sense (an ahead-of-time, trust, security, ABI or domain boundary) is সীমারেখা: “আস্থার সীমারেখা”, “ABI সীমারেখা”, “আগাম কম্পাইলেশনের (ahead-of-time) সীমারেখা”. সীমানা, সীমারেখা, লিমিট, ঊর্ধ্বসীমা and পরিসর never stand for one another, and the field name `boundaries` is a code span that stays as written. The spelled-out ahead-of-time is “আগাম”.
- A lowercase release or aggregate that names a Release or an Aggregate entity (the release resolves to, a release file, `--release <release>`, a sub-aggregate) is written as the entity's name in Latin letters, Release or Aggregate (“উপ-Aggregate”). সংস্করণ is only a release of the product, such as the compiler's.
- A lowercase plural of an entity name keeps its number: releases is Releases, and three releases is “তিনটি Releases”.
- A plural kept term stays plural wherever the source writes it, also when two are joined: “Components ও Features”.
- Lowercase component, feature, workload, manifest, plugin, provider and operator are ordinary words, translated as the vocabulary gives them, also beside a kept term and inside a compound (“ওয়ার্কলোড সংশ্লেষণ” for workload synthesis). A provider-native manifest is “প্রদানকারী-নেটিভ ম্যানিফেস্ট”, never “মেটাডেটা”.
- A slot, said of an attachment slot or a slot a Component declares, is স্লট: “সংযুক্তি স্লট”. A socket stays “সকেট”.
- An instance, said of an instance name, a Component instance, a database instance, a virtual machine instance or a service instance, is ইনস্ট্যান্স: “ইনস্ট্যান্সের নাম”. Never কপি nor অনুলিপি, which are a copy.
- A stack, a search stack, a CloudFormation stack or a Docker Compose stack, is স্ট্যাক: “Compose স্ট্যাক”. Never প্যাকেজ, which is a package.
- A pass, said of one run through a check or a build, is দফা: “এক দফায়”.
- Mapping, a Manifest mapping or a values mapping, is ম্যাপিং: never বাইন্ডিং, which is binding, nor মিলকরণ, which is matching.
- To resolve and resolution, said of dependencies, references, a Release or a catalog, are নির্ণয় করা and নির্ণয়: “নির্ভরতা নির্ণয়”, “Release নির্ণয় করা”, “নির্ণীত রেফারেন্স”. To parse is পার্স করা, as in “YAML পার্সিং”, and to evaluate is মূল্যায়ন করা: the three never share a word. To derive is উদ্ভূত করা (“উদ্ভূত আইডেন্টিফায়ার”, “উদ্ভূত IR নোড”), never নির্ণয় করা nor a word for inheriting.
- Configuration, a configuration file or the workspace configuration, is কনফিগারেশন, and configured is “কনফিগার করা”. A setting is সেটিং, and to seed or to initialise, as `aggrega config init` does, is “ইনিশিয়ালাইজ করা”.
- A marker in any sense (a deprecation marker, a withdrawal marker, a marker file, the literal marker `schema: inherited`, a root marker) is চিহ্ন: “অপ্রচলিতকরণের চিহ্ন”. ফ্ল্যাগ is only a flag and সংকেত is only a signal, so neither is ever a marker. A label is লেবেল, never ট্যাগ, and markings are “চিহ্নিতকরণ”.
- An exit code is এক্সিট কোড and an exit status is এক্সিট স্ট্যাটাস: the two stay apart on every page. Exits non-zero is “শূন্য নয় এমন এক্সিট কোড দিয়ে শেষ হয়”.
- The plugin trust record is আস্থা রেকর্ড (“প্লাগইনের আস্থা রেকর্ড”), and a lockfile is “লকফাইল”.
- A gate, a check that halts a build (the publish gate, a verdict-role plugin), is গেট, and the publish gate is “প্রকাশের গেট”. A gateway, an AI gateway or an API gateway, is “গেটওয়ে”. The two never share a word. A verdict is “রায়”.
- The Wasm host is হোস্ট and the Wasm guest is গেস্ট, in the singular and the plural: “গেস্ট মডিউল”. Never “অতিথি”.
- Provenance, said of where a value, a label, a file or a key came from, is উৎপত্তি (“উৎপত্তির লেবেল”, “`publishedAt`-এর উৎপত্তি”). Never সোর্স, which is a source.
- A source in the sense of an input artifact or text (a Recipe's source, a fetched or Bicep source, an importer's source and source node, a source chart, source text and a source line, source control) is “সোর্স”. Where source means where something comes from (a data, credential, inject, event or certificate source, a single source of a vocabulary), it is উৎস, and source of truth is “সত্যের উৎস”. The source end of an edge, a path or a connection is “উৎস প্রান্ত”.
- The head of a printed diagnostic, the bracketed part that carries the category and the short code, is শীর্ষাংশ (“ডায়াগনস্টিকের শীর্ষাংশ”). An HTTP header or a header of a file is “হেডার”. The two never share a word.
- A finding, what a check or a build reports, is পর্যবেক্ষণ, never নোট or “মন্তব্য”.
- A cascade, said of a layered lookup (the plugin cascade, the catalog cascade, the configuration cascade), is স্তরানুক্রম: “প্লাগইন স্তরানুক্রম”. Cascading Annotations stays as pinned above.
- A template, a Go template or a values template, is টেমপ্লেট: “`values` টেমপ্লেট”. A template context is “টেমপ্লেট প্রসঙ্গ”.
- Structured, said of a tree, an object, a map or a value, is কাঠামোবদ্ধ: “কাঠামোবদ্ধ অবজেক্ট”. Structural, as in a structural schema, is “কাঠামোগত”.
- Sourced, said of an input kind, an input mode, a path or a template, is সোর্সভিত্তিক: “সোর্সভিত্তিক মোড”, “সোর্সভিত্তিক Recipe”, in a title and in the name of a mode too. The synthesized input kind, and a synthesized harness, Aggregate or Release that Aggrega builds itself, are “সংশ্লেষিত”.
- A kit, said of the plugin development kit and of a language's kit, is কিট; the whole name is “প্লাগইন ডেভেলপমেন্ট কিট”: “Go কিটের উদাহরণ”.
- An export, said of a plugin's ABI export, is এক্সপোর্ট: “এক্সপোর্টের নাম”. To emit is নির্গত করা, so নির্গত never stands for an ABI export.
- A controller, said of an ingress controller, a gateway controller or any process that reconciles a resource and is not a Kubernetes Operator, is কন্ট্রোলার: “Ingress কন্ট্রোলার”.
- A hyphen, said of the character, is হাইফেন; an underscore is আন্ডারস্কোর, a dot is ডট and a slash is “স্ল্যাশ”.
- A selector is সিলেক্টর, never অপশন, which is an option.
- A sandbox is স্যান্ডবক্স in every phrase. An air-gapped machine is “নেটওয়ার্ক-বিচ্ছিন্ন মেশিন”.
- Cognitive, said of cognitive logic, cognitive load, a cognitive intent or a cognitive identity, is জ্ঞানীয়: “জ্ঞানীয় লজিক”, “জ্ঞানীয় চাপ”. A mental model is “মানসিক মডেল”.
- A primitive (a cloud primitive, a structural primitive, an operational primitive) is “প্রিমিটিভ”. Never অবকাঠামো, which is infrastructure.
- To interpolate and interpolation, said of values placed into a template or a string, are ইন্টারপোলেট করা and ইন্টারপোলেশন: “Terraform-এর ইন্টারপোলেশন স্ট্রিং”. Never ইনজেক্ট, which is to inject.
- Core, said of the compiler's core, is কোর (“কম্পাইলারের কোর”), and the core compiler is “কোর কম্পাইলার”. A core importer, one the compiler itself ships, is “কোর ইমপোর্টার”.
- An importer, said of an importer plugin, is ইমপোর্টার (“MCP ইমপোর্টার”, “ইমপোর্টার প্লাগইন”), as a parser is “পার্সার”. An import, the act, is ইমপোর্ট, and to import is “ইমপোর্ট করা”.
- A draft, as a noun (what an import writes), is খসড়া, and to draft is খসড়া করা: “Release-এর খসড়া”, “খসড়া করা Component”.
- A store that holds data is a স্টোর: a datastore is “ডেটা স্টোর”, a vector store “ভেক্টর স্টোর” and a credential store “ক্রেডেনশিয়াল স্টোর”. A database is ডেটাবেস and a repository is রিপোজিটরি, so neither is a store.
- A leaf, said of the end value of a dotted path in a payload or a schema, is লিফ (“সংবেদনশীল লিফ”, “লিফ পাথ”). Never “পাতা”.
- Sensitive, said of a value, a leaf or a slot a declaration marks, is সংবেদনশীল (“সংবেদনশীল হিসেবে ঘোষিত মান”, “সংবেদনশীলতা”).
- Verbatim is হুবহু (“গেস্টকে হুবহু পাঠানো হয়”); as written is “যেমন লেখা আছে”, and exact is “নির্ভুল”. The three never share a rendering.
- A contributor takes the classifier টি (“দুটি অবদানকারী”). A contribution, the noun, is “অবদান”, and to contribute to something is “অবদান রাখা”. To contribute a thing, where a module, a Feature or a step supplies a component, files or units, is “যোগ করা” with the thing as its object: “ইমপোর্ট করা মডিউল যে উপাদান যোগ করে”, never “যে উপাদানের অবদান রাখে”, which says the module adds to the component.
- A crossing, said of one render call a node makes across the socket (a source render, a workload synthesis, an artifacts placement), is “সকেট-পারাপার কল”.
- Fixed, said of an order or a set, is “নির্দিষ্ট”: “নির্দিষ্ট ক্রম”. Deterministic is ডিটারমিনিস্টিক (“ডিটারমিনিস্টিক আউটপুট”, “ডিটারমিনিস্টিকভাবে”), never fixed.
- A claim, the noun, said of what a provider or a plugin declares about what it supports or serves, is দাবি: “সমর্থনের দাবি”. To claim, said of an input kind or a render path, is “দাবি করা”.
- A well-known annotation, said of the platform-native `aggrega.ai/` keys a provider reads, is “সুপরিচিত অ্যানোটেশন”.
- A posture, said of a single authoring mode or of opaque metadata, is “অবস্থান”. A site, where a template is evaluated (a template site, an evaluation site), is স্থান: “টেমপ্লেটের স্থান”.
- To supply and supplied, said of what a Release, a lockfile or a file provides, is জোগান দেওয়া: “Release যা জোগান দেয়”. Never প্রদান করা, which would read as a provider's act.
- Explicit, said of an explicit `null`, a binding or a capability, is “সুস্পষ্ট”; a clear error or diagnostic, meaning one that names what to fix, is “পরিষ্কার”. The two never share a word.
- A consumer in the Aggrega sense (a component or a Recipe that reads what a producer publishes) is ভোক্তা and a producer is উৎপাদক; a consuming component is “ভোক্তা উপাদান” and the consumer's side is “ভোক্তার দিক”. Never ব্যবহারকারী, which is a user.
- The base layer is written with ভিত্তি: a base Recipe is “ভিত্তি Recipe”, base rendering is “ভিত্তি রেন্ডারিং”, the base component an attachment modifies is “ভিত্তি উপাদান” and Infrastructure Base is “অবকাঠামো ভিত্তি”. The base an entity extends is বেস (“বেস Component”, “বেস Release”), as are a base file, a base URL and the pinned অনাবৃত বেস for Naked Base.
- A Release or a Manifest built on another, extending it, is “প্রসারিত করে”: “যে Release আরেকটি Release-কে প্রসারিত করে”. Never বিল্ড for it.
- Legacy, said of a chart or a format, is “পুরোনো”: “পুরোনো chart”. Never সংস্করণ, which is only a release of the product.
- Execution, said of running a step, a pipeline or a model, is চালানো: “ধাপে ধাপে চালানোর পাইপলাইন”, “চালানোর পরিসর”. Never নির্বাহ nor “প্রক্রিয়াকরণ”.
- A chain, the noun (an extends chain, a chain of errors), is চেইন: “চক্রাকার extends চেইন”. To chain (a pipeline chains plugins, a certificate chains to a trust root) is “চেইন করা”.
- A cycle, a loop in a graph or in YAML anchors, is চক্র; a cyclic chain is “চক্রাকার চেইন”.
- A root of a directory tree or of a render context (a workspace, project, output, bundle or cache root, a template-context root such as `.context`, `.values` or `.workload`, the root of an extends chain, a document root) is রুট: “ওয়ার্কস্পেসের রুট”. A trust root is “আস্থার মূল”.
- A bridge is ব্রিজ in every sense: the schema bridge is “স্কিমা ব্রিজ”. Never “সেতু”.
- To realize, said of a FeatureRecipe that turns an attachment or a Feature into concrete resources, is বাস্তবায়ন করা, and realization is “বাস্তবায়ন”. Never ইমপ্লিমেন্ট করা, which is to implement. `realization` in inline code stays as written.
- A guard stays guard in Latin letters, as predicate, assertion and closure do. A gate is গেট and a guardrail is “গার্ডরেল”.
- Load-bearing, said of a distinction, a split or an order, is গুরুত্বপূর্ণ; never ভারবাহী nor “কাঠামোগতভাবে গুরুত্বপূর্ণ”.
- In a Release's terms is “Release-এর পরিভাষায়”.
- A closing colon, where a sentence introduces a code block, a list or a table, stays directly after the last Bengali word: “নিচের কমান্ড চালান:”.
- The words kept in Latin letters (pull, push, sync, lint, linter, sentinel, chart, shell, sidecar, vendored and the rest) are listed under English terms kept as they are, with how they stand as verbs.
- A pronoun that stands for things in the plural (tools, clients, Recipes, plugins) is “সেগুলো”, “এগুলো” or “যেগুলো”, and in the genitive “সেগুলোর”: never “তারা”, “তাদের” nor “যাদের”, which are for persons.
- Semantic, in every phrase, is অর্থভিত্তিক: “অর্থভিত্তিক লেবেল”, “অর্থভিত্তিক ক্যাশ”, “অর্থভিত্তিক ওয়্যারিং”. Never “অর্থগত” nor “অর্থবহ”.
- Security, in every phrase, is নিরাপত্তা: “নিরাপত্তা প্রক্সি”, “নিরাপত্তা পলিসি”. Never “সিকিউরিটি”.
- A policy is পলিসি in every phrase and a policy engine is “পলিসি ইঞ্জিন”. Never “নীতি”, which reads as a principle.
- A standard, the noun for a published norm (Kubernetes standards, industry standards), is মানদণ্ড; standard as an adjective, and in standard input, is “স্ট্যান্ডার্ড”. “মান” is only a value.
- A team is টিম and a group is গ্রুপ: never “দল” for either.
- A goal or an objective, what someone sets out to achieve, is “উদ্দেশ্য”. “লক্ষ্য” is only a target.
- Hardcoded is হার্ডকোডেড in every use, before a noun too: “হার্ডকোডেড অবকাঠামো-নির্ভরতা”. Hardcoding, the act, is “হার্ডকোড করা”.
- Governed is “গভর্নেন্সের অধীন”: “গভর্নেন্সের অধীন পছন্দ”. Never “নিয়ন্ত্রিত”, which is controlled.
- A capability, as in capability-agnostic, is ক্ষমতা: “ক্ষমতা-নিরপেক্ষ”. A capacity, as in Abstract Capacity, is “সামর্থ্য”. The two never share a word.
- To translate one format or source into another, as a compiler or a tool does, is “রূপান্তর করা”. “অনুবাদ” is only translation between languages.
- To express a rule or a constraint is “লেখা” or “ব্যক্ত করা”: never “প্রকাশ করা”, which is to publish.
- To carry, said of a file, a line, a block, a leaf, a message, a package, a label, a locator or a delivery key that holds something, is ধারণ করা, as the Vocabulary gives it. Never “বহন করা”.
- Absolute, said of a path, is পূর্ণ (“পূর্ণ পাথ”), set against “আপেক্ষিক”. Never “অ্যাবসলিউট”.
- Exact, said of a version, a pin or a match, is সুনির্দিষ্ট (“সুনির্দিষ্ট ভার্সন”): “নির্ভুল” means error-free.
- Otherwise is অন্যথায়, never “নইলে”. Already is “ইতিমধ্যে”, in that one spelling.
- A number and a version are read aloud in English, and the ending follows the last sound. A number ending in zero, two or three, in twenty to ninety, and a version read ending in zero or oh (`1.0.0`, 2.0) end in a vowel sound and take -র and -তে: “স্তর 3-র”, “Version 2.0-র”, “`1.0.0`-র সঙ্গে”. The other numbers take -এর and -এ: “2020-12-এর”, “ধাপ 4-এ”. A file name or path read letter by letter ends in its last letter's name: “plugin.md-তে”.
- “Written against X”, said of a Recipe or a template that follows a base, is “X-এর ওপর ভিত্তি করে লেখা”: never “বিপরীতে”, which means opposite to.
- A key or a field named in plain text (name, email, url) stays in Latin letters wherever it stands, not only inside error text.
- A quoted English message stays as the source writes it, with no Bengali rendering added after it unless the source gives one. A gloss never drops the backticks of a code span.
- Where the source puts a named mechanism in parentheses after another, the Bengali keeps both: the first name, then one pair of parentheses holding its English, a semicolon, the Bengali of the second and a comma and its English: “বিলম্বিত বাইন্ডিং (Late Binding; নির্ভরতার বিপরীতকরণ, Dependency Inversion)”. A name alone in the source's parentheses takes its Bengali, a comma and its English: “(বিলম্বিত বাইন্ডিং, Late Binding)”. A parenthetical that is not a named mechanism has no English: “AOT বিশুদ্ধতা (AOT Purity; লাইভ ক্লাউড থেকে কিছু আনা হয় না)”.
- Content, the noun, is কনটেন্ট and content-addressed is “কনটেন্ট-অ্যাড্রেসড”; “বিষয়বস্তু” stays only in the qualifier content-neutral.
- State, said of what a system holds or a tool reconciles, is স্টেট: “সার্ভার-স্টেট”, “কাঙ্ক্ষিত স্টেট”. To reconcile is “রিকনসাইল করা”, and to converge on a state is “কাঙ্ক্ষিত স্টেটে মিলিয়ে আনা”.
- Version and release: ভার্সন is the version label of anything (a package, a Component, a schema, an executable, a Recipe, the `version` key, a version contract, a version bump); সংস্করণ is a published release of the product, the thing downloaded and installed: “সর্বশেষ সংস্করণ”. The label of a release reads “যে সংস্করণ থেকে এসেছে তার ভার্সন”.
- Restricted, said of data or access, is বিধিনিষেধযুক্ত; “সীমিত” is limited. Dedicated is “স্বতন্ত্র”, never “নিবেদিত”.
- power, Kiro's installable unit, stays power in Latin letters, with its ending after a hyphen: “power-এর”.
- `escape hatch`, জরুরি বহির্গমন পথ, is a way out the author takes on purpose, never a fault state.
- A domain name or a named mechanism takes its English in parentheses at its first occurrence in the text you are given at one time, whether that text is a whole page or only one later part of it: treat the part as if it opened its page. A later part of the same page repeats the English once, at its own first occurrence.
- A link text, or a heading of another page quoted in running text, whose Bengali you are not given is translated like a heading, by the Vocabulary and these terms, never left in English: “Status of the Language” is “ভাষার অবস্থা”. Where the Bengali title is given with the text, copy it exactly. Only a heading on an error or warnings page, and the links to it, keep the English first; a command and a file name or path stay as written.
- A line that is a bold run-in label, or starts with one (**The Solution:**, **Architectural Note:**), stays on its own line where the source starts a new line, and is never joined to the line before or after it.
- A thing that is singular (the compiler, Aggrega, a plugin, an entity, a configuration, a consumer component, a system) is “এটি”, “এটিকে” or “এর”, never “সে” nor “তাকে”, which are for persons; a role or a team of persons takes the honorific “তাঁরা”.
- Against, said of evaluating, validating, matching or running something on a target, is “সাপেক্ষে” or “ওপর”: “লেবেলের সাপেক্ষে মূল্যায়ন করে”, “গ্রাফের ওপর চালায়”. Never “বিপরীতে”, which means opposite to.
- Material, said of secret content (secret material, a value that must not be fetched), is “সিক্রেট ডেটা”: never উপাদান, which is a component, nor “আসল মান”.
- To fetch is আনা (“ক্যাশে আনে”), never “ফেচ করা”. Dynamic is ডায়নামিক (“ডায়নামিকভাবে”), never “ডাইনামিক” nor “গতিশীল”. Topological is “টপোলজিক্যাল”. Architecture is আর্কিটেকচার, never “স্থাপত্য”. Type safety is “টাইপ নিরাপত্তা”, never “সুরক্ষা”. Explicitly is “সুস্পষ্টভাবে”, never “স্পষ্টভাবে”.
- The governance socket and a governance role are “গভর্নেন্স সকেট” and “গভর্নেন্স ভূমিকা”; only the plugin type before প্লাগইন stays in Latin letters, “governance প্লাগইন”. A verdict role is “রায় ভূমিকা” and “রায় ভূমিকায়”, never “রায়ের ভূমিকা”. The Static Analyzer is “স্ট্যাটিক বিশ্লেষক”, and static analysis is “স্ট্যাটিক বিশ্লেষণ”.
- A kind always takes the genitive before ধরন: “এনটিটির ধরন”, “Workload-এর ধরন”, “ইনপুটের ধরন”, never a bare “এনটিটি ধরন” nor “Workload ধরন”.
- To resolve X into Y is “X-কে Y-এ নির্ণয় করা”, a conversion, and never a range with “থেকে … পর্যন্ত”. To bridge, as a verb, is “যোগসূত্র তৈরি করা”, never “সেতু গড়া”.
- A code span or Latin token whose last sound is unclear takes its ending by how an English reader says it aloud, in this order. A path or a file name is read by its last segment. An abbreviation, or a token that is not an English word, is read letter by letter, so the ending follows the last letter's name: A, B, C, D, E, G, I, J, K, O, P, Q, T, U, V, W, Y and Z end in a vowel sound and take -র and -তে; F, H, L, M, N, R, S and X end in a consonant sound and take the endings -এর and -এ, as in these examples: “`/mcp`-তে”, “`core/datastore/documentdb`-র”, “`core/datastore/postgres`-এর”. A random string, a hash or an identifier takes the ending of its last character, a digit read as in the number rule above. A token that ends in a symbol or a punctuation mark (`~/…`, `${userHome}`, `+`) takes no ending: a Bengali noun in the genitive follows it instead, “`${userHome}` মানের”, “`+` চিহ্নের”.
- A thing is never সে, তাকে, তারা, তাদের, যাকে nor যাদের, and two or more things are never কেউ, whether as subject, as the subject of a relative clause or as possessor: a flag, a line, a row, an entity, a configuration, a provider, a page, a grid, a FeatureRecipe are “এটি”, “এগুলো”, “এর” and “এগুলোর”: “এটি যে লেবেল ঘোষণা করে”, “এগুলোর মধ্যে `--answers`”, “যেটিকে কল করা হচ্ছে”, “কম্পাইলার বা প্রদানকারী কোনোটিই”.
- A word ending in a vowel sound takes -র also when it is a product or a name read as a word: “OpenAI-র”, “Langflow-র”, “crew-র”, “flow-র”, “Draft entity-র”, “Add folder to this window…-র”.
- To weigh a candidate or a resource against the catalog, said of what an importer does, is “মিলিয়ে দেখা”: “ক্যাটালগের সঙ্গে প্রতিটি রিসোর্স মিলিয়ে দেখে”. Never “ওজন করা” nor “বিবেচনা করা”. Against, said of evaluating or validating, stays সাপেক্ষে as above.
- Carried, said of what an import brings from its source into a draft (a value not carried, a function's code not carried), is “আনা”: “খসড়ায় আনা হয় না”. ধারণ করা is only to hold, as the Vocabulary gives it.
- To expose, said of a parameter or a variation point a Release may fill, is “উন্মুক্ত করা” and exposed is “উন্মুক্ত”. Never প্রকাশ করা nor প্রকাশিত, which are publish and published.
- A reply a server or a provider sends to a request, an HTTP reply, is প্রতিক্রিয়া, as response is: “Dify-এর প্রতিক্রিয়ার বার্তা”. উত্তর is the answer to a question, as in an answers file. Returns, said of a command that has finished waiting, is “ফিরে আসে”, never “ফেরত আসে”.
- An environment is পরিবেশ in every phrase, never “এনভায়রনমেন্ট”; an application, and an app, is অ্যাপ্লিকেশন, never “অ্যাপ”; a page is পৃষ্ঠা also in home page, “হোম পৃষ্ঠা”, never “পেজ”; a panel is প্যানেল in Bengali letters, never the Latin panel, and a component of another product (a Langflow component) is উপাদান, never “কম্পোনেন্ট”.
- Architectural is “আর্কিটেকচারগত”, never “স্থাপত্যগত”: “আর্কিটেকচারগত ইনভ্যারিয়েন্ট”.
- A bundle of files that a library entry pulls in is বান্ডল, never “গুচ্ছ”.
- A count of kinds keeps the genitive before ধরন too: “তিনটি ইনপুটের ধরন”, never “তিন ধরনের ইনপুট” nor “ইনপুট ধরন”.
- Meanwhile is “এই সময়ে”, never “এর মধ্যে”, which reads as inside it.
- Never a reduplicated “করে করে” for by doing or additively: “রিস্টার্ট করার মাধ্যমে”, “সংযোজনের মাধ্যমে”.
- A sentence of the form returns once A, B and C keeps all the conditions in one clause before the verb: “A হওয়ার, B শেষ হওয়ার এবং C শুরু হওয়ার পর ফিরে আসে”, never the conditions split into clauses after the verb.
- A subject that is the thing a sentence is about is named, never left as a bare “প্রতিটি”: "each one runs the binary", said of frontends, is “প্রতিটি ফ্রন্টএন্ড বাইনারি চালায়”.
- A link keeps its text as the translation of the source's link text, in the same place in the sentence, with the target unchanged: a translation never moves the link outside the phrase it wraps and never invents a new link text.
- The English in parentheses at a named mechanism's first occurrence applies in a bold run-in label too: “**অনাবৃত বেস (Naked Base):**”.

A native speaker who finds a default here wrong corrects this file; every translation made after the correction follows it.
- An answer, the reply a server, a tool or a model gives to what it was asked, is উত্তর: “সার্ভারের উত্তর”, “টুলের উত্তর”, “মডেলের উত্তর সম্পূর্ণ হলে”. Never প্রতিক্রিয়া for it, which stays the word for a response, the HTTP response a server or a gateway sends: “প্রতিক্রিয়াটি গেটওয়ের নিজস্ব হেডার ধারণ করে”.
- Recorded is “রেকর্ড করা” (“রেকর্ড করা হয়”), never “লিপিবদ্ধ”.
- A summary is “সারাংশ”, never “সারসংক্ষেপ”.
- The caller, the program that calls a tool or a server, is “কলার”, never “কলকারী”.
- A reading, a read operation, is “পড়া”, and reading a value is “মান পড়া”: “ফাইল পড়া”, “পড়ার অনুরোধ”. Never “তথ্য”, which is information.
- To ask, and a query, is জিজ্ঞাসা: “জিজ্ঞাসা করে”, “জিজ্ঞাসার ফলাফল”. Never “জিজ্ঞেস”. To ask for a thing, to request it, is “চাওয়া”: “কন্টেইনারটি চেয়ে নিন”, never “কন্টেইনারটি জিজ্ঞাসা করুন”, which asks the container a question.
- A case ending or a definite marker on a Bengali word joins the word directly, with no hyphen and no space: “কীর”, “সেটিংয়ে”, “ট্রির”, never “কী-এর”, “সেটিং-এ”, “ট্রি-র”. The hyphen follows only a Latin term or a code span, as the case-ending section says, and a code span takes the ending its English final sound gives: `aggrega` ends in a vowel sound and takes -র, “`aggrega`-র”.
- A case ending is never set apart from its word by a space: “কলের”, never “কল এর”. After a Latin term or a code span the ending follows a hyphen: “Manifest-এর”, “`candidates`-এর”, “`source:`-এর”.
- After a link whose text ends in a Bengali word, the ending joins no hyphen to the link, and “[ভাষার অবস্থা](x.md)-এর” is never written. Either a Bengali noun follows the link and carries the ending, “[ভাষার অবস্থা](x.md) পৃষ্ঠার তালিকা”, or the sentence is rephrased so that the link needs none.
- Coordinates, said of positions in a layout or on a canvas, is “স্থানাঙ্ক”: “নোডের স্থানাঙ্ক”.
- Well-formed, said of a file or a value whose structure is valid, is “সুগঠিত”: “সুগঠিত YAML”.
- A count of kinds of a kept term puts the genitive before ধরন and the term in the genitive, with its ending after a hyphen: “3টি Component-এর ধরন”, “দুটি Feature-এর ধরন”, never “3 ধরনের Component” nor “Component ধরন”.
- An error message on an error page (the fatal halts, the sentinels, the warnings), whether it stands alone as a paragraph, a heading, a list item, a quoted line or a table cell, keeps the English message first, exactly as the source writes it with its placeholders and inline code, and then its Bengali translation in parentheses: “A plugin was built from a working tree with uncommitted changes (কমিট না করা পরিবর্তনসহ ওয়ার্কিং ট্রি থেকে প্লাগইন বিল্ড করা হয়েছে)”. The English alone is a defect, also in a long message. Only inside inline code or a code block does the message stay as written with no translation.
- Its, of it and of this, as a pronoun, is “এটির”, “সেটির” or, for several things, “এসবের”, never a bare এর right after a noun, a kept term or a code span, where it reads as that word's case ending set apart by a space: “যে ম্যানিফেস্ট ফাইলটির নাম দেয়”, “`aggrega pull --dry-run` এসবের কিছুই জানায় না”, “সার্ভার সেটির মেটাডেটা পড়ে”.
- An English word that is neither a kept term nor a name is never left in Latin letters: a host is “হোস্ট” (“অন্য হোস্টে”), to redirect is “রিডাইরেক্ট করা”, undo is “আনডু” (“আনডু ইতিহাস”) and a schedule is “শিডিউল” (“cron শিডিউল”). A word the source quotes from a field's value stays inline code where the source writes it so, and is translated where it stands as a plain word: the recurring form of a `form: scheduled` workload is its “পুনরাবৃত্ত রূপ”.
- Foreign, said of a format, a source or content that comes from outside Aggrega, is “বহিরাগত”: “বহিরাগত সোর্স ফরম্যাট”, “বহিরাগত কনটেন্ট”. Never “বিদেশি”, which means from another country.
- Delivery, of a credential, a secret or a key, is “ডেলিভারি”: “ডেলিভারি কী”, “ডেলিভারি চুক্তি”, “ক্রেডেনশিয়াল ডেলিভারির দুটি আকৃতি”. Never “সরবরাহ” for it, which is supply.
- An assembly, what a provider builds a boundary's output into, is “অ্যাসেম্বলি”, to assemble is “অ্যাসেম্বল করা” and the assembled output is “অ্যাসেম্বল করা আউটপুট”: “প্রদানকারীর নিজস্ব অ্যাসেম্বলি”, “সীমানার অ্যাসেম্বল করা আউটপুট”. Never “সংযোজিত”, “একত্র করা” nor “সংকলিত” for it.
- Cross-, joining several things of one kind, is “আন্তঃ-”, as cross-Recipe is “আন্তঃ-Recipe”: “আন্তঃ-নোড”, “আন্তঃ-ডকুমেন্ট”, “আন্তঃ-ফিল্ড”, “আন্তঃ-টুল”, “আন্তঃ-এনটিটি”, “আন্তঃ-উপাদান”. Never “ক্রস-নোড” or the like; ক্রস- stays only in the loanwords “ক্রস-রেফারেন্স”, “ক্রস-কাটিং”, “ক্রস-চেক” and “ক্রস-কম্পাইল”.
- Keyed by, said of a map or a list, is a relative clause that names the key: “কন্টেইনারের নাম যার কী, এমন একটি ক্রমযুক্ত ম্যাপ”, “নোডগুলো, যেগুলোর কী নোডের id”. Keyed as a name is “সেই নামের কীর অধীনে থাকা”: “`ledger` কীর অধীনে থাকে”. Never “… অনুযায়ী কী করা” nor “কী করা হয়”, which read as what to do.
- A connection or an edge is drawn with “আঁকা”: “Release যে সংযোগ আঁকে”, “সংযোগ আঁকতে পারে এমন প্রতিটি সারফেস”. Never “টানা”.
- To commit to a digest, said of a manifest, a signature, a lockfile or a pin that binds itself to that digest, is “আবদ্ধ করা”: “যে ম্যানিফেস্ট কনটেন্টের ডাইজেস্টে আবদ্ধ”, “সেগুলোর জন্য আবদ্ধ ডাইজেস্ট”. Never “প্রতিশ্রুতি দেওয়া”, “প্রতিশ্রুতিবদ্ধ” nor “প্রতিশ্রুত”, which are a promise; a git commit stays “কমিট”.
- A rule, of a lint check, a policy, a gateway or a route, is “নিয়ম”: “নিয়মটি যে প্রতিটি নোডের সঙ্গে মেলে”. Never “রুল”.
- To wire a model, a service, a socket or a connection is “ওয়্যার করা”: “প্রতিটি ওয়্যার করা মডেলের রাউট”, “গেটওয়ের সকেটে ওয়্যার করা সার্ভিস”. Never “সংযুক্ত” for it, which is the verb of an attachment.
- To share, shared and sharing are “ভাগ করা”: “ভাগ করা আউটপুট”, “ক্রেডেনশিয়াল ভাগ করা”. Never “শেয়ার”.
- To edit and an edit are “সম্পাদনা করা” and “সম্পাদনা”: “প্রতিটি সম্পাদনায়”, “একটি সীমাবদ্ধ সম্পাদনা”. Never “এডিট”; an editor stays “এডিটর”.
- A lifecycle is “জীবনচক্র”; composition is “কম্পোজিশন”, never “সংমিশ্রণ” nor “বিন্যাস”, which is a layout; a decision is “সিদ্ধান্ত”; a self-report is “স্ব-প্রতিবেদন”; mechanism and mechanics are “মেকানিজম”, never “কার্যপ্রণালি” nor “কার্যপদ্ধতি”; a category is “শ্রেণি”, never “ক্যাটাগরি”; a changelog is “চেঞ্জলগ”.
- A YAML anchor is “অ্যাংকর” and an alias “অ্যালিয়াস”. A plugin runner, the program that runs plugins, is “রানার”; runner stays in Latin letters only for a CI runner.
