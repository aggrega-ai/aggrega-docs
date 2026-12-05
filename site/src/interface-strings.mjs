import { existsSync, readFileSync } from "node:fs";
import { createRequire } from "node:module";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { KEYS } from "./pagefind-strings.mjs";
import { publishedLanguages } from "./translations.mjs";

// The site's interface strings ("Skip to content", "On this page", the
// search and theme labels) for a published language Starlight does not
// translate.
//
// Starlight carries a dictionary for a fixed set of languages and shows the
// English strings for any other. This module lets a language outside that set
// bring its own: a file `src/interface-strings/<lang>.json` holding exactly the
// keys of Starlight's `translations/en.json`, which src/content.config.ts hands
// to Starlight beside the language's `pagefind.*` strings. A language Starlight
// does translate takes none, so its pages keep Starlight's strings. Starlight's
// table is read from the installed package, and a language counts as shipped
// by the same lookup Starlight applies: the full code, then the code without
// its region. A published language that has neither a Starlight dictionary nor
// a file stops the build, naming it, and so does a file whose keys differ from
// Starlight's, naming the key. The file may also carry the search dialog's
// messages as `pagefind.*` keys, which a language that neither Starlight nor
// Pagefind translates needs (src/pagefind-strings.mjs checks them).

const require = createRequire(import.meta.url);

// Starlight's translations directory, beside the package's entry file (the
// package's exports do not expose its own package.json or the directory).
function translationsDir() {
  return path.join(path.dirname(require.resolve("@astrojs/starlight")), "translations");
}

const DEFAULT_DIR = fileURLToPath(new URL("./interface-strings/", import.meta.url));

let builtin;

/** The language codes Starlight ships a dictionary for, read from its translation table. */
export function starlightLanguages() {
  if (builtin) return builtin;
  const dir = translationsDir();
  const source = readFileSync(path.join(dir, "index.ts"), "utf-8");
  const body = source.match(/Object\.entries\(\{([\s\S]*?)\}\)\.map/);
  if (!body) throw new Error("Starlight's translation table was not found: its build changed shape.");
  const codes = new Set();
  for (const entry of body[1].split(",")) {
    const name = entry.trim().split(":")[0].trim().replace(/^['"]|['"]$/g, "");
    if (name) codes.add(name);
  }
  if (codes.size === 0) throw new Error("Starlight's translation table lists no language: its build changed shape.");
  builtin = codes;
  return codes;
}

/** Starlight's English interface keys, the set every language file must hold exactly. */
export function starlightKeys() {
  const dir = translationsDir();
  return Object.keys(JSON.parse(readFileSync(path.join(dir, "en.json"), "utf-8")));
}

/** Whether Starlight ships a dictionary for the language code (the full code, then the code without its region). */
export function starlightTranslates(lang) {
  const codes = starlightLanguages();
  return codes.has(lang) || codes.has(lang.replace(/-[a-zA-Z]{2}/, ""));
}

/**
 * The docs' own interface strings for a language, or undefined when Starlight
 * translates the language itself. Stops with an error naming the language when
 * it has neither, and naming the key when the file's keys differ from Starlight's.
 */
export function interfaceStringsFor(lang, dir = DEFAULT_DIR) {
  if (starlightTranslates(lang)) return undefined;
  const file = path.join(dir, `${lang}.json`);
  if (!existsSync(file)) {
    throw new Error(
      `The interface has no translated strings for ${lang}: Starlight carries none and ` +
        `${path.join("src/interface-strings", `${lang}.json`)} does not exist, so its pages would show English.`,
    );
  }
  const data = JSON.parse(readFileSync(file, "utf-8"));
  const wanted = starlightKeys();
  const searchKeys = KEYS.map((key) => `pagefind.${key}`);
  const extra = Object.keys(data).filter((key) => !wanted.includes(key) && !searchKeys.includes(key));
  const missing = wanted.filter((key) => !(key in data));
  if (extra.length > 0 || missing.length > 0) {
    const parts = [];
    if (extra.length > 0) parts.push(`holds ${extra.map((k) => `"${k}"`).join(", ")}, which Starlight does not have`);
    if (missing.length > 0) parts.push(`lacks ${missing.map((k) => `"${k}"`).join(", ")}`);
    throw new Error(`The interface strings of ${lang} (${file}) ${parts.join(" and ")}.`);
  }
  return data;
}

/**
 * The docs' interface strings for every published language Starlight does not
 * translate, as [lang, strings] entries.
 */
export function interfaceStrings(languages = publishedLanguages, dir = DEFAULT_DIR) {
  const entries = [];
  for (const { lang } of languages) {
    const data = interfaceStringsFor(lang, dir);
    if (data) entries.push([lang, data]);
  }
  return entries;
}
