# اردو

Translate into standard written Urdu, technical and plain, as Urdu software documentation is written. Each choice below is a default, made without a native speaker's review and awaiting one, and a native speaker may change any of it.

## Register

- Plain, neutral written Urdu, as Urdu software documentation is written: precise and concise, with no emphasis the source does not have. No colloquial or regional form, and no ornate literary style.
- The reader is “آپ”, with its verb forms: “آپ یہ فلیگ دے سکتے ہیں”, “آپ کی Release”. Never “تم” nor the pronoun “تو”; “تو” meaning "then" after an if-clause (“اگر … تو”) is ordinary Urdu. Where the verb's ending makes the subject clear, آپ may be left out.
- An instruction takes the polite imperative: “چلائیں”, “شامل کریں”, “دیکھیں”, “لکھیں”. Never the familiar imperative (چلاؤ، کرو), never the bare stem (چلا، کر), and never “براہ کرم” before an instruction unless the source says please.
- A prompt the documentation gives a reader to paste into an AI assistant speaks to the assistant as “آپ”, with the polite imperative and آپ's verb forms, like every other text here: “مجھ سے پوچھیں”, “`aggrega skills install --help` چلائیں”, “آپ کے انٹرفیس میں”. Never “تم”, “تمہارا” nor “تمہیں”, and never the familiar imperative (پوچھو، چلاؤ، بتاؤ), in a prompt as elsewhere.
- A thing (the compiler, a command, a file, a kept term) takes the third person singular, its verb agreeing with the thing's gender: “کمپائلر Release بلڈ کرتا ہے”, “فائل بنتی ہے”. A person or a role (a user, a developer, the Platform Operator) takes the respectful plural: “آپریٹر پیرامیٹر کی قدر دیتے ہیں”.
- "It", "this one" and "that one" are “یہ” and “وہ”, in the oblique “اس” and “ان” before a postposition: “اس کی قدر”, “ان کی فہرست”. The relative "which" and "that" is “جو”, in the oblique “جس” and “جن”: “وہ فائل جو کمپائلر جاری کرتا ہے”, “جس Component کا نام”. These pronouns serve a thing and a person alike.
- Write the active voice where Urdu allows it. The passive with جانا stands where the source says something is done and names no doer: “Release مسترد کی جاتی ہے”. Where the source names the doer, the doer is the subject: “کمپائلر Release مسترد کرتا ہے”.
- "Can", "is able to" and "may" in the sense of being allowed take سکنا: “آپ یہ فلیگ دے سکتے ہیں”, “Release یہ قدر بدل سکتی ہے”; "cannot" puts نہیں before the verb: “Release یہ قدر نہیں بدل سکتی”. "May" in the sense of possibility is “ہو سکتا ہے”.
- "Must" is the infinitive with ہونا in the future: “آپ کو یہ فلیگ دینا ہوگا”, and with a feminine object both agree: “آپ کو یہ فائل بدلنی ہوگی”. "Must not" is “… کی اجازت نہیں”: “Release میں `values:` لکھنے کی اجازت نہیں”. "Need not" is “… کی ضرورت نہیں”, "should" is “چاہیے” (“آپ کو یہ فلیگ دینا چاہیے”) and "should not" puts نہیں before the infinitive: “آپ کو یہ فائل نہیں بدلنی چاہیے”. Where no person acts, "must" is “… ہونا ضروری ہے”: “بائنری کا وہیں انسٹال ہونا ضروری ہے”. "Must never" is “… کی کبھی اجازت نہیں”: “کمپائلر کو کمپیوٹ ایجاد کرنے کی کبھی اجازت نہیں”. چاہیے is only should: "must", "has to" and "must never" are never written with “چاہیے”. چاہیے meaning need or want (“جس کلائنٹ کو متن چاہیے”) is ordinary Urdu.
- "Never", said of what the compiler or a command does, is کبھی with the negated verb: “کمپائلر کبھی سیکرٹ متعین نہیں کرتا”. "Always" is “ہمیشہ”. Never soften "never" to “عام طور پر … نہیں” nor “شاذ و نادر”, which mean usually not and seldom.
- "Required", in a schema or a flag table, is “لازمی”, and "optional" is “اختیاری”.

## Spelling and letters

- Every word takes the standard Urdu dictionary spelling, with no regional variant, and one spelling on every page: a second spelling of a word is a different word to search.
- A technical loanword is written as Urdu developers write it, “فائل”, “سرور”, “کمپائلر”, with the one spelling the Vocabulary gives it. A loanword the Vocabulary does not list follows these rules:
  - English t and d are the retroflex ٹ and ڈ: “ڈیٹا”, “ٹوکن”, “ڈیفالٹ”;
  - an s that opens a word before t, k, p, m or n takes a leading ا: “اسٹرنگ”, “اسکیما”, “اسٹور”, “اسنیپ شاٹ”; before l or w it takes none: “سلاٹ”, “سلیش”;
  - v and w are و: “ورژن”, “ورک اسپیس”, “سافٹ ویئر”;
  - the English vowel of "cat" is ی after the consonant: “کیش”, “کیٹلاگ”, “پیکیج”;
  - the ending -ation is “یشن”, as in “کنفیگریشن”, “ایپلیکیشن”, and -tion after a consonant is شن: “کنکشن”, “انٹرسیپشن”;
  - a compound that Urdu writes as two words keeps a space between them, never a joiner: “ڈیٹا بیس”, “نیٹ ورک”, “پلگ ان”.
- A word of Arabic or Persian origin that Urdu developers use stays: “قدر”, “متغیر”, “صارف”, “معلومات”. A Persian-Arabic coinage that developers do not use is never written for a technical word: never “شمارندہ” for computer nor “مصنع لطیف” for software.
- A Hindi word of Sanskrit origin is never written, in any script: never *pranali* for system nor *sanganak* for computer. Urdu takes the loanword or the Urdu word the Vocabulary gives.
- Urdu's own letters, never the Arabic forms:
  - the Urdu yeh ی (U+06CC) is written at the start and in the middle of a word, and at its end for the vowel i; the bari yeh ے (U+06D2) ends a word for the vowels e and ai: “فائلیں”, “کے لیے”. Never the Arabic yeh (U+064A) nor the alef maksura (U+0649).
  - kaf is the keheh ک (U+06A9), never the Arabic kaf (U+0643).
  - h is the heh goal ہ (U+06C1) in every position: “ہے”, “مرحلہ”, “ہیش”. The do-chashmi heh ھ (U+06BE) stands only as the second half of an aspirated consonant: “بھی”, “تھا”, “کھولیں”, “ٹھیک”. Never the Arabic heh (U+0647), and never ھ for a plain h.
  - an Arabic word that ends in the teh marbuta in Arabic ends in ہ or ت in Urdu, as the Urdu dictionary writes it: “طریقہ”, “اجازت”. Never the Arabic teh marbuta (U+0629), the heh with yeh above (U+06C0) nor the Arabic letter ae (U+06D5). An izafat after a word ending in ہ is the heh goal with hamza above, ۂ (U+06C2): “دائرۂ کار”.
  - the letter with hamza is one character, the yeh with hamza above ئ (U+0626): “کمپائلر”, “گئی”, “جائزہ”. Never the Urdu yeh followed by a separate hamza above (U+0654), which looks the same.
  - the noon ghunna ں (U+06BA) ends a word with a nasal vowel, “میں”, “فائلیں”; inside a word the nasal is ن: “پانچ”.
- These common words take one spelling each: “لیے” (never “لئے”), “کیے”, “دیے”, “چاہیے”, “گئے” and “گئی”, “ہوئے” and “ہوئی”, “نئے” and “نئی”, “ذریعے” in “کے ذریعے”, “اس لیے”, “کیونکہ”, “تاکہ”, “یعنی”, “بجائے” in “کے بجائے” (never “کی بجائے”), “ہمیشہ”, “کبھی”, “یہاں”, “وہاں”, “پہلے”, “بعد”.

## Punctuation, spacing and digits

- A sentence ends with the Urdu full stop ۔ (U+06D4), written directly after its last word or code span with no space before it, and followed by a single space where another sentence follows: “اس کی قدر `true` ہے۔” A sentence never ends with the Latin full stop `.` nor with a look-alike such as the Devanagari danda (U+0964).
- Where the source ends a heading, a list item or a table cell with a full stop, the translation ends it with the Urdu full stop. Where the source ends one without a full stop, the translation ends it without one.
- The comma is ، (U+060C), the semicolon ؛ (U+061B) and the question mark ؟ (U+061F), each written directly after the Urdu word, the Latin term or the code span before it and followed by a space: “Components، Features اور Recipes”, “کیا یہ فائل موجود ہے؟” The colon `:` and the exclamation mark `!` are the Western marks. A Latin comma, semicolon or question mark never follows an Urdu letter, and never follows a Latin term or a code span inside an Urdu sentence.
- Words are separated by a single space, as in English; never two spaces in a row. A Latin term, a number, inline code and link text stand with a space on each side, unless a punctuation mark follows directly: “`aggrega build` چلانے سے پہلے”, “Component کا نام”.
- Parentheses are the ordinary ( ), with a space before the opening one and after the closing one, and none inside. An English name given in parentheses takes them too, and a postposition follows the closing parenthesis as a word of its own: “بھوتیا انفراسٹرکچر (Ghost Infrastructure) کی کوئی گنجائش نہیں”.
- A list puts ، after each item but the last two and joins the last one with “اور”, or with “یا” where the source says or, with no comma before “اور” or “یا”: “فائل، فولڈر اور ڈائریکٹری”, “Components، Features اور Recipes”, “`values`، `parameters` یا `provides`”. Two clauses are joined with “اور”.
- A quoted phrase takes the quotation marks “ ” and a quotation inside it takes ‘ ’, written in their Unicode order: the opening mark U+201C before the quoted words and the closing mark U+201D after them, as in “فائل”, and the page draws them for right-to-left text. These are the inverted commas Urdu print uses, the “واوین”; the guillemets « » are the marks of Arabic and Persian print, and an Urdu reader meets them as foreign. The source's straight double quotes " " become “ ” wherever the quoted words are translated, and also around a kept term, a name or a number the source quotes inside a sentence that is translated: the source's "programmer" is “پروگرامر”, its "Day 0" is “Day 0” and its "Confused Deputy" is “Confused Deputy”. A straight double quote beside an Urdu word is a defect. Straight double quotes stay only inside inline code and code blocks, and around a quoted English message that stays in English. A heading name quoted in running Urdu text takes “ ” too.
- A dash, a slash and an ellipsis stay as the source writes them.
- No abbreviation written with full stops: write the word in full. "E.g." is “مثلاً”, "i.e." is “یعنی”, and "etc." and "and so on" are “وغیرہ”.
- Numbers take Western digits 0–9, always: never the Arabic-Indic digits (U+0660 to U+0669) nor the extended Arabic-Indic digits (U+06F0 to U+06F9), in a count, a version, a date, a heading or a table. A number keeps the decimal point `.`, the thousands separator `,` and the percent sign `%` the source writes (21,867 and 99.9%), grouped in thousands as the source groups them, never regrouped in lakhs and crores: never the Arabic decimal separator (U+066B), the Arabic thousands separator (U+066C), the Arabic percent sign (U+066A), and never ، inside a number.
- A date and a year stay in the source's form and in the Gregorian calendar, never converted to the Hijri calendar. A month the source names in words takes its Urdu name: “دسمبر 2026”, “5 دسمبر 2026”.
- Inline code is never put in quotation marks: it keeps its backticks.

## Direction

- An Urdu page is laid out right to left from its language's entry in the site's list; code spans, commands, paths and versions stay left to right through the site's own rules.
- An arrow `→` between words or code spans that means "becomes", "then" or "leads to" is written ← in Urdu text; the two sides keep the source's order: “ان پٹ ← آؤٹ پٹ”.
- Where the nearest word on each side of the arrow, code spans aside, is in Latin letters (two kept terms, or a menu path of screen labels kept in English), a right-to-left page shows ← pointing back at the first word, so the meaning reads reversed. Write the arrow's meaning there as an Urdu word, the two sides in the source's order: “بن جاتا ہے” (becomes, agreeing with its subject), “پھر” (then, and between the steps of a menu path), “کی طرف لے جاتا ہے” (leads to). The source's `**Settings → AI → MCP Servers**` is “**Settings پھر AI پھر MCP Servers**”.
- An arrow inside inline code or a code block is code: it stays as the source writes it.
- A sentence may begin with a Latin term or a code span where Urdu grammar puts it there; the page handles its direction. Never reorder a sentence to avoid it, and never add a mark to steer it.

## Characters and their order

- Text is stored in Unicode Normalization Form C, so that a word is always the same string to search and compare:
  - the yeh with hamza above is the one character ئ (U+0626), never the Urdu yeh U+06CC followed by the hamza above U+0654;
  - the alef with madda above is the one character آ (U+0622), never the alef U+0627 followed by the madda above U+0653;
  - the bari yeh with hamza above ۓ (U+06D3) and the heh goal with hamza above ۂ (U+06C2) are each one character where they are written, never the bari yeh U+06D2 or the heh goal U+06C1 followed by the hamza above U+0654. The dictionary spelling writes the yeh with hamza above and then the bari yeh in “ہوئے”, “گئے” and “نئے”;
  - a base letter is never followed by a separate hamza above or madda above.
- No tatweel (U+0640), the stroke that stretches a joined letter, and no character of the Arabic Presentation Forms blocks (U+FB50 to U+FDFF and U+FE70 to U+FEFF): text is stored as base letters, and the font joins them.
- No invisible character of any kind: no zero-width non-joiner (U+200C), zero-width joiner (U+200D), zero-width space (U+200B), word joiner (U+2060), soft hyphen (U+00AD) or byte order mark (U+FEFF). Words are separated by a space, also the two parts of a compound: “ڈیٹا بیس”, “سافٹ ویئر”. The sites decide where a line breaks.
- No direction mark and no bidi control of any kind: not the left-to-right mark (U+200E), the right-to-left mark (U+200F) nor the Arabic letter mark (U+061C), and no embedding, override or isolate (U+202A to U+202E, U+2066 to U+2069). The site lays code out.
- Short-vowel marks (zabar, zer, pesh, shadda, jazm) stand only where a word would be misread without them, each after the letter it belongs to; on one letter the short vowel comes before the shadda, the order Normalization Form C gives them. Tanwin stays in the fixed loan adverbs, written on the alef: “تقریباً”, “مثلاً”, “فوراً”, “عموماً”. The superscript alef stays where the dictionary writes it: “دعویٰ”.
- Urdu and Latin letters only. No letter of another script: no Devanagari, no Arabic form named under Spelling and letters, and no Persian or Sindhi letter that Urdu does not write. ۔ ، ؛ ؟ are the Arabic-script marks an Urdu text writes.

## Postpositions, gender and number

These rules are the guide's default, awaiting a native speaker's review like every other choice here.

- A postposition (کا، کی، کے، کو، میں، سے، پر، تک) stands as a separate word after the word it governs, a kept term, an abbreviation, a number or an inline code span included: “Component کا نام”, “Release میں”, “API سے”, “`values` کی قدر”, “ورژن 2 تک”. Never joined to it without a space, never written in Urdu letters as part of it, and never inside backticks, link brackets or emphasis markers: after a link it follows the closing parenthesis, “[Release](../x.md) کی”, and after emphasis the closing marker, “**Settings** میں”.
- A compound postposition follows the same rule: “Component کے لیے”, “Recipe کے ساتھ”, “Release کے ذریعے”, “hub کے بغیر”, “Aggregate کے اندر”.
- An Urdu noun before a postposition takes its oblique form, as Urdu writes it: “فائلوں میں”, “سروروں پر”, “اس صفحے پر”. A kept term, an abbreviation and inline code never change their form and never take an Urdu ending: “Components میں”.
- The possessive (کا، کی، کے) agrees with the noun that follows it, the thing possessed: “Release کا نام”, “Release کی فائل”, “Release کے نوڈ”. An adjective agrees with its noun, and a verb with its subject. A kept term's gender therefore shows wherever it is the thing possessed, the subject or the noun an adjective qualifies: “Aggregate کی Release”, “Release بلڈ ہوتی ہے”, “Component بنتا ہے”.
- One gender for every glossary term, every word kept in Latin letters and every loanword, the same on every page. The glossary terms:

| Term | Gender | Example |
|---|---|---|
| Aggrega | masculine | “Aggrega یہ فائل جاری کرتا ہے” |
| Aggregate, Aggregates | masculine | “آپ کا Aggregate”, “آپ کے Aggregates” |
| Component, Components | masculine | “Aggregate کا Component”, “Aggregate کے Components” |
| Feature, Features | masculine | “نوڈ کا Feature”, “نوڈ کے Features” |
| FeatureRecipe, FeatureRecipes | feminine | “Feature کی FeatureRecipe” |
| Recipe, Recipes | feminine | “Manifest کی Recipe”, “Manifest کی Recipes” |
| Manifest, Manifests | masculine | “Release کا Manifest” |
| Release, Releases | feminine | “آپ کی Release”, “Release بلڈ ہوتی ہے” |
| Provider, Providers | masculine | “Release کا Provider” |
| Plugin, Plugins | masculine | “ورک اسپیس کا Plugin” |
| SchemaLibrary, SchemaLibraries | feminine | “کیٹلاگ کی SchemaLibrary” |
| MappingLibrary, MappingLibraries | feminine | “کیٹلاگ کی MappingLibrary” |
| ArtifactLibrary, ArtifactLibraries | feminine | “کیٹلاگ کی ArtifactLibrary” |
| WorkloadLibrary, WorkloadLibraries | feminine | “کیٹلاگ کی WorkloadLibrary” |
| Workload, Workloads | masculine | “Component کا Workload” |
| Wasm | masculine | “Wasm چلتا ہے” |
| Studio, Studios | masculine | “آپ کا Studio” |

- A word kept in Latin letters (listed under English terms kept as they are) is masculine, “daemon رک جاتا ہے”, except release (a Helm release), Service (a headless Service), space, id, governance and skill, which are feminine: “chart کی release”. So assertion, guard, harness, predicate and closure are masculine too: “assertion چلتا ہے”, “ایسا assertion”.
- A loanword written in Urdu letters takes the gender of this list, which holds every loanword of the Vocabulary; a word of Urdu, Arabic or Persian origin takes the gender the Urdu dictionary gives it. A loanword the list does not hold is feminine when it ends in “یشن”, in “نگ” or in the sound “ی”, as “کنفیگریشن”, “میپنگ” and “پالیسی” are, and masculine otherwise, as “ٹول” is; “آپریشن”, which the list holds, is masculine.
  - masculine: آبجیکٹ، اپ اسٹریم، آپریٹر، آپریشن، آپس، آپشن، آرٹیفیکٹ، آرکائیو، آرکسٹریٹر، آرکیٹیکٹ، آرکیٹیکچر، آرگیومنٹ، ارے، اسٹور، اسٹیٹس بار، اسٹیک، اسسٹنٹ، اسکرپٹ، اسکیلر، اسکیما، اسنیپ شاٹ، امپورٹ، امپورٹر، ان پٹ، ان پٹ موڈ، انٹرفیس، انجن، انجیکشن، انجینئر، انڈر اسکور، انڈو، انڈیکس، انسٹینس، انفراسٹرکچر، انویریئنٹ، اوور رائیڈ، اوورلے، آؤٹ پٹ، آؤٹ پٹ چینل، ایج، ایجنٹ، ایڈمنسٹریٹر، ایڈیٹر، ایکسپورٹ، ایکسیس ٹوکن، ایکو سسٹم، ایگزٹ اسٹیٹس، ایگزٹ کوڈ، ایلیاس، اینٹری پوائنٹ، اینڈ پوائنٹ، اینکر، بٹن، براؤن فیلڈ، بریج، بلاک، بلڈ، بنڈل، بولین، بیس، بیک اپ، پاتھ، پارسر، پراجیکٹ، پرامپٹ، پرسونا، پروب، پروٹوکول، پروڈیوسر، پروسیس، پروگرام، پروویژنر، پریمیٹو، پریویو، پلگ ان، پلیٹ فارم، پلیس ہولڈر، پن، پوائنٹر، پورٹ، پیٹرن، پیچ، پیرامیٹر، پیرنٹ، پیکیج، پینل، پیئر، پے لوڈ، تھریڈ، ٹائپ، ٹرانسپورٹ، ٹرمینل، ٹوکن، ٹول، ٹیبل، ٹیگ، ٹیمپلیٹ، چیک آؤٹ، چینج لاگ، چینل، ڈاٹ، ڈاؤن اسٹریم، ڈائجسٹ، ڈائیگناسٹک، ڈرائی رن، ڈسپیچ گروپ، ڈومین، ڈویلپر، ڈیپارٹمنٹ، ڈیٹا، ڈیٹا بیس، ڈیٹا ماڈل، ڈیفالٹ، راؤٹ، راؤٹر، رن ٹائم، رنر، روٹ، ریپلیکا، ریسپانس، ریسورس، ریکارڈ، سافٹ ویئر، ساکٹ، سب سسٹم، سرٹیفکیٹ، سرور، سگنل، سلاٹ، سلیش، سلیکٹر، سمبولک لنک، سورس، سورس کوڈ، سیٹ، سیکرٹ، سینڈ باکس، شیڈول، شیوران، فارمیٹ، فرنٹ اینڈ، فریم، فلو، فلیگ، فنکشن، فولڈر، فیکٹ، فیلڈ، کال بیک، کالم، کریڈینشل، کلاؤڈ، کلائنٹ، کلسٹر، کمپائلر، کمٹ، کنٹرول، کنٹرولر، کنٹینر، کنزیومر، کنکشن، کوڈ، کور، کیٹلاگ، کیریٹ، کیریکٹر، کیس، کیش، گراف، گرامر، گروپ، گرین فیلڈ، گیٹ، گیٹ وے، گیسٹ، لاک، لاگ، لائسنس، لائف سائیکل، لسنر، لنک، لوپ، لیبل، لیف، ماڈل، ماڈیول، مڈل ویئر، موڈ، میپ، میتھڈ، میٹا ڈیٹا، میٹرکس، میکانزم، مینو، مینی فیسٹ، نوٹس، نوڈ، نیٹ ورک، والیوم، ورژن، ورک لوڈ، ورکر، ویریئنٹ، ویکٹر اسٹور، ہارڈ ویئر، ہائفن، ہوسٹ، ہوور، ہیڈر، ہیش، ہیلتھ پروب
  - feminine: آتھنٹیکیشن، آتھورائزیشن، آرکسٹریشن، اسٹرنگ، اسٹیٹ، اسمبلی، امپلیمنٹیشن، امیج، انٹرپولیشن، انٹرسیپشن، آنٹولوجی، ایپلیکیشن، ایکسٹینشن، ایگزیکیوٹیبل فائل، ایمبیڈنگ، اینٹیٹی، اینوٹیشن، باڈی، باؤنڈری، بائنڈنگ، بائنری، پارسنگ، پالیسی، پائپ لائن، پراپرٹی، پراکسی، پروجیکشن، پروویژننگ، پوزیشننگ، ٹری، ٹوپولوجی، ٹول ٹپ، ٹیگنگ، ٹیم، جنریشن، ڈاکیومنٹیشن، ڈائریکٹری، ڈک ٹائپنگ، ڈیپلائمنٹ، ڈیلیوری، رپورٹ، رجسٹری، ریپوزیٹری، ریلیز، رینڈرنگ، سرفیس، سروس، سیٹنگ، سیکیورٹی، فارمیٹ اسٹرنگ، فائل، کٹ، کمانڈ، کمانڈ لائن، کمپائلیشن، کمپلیشن، کمپوزیشن، کنٹینر امیج، کنفیگریشن، کنفیگریشن فائل، کوئری، کیو، گارڈ ریل، گورننس، لاک فائل، لائبریری، لائن، لمٹ، لوکل مشین، ماسکنگ، میپنگ، نیم اسپیس، وائرنگ، ورژننگ، ورک اسپیس، ورکنگ ٹری، ویلیڈیشن، ہائیڈریشن
- “فیلڈ” is masculine: “Recipe کا فیلڈ”, “ایسا فیلڈ”, “ہر فیلڈ کیا قبول کرتا ہے”, plural with no ending, “دو فیلڈ”, before a postposition “فیلڈوں میں”; “کی فیلڈ” and “فیلڈیں” are defects.
- A compound this list does not hold takes the gender of its last word: “ڈیٹا اسٹور” is masculine like “اسٹور”, and “میموری لمٹ” feminine like “لمٹ”. The rendering of attachment, “منسلکہ”, is masculine: “Feature کا منسلکہ”.
- A kept term keeps the source's singular or plural, `Component` and `Components` being two distinct terms, also after a number or a quantifier, and takes no Urdu plural ending: “تمام Components”, “3 Releases”, “Components کی فہرست”.
- An Urdu noun takes its plural where Urdu needs one, also after a number greater than one: “ایک فائل”, “3 فائلیں”, “دو سرور”, “تمام فائلیں”, “ڈویلپروں کے لیے”. A loanword in Urdu letters takes the Urdu plural of its gender, never the English s or es: “ٹولز”, “سیٹنگز”, “آرٹیفیکٹس”, “کنفیگریشنز” and “اینٹیٹیز” are defects.
  - A masculine loanword takes no ending in the plain plural and “وں” before a postposition: “دو ٹول”, “تمام آرٹیفیکٹ”, “کئی پلگ ان”, “یہ ریسورس”, “ٹولوں کی فہرست”, “آرٹیفیکٹوں میں”. A word such as “تمام”, “کئی”, “متعدد”, “یہ” or a number shows the plural where the noun does not.
  - A feminine loanword takes “یں” in the plain plural and “وں” before a postposition: “سیٹنگیں”, “کمانڈیں”, “کنفیگریشنیں”, “سیٹنگوں میں”. One that ends in ی takes “اں” and “وں”: “پالیسیاں”, “اینٹیٹیاں”, “لائبریریوں میں”.
  - A word whose singular ends in س or ز keeps that letter and follows the same rule: “تمام ریسورس”, “دو انٹرفیس”, “سروسیں”, “سرفیسیں”.
- A count is the number, then the noun, with no word between them: “3 فائلیں”, “دو گروپ”. A number the source writes in digits stays in digits; a number the source writes as a word becomes the Urdu number word: "two files" is “دو فائلیں”, never “2 فائلیں”. An ordinal written as a word is the Urdu ordinal, which agrees like an adjective: “پہلا”, “دوسرا”, “تیسرا”, “پہلی فائل”. A numbered name keeps its number after the noun: "Domain 2" is “شعبہ 2”.
- "A" or "an" that only marks a single thing is left out where Urdu reads clearly without it: "create a file" is “فائل بنائیں”. “ایک” stands where the source counts one thing or sets one apart from others: “ایک Release دو Aggregates استعمال کرتی ہے”.
- "Each" and "every" are ہر before the noun, which stays singular: “ہر فائل”, “ہر Component”. "All" is تمام before the plural: “تمام فائلیں”.

## English terms kept as they are

- The glossary's do-not-translate terms, in Latin letters and as the glossary writes them, capital letter included; never translated, never written in Urdu letters: “ہر Component”, “Release فائل”.
- A kept term's singular and plural are two distinct terms: `Component` and `Components`, `Release` and `Releases`. Write the form the source writes, a plural where the source has the plural and a singular where it has the singular.
- Everything in inline code, and every YAML key, CLI command and flag, entity kind, file name and path.
- The names of other products, standards, published methods and named security problems: Kubernetes, Helm, Docker Compose, Terraform, CloudFormation, WebAssembly, JSON Schema, YAML, OCI, Model Context Protocol, Team Topologies, Confused Deputy. A Kubernetes resource kind the source capitalizes (Deployment, StatefulSet, Ingress) stays as written.
- Abbreviations such as AOT, IR, CLI and ABI stay; their expansion is translated where the source spells it out.
- These stay in Latin letters, as the source writes them:
  - pull and push, the `aggrega pull` and `aggrega push` operations, and a person or a step that pulls or pushes an entity, in prose too; a server pushing diagnostics is the ordinary verb “بھیجنا”
  - sync, the import send mode (ordinary synchronising is “سنک کرنا”)
  - lint, the check, and linter
  - sentinel, an error sentinel
  - chart, a Helm chart, in every phrase; never “چارٹ” nor “نقشہ”
  - playbook, an Ansible playbook, as chart is for Helm
  - streamable HTTP and event-stream, the names of the two HTTP transports an MCP client speaks: “streamable HTTP ٹرانسپورٹ”
  - shell
  - sidecar
  - vendored, vendors and to vendor, in the form the source writes (a vendor, a company, is “فروخت کنندہ”)
  - pod, webhook, span, rail and jailbreak, and a headless Service
  - init, in an init container: “init کنٹینر”
  - hub, the hub written lowercase: the official hub is “آفیشل hub”
  - referrer, in the OCI sense
  - runner, a CI runner
  - daemon, the long-running `aggrega serve` process, in every phrase: “daemon رک جاتا ہے”; never “بیک گراؤنڈ سروس” nor “پس منظر کا سرور”
  - release, lowercase, for a Helm release (a deployed chart instance, a release name)
  - consumer, a Kong consumer (the Aggrega consumer is “کنزیومر”)
  - Operator, a Kubernetes operator (a person who operates is “آپریٹر”)
  - invalid-params, the protocol's error name (an invalid parameter is “غلط پیرامیٹر”)
  - Day-0, Day-1 and Day-2
  - stdin, stdout and stderr where the source writes them so (standard input, output and error written out are “اسٹینڈرڈ ان پٹ”, “اسٹینڈرڈ آؤٹ پٹ” and “اسٹینڈرڈ ایرر”)
  - an SSH agent, as written
  - wire, a plugin's wire types, shapes and encodings: “wire ٹائپ”, “wire انکوڈنگ”
  - language server, the editor's language server, never “زبان کا سرور”; a server alone is “سرور”
  - challenge, the HTTP authentication challenge; handshake, the protocol's initialize exchange; envelope, the error or entity envelope (a schema envelope is “اسکیما کا envelope”); origin, the browser Origin value (the origin of an edge, a value or a label, said in prose, is “ماخذ”); issuer, the token issuer's address
  - keyless, of keyless signing: “keyless دستخط”
  - skill, the assistant skill
  - closure, a Release's dependency closure; assertion, a Recipe or FeatureRecipe assertion; harness, the synthesized harness a single entity is validated in; predicate, a `validate:` predicate; guard, a guard condition or a guard clause
  - bundle, a Sigstore signature bundle (the desktop and documentation bundles are “بنڈل”)
  - frontmatter, the header block of a Markdown file
  - id, a step id or an instance id, as the source writes it
  - marshal, turning a value into a payload to send
  - space, the name space inside which a guest's derived names must be distinct, and a key space: “کلید کی space”
  - vault, a secret store such as HashiCorp Vault, in every phrase
  - scrape, of a Prometheus scrape target: “scrape ہدف”
  - self-inject, the component-level inject, and inject in the inject pipe and inject mapping: “self-inject کا تعین”, “inject پائپ”, “inject میپنگ”, “inject کی ہائیڈریشن”
  - umbrella, of a Helm umbrella chart: “umbrella chart”
  - linter, governance and cli as the names of plugin types: “linter پلگ ان”, “governance پلگ ان”, “cli پلگ ان”
- Every other English word is written in Urdu letters by the spelling rules or rendered as the Vocabulary gives it: a word stays in Latin letters only where the glossary or the list above keeps it, or where it is a product's name, a screen label or a field named in plain text: “لوپ بیک”, “فال بیک”, “ای میل”, “ری ٹرائی”.
- A verb kept in Latin letters takes کرنا after it, as Urdu takes a borrowed verb: “hub سے Recipe pull کریں”, “رجسٹری میں آرٹیفیکٹ push کیا جاتا ہے”, “تمام فائلیں lint کرتا ہے”. As a noun it takes the infinitive, “pull کرتے وقت”, or stands before another noun with کا: “pull کا قدم”. `--auto-pull` and `auto_pull` stay as written.
- Every word kept in Latin letters takes its postposition as a separate word, as a glossary term does: “hub پر”, “daemon کا”, “chart میں”.
- A registry, in every sense, is “رجسٹری”, and a tag (an OCI tag, an image tag, a git tag or a tag on a cloud resource) is “ٹیگ”: Urdu technical writing reads both in Urdu letters, as the Vocabulary gives them.

## The qualifiers

| Qualifier | Urdu | Note |
|---|---|---|
| `social contract` | سماجی معاہدہ | plural: “سماجی معاہدے” |
| `best practice` | بہترین طریقہ | plural: “بہترین طریقے”. Never “قاعدہ” or “اصول” (a rule) nor “لازمی شرط” (a requirement). |
| `escape hatch` | ہنگامی راستہ | plural: “ہنگامی راستے”. Never “چور دروازہ” (it reads as a back door) nor “خامی” or “سقم” (they read as a loophole). |
| `convention` | رواج | As in “نام رکھنے کا رواج”. Never “قاعدہ”, “ضابطہ” nor “معیار” (a standard). |
| `unopinionated` | رائے سے آزاد | "Mathematically unopinionated" is “ریاضیاتی طور پر رائے سے آزاد”. |
| `content-neutral` | مواد کے لحاظ سے غیر جانبدار | |
| `agnostic to` | … سے غیر وابستہ | The object takes سے: “رواج سے غیر وابستہ”, “کسی فراہم کنندہ سے غیر وابستہ”. Never “لاادری” nor “ناقابل علم”, which read as "unknowable". |

## Vocabulary

One rendering for each word, on every page.

A verb is given as its infinitive, with کرنا or another verb; the translation conjugates it. Write each loanword letter for letter as it is spelled here: a second spelling, such as “ڈیٹہ” for “ڈیٹا” or “پروجیکٹ” for “پراجیکٹ”, is a different word to search. A loanword this guide does not list follows the rules under Spelling and letters; where Urdu technical writing keeps the English word, keep it in Latin letters. A noun's gender is the one given under Postpositions, gender and number. In this guide, quotation marks around Urdu only set off an example or a rendering: a translation writes quotation marks only where the source quotes.

Files and data:

| English | Urdu |
|---|---|
| file | فائل |
| folder | فولڈر |
| directory | ڈائریکٹری |
| catalog | کیٹلاگ |
| documentation | ڈاکیومنٹیشن |
| document | دستاویز |
| data | ڈیٹا |
| database | ڈیٹا بیس |
| information | معلومات |
| message | پیغام |
| table | ٹیبل |
| row (of a table) | قطار |
| column (of a table) | کالم |
| line (of text or code) | لائن |
| path (a file path, the route through a provider) | پاتھ |
| log | لاگ |
| cache | کیش |
| semantic cache | معنوی کیش |
| binary | بائنری |
| configuration file | کنفیگریشن فائل |
| artifact | آرٹیفیکٹ |
| output, outputs (what a command, a build or a render writes) | آؤٹ پٹ |
| lock, short for a lockfile | لاک |
| lockfile | لاک فائل |
| entry (a row of a list, a map, a catalog or a lockfile) | اندراج (plural: اندراجات) |
| input (what a build, a step or a template reads) | ان پٹ |
| mode | موڈ |
| input mode | ان پٹ موڈ |
| source (a Recipe's source, in plain text) | سورس |
| sourced (an input kind, an input mode, a path, a template) | سورس پر مبنی |
| synthesized (an input kind) | ترکیب شدہ |
| fact (what a provider reports or a template reads) | فیکٹ |
| declare, declaration | اعلان کرنا، اعلان |
| declarative | اعلانیہ |
| condition (documented by an error or warnings page) | شرط |
| remedy (an error entry's way out) | تدارک |
| link | لنک |
| symbolic link, link on disk | سمبولک لنک، لنک |
| plugin trust record | اعتماد کا ریکارڈ |

An artifact is آرٹیفیکٹ and output is “آؤٹ پٹ”: the two stay apart, and output is never “آرٹیفیکٹ” nor “نتیجہ”. Output stays آؤٹ پٹ in every phrase: the output of a verdict is “فیصلے کا آؤٹ پٹ”. What a compiler, a Recipe or a plugin writes is emitted, “جاری کرنا”, and an emitted file is “جاری کردہ فائل”. Log is لاگ and lock is “لاک”, one letter apart: neither ever stands for the other. Information is “معلومات”, data is ڈیٹا and a fact is “فیکٹ”: three words, never one for another.

Code:

| English | Urdu |
|---|---|
| software | سافٹ ویئر |
| hardware | ہارڈ ویئر |
| program | پروگرام |
| code | کوڈ |
| source code | سورس کوڈ |
| string | اسٹرنگ |
| character | کیریکٹر (a letter is حرف and a digit is ہندسہ) |
| variable | متغیر |
| function | فنکشن |
| parameter | پیرامیٹر |
| argument | آرگیومنٹ |
| type | ٹائپ |
| duck typing | ڈک ٹائپنگ |
| array | ارے |
| object | آبجیکٹ |
| map (a YAML map, the type) | میپ |
| boolean, bool (the type) | بولین |
| module | ماڈیول |
| package | پیکیج |
| library | لائبریری |
| value | قدر (plural: قدریں) |
| field | فیلڈ |
| property (a schema property) | پراپرٹی |
| schema | اسکیما |
| entity | اینٹیٹی |
| entity kind | اینٹیٹی کی قسم |
| instance | انسٹینس |
| mapping | میپنگ |
| severity | شدت |
| metadata | میٹا ڈیٹا |
| provenance | ماخذ |
| head of a printed diagnostic | سرنامہ |
| HTTP header, header of a file | ہیڈر |
| error | “خرابی”, also inside a compound: “کلائنٹ کی خرابی کا ریسپانس”, “خرابی کا اسٹریم”; never “ایرر”, except in “اسٹینڈرڈ ایرر” |
| warning | انتباہ |
| diagnostic | ڈائیگناسٹک |
| short code (an error's) | مختصر کوڈ |
| finding (what a check or a build reports) | مشاہدہ (plural: مشاہدات) |
| advisory (a finding a build raises without halting) | مشورہ (the adjective: مشاورتی) |
| failure, as a noun | ناکامی (to fail: ناکام ہونا) |
| structured (a tree, an object, a map, a value) | منظم |
| opaque (a body, a patch target, metadata or a map the compiler does not read) | غیر شفاف |
| reserved (a key, a prefix, a namespace or a label set aside) | مختص (reserved for: “کے لیے مختص”; never “مخصوص”, which is specific, nor “محفوظ”, which is secure or saved) |
| pillar (`values`, `infra`, `parameters`, `provides`) | ستون |
| scalar (a single value) | اسکیلر |
| block (a YAML block, a code block) | بلاک |
| patch (a JSON-Patch operation, a patch target) | پیچ |
| hydration (the inject pipe) | ہائیڈریشن |
| Semantic Versioning | معنوی ورژننگ |
| callback (a source callback) | کال بیک |
| export (a plugin's ABI export) | ایکسپورٹ |
| kit (the plugin development kit, a language's kit) | کٹ |
| controller (a process that reconciles a resource) | کنٹرولر |
| wire (a plugin's wire types, shapes and encodings) | wire, in Latin letters |
| hyphen (the character) | ہائفن |
| tag (an OCI, image or git tag, a tag on a cloud resource) | ٹیگ |
| tagging (the built-in tagging plugins, the selector tagger) | ٹیگنگ |
| markings (what a sensitivity declaration puts on a value) | نشان دہی (marked: نشان زدہ) |
| to implement | امپلیمنٹ کرنا |
| implementation | امپلیمنٹیشن |
| to optimize | آپٹمائز کرنا |
| thread | تھریڈ |
| process | پروسیس (a procedure, a series of steps, is طریقۂ کار) |
| operation (what an API, a tool or a command performs) | آپریشن |
| queue | کیو |
| loop (an authoring, agent or feedback loop, a loop in code) | لوپ (a loop in a graph or in YAML anchors, a cycle, is چکر) |
| dependency | انحصار (plural: انحصارات) |
| transitive, transitively (through intermediaries: transitive trust, a transitive chain, resolved transitively) | “بالواسطہ”, and the adverb “بالواسطہ طور پر”: “بالواسطہ اعتماد”, “بالواسطہ طور پر حل کرتا ہے”; never “عبوری”, which means interim |
| node (of a graph or a Release) | نوڈ |
| edge (of a graph, a `uses` edge) | ایج |
| version | ورژن |
| a release of the product | ریلیز |

Build and run:

| English | Urdu |
|---|---|
| to run, to execute | چلانا |
| to synchronise (ordinary synchronising, not the `sync` send mode) | سنک کرنا |
| to call, to invoke | کال کرنا |
| computed (what a host calculates) | حساب کیا گیا (to compute: حساب لگانا) |
| to create | بنانا |
| to build, a build | بلڈ کرنا، بلڈ |
| to compile | کمپائل کرنا |
| compilation (the noun) | کمپائلیشن |
| compiled | کمپائل شدہ |
| compile time | کمپائل کا وقت (runtime, the phase it is set against, is چلنے کا وقت) |
| a runtime (an engine that runs code) | رن ٹائم |
| compiler | کمپائلر |
| to render | رینڈر کرنا |
| walkthrough (a page that builds an example step by step) | مرحلہ وار رہنمائی |
| walkthrough (the explain output for one condition) | تفصیلی وضاحت |
| to generate | جنریٹ کرنا (generated: جنریٹ شدہ) |
| to emit | جاری کرنا |
| to stamp (what the host or a guest puts on an output) | مہر لگانا |
| contributor (what contributes files or units to an assembled output) | معاون |
| prompt (what is sent to a model) | پرامپٹ |
| model (a language model, the onion model) | ماڈل |
| to deploy | ڈیپلائے کرنا |
| deploying, as a noun (the act, a deployed instance) | ڈیپلائمنٹ (a Kubernetes Deployment, capitalized, stays Deployment) |
| to provision, provisioning, a provisioner | پروویژن کرنا، پروویژننگ، پروویژنر (never “فراہم کرنا”, the provider's word) |
| to publish | شائع کرنا |
| to apply | لاگو کرنا |
| to resolve, resolution (dependencies, references, a Release, a catalog) | متعین کرنا، تعین (resolved: متعین) |
| to parse, parsing | پارس کرنا، پارسنگ |
| to evaluate (an expression, a local) | ایویلیوایٹ کرنا |
| a pass (one run through a check or a build) | دور |
| step (of a procedure, a pipeline or a walkthrough) | قدم (plural “قدم”, before a postposition “قدموں”; never “اقدامات”, which are measures) |
| dry run | ڈرائی رن |
| exit code | ایگزٹ کوڈ |
| exit status | ایگزٹ اسٹیٹس |
| to halt, a halt | روکنا، رکنا (the build halts: بلڈ رک جاتا ہے) |
| to check | جانچ کرنا |
| to validate, validation | ویلیڈیٹ کرنا، ویلیڈیشن |
| to verify (a signature, a digest) | تصدیق کرنا |
| attachment (the entity attached, and the act) | منسلکہ |
| to attach | منسلک کرنا |
| stack (a search stack, a CloudFormation stack, a Docker Compose stack) | اسٹیک |
| gate (a check that halts a build) | گیٹ |
| publish gate | اشاعت کا گیٹ |
| gateway (an AI gateway, an API gateway) | گیٹ وے |
| cluster | کلسٹر |
| container | کنٹینر |
| image (an OCI image, a container image) | امیج |
| container image | کنٹینر امیج |
| repository | ریپوزیٹری |
| registry | رجسٹری |
| workspace | ورک اسپیس |
| local (a local file, catalog, entity) | لوکل |
| local machine | لوکل مشین |
| remote | ریموٹ |
| cloud | کلاؤڈ |
| serverless | سرور لیس |
| platform | پلیٹ فارم |
| native (provider-native) | نیٹیو |
| environment | ماحول |
| service (in plain text) | سروس |
| application | ایپلیکیشن |
| command line | کمانڈ لائن |
| terminal | ٹرمینل |
| editor | ایڈیٹر |
| command | کمانڈ |
| flag | فلیگ |
| option | آپشن |
| selector | سلیکٹر |
| default | ڈیفالٹ |
| to configure, configuration | کنفیگر کرنا، کنفیگریشن |
| template | ٹیمپلیٹ |
| example | مثال |
| runnable (an example, a workspace) | چلانے کے قابل (“چلانے کے قابل مثال”; never “قابل اجرا”) |
| project | پراجیکٹ |
| user | صارف |
| administrator, administrator rights | ایڈمنسٹریٹر، ایڈمنسٹریٹر کے اختیارات |
| to author, authoring | لکھنا (an author: مصنف); authoring before a noun is “لکھنے کا” or “لکھنے کی”: “لکھنے کی سرفیس”, “لکھنے کا معاہدہ”, never “تحریری” |
| to support | سپورٹ کرنا |
| marker (a deprecation marker, a withdrawal marker, a marker file) | نشان |
| deprecation notice | متروک ہونے کا نوٹس |
| deprecation, deprecated | متروک قرار دینا، متروک |
| withdrawal, retracted | واپسی، واپس لیا گیا |
| interface | انٹرفیس |
| router | راؤٹر |
| pipeline | پائپ لائن |
| orchestrator, orchestration, to orchestrate | آرکسٹریٹر، آرکسٹریشن، آرکسٹریٹ کرنا (never “ترتیب”, which is an order) |
| proxy | پراکسی |
| agent | ایجنٹ |
| worker (a worker process, node, pool or tier) | ورکر |
| middleware | مڈل ویئر |
| to wire, wiring | وائر کرنا، وائرنگ |
| to bind, binding | بائنڈ کرنا، بائنڈنگ |
| physical | طبعی |
| hardcoded | ہارڈ کوڈڈ |
| graph | گراف |
| limit (a resource limit, a rate or concurrency limit) | لمٹ |
| cap (a ceiling on a count, a size or a number of results) | بالائی حد |
| boundary (a Release's `boundaries`) | باؤنڈری |
| scope | دائرۂ کار |
| mandate (a presence mandate) | تقاضا |
| cascade (a layered lookup) | تہ در تہ ترتیب |
| drift | انحراف |
| to fill | بھرنا |
| sandbox | سینڈ باکس |
| setting | سیٹنگ |
| configuration key | کنفیگریشن کلید |

A registry, as a noun of any kind (a registry's index, a plugin registry, the Higress plugin registry), is “رجسٹری”: “لوکل رجسٹری کا انڈیکس”. ریپوزیٹری is a repository and لاگ is a log, so neither is ever a registry. The official hub is “آفیشل hub”: hub stays in Latin letters.

To deploy is ڈیپلائے کرنا and to publish is “شائع کرنا”: two verbs, never one for the other. What a server or a run makes available (the language server publishes diagnostics, findings or advisories) is published too: “سرور ڈائیگناسٹک شائع کرتا ہے”. "Publishes but never deploys" is “شائع کرتا ہے لیکن کبھی ڈیپلائے نہیں کرتا”. To apply is “لاگو کرنا”, to adjust is “ایڈجسٹ کرنا” and to customise is “کسٹمائز کرنا”.

To build is بلڈ کرنا and to create is “بنانا”: a build is never “بنانا”, so "builds the Release" is “Release بلڈ کرتا ہے” and "creates a file" is “فائل بناتا ہے”. To compile is کمپائل کرنا and the compiler is “کمپائلر”. A release of the product, such as the compiler's, is ریلیز (“ریلیز 0.10.0”, a patch release “پیچ ریلیز”); a `Release` entity stays Release, and a version is “ورژن”.

Network:

| English | Urdu |
|---|---|
| server | سرور |
| client | کلائنٹ |
| loopback (the loopback address or interface) | لوپ بیک |
| email (an address, a message) | ای میل (a field named email stays in Latin letters) |
| fallback | فال بیک |
| retry, to retry | ری ٹرائی، ری ٹرائی کرنا |
| mirror (a registry mirror) | مرر |
| byte | بائٹ (plural “بائٹ”, before a postposition “بائٹوں”; never “بائٹس”) |
| intrinsic function | انٹرنسک فنکشن |
| workflow (outside a product that names its own) | ورک فلو |
| trigger | ٹریگر |
| sequence (a YAML sequence) | سیکوئنس |
| position (in a document or a file) | پوزیشن (never “مقام”, which is a template's site) |
| network | نیٹ ورک |
| network address | پتہ |
| DNS domain | ڈومین |
| port | پورٹ |
| protocol | پروٹوکول |
| request | درخواست |
| response | ریسپانس |
| socket | ساکٹ |
| slot | سلاٹ |
| namespace | نیم اسپیس (the scope of a patch target, beside its key, is “دائرۂ کار”) |
| collision | ٹکراؤ (to collide: ٹکرانا) |
| surface (the places a command or a tool reaches) | سرفیس |
| connection, between two nodes of a Release | کنکشن |
| to connect (a client to a server) | کنیکٹ کرنا |

Security:

| English | Urdu |
|---|---|
| key (a cryptographic key, a map key) | کلید |
| signature | دستخط |
| certificate | سرٹیفکیٹ |
| credential | کریڈینشل |
| secret | سیکرٹ |
| token | ٹوکن |
| an access token | ایکسیس ٹوکن |
| identity | شناخت |
| authorization, step-up authorization | آتھورائزیشن، اسٹیپ اپ آتھورائزیشن |
| flow (an authentication, authorization or OIDC flow) | فلو (“آتھورائزیشن فلو”; a Langflow or Flowise flow stays flow) |
| digest | ڈائجسٹ |
| hash | ہیش |
| policy | پالیسی |

Every token is “ٹوکن”: an access token (a credential or bearer token) is “ایکسیس ٹوکن”, and an LLM token (billing, budget, count), a lexical token and a lowercase kind or schema token are ٹوکن too. A word in inline code (`token`) stays as written. A key is کلید in every sense, never written as the loanword: the possessive کی is a different word.

The product's nouns:

| English | Urdu |
|---|---|
| a plugin, in plain text | پلگ ان |
| an editor extension | ایکسٹینشن |
| a provider, in plain text | فراہم کنندہ (plural: فراہم کنندگان) |
| a component, in plain text | جزو (plural: اجزا) |
| a workload, in plain text | ورک لوڈ |
| a feature, in plain text | خصوصیت (plural: خصوصیات) |
| a manifest, in plain text (a Kubernetes or OCI manifest) | مینی فیسٹ |
| the Wasm host | ہوسٹ |
| the Wasm guest | گیسٹ |
| annotation | اینوٹیشن |
| comment | تبصرہ |
| label | لیبل |
| AI assistant | AI اسسٹنٹ |

Each of these is the ordinary word, written in lowercase in the source; the same word capitalized (Workload, Feature, Manifest, Provider, Component, Plugin, Release) is the glossary's term and stays in Latin letters.

More words:

| English | Urdu |
|---|---|
| halt, as a noun (a halting condition, a fatal halt) | رکاوٹ (plural “رکاوٹیں”): “مہلک رکاوٹ”; never “رکاؤ”, never left in Latin letters; `halt` as a value in inline code stays as written |
| supported (a format, a set, an input kind), unsupported | سپورٹ شدہ، غیر سپورٹ شدہ |
| supporting, auxiliary (supporting files, resources, templates, helpers) | ضمنی (never “معاون”, which is a contributor) |
| to compose, composed (parts into a whole) | کمپوز کرنا، کمپوز شدہ (never “ترتیب دینا”, which is to order) |
| flat (a flat map, a flat mapping, a flat output), to flatten | ہموار، ہموار کرنا (never “فلیٹ”) |
| construct, as a noun (a language construct) | ساخت (never “تعمیر”, which is building) |
| to bind, as to oblige (a contract binds a Component) | پابند کرنا: “معاہدہ Component کو پابند کرتا ہے”; never “… کا پابند ہے”, which turns the subject round |
| belongs in X, belongs to X (where a thing is written, kept or declared) | “X میں ہوتا ہے”, “X میں رکھا جاتا ہے” or “X کا حصہ ہے”; never “X میں ہونا چاہیے”, which is advice |
| to document, documented | ڈاکیومنٹیشن میں درج ہونا: “… ڈاکیومنٹیشن میں درج ہے”; never “دستاویز کیا گیا” |
| nested | نیسٹڈ |
| locator | لوکیٹر |
| accessor | ایکسیسر |
| to iterate (over a list or a map) | ایٹریٹ کرنا |
| hook | ہک |
| retention | ریٹینشن |
| global | عالمی (never “گلوبل”) |
| to degrade (to work with less) | ڈاؤن گریڈ کرنا |
| page | صفحہ |
| heading | عنوان |
| section (of a page) | حصہ |
| reference (a reference page, a reference to an entity) | حوالہ |
| tool | ٹول |
| team | ٹیم |
| group | گروپ |
| logic | منطق |
| infrastructure | انفراسٹرکچر |
| resource | ریسورس |
| guardrail | گارڈ ریل |
| contract (a schema or API contract) | معاہدہ |
| governance | گورننس |
| verdict | فیصلہ |
| record (a registry, withdrawal or import record) | ریکارڈ |
| context (a template context, a render context) | سیاق |
| target, to target | ہدف، ہدف بنانا (plural: اہداف) |
| override | اوور رائیڈ |
| authentication | آتھنٹیکیشن |
| shape (of a schema, an entity or a drawing) | شکل (a size is سائز) |
| concern (a role's concern) | ذمہ داری |
| variant (of one entity) | ویریئنٹ |
| trait (an intrinsic or operational trait) | خاصیت (plural “خاصیتیں”; never “خصوصیت”, which is a feature) |
| hover (the editor's) | ہوور |
| completion (the editor's code completion) | کوڈ کمپلیشن |
| shell completion | shell کمپلیشن |
| tooltip | ٹول ٹپ |
| preview, preview build | پریویو، پریویو بلڈ |
| flow (the order of a panel's buttons) | بٹنوں کی ترتیب |
| caret, chevron | کیریٹ، شیوران |
| picker, chooser (a menu that offers a choice) | انتخاب کا مینو |
| redraw, re-render (a graph or a panel drawn again) | دوبارہ ڈرا کرنا |
| ending (the closing message of an operation) | اختتامی پیغام |
| output channel | آؤٹ پٹ چینل |
| status bar | اسٹیٹس بار |
| notification | اطلاع (a notice is نوٹس) |
| welcome page | خوش آمدید کا صفحہ |
| preference (a user preference) | ترجیح |
| topology | ٹوپولوجی (topological: ٹوپولوجیکل) |
| subsystem | سب سسٹم |
| wave (a sync wave) | لہر (a sync-wave annotation: لہر کی اینوٹیشن) |
| applicability (a Feature's declared applicability) | اطلاق |
| listener (the process that accepts network connections) | لسنر |
| transport (stdio or http) | ٹرانسپورٹ |
| endpoint | اینڈ پوائنٹ |
| MCP client | MCP کلائنٹ |
| to announce (a tool a server offers in its tool list) | بتانا (an announced tool: بتایا گیا ٹول) |
| reach (how far an operation's effects travel) | دائرۂ اثر |
| withheld, kept back (a value an answer omits) | پوشیدہ رکھا گیا |
| list, the noun | فہرست (to list: فہرست دکھانا) |
| candidate (what may fill a slot or attach to a node) | امیدوار |
| to pin | پن کرنا |
| relative to (a path, a name) | … کی نسبت سے (a relative path: نسبتی پاتھ) |
| bundle (the desktop bundle, the documentation bundle) | بنڈل |
| executable (the `aggrega` program file) | ایگزیکیوٹیبل فائل |
| signing (an artifact or a reference) | دستخط کرنا (keyed signing: کلید پر مبنی دستخط) |
| method (a protocol method of the daemon) | میتھڈ |
| ambient (an ambient OIDC endpoint) | ماحولی |
| held to (a plugin held to its recorded digest) | پابند |
| fix, the noun (what must change to resolve a failure) | تدارک |
| frame, framed (a diagnostic's frame, a nested context frame) | فریم، فریم شدہ (to frame someone as a role: کے طور پر پیش کرنا) |
| to raise (a condition or a failure) | اٹھانا |
| to ship (what a release, a catalog or a build delivers) | کے ساتھ آنا (what ships is its subject: “Aggrega کے ساتھ آنے والے رینڈرر پلگ ان”) |
| overlay (a source overlay), to overlay | اوورلے، اوورلے کرنا |
| probe, health probe | پروب، ہیلتھ پروب |
| cycle (a loop in a graph or in YAML anchors) | چکر |
| replica | ریپلیکا |
| placeholder | پلیس ہولڈر |
| fragment (of a template or a document) | ٹکڑا |
| to contribute, a contribution | حصہ ڈالنا، شراکت |
| to walk (a tree, a chain or a document) | ٹراورس کرنا |
| volume (a container or Compose volume) | والیوم |
| peer | پیئر |
| sibling (failures at the same level) | ہم سطح |
| acquisition (fetching an artifact from a registry) | حصول |
| root (of a directory tree or a render context) | روٹ (a trust root: اعتماد کی جڑ) |
| allowlist | اجازت کی فہرست |
| arrangement | انتظام |
| reproducible | قابل تکرار |
| backup | بیک اپ |
| bridge (the compose bridge, a network bridge, the schema bridge) | بریج |
| checkout (a working copy of a repository) | چیک آؤٹ |
| tree (an output tree, a rendered tree of files) | ٹری |
| to realize, realization | عملی شکل دینا، عملی شکل |
| importer, an import, parser | امپورٹر، امپورٹ، پارسر |
| draft, to draft | مسودہ، مسودہ بنانا |
| store (a datastore, a vector store, a credential store) | اسٹور |
| leaf (the end value of a dotted path) | لیف |
| payload | پے لوڈ |
| sensitive | حساس |
| pointer | پوائنٹر |
| in-band, out-of-band | اسی چینل میں، الگ چینل میں |
| static analysis, statically linked | اسٹیٹک تجزیہ، اسٹیٹک طور پر لنک شدہ |
| verbatim | لفظ بہ لفظ (as written: جیسا لکھا ہے) |
| exact (a decimal form, a spelling) | درست |
| inline (a value written in the body of a document) | ان لائن |
| to encode, to decode | انکوڈ کرنا، ڈیکوڈ کرنا |
| entry point | اینٹری پوائنٹ |
| to dispatch | ڈسپیچ کرنا (a dispatch group: ڈسپیچ گروپ) |
| fixed (an order, a set) | مقررہ |
| cognitive | ادراکی |
| mental model | ذہنی ماڈل |
| claim, to claim | دعویٰ، دعویٰ کرنا |
| prose guidance | بیانیہ رہنمائی |
| free-form, fixed-shape | آزاد شکل کا، مقررہ شکل کا |
| invariant | انویریئنٹ |
| to derive, derived | اخذ کرنا، اخذ شدہ |
| posture | موقف |
| knob (a sizing knob) | کنٹرول |
| to supply | مہیا کرنا |
| alias | عرفی نام (a flag's short alias or shorthand: مختصر نام) |
| subkey | ذیلی کلید |
| explicit (an explicit `null`, a binding, a capability) | صریح |
| clear (an error or a diagnostic that names what to fix) | واضح |
| dictionary (a flat map the compiler reads) | میپ |
| minimum-version floor | کم سے کم ورژن |
| consumer, producer (in the Aggrega sense) | کنزیومر، پروڈیوسر |
| site (where a template is evaluated) | مقام |
| bucket (an annotation bucket) | خانہ |
| bucket (a storage bucket: an S3 bucket, a GCS bucket) | بکٹ |
| quotation marks | واوین (double-quoted: دوہری واوین میں) |
| upstream, downstream | اپ اسٹریم، ڈاؤن اسٹریم |
| phase (of a check or a compilation) | مرحلہ |
| interception | انٹرسیپشن |
| to fold (a name onto letters and digits) | فولڈ کرنا |
| worked example | حل شدہ مثال |
| missing key | غائب کلید |
| projection | پروجیکشن |
| emptiness | خالی پن |
| self-contained | خود مکمل |
| custom | کسٹم |
| load-bearing | اہم |
| to escape (a brace, a character) | ایسکیپ کرنا |
| taxonomy | درجہ بندی |
| ontology | آنٹولوجی (taxonomy stays درجہ بندی) |
| tier (of the onion model, an entity, a resolution) | پرت (a support tier: معاونت کی سطح) |
| execution (of a step, a pipeline or a model) | چلانا |
| abstraction | تجرید |
| abstract (an abstract component, interface, intent or capacity) | تجریدی |
| intelligence | ذہانت |
| reality | حقیقت |
| end-to-end | شروع سے آخر تک |
| temporal sequencing | وقت کے لحاظ سے ترتیب |
| managed (a database, a model or a target a cloud provider runs) | زیر انتظام |
| masking, unmasked | ماسکنگ، ماسکنگ کے بغیر |
| compact form | مختصر شکل |
| literal (a value written as it is) | لفظی قدر |
| chain, to chain | زنجیر، زنجیر میں جوڑنا |
| to leave out | چھوڑ دینا |
| to serve (a plugin serving a capability) | سرو کرنا |
| format string | فارمیٹ اسٹرنگ (a string format: اسٹرنگ فارمیٹ) |
| to recognise | پہچاننا |
| archive | آرکائیو |
| skeleton (the file a plugin or an entity starts from) | ابتدائی ڈھانچہ |
| licence | لائسنس |
| frontend | فرنٹ اینڈ |
| snapshot | اسنیپ شاٹ |
| legacy (a chart, a format) | پرانا |
| to shape labels | لیبلوں کو شکل دینا |
| to extend, built on (a Release or a Manifest built on another) | توسیع کرنا |
| to carry (a platform or a draft that holds a flow) | رکھنا |
| reuse, reusable | دوبارہ استعمال، قابل دوبارہ استعمال |
| pluggable | پلگ ایبل |
| data model | ڈیٹا ماڈل |
| primitive (a cloud, structural or operational primitive) | پریمیٹو |
| to interpolate, interpolation | انٹرپولیٹ کرنا، انٹرپولیشن |
| core (the compiler's core) | کور |
| imperative (set against declarative) | امری |
| persona | پرسونا |
| deterministic | ڈیٹرمنسٹک |
| cloud-native | کلاؤڈ نیٹیو |
| ecosystem | ایکو سسٹم (never “ماحولیاتی نظام”, which reads as ecology) |
| positioning (where a product sits among others) | پوزیشننگ (never “مقام”, which is a template's site) |
| greenfield, brownfield | گرین فیلڈ، براؤن فیلڈ |
| field, problem domain (the subject a tool works on) | میدان (a problem domain: “مسئلے کا میدان”; a schema field stays “فیلڈ”) |
| department (of a company) | ڈیپارٹمنٹ |
| fleet (of servers or machines) | بیڑا (“سروروں کا بیڑا”; never “فلیٹ”, which reads as an apartment) |
| embedding (a vector embedding) | ایمبیڈنگ |
| routing, a route, to route | راؤٹنگ، راؤٹ، راؤٹ کرنا (never “روٹنگ”: “روٹ” is a root) |
| environment variable | “ماحول کا متغیر”, plural “ماحول کے متغیرات” (never “ماحولیاتی متغیر”, which reads as ecological) |
| parent (of a directory, a boundary, a template, a stack or a process) | پیرنٹ: “پیرنٹ ڈائریکٹری”, “نیسٹڈ اسٹیک کا پیرنٹ”; never “والد” |
| to infer, inference (what a tool or the compiler infers) | اندازہ لگانا، اندازہ: “ہدف کا اندازہ”; never “استنباط”, a juristic term |

## Tables

- A table row is قطار and a column is “کالم”. A line of text or code is “لائن”, never “قطار”.
- A table keeps its columns in the source's order: the page lays the table out from right to left.
- A cell's text keeps a space before the `|` that closes the cell: a `|` never follows an Urdu letter directly.

## Markdown

- A segment keeps every line of its source, each on its own line, exactly where the source breaks it. A hard line break stays a line break.
- Lines of a plain paragraph that the source merely wraps (no Markdown marker) may be joined into one line. The rule above applies to lines that start with a marker.
- A line that starts with a Markdown marker (`>`, `-`, `|`, a number) stays its own line and keeps that marker. A quoted message over several lines keeps each line with its leading `>`; joining the lines into one sentence is a defect, because the page then shows the markers as text.
- A link's target, the part in parentheses after the link text, stays exactly as the source writes it, its `#` anchor included: only the link text is translated.

## Recurring terms

- A kept term keeps the source's number inside a compound too, a hyphenated one included: “Component کے انسٹینس” for Component instances, “Feature بائنڈنگ” for Feature binding, “Feature کے ٹائپ” for Feature types, “بین Recipe” for cross-Recipe and “بین Component دوبارہ استعمال” for cross-Component reuse. “Features بائنڈنگ” is only for Features bindings.
- The four domains are always translated, with the English in parentheses at a page's first occurrence, as in “ڈویلپر (Developer)”:
  - Developer: ڈویلپر
  - Platform Architect: پلیٹ فارم آرکیٹیکٹ (the Architect alone, and the architect role: آرکیٹیکٹ)
  - Platform Ops: پلیٹ فارم آپس
  - Platform Operator: پلیٹ فارم آپریٹر
- Domain, said of the four domains and of Domain 1 to 4, is شعبہ: “شعبہ 2”, “چار شعبے”. Domain-specific, and domain intelligence, the knowledge of one field, take خصوصی: “خصوصی منطق”, “خصوصی ذہانت”. A DNS domain or sub-domain is “ڈومین”. A problem domain or a field, the subject a tool works on, is “میدان” (“مسئلے کا ایک مختلف میدان”), and a department of a company is “ڈیپارٹمنٹ”: “الگ الگ ڈیپارٹمنٹ”, never “شعبہ جات”. None of these words stands for another.
- The named mechanisms are translated, with the English in parentheses at a page's first occurrence:
  - Ghost Infrastructure: بھوتیا انفراسٹرکچر
  - Loud Guardrails: بلند آہنگ گارڈ ریل
  - String Pipe: اسٹرنگ پائپ
  - Parameter Hoisting: پیرامیٹر کی بالائی منتقلی
  - Naked Base: برہنہ بیس
  - Flavored Edges: ذائقہ دار ایج
  - Enterprise Exception: انٹرپرائز استثنا
  - Zero-Port: صفر پورٹ
  - Injection Contract: انجیکشن کا معاہدہ
  - Separation of Concerns: ذمہ داریوں کی علیحدگی
  - Cascading Annotations: تہ در تہ اینوٹیشن
  - Semantic Wiring: معنوی وائرنگ
  - Late Binding: تاخیری بائنڈنگ
  - Control Inversion: کنٹرول کی معکوسیت
  - Dependency Inversion: انحصار کی معکوسیت
  - AOT Purity: AOT خالص پن
  - Physical Reality: طبعی حقیقت
  - Resource Generation, the FeatureRecipe section: ریسورس جنریشن
  - Conway's Law: کونوے کا قانون
  - Two-Part Plugin Principle: دو حصوں والا Plugin اصول (the glossary term Plugin in Latin letters)
- The named mechanisms are translated in a heading and in an emphasised phrase too. The 5-Tier Onion Model is “5 پرتوں والا پیاز ماڈل (5-Tier Onion Model)” at a page's first occurrence, with Western digits, and a tier of it is “پرت 3”.
- Loud Guardrails is بلند آہنگ گارڈ ریل only where the source says Loud; a plain guardrail is “گارڈ ریل”.
- Ops outside the Platform Ops domain: bare Ops is “آپس”, an Ops team “آپس ٹیم”, an Ops engineer “آپس انجینئر” (a person on the Platform Ops team is “پلیٹ فارم آپس انجینئر”) and an Ops Recipe “آپس Recipe”. Operational is “آپریشنل”.
- An operator, a person, is “آپریٹر”, and an operator in programming is آپریٹر too, as in English; a Kubernetes operator is Operator, in Latin letters, and a controller that is not an Operator is “کنٹرولر”.
- To pipe, the String Pipe's verb, is “پائپ کرنا”, and a pipe is “پائپ”.
- To inject and injection, said of a prompt or of what the compiler never adds, are انجیکٹ کرنا and “انجیکشن”: “کچھ بھی انجیکٹ نہیں کیا جاتا”, prompt injection “پرامپٹ انجیکشن”. `inject` in inline code stays as written, and the inject pipe keeps inject in Latin letters, as listed under English terms kept as they are.
- A contract, a schema or API contract, is “معاہدہ”: a typed contract is “ٹائپ شدہ معاہدہ” and a typed parameter is “ٹائپ شدہ پیرامیٹر”.
- `agnostic to` is the qualifier above. X-agnostic is X followed by “سے غیر وابستہ”, as in provider-agnostic “فراہم کنندہ سے غیر وابستہ”; agnostic with no object is “غیر وابستہ”, and never gains an object the source does not name.
- A heading on an error or warnings page, and the text of every link to such a heading, is the English name first, then the Urdu in parentheses: “The provider does not support omits (فراہم کنندہ omits کو سپورٹ نہیں کرتا)”. One link text per target. The English keeps its inline code, and a capitalized glossary term inside the Urdu in parentheses stays in Latin letters, as anywhere else. The Urdu gloss writes every key, field and file the English names in plain text (aggregates, components, value:, from:, in:, function:) in Latin letters as the source writes it, never as an Urdu paraphrase of that key.
- Every heading on a page under language-reference/errors/ (fatal halts, warnings, sentinels and the error-translation page), its page title and its section headings included, is the English name first and the Urdu in parentheses: “When building the topology (ٹوپولوجی بلڈ کرتے وقت)”, “Error translation discipline (خرابی کے ترجمے کا ضابطہ)”. The Urdu gloss repeats every key the English writes in inline code, in Latin letters without the backticks: “`valuesMapping` requires `source` (valuesMapping کے لیے source لازمی ہے)”.
- A heading on an error page and every quotation of it, in a link, a list of headings or a sentence of another page, carry the same Urdu character for character: a quotation copies each heading's Urdu as the heading writes it, and a link never translates a heading anew. A link that differs from its heading by one letter or one mark is a defect.
- A link text is the target heading's own translation. A link from any page to a heading that is not on an error page, and a link from one page to another page or an example, uses the Urdu alone, also in an example README: its text is the target's translated title, never the English title. A command (`aggrega serve`) and a product name (Claude Desktop) in a link text stay as written. The English-first form belongs only to a heading on an error or warnings page and to the links to it; every other link text is translated, even where the source shows the heading verbatim, and also where it is a page title after a path prefix such as `arm →` (the part after the arrow).
- A link whose text is a page or heading name takes that page's Urdu title or heading exactly as this guide prescribes. A translator who cannot see that Urdu title copies the title given with the text to translate and never invents an Urdu name. A link text that is a file name or a path (`well-known-annotations.md`, `../templates/rendered-resource-names.md`) is not a title and stays as the source writes it.
- A label an editor or a client shows on screen (a setting's name, a button, a menu item) stays in English exactly as the screen shows it, in the source's emphasis, with any postposition after it as a word of its own: “**Settings** میں”. VS Code's Command Palette, named in prose, stays Command Palette too.
- A status label in inline code stays as it is; in plain text it is translated.
- A bold run-in label that opens a paragraph (such as the heading of a feature list) is translated like any heading, also where it names a language or a tool: its Latin words stay, and the label's own words are Urdu.
- The recurring section titles of an example README take one wording on every page: “یہ کیا دکھاتا ہے” for "What it shows" and for "What it demonstrates", “سکھانے کی ترتیب” for "the teaching order", “اسے کیسے چلائیں” for "Run it", “فائلیں” for "Files".
- The closing sections take one wording each: Where next and Where to go next are “آگے کہاں جائیں”, See also is “یہ بھی دیکھیں”, Related is “متعلقہ” and Cross-references is “باہمی حوالے”.
- A heading that opens with How over a clause is the clause with کیسے before its verb: “امپورٹ کیسے کام کرتا ہے”, “کریڈینشل کنٹینر تک کیسے پہنچتے ہیں”. How to followed by a verb is the polite imperative with کیسے: “یہ میٹرکس کیسے پڑھیں”. How a name is derived is “نام کیسے اخذ کیا جاتا ہے”.
- A heading that opens with Why is the clause with کیوں before its verb: “رواج کیوں موجود ہے”.
- A heading that opens with Where is “… کہاں سے آتا ہے” for Where X comes from, “… کہاں ہوتا ہے” for Where X is or lives, “… کہاں …” for a heading that tells where something is kept, configured, written or found: “ہر کلائنٹ اپنے سروروں کی فہرست کہاں رکھتا ہے”, and “جہاں …” for a situation or a condition: “جہاں کمپائلر تشریح نہیں کرتا”. Each verb agrees with its subject.
- What X looks like is “X کیسا دکھائی دیتا ہے”, agreeing with X. When to use X is “X کب استعمال کریں”, and When followed by a clause is “جب …”.
- The control case of an example, The control:, is “کنٹرول کیس:”. A label "The Solution:" opening a paragraph is “حل:” and "The Problem:" is “مسئلہ:”.
- The label "How to fix:" is **اسے کیسے ٹھیک کریں:** at the start of its paragraph, and the `remediation:` label inside an emitted message's translation is “اصلاح:”.
- Credential values a … holds, the recurring importer heading, is “… جو کریڈینشل قدریں رکھتا ہے”, agreeing with what holds them.
- The pillar headings Values, Infra, Provides, Uses, Locals and Parameters keep the pillar's name in Latin letters, as the source writes it.
- A glossary term that opens a heading, or the phrase after a dash, stays in Latin letters as the source writes it, as it does everywhere: “Plugin کٹ” for Plugin kits, “Provider کے لیے مخصوص اوور رائیڈ” for Provider-specific overrides, “Plugin لکھنے کا حوالہ” for Plugin authoring reference, “AI Features” for AI Features.
- The title of a schema page keeps the English order, each word translated and every kept term in Latin letters: “Aggrega کیٹلاگ (Component) اسکیما”, “Aggrega انحصار لاک فائل (Manifest) اسکیما”, “Aggrega کور (Plugin) اسکیما”, “Aggrega انفراسٹرکچر بنیاد (FeatureRecipe) اسکیما”, “Aggrega ڈویلپر ارادہ (Aggregate) اسکیما”, “Aggrega Release اسکیما”, “Aggrega ورک اسپیس کنفیگریشن اسکیما”, “Aggrega Plugin اعتماد ریکارڈ اسکیما”. No kind is added where the source has none, and the English name is never left in Latin letters.
- The title of a socket schema page, “Aggrega Wasm X Socket schema”, is “Aggrega Wasm”, the role's Urdu name, then “ساکٹ اسکیما”: “Aggrega Wasm امپورٹر ساکٹ اسکیما”, “Aggrega Wasm پارسر ساکٹ اسکیما”, “Aggrega Wasm linter ساکٹ اسکیما”, “Aggrega Wasm پالیسی ساکٹ اسکیما”, “Aggrega Wasm Provider رینڈر ساکٹ اسکیما” (Provider and Plugin, capitalized, are kept terms here too), “Aggrega Wasm FeatureRecipe پائپ لائن قدم ساکٹ اسکیما”. A mutator is “تبدیل کنندہ”. Never the English Socket nor an English role name such as Parser or Policy.
- The title of a provider page, “X Provider”, is the provider's name and Provider in Latin letters, as a proper name: “Helm Provider”, “ARM Provider”, “CloudFormation Provider”. The lowercase provider of running text and of a sentence-case heading is “فراہم کنندہ”: “helm فراہم کنندہ”.
- The title of an example built around one product's stack is the name and “اسٹیک”: “Kong اسٹیک”, “Thanos اسٹیک”. A gateway named after its product is the name and “گیٹ وے”, “Contour گیٹ وے”, and an API gateway is “API گیٹ وے”. A product whose own name holds Gateway, such as Envoy Gateway, stays as written.
- The title of an import page is what is imported, then امپورٹ کرنا: “CrewAI پراجیکٹ امپورٹ کرنا”, “Google ADK ایجنٹ امپورٹ کرنا”. Where what is imported keeps its Latin name, the product takes the possessive: “Flowise کا chatflow امپورٹ کرنا”, “Langflow کا flow امپورٹ کرنا”, “n8n کا workflow امپورٹ کرنا”.
- In example titles, one Aggregate is “ایک Aggregate”, a count of targets is “دو اہداف”, “چار اہداف”, and optional authentication is “اختیاری آتھنٹیکیشن”.
- A schema page writes its labels the same way on every page: the table header “| پراپرٹی | ٹائپ | لازمی | تفصیل |”, yes and no in the required column “ہاں” and “نہیں”, and in a description “ڈیفالٹ:”, “اجازت شدہ قدریں:”, “پیٹرن:”, “کلید:”, “مستقل:”, “کم از کم 1 اندراج” for at least 1 entry and “کم از کم 1 کیریکٹر” for at least 1 character. The key rule is “کلید: ایک یا زیادہ حروف، ہندسے، انڈر اسکور یا ہائفن۔ ڈاٹ کی اجازت نہیں۔”
- A type word written in plain text in a type column is translated the same way on every page: string “اسٹرنگ”, boolean and bool “بولین”, object “آبجیکٹ”, array “ارے”, map “میپ”, integer “عدد صحیح”, number “عدد”; "map of string or object" is “اسٹرنگ یا آبجیکٹ کا میپ”. A type written in inline code (`string[]`) stays as written.
- A type is ٹائپ and a kind is “قسم”: an entity kind is “اینٹیٹی کی قسم”, an input kind “ان پٹ کی قسم”, a plugin type, which names the kind of plugin, “پلگ ان کی قسم”, and the reach kinds none, workspace, registry and machine are “دائرۂ اثر کی اقسام”. The socket's type is “ساکٹ کا ٹائپ”.
- A plugin of one type is the type's Urdu name before پلگ ان: “فراہم کنندہ پلگ ان”, “امپورٹر پلگ ان”, “پارسر پلگ ان”, “پائپ لائن قدم پلگ ان”, and linter, governance and cli stay in Latin letters before it.
- A condition, said of what an error page or a warnings page documents (a halting condition, the condition's own sentence, the condition's short code), is شرط: “یہ شرط”, “شرط کا مختصر کوڈ”. A logical condition, as in an `if`, is شرط too.
- To declare, and a declaration, said of an entity, a Recipe, a provider or a plugin, are اعلان کرنا and “اعلان”, and declarative is اعلانیہ (“اعلانیہ ایجنٹ”). To set is “مقرر کرنا”, to define is “تعریف کرنا”, to specify is مخصوص کرنا and to announce is “بتانا”: none of them stands for declare. Imperative, set against declarative, is “امری”.
- A collision, said of two names, two files or two outputs that reach one place, is ٹکراؤ (“ناموں کا ٹکراؤ”). A merge conflict is “تنازع”, never a collision.
- A namespace is “نیم اسپیس”, never “دائرۂ کار”, which is a scope.
- An entry, a row of a list, a map, a catalog or a lockfile, is اندراج (“لاک فائل کا اندراج”), and a list is “فہرست”. An input is “ان پٹ”; the same input, said of a build that gives the same result for the same input, is “ایک ہی ان پٹ”.
- A surface, said of the set of places a command, a tool or a check reaches, is سرفیس (“ٹول کی سرفیس”). انٹرفیس is an interface and never a surface.
- A remedy, the way out an error entry names, and a fix, as a noun, are “تدارک”. A solution is “حل”.
- Overview, in a heading or a link, is “جائزہ”.
- A field name written in plain text (pluginType) stays as written inside translated error text.
- An emitted message is “جاری کردہ پیغام”.
- Published, said of a schema, a document, a name, a value, an address, an alias or a port that is made available, is شائع شدہ: “شائع شدہ اسکیما”. Never “ڈیپلائے”, which is deploying.
- A router, the Release as "the router" or a text-router, is “راؤٹر”. A prompt, what is sent to a model, and a prompt the assistant pages hand a reader to paste, is “پرامپٹ”. Never “کمانڈ” for a prompt, which is a command.
- Pipeline, in plain text, is “پائپ لائن”, also for the compiler's own pipeline and a feature-recipe pipeline: “کمپائلر کی پائپ لائن”. A CI/CD pipeline is “CI/CD پائپ لائن”. Never “پاتھ”, which is a path.
- A path, said of the route a Release takes through one provider (the Compose path, the helm path, the Kubernetes path, the synthesized helm path) or of a file path, is پاتھ: “Compose پاتھ”, “ترکیب شدہ helm پاتھ”.
- Walkthrough, said of a page that builds an example step by step, is “مرحلہ وار رہنمائی”; a link to such a page uses the page's own Urdu title. Said of what the explain output gives for one condition, it is “تفصیلی وضاحت”.
- A proxy is پراکسی and an agent is “ایجنٹ”, so the two never share a word. An SSH agent stays as written.
- To wire and wiring are وائر کرنا and “وائرنگ”; to bind and binding are بائنڈ کرنا and “بائنڈنگ”; to connect and a connection, for a client reaching a server and for a connection between two nodes of a Release, are کنیکٹ کرنا and “کنکشن”; to attach and an attachment are منسلک کرنا and “منسلکہ”: the four never share a word. A plugin's wire types and encodings stay wire, in Latin letters.
- An attachment, the entity a Release or an Aggregate attaches and the act of attaching it, is منسلکہ: “Feature منسلکہ”, “منسلکے کا نام”, “گورننس منسلکہ”. Attached is منسلک: “نوڈ سے منسلک Feature”. The component a FeatureRecipe attachment is attached to is “وصول کنندہ جزو”, never “ہوسٹ”, which is the Wasm host.
- Physical, said of infrastructure, resources and sizing, is “طبعی”, as in “طبعی انفراسٹرکچر”; the pair physical and logical is طبعی and “منطقی”.
- A graph is گراف: the IR graph is “IR گراف”. Never “اسکیما”, which is a schema.
- Opaque, said of a body, a patch target, metadata or a map the compiler does not read, is غیر شفاف: “غیر شفاف باڈی”, “غیر شفاف میٹا ڈیٹا”.
- A pillar, said of the `values`, `infra`, `parameters` and `provides` pillars of a document, is ستون: “`provides:` ستون”. Never “کالم”, which is a table column.
- A scalar, said of a single value, is اسکیلر: “غیر شفاف اسکیلروں کا میپ”. A YAML block scalar is “بلاک اسکیلر” only where the source names the YAML construct.
- A patch, said of a JSON-Patch operation, a patch target or the pipeline patch model, is پیچ: “پیچ کا ہدف”, “پیچ لاگو کرنا”. A patch release is “پیچ ریلیز”.
- Hydration, said of the inject pipe, is ہائیڈریشن (“inject کی ہائیڈریشن”). بھرنا is only the fill of a slot, so it never stands for hydration.
- To stamp, said of what the host or a guest puts on an output (a label, an annotation, provenance), is مہر لگانا: “لیبل کے طور پر مہر لگاتا ہے”.
- An advisory, said of the findings a build raises without halting, is “مشورہ”, and the adjective is “مشاورتی”. Never “انتباہ” for an advisory, which is a warning.
- A limit, a resource limit (a CPU limit, a memory limit) or any other (a concurrency limit, a rate limit, a budget limit), is “لمٹ”, and a cap, a ceiling on a count, a size or a number of results, is بالائی حد (“سائز کی بالائی حد”). Scope is “دائرۂ کار”. A name inside inline code stays as written.
- A boundary of a Release (a boundary attachment, a boundary annotation, a boundary path, a cross-boundary reference, a stack's or a template's boundary, and the word boundary in prose about a Release's `boundaries`) is “باؤنڈری”. A boundary in the general sense (an ahead-of-time, trust, security, ABI or domain boundary) is حد: “اعتماد کی حد”, “ABI کی حد”, “پیشگی کمپائلیشن (ahead-of-time) کی حد”. “باؤنڈری”, the bare “حد”, “لمٹ”, “بالائی حد” and “دائرۂ کار” never stand for one another, and the field name `boundaries` is a code span that stays as written. The spelled-out ahead-of-time is “پیشگی”.
- A lowercase release, aggregate or recipe that names a Release, an Aggregate or a Recipe entity (the release resolves to, a release file, `--release <release>`, a sub-aggregate, a Docker Compose recipe, the `aws-rds` recipe) is written as the entity's name in Latin letters, Release, Aggregate or Recipe (“ذیلی Aggregate”, “Docker Compose کی Recipe”, “`aws-rds` Recipe”). ریلیز is only a release of the product, such as the compiler's.
- A lowercase plural of an entity name keeps its number: releases is Releases, and three releases is “تین Releases”.
- A plural kept term stays plural wherever the source writes it, also when two are joined: “Components اور Features”.
- Lowercase component, feature, workload, manifest, plugin, provider and operator are ordinary words, translated as the vocabulary gives them, also beside a kept term and inside a compound (“ورک لوڈ کی ترکیب” for workload synthesis). A provider-native manifest is “فراہم کنندہ کا نیٹیو مینی فیسٹ”, never “میٹا ڈیٹا”.
- A slot, said of an attachment slot or a slot a Component declares, is سلاٹ: “منسلکہ سلاٹ”. A socket stays “ساکٹ”.
- An instance, said of an instance name, a Component instance, a database instance, a virtual machine instance or a service instance, is انسٹینس: “انسٹینس کا نام”. Never “کاپی” nor “نقل”, which are a copy.
- A stack, a search stack, a CloudFormation stack or a Docker Compose stack, is اسٹیک: “Compose اسٹیک”. Never “پیکیج”, which is a package.
- A pass, said of one run through a check or a build, is دور: “ایک ہی دور میں”.
- Mapping, a Manifest mapping or a values mapping, is میپنگ: never “بائنڈنگ”, which is binding, nor “مطابقت”, which is matching.
- To resolve and resolution, said of dependencies, references, a Release or a catalog, are متعین کرنا and “تعین”: “انحصارات کا تعین”, “Release متعین کرنا”, “متعین حوالہ”. To parse is “پارس کرنا”, as in “YAML پارسنگ”, and to evaluate is “ایویلیوایٹ کرنا”: the three never share a word. To derive is اخذ کرنا (“اخذ شدہ شناخت کنندہ”, “اخذ شدہ IR نوڈ”), never “متعین کرنا” nor a word for inheriting.
- Configuration, a configuration file or the workspace configuration, is “کنفیگریشن”, and configured is “کنفیگر شدہ”. A setting is “سیٹنگ”, and to seed or to initialise, as `aggrega config init` does, is “انیشیلائز کرنا”.
- A marker in any sense (a deprecation marker, a withdrawal marker, a marker file, the literal marker `schema: inherited`, a root marker) is نشان: “متروک ہونے کا نشان”. فلیگ is only a flag and سگنل is only a signal, so neither is ever a marker. A label is “لیبل”, never “ٹیگ”, and markings are “نشان دہی”.
- An exit code is ایگزٹ کوڈ and an exit status is “ایگزٹ اسٹیٹس”: the two stay apart on every page. Exits non-zero is “صفر کے سوا کسی ایگزٹ کوڈ کے ساتھ ختم ہوتا ہے”.
- The plugin trust record is اعتماد کا ریکارڈ (“پلگ ان کے اعتماد کا ریکارڈ”), and a lockfile is “لاک فائل”.
- A gate, a check that halts a build (the publish gate, a verdict-role plugin), is “گیٹ”, and the publish gate is “اشاعت کا گیٹ”. A gateway, an AI gateway or an API gateway, is “گیٹ وے”. The two never share a word. A verdict is “فیصلہ”.
- The Wasm host is ہوسٹ and the Wasm guest is “گیسٹ”, in the singular and the plural: “گیسٹ ماڈیول”. Never “مہمان” nor “میزبان”.
- Provenance, said of where a value, a label, a file or a key came from, is ماخذ (“ماخذ کا لیبل”, “`publishedAt` کا ماخذ”). Never “سورس”, which is a source.
- A source in the sense of an input artifact or text (a Recipe's source, a fetched or Bicep source, an importer's source and source node, a source chart, source text and a source line, source control) is “سورس”. Where source means where something comes from (a data, credential, inject, event or certificate source, a single source of a vocabulary), it is “ذریعہ”, and source of truth is “سچائی کا ذریعہ”. The source end of an edge, a path or a connection is “ابتدائی سرا”.
- The head of a printed diagnostic, the bracketed part that carries the category and the short code, is سرنامہ (“ڈائیگناسٹک کا سرنامہ”). An HTTP header or a header of a file is “ہیڈر”. The two never share a word.
- A finding, what a check or a build reports, is “مشاہدہ”, never “نوٹ” or “تبصرہ”.
- A cascade, said of a layered lookup (the plugin cascade, the catalog cascade, the configuration cascade), is تہ در تہ ترتیب: “پلگ ان کی تہ در تہ ترتیب”. Cascading Annotations stays as pinned above.
- A template, a Go template or a values template, is ٹیمپلیٹ: “`values` ٹیمپلیٹ”. A template context is “ٹیمپلیٹ کا سیاق”.
- Structured, said of a tree, an object, a map or a value, is منظم: “منظم آبجیکٹ”. Structural, as in a structural schema, is “ساختی”.
- Sourced, said of an input kind, an input mode, a path or a template, is سورس پر مبنی: “سورس پر مبنی موڈ”, “سورس پر مبنی Recipe”, in a title and in the name of a mode too. The synthesized input kind, and a synthesized harness, Aggregate or Release that Aggrega builds itself, are “ترکیب شدہ”.
- A kit, said of the plugin development kit and of a language's kit, is “کٹ”; the whole name is “پلگ ان ڈویلپمنٹ کٹ”: “Go کٹ کی مثال”.
- An export, said of a plugin's ABI export, is ایکسپورٹ: “ایکسپورٹ کا نام”. To emit is “جاری کرنا”, so جاری never stands for an ABI export.
- A controller, said of an ingress controller, a gateway controller or any process that reconciles a resource and is not a Kubernetes Operator, is کنٹرولر: “Ingress کنٹرولر”.
- A hyphen, said of the character, is “ہائفن”; an underscore is “انڈر اسکور”, a dot is ڈاٹ and a slash is “سلیش”.
- A selector is “سلیکٹر”, never “آپشن”, which is an option.
- A sandbox is سینڈ باکس in every phrase. An air-gapped machine is “نیٹ ورک سے منقطع مشین”.
- Cognitive, said of cognitive logic, cognitive load, a cognitive intent or a cognitive identity, is ادراکی: “ادراکی منطق”, “ادراکی بوجھ”. A mental model is “ذہنی ماڈل”.
- A primitive (a cloud primitive, a structural primitive, an operational primitive) is “پریمیٹو”. Never “انفراسٹرکچر”, which is infrastructure.
- To interpolate and interpolation, said of values placed into a template or a string, are انٹرپولیٹ کرنا and “انٹرپولیشن”: “Terraform کی انٹرپولیشن اسٹرنگ”. Never “انجیکٹ”, which is to inject.
- Core, said of the compiler's core, is کور (“کمپائلر کا کور”), and the core compiler is “کور کمپائلر”. A core importer, one the compiler itself ships, is “کور امپورٹر”.
- An importer, said of an importer plugin, is امپورٹر (“MCP امپورٹر”, “امپورٹر پلگ ان”), as a parser is “پارسر”. An import, the act, is “امپورٹ”, and to import is “امپورٹ کرنا”.
- A draft, as a noun (what an import writes), is “مسودہ”, and to draft is مسودہ بنانا: “Release کا مسودہ”, “مسودے میں لکھا گیا Component”.
- A store that holds data is “اسٹور”: a datastore is “ڈیٹا اسٹور”, a vector store “ویکٹر اسٹور” and a credential store “کریڈینشل اسٹور”. A database is ڈیٹا بیس and a repository is “ریپوزیٹری”, so neither is a store.
- A leaf, said of the end value of a dotted path in a payload or a schema, is لیف (“حساس لیف”, “لیف پاتھ”). Never “پتا”.
- Sensitive, said of a value, a leaf or a slot a declaration marks, is حساس (“حساس قرار دی گئی قدر”, “حساسیت”).
- Verbatim is لفظ بہ لفظ (“گیسٹ کو لفظ بہ لفظ بھیجا جاتا ہے”); as written is “جیسا لکھا ہے”, and exact is “درست”. The three never share a rendering.
- A contributor is “معاون” (“دو معاون”). A contribution, the noun, is “شراکت”, and to contribute to something is “حصہ ڈالنا”. To contribute a thing, where a module, a Feature or a step supplies a component, files or units, is شامل کرنا with the thing as its object: “امپورٹ کیا گیا ماڈیول جو جزو شامل کرتا ہے”, never “جس جزو میں حصہ ڈالتا ہے”, which says the module adds to the component.
- A crossing, said of one render call a node makes across the socket (a source render, a workload synthesis, an artifacts placement), is “ساکٹ کے پار کال”.
- Fixed, said of an order or a set, is “مقررہ”: “مقررہ ترتیب”. Deterministic is ڈیٹرمنسٹک (“ڈیٹرمنسٹک آؤٹ پٹ”, “ڈیٹرمنسٹک طور پر”), never fixed.
- A claim, the noun, said of what a provider or a plugin declares about what it supports or serves, is دعویٰ: “سپورٹ کا دعویٰ”. To claim, said of an input kind or a render path, is “دعویٰ کرنا”.
- A well-known annotation, said of the platform-native `aggrega.ai/` keys a provider reads, is “معروف اینوٹیشن”.
- A posture, said of a single authoring mode or of opaque metadata, is “موقف”. A site, where a template is evaluated (a template site, an evaluation site), is مقام: “ٹیمپلیٹ کا مقام”.
- To supply and supplied, said of what a Release, a lockfile or a file provides, is مہیا کرنا: “جو Release مہیا کرتی ہے”. Never “فراہم کرنا”, which would read as a provider's act.
- Explicit, said of an explicit `null`, a binding or a capability, is “صریح”; a clear error or diagnostic, meaning one that names what to fix, is “واضح”. The two never share a word.
- A consumer in the Aggrega sense (a component or a Recipe that reads what a producer publishes) is کنزیومر and a producer is “پروڈیوسر”; a consuming component is “کنزیومر جزو” and the consumer's side is “کنزیومر کی جانب”. Never “صارف”, which is a user.
- The base layer is written with بنیاد: a base Recipe is “بنیادی Recipe”, base rendering is “بنیادی رینڈرنگ”, the base component an attachment modifies is “بنیادی جزو” and Infrastructure Base is “انفراسٹرکچر بنیاد”. The base an entity extends is بیس (“بیس Component”, “بیس Release”), as are a base file, a base URL and the pinned برہنہ بیس for Naked Base.
- A Release or a Manifest built on another, extending it, is “کی توسیع کرتا ہے”, agreeing with its subject: “وہ Release جو کسی دوسری Release کی توسیع کرتی ہے”. Never “بلڈ” for it.
- Legacy, said of a chart or a format, is “پرانا”: “پرانا chart”. Never “ریلیز”, which is only a release of the product.
- Execution, said of running a step, a pipeline or a model, is چلانا: “مرحلہ وار چلانے کی پائپ لائن”, “چلانے کا دائرۂ کار”. Never “تعمیل” nor “عمل درآمد”.
- A chain, the noun (an extends chain, a chain of errors), is زنجیر: “چکر دار extends زنجیر”. To chain (a pipeline chains plugins, a certificate chains to a trust root) is “زنجیر میں جوڑنا”.
- A cycle, a loop in a graph or in YAML anchors, is “چکر”; a cyclic chain is “چکر دار زنجیر”.
- A root of a directory tree or of a render context (a workspace, project, output, bundle or cache root, a template-context root such as `.context`, `.values` or `.workload`, the root of an extends chain, a document root) is روٹ: “ورک اسپیس کا روٹ”. A trust root is “اعتماد کی جڑ”. A route, of a model or a gateway, is “راؤٹ”, so it never shares the root's word.
- A bridge is بریج in every sense: the schema bridge is “اسکیما بریج”. Never “پل”.
- To realize, said of a FeatureRecipe that turns an attachment or a Feature into concrete resources, is “عملی شکل دینا”, and realization is “عملی شکل”. Never “امپلیمنٹ کرنا”, which is to implement. `realization` in inline code stays as written.
- A guard stays guard in Latin letters, as predicate, assertion and closure do. A gate is گیٹ and a guardrail is “گارڈ ریل”.
- Load-bearing, said of a distinction, a split or an order, is “اہم”; never “بوجھ اٹھانے والا” nor “ساختی طور پر اہم”.
- In a Release's terms is “Release کی اصطلاح میں”.
- A closing colon, where a sentence introduces a code block, a list or a table, stays directly after the last Urdu word: “درج ذیل کمانڈ چلائیں:”.
- The words kept in Latin letters (pull, push, sync, lint, linter, sentinel, chart, shell, sidecar, vendored and the rest) are listed under English terms kept as they are, with how they stand as verbs.
- A pronoun that stands for things in the plural (tools, clients, Recipes, plugins) is “وہ”, “یہ” or “جو”, in the oblique “ان” and “جن”: “ان کی قدریں”, “جن میں سے ایک”. Its verb is the plural of the things' gender: “یہ فائلیں بنتی ہیں”.
- Semantic, in every phrase, is معنوی: “معنوی لیبل”, “معنوی کیش”, “معنوی وائرنگ”. Never “سیمینٹک” nor “مفہومی”.
- Security, in every phrase, is سیکیورٹی: “سیکیورٹی پراکسی”, “سیکیورٹی پالیسی”. Never “تحفظ” for it.
- A policy is پالیسی in every phrase and a policy engine is “پالیسی انجن”. Never “اصول”, which reads as a principle.
- A standard, the noun for a published norm (Kubernetes standards, industry standards), is “معیار”; standard as an adjective, and in standard input, is “اسٹینڈرڈ”. “قدر” is only a value.
- A team is ٹیم and a group is “گروپ”: never “جماعت” nor “دستہ” for either.
- A goal or an objective, what someone sets out to achieve, is “مقصد”. “ہدف” is only a target.
- Hardcoded is ہارڈ کوڈڈ in every use, before a noun too: “ہارڈ کوڈڈ انفراسٹرکچر انحصار”. Hardcoding, the act, is “ہارڈ کوڈ کرنا”.
- Governed is “گورننس کے تحت”: “گورننس کے تحت انتخاب”. Never “کنٹرول شدہ”, which is controlled.
- A capability, as in capability-agnostic, is صلاحیت: “صلاحیت سے غیر وابستہ”. A capacity, as in Abstract Capacity, is “گنجائش”. The two never share a word.
- To translate one format or source into another, as a compiler or a tool does, is “تبدیل کرنا”, and a translator, the compiler or tool that does it, is “تبدیل کرنے والا”. “ترجمہ” and “مترجم” are only translation between languages.
- To express a rule or a constraint is “لکھنا” or “بیان کرنا”: never “شائع کرنا”, which is to publish.
- To carry, said of a file, a line, a block, a leaf, a message, a package, a label, a locator or a delivery key that holds something, is “رکھنا”, as the Vocabulary gives it. Never “لے جانا”.
- Absolute, said of a path, is مطلق (“مطلق پاتھ”), set against “نسبتی”. Never “ایبسولیوٹ”.
- Exact, said of a version, a pin or a match, is قطعی (“قطعی ورژن”): “درست” means correct.
- Otherwise is “بصورت دیگر”, never “نہیں تو”. Already is “پہلے سے”, in that one wording.
- A number and a version take their postposition as a word of their own, and the noun they count or name sets the agreement: “پرت 3 میں”, “ورژن 2.0 کی ریلیز”, “`1.0.0` کے ساتھ”, “2020-12 کا اسکیما”, “قدم 4 میں”. A file name or path is the same: “plugin.md میں”.
- “Written against X”, said of a Recipe or a template that follows a base, is “X کی بنیاد پر لکھا گیا”: never “کے خلاف”, which means opposed to.
- A key or a field named in plain text (name, email, url) stays in Latin letters wherever it stands, not only inside error text.
- A quoted English message stays as the source writes it, with no Urdu rendering added after it unless the source gives one. A gloss never drops the backticks of a code span.
- Where the source puts a named mechanism in parentheses after another, the Urdu keeps both: the first name, then one pair of parentheses holding its English, ؛, the Urdu of the second, ، and its English: “تاخیری بائنڈنگ (Late Binding؛ انحصار کی معکوسیت، Dependency Inversion)”. A name alone in the source's parentheses takes its Urdu, ، and its English: “(تاخیری بائنڈنگ، Late Binding)”. A parenthetical that is not a named mechanism has no English: “AOT خالص پن (AOT Purity؛ لائیو کلاؤڈ سے کچھ نہیں لایا جاتا)”.
- Content, the noun, is “مواد”, the word the qualifier content-neutral has too, and content-addressed is “مواد پر مبنی پتے والا”. Never “کانٹینٹ”.
- State, said of what a system holds or a tool reconciles, is اسٹیٹ: “سرور اسٹیٹ”, “مطلوبہ اسٹیٹ”. To reconcile is “ری کنسائل کرنا”, and to converge on a state is “مطلوبہ اسٹیٹ تک لانا”.
- Version and release: ورژن is the version label of anything (a package, a Component, a schema, an executable, a Recipe, the `version` key, a version contract, a version bump); ریلیز is a published release of the product, the thing downloaded and installed: “تازہ ترین ریلیز”. The label of a release reads “جس ریلیز سے آیا، اس کا ورژن”.
- Restricted, said of data or access, is “پابندیوں والا”; “محدود” is limited. Dedicated is “علیحدہ”, never “وقف”.
- power, Kiro's installable unit, stays power in Latin letters, with its postposition after it: “power کا”.
- `escape hatch`, “ہنگامی راستہ”, is a way out the author takes on purpose, never a fault state.
- A domain name or a named mechanism takes its English in parentheses at its first occurrence in the text you are given at one time, whether that text is a whole page, only one later part of it or a single heading: treat the part as if it opened its page. A heading given alone that names a mechanism carries its English: “2. حقیقی کنٹرول کی معکوسیت (Control Inversion) اور معنوی وائرنگ (Semantic Wiring)”. A later part of the same page repeats the English once, at its own first occurrence.
- A link text, or a heading of another page quoted in running text, whose Urdu you are not given is translated like a heading, by the Vocabulary and these terms, never left in English: “Status of the Language” is “زبان کی صورت حال”. Where the Urdu title is given with the text, copy it exactly. Only a heading on an error or warnings page, and the links to it, keep the English first; a command and a file name or path stay as written.
- A line that is a bold run-in label, or starts with one (**The Solution:**, **Architectural Note:**), stays on its own line where the source starts a new line, and is never joined to the line before or after it.
- A thing that is singular (the compiler, Aggrega, a plugin, an entity, a configuration, a consumer component, a system) is “یہ” or “وہ”, in the oblique “اس”, and its verb takes the thing's gender in the singular: “یہ چلتا ہے”, “وہ بنتی ہے”. A role or a team of persons takes the respectful plural: “وہ لکھتے ہیں”.
- Against, said of evaluating, validating, matching or running something on a target, is “کے مطابق” or “پر”: “لیبلوں کے مطابق ایویلیوایٹ کرتا ہے”, “گراف پر چلاتا ہے”. Never “کے خلاف”, which means opposed to.
- Material, said of secret content (secret material, a value that must not be fetched), is “سیکرٹ ڈیٹا”: never “جزو”, which is a component, nor “اصل قدر”.
- To fetch is لانا (“کیش میں لاتا ہے”), never “فیچ کرنا”. Dynamic is ڈائنامک (“ڈائنامک طور پر”), never “متحرک”. Topological is “ٹوپولوجیکل”. Architecture is “آرکیٹیکچر”, never “فن تعمیر”. Type safety is “ٹائپ کی حفاظت”, never “ٹائپ سیکیورٹی”. Explicitly is “صراحتاً”, never “واضح طور پر”.
- The governance socket and a governance role are “گورننس ساکٹ” and “گورننس کردار”; only the plugin type before پلگ ان stays in Latin letters, “governance پلگ ان”. A verdict role is “فیصلے کا کردار” and “فیصلے کے کردار میں”, in that one wording. The Static Analyzer is “اسٹیٹک تجزیہ کار”, and static analysis is “اسٹیٹک تجزیہ”.
- A kind always takes the possessive before قسم: “اینٹیٹی کی قسم”, “Workload کی قسم”, “ان پٹ کی قسم”, never a bare “اینٹیٹی قسم” nor “Workload قسم”.
- To resolve X into Y is “X کو Y میں متعین کرنا”, a conversion, and never a range with “سے … تک”. To bridge, as a verb, is “ربط قائم کرنا”, never “پل بنانا”.
- A code span or a Latin token whose gender this guide does not give takes the gender of the Urdu noun for what it is: a file name is feminine like فائل (“`plugin.md` بدل گئی”), a command is feminine like کمانڈ (“`aggrega build` ناکام ہوتی ہے”), a YAML key is feminine like کلید (“`name` کلید”), and a flag, a path, a field or a value of uncertain kind is masculine (“`/mcp` پر”, “`core/datastore/postgres` کا ڈیٹا اسٹور”). A token that ends in a symbol or a punctuation mark (`~/…`, `${userHome}`, `+`) is followed by an Urdu noun that carries the postposition: “`${userHome}` کی قدر”, “`+` کا نشان”.
- A thing is never “کون” nor “کس”, which ask about persons, and two or more things are never “کوئی” in the sense of someone: a flag, a line, a row, an entity, a configuration, a provider, a page, a grid, a FeatureRecipe are “یہ”, “وہ”, “جو” and “جس”: “وہ لیبل جس کا یہ اعلان کرتا ہے”, “ان میں سے `--answers`”, “جسے کال کیا جا رہا ہے”, “نہ کمپائلر اور نہ فراہم کنندہ”.
- A product or a name read as a word takes its postposition as a word of its own, and the noun it stands beside sets the agreement: “OpenAI کا ماڈل”, “Langflow کا flow”, “crew کی ترتیب”, “Draft entity کا بٹن”, “**Add folder to this window…** کا آپشن”.
- To weigh a candidate or a resource against the catalog, said of what an importer does, is “ملا کر دیکھنا”: “کیٹلاگ کے ساتھ ہر ریسورس ملا کر دیکھتا ہے”. Never “وزن کرنا” nor “غور کرنا”. Against, said of evaluating or validating, stays “کے مطابق” as above.
- Carried, said of what an import brings from its source into a draft (a value not carried, a function's code not carried), is “لانا”: “مسودے میں نہیں لایا جاتا”. رکھنا is only to hold, as the Vocabulary gives it.
- To expose, said of a parameter or a variation point a Release may fill, is “ظاہر کرنا” and exposed is “ظاہر کیا گیا”. Never “شائع کرنا” nor “شائع شدہ”, which are publish and published.
- A reply a server or a provider sends to a request, an HTTP reply, is “ریسپانس”, as response is: “Dify کے ریسپانس کا پیغام”. جواب is the answer to a question, as in an answers file. Returns, said of a command that has finished waiting, is “واپس آتا ہے”, never “لوٹا دیتا ہے”.
- An environment is ماحول in every phrase, never “انوائرمنٹ”; an application, and an app, is “ایپلیکیشن”, never “ایپ”; a page is صفحہ also in home page, “مرکزی صفحہ”, never “پیج”; a panel is پینل in Urdu letters, never the Latin panel, and a component of another product (a Langflow component) is “جزو”, never “کمپوننٹ”.
- Architectural is “آرکیٹیکچرل”, never “تعمیراتی”: “آرکیٹیکچرل انویریئنٹ”.
- A bundle of files that a library entry pulls in is “بنڈل”, never “مجموعہ”.
- A count of kinds keeps the possessive before قسم too: “ان پٹ کی تین اقسام”, never “تین قسم کے ان پٹ” nor “ان پٹ اقسام”.
- Meanwhile is “اس دوران”, never “اس کے اندر”, which reads as inside it.
- Never a doubled “کر کر کے” for by doing or additively: “ری اسٹارٹ کر کے”, “اضافے کے ذریعے”.
- A sentence of the form returns once A, B and C keeps all the conditions in one clause before the verb: “A ہونے، B ختم ہونے اور C شروع ہونے کے بعد واپس آتا ہے”, never the conditions split into clauses after the verb.
- A subject that is the thing a sentence is about is named, never left as a bare “ہر ایک”: "each one runs the binary", said of frontends, is “ہر فرنٹ اینڈ بائنری چلاتا ہے”.
- A link keeps its text as the translation of the source's link text, in the same place in the sentence, with the target unchanged: a translation never moves the link outside the phrase it wraps and never invents a new link text.
- The English in parentheses at a named mechanism's first occurrence applies in a bold run-in label too: “**برہنہ بیس (Naked Base):**”.
- An answer, the reply a server, a tool or a model gives to what it was asked, is جواب: “سرور کا جواب”, “ٹول کا جواب”, “ماڈل کا جواب مکمل ہونے پر”. Never ریسپانس for it, which stays the word for a response, the HTTP response a server or a gateway sends: “ریسپانس میں گیٹ وے کے اپنے ہیڈر ہوتے ہیں”.
- Recorded is “ریکارڈ کیا گیا” (“ریکارڈ کیا جاتا ہے”), never “قلم بند”.
- A summary is “خلاصہ”, never “لب لباب”.
- The caller, the program that calls a tool or a server, is “کال کرنے والا” (“کال کرنے والا پروگرام”), never “کالر”, which reads as a collar.
- A reading, a read operation, is “پڑھنا”, and reading a value is “قدر پڑھنا”: “فائل پڑھنا”, “پڑھنے کی درخواست”. Never “معلومات”, which is information.
- To ask is “پوچھنا”, and a query is “کوئری”: “کوئری کے نتائج”. To ask for a thing, to request it, is “مانگنا”: “کنٹینر مانگیں”, never “کنٹینر سے پوچھیں”, which asks the container a question.
- A postposition after an Urdu word is a word of its own too, also after a loanword: “کلید کی”, “سیٹنگ میں”, “ٹری کا”, “کے لیے”, never written as one word with it. The possessive pronouns are two words: “اس کا”, “ان کی”.
- An Urdu ending (the plural “یں”, the oblique “وں”) joins its word and is never set apart by a space: “کالوں کا”, never “کال وں کا”. A Latin term or a code span takes no Urdu ending at all; the postposition alone follows it: “Manifest کا”, “`candidates` کی”, “`source:` کا”.
- After a link, the postposition follows the closing parenthesis as a word of its own, “[زبان کی صورت حال](x.md) میں”, and an Urdu ending is never joined to the link. Where the link needs an oblique form, an Urdu noun follows it and carries the form: “[زبان کی صورت حال](x.md) کے صفحے پر”.
- Coordinates, said of positions in a layout or on a canvas, is “محددات”: “نوڈ کے محددات”.
- Well-formed, said of a file or a value whose structure is valid, is “صحیح ساخت والا”: “صحیح ساخت والا YAML”.
- A count of kinds of a kept term puts the term with its possessive before اقسام: “Component کی 3 اقسام”, “Feature کی دو اقسام”, never “3 قسم کے Component” nor “Component اقسام”.
- An error message on an error page (the fatal halts, the sentinels, the warnings), whether it stands alone as a paragraph, a heading, a list item, a quoted line or a table cell, keeps the English message first, exactly as the source writes it with its placeholders and inline code, and then its Urdu translation in parentheses: “A plugin was built from a working tree with uncommitted changes (پلگ ان ایسی ورکنگ ٹری سے بلڈ کیا گیا جس میں غیر کمٹ شدہ تبدیلیاں ہیں)”. The English alone is a defect, also in a long message. Only inside inline code or a code block does the message stay as written with no translation.
- Its, of it and of this, as a pronoun, is “اس کا”, “اس کی” or “اس کے”, and for several things “ان کا”, “ان کی” or “ان کے”, agreeing with the thing possessed. Where the possessor is the sentence's own subject, it is “اپنا”, “اپنی” or “اپنے”: “سرور اپنا میٹا ڈیٹا پڑھتا ہے”, “وہ مینی فیسٹ فائل جس کا یہ نام لیتا ہے”, “`aggrega pull --dry-run` ان میں سے کچھ نہیں بتاتا”.
- An English word that is neither a kept term nor a name is never left in Latin letters: a host is “ہوسٹ” (“دوسرے ہوسٹ پر”), to redirect is “ری ڈائریکٹ کرنا”, undo is “انڈو” (“انڈو کی تاریخ”) and a schedule is “شیڈول” (“cron شیڈول”). A word the source quotes from a field's value stays inline code where the source writes it so, and is translated where it stands as a plain word: the recurring form of a `form: scheduled` workload is its “دہرائی جانے والی شکل”.
- Foreign, said of a format, a source or content that comes from outside Aggrega, is “بیرونی”: “بیرونی سورس فارمیٹ”, “بیرونی مواد”. Never “غیر ملکی”, which means from another country.
- Delivery, of a credential, a secret or a key, is “ڈیلیوری”: “ڈیلیوری کلید”, “ڈیلیوری کا معاہدہ”, “کریڈینشل ڈیلیوری کی دو شکلیں”. Never “مہیا کرنا” for it, which is supply.
- An assembly, what a provider builds a boundary's output into, is “اسمبلی”, to assemble is “اسمبل کرنا” and the assembled output is “اسمبل شدہ آؤٹ پٹ”: “فراہم کنندہ کی اپنی اسمبلی”, “باؤنڈری کا اسمبل شدہ آؤٹ پٹ”. Never “جمع کرنا”, “یکجا کرنا” nor “مرتب کرنا” for it.
- Cross-, joining several things of one kind, is “بین”, written as a word of its own before the noun, as cross-Recipe is “بین Recipe”: “بین نوڈ”, “بین دستاویز”, “بین فیلڈ”, “بین ٹول”, “بین اینٹیٹی”, “بین جزو”. Never “کراس نوڈ” or the like; کراس stays only in the loanwords “کراس کٹنگ”, “کراس چیک” and “کراس کمپائل”, and cross-references are “باہمی حوالے”.
- Keyed by, said of a map or a list, is a relative clause that names the key: “ایک ترتیب وار میپ جس کی کلید کنٹینر کا نام ہے”, “نوڈ، جن کی کلید نوڈ کی id ہے”. Keyed as a name is “اس نام کی کلید کے تحت ہونا”: “`ledger` کلید کے تحت ہوتا ہے”. Never “کے مطابق کلید کرنا”.
- A connection or an edge is drawn with “ڈرا کرنا”: “وہ کنکشن جو Release ڈرا کرتی ہے”, “ہر وہ سرفیس جو کنکشن ڈرا کر سکتی ہے”. Never “کھینچنا”.
- To commit to a digest, said of a manifest, a signature, a lockfile or a pin that binds itself to that digest, is “کا پابند ہونا”: “وہ مینی فیسٹ جو مواد کے ڈائجسٹ کا پابند ہے”, “ان کے لیے پابند ڈائجسٹ”. Never “وعدہ” nor “عہد”, which are a promise; a git commit stays “کمٹ”.
- A rule, of a lint check, a policy, a gateway or a route, is “قاعدہ”: “وہ قاعدہ جو ہر نوڈ سے ملتا ہے”. Never “رول”.
- To wire a model, a service, a socket or a connection is “وائر کرنا”: “ہر وائر شدہ ماڈل کا راؤٹ”, “گیٹ وے کے ساکٹ میں وائر کی گئی سروس”. Never “منسلک” for it, which is the verb of an attachment.
- To share is “بانٹنا” and shared is “مشترکہ”: “مشترکہ آؤٹ پٹ”, “کریڈینشل بانٹنا”. Never “شیئر کرنا”.
- To edit and an edit are “ترمیم کرنا” and “ترمیم”: “ہر ترمیم میں”, “ایک محدود ترمیم”. Never “ایڈٹ”; an editor stays “ایڈیٹر”.
- A lifecycle is “لائف سائیکل”; composition is “کمپوزیشن”, never “امتزاج” nor “ترتیب”, which is an order; a decision is “فیصلہ”, the word of a verdict; a self-report is “خود رپورٹ”; mechanism and mechanics are “میکانزم”, never “طریقۂ کار”, which is a procedure; a category is “زمرہ”, never “کیٹیگری”; a changelog is “چینج لاگ”.
- A YAML anchor is “اینکر” and a YAML alias “ایلیاس”. A plugin runner, the program that runs plugins, is “رنر”; runner stays in Latin letters only for a CI runner.
- To reach, said of a client, an assistant or a change that gets to a server, a tool or a person, is “تک پہنچنا” in the active voice: “اسسٹنٹ Aggrega کے ٹولز تک پہنچتا ہے”. Reached or reachable over a protocol or a network is “… کے ذریعے قابل رسائی”, and as a clause “جس تک … کے ذریعے رسائی ہوتی ہے”. The heading A server reached over HTTPS is “HTTPS کے ذریعے قابل رسائی سرور”, and every link to it carries the same words. Never the passive of پہنچنا (“پہنچا جانے والا”, “پہنچا جاتا ہے”), and never “HTTPS پر” for over HTTPS.
- Anti-goals, what the platform deliberately does not set out to do, are “وہ باتیں جو مقصد نہیں”, and one anti-goal is “ایسی بات جو مقصد نہیں”. In a heading, what qualifies them comes first with کی: “آپریشنل اور لائف سائیکل کی وہ باتیں جو مقصد نہیں”. Never the coinage “غیر مقاصد”.
- A borrowed verb that qualifies a noun takes its participle in full: “انسٹال شدہ `aggrega`”, “اسٹینڈرڈ ان پٹ اور آؤٹ پٹ کے ذریعے کنیکٹ ہونے والا اسسٹنٹ”. Never the bare stem beside the noun (“انسٹال `aggrega`”, “کنیکٹ اسسٹنٹ”).

A native speaker who finds a default here wrong corrects this file; every translation made after the correction follows it.
