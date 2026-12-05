// Checks that a published language Starlight does not translate gets its
// interface strings from the docs' own file, and that one without a file, or
// with a file whose keys differ from Starlight's, stops the build.
//   node --test src/interface-strings.test.mjs        (from site/)
import assert from "node:assert/strict";
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { after, describe, it } from "node:test";
import { interfaceStrings, interfaceStringsFor, starlightKeys, starlightTranslates } from "./interface-strings.mjs";
import { publishedLanguages } from "./translations.mjs";

const dir = mkdtempSync(path.join(tmpdir(), "interface-strings-"));
after(() => rmSync(dir, { recursive: true, force: true }));

const full = () => Object.fromEntries(starlightKeys().map((key) => [key, `x ${key}`]));
const write = (lang, data) => writeFileSync(path.join(dir, `${lang}.json`), JSON.stringify(data));

describe("interfaceStringsFor", () => {
  it("gives nothing for a language Starlight ships", () => {
    assert.equal(interfaceStringsFor("th", dir), undefined);
  });

  it("counts a regional code as shipped when its language is", () => {
    assert.ok(starlightTranslates("pt-BR"));
    assert.ok(starlightTranslates("zh-CN"));
    assert.ok(starlightTranslates("zh-TW"));
  });

  it("gives a language with a file its strings", () => {
    write("xx", full());
    assert.deepEqual(interfaceStringsFor("xx", dir), full());
  });

  it("stops, naming the language, when it has neither", () => {
    assert.throws(() => interfaceStringsFor("yy", dir), /no translated strings for yy: Starlight carries none/);
  });

  it("stops, naming the key, when the file holds one Starlight lacks", () => {
    write("ex", { ...full(), "extra.key": "x" });
    assert.throws(() => interfaceStringsFor("ex", dir), /holds "extra\.key", which Starlight does not have/);
  });

  it("accepts the search dialog's pagefind keys beside Starlight's", () => {
    write("sd", { ...full(), "pagefind.load_more": "x" });
    assert.equal(interfaceStringsFor("sd", dir)["pagefind.load_more"], "x");
  });

  it("stops, naming the key, when the file holds a pagefind key the dialog lacks", () => {
    write("sf", { ...full(), "pagefind.nope": "x" });
    assert.throws(() => interfaceStringsFor("sf", dir), /holds "pagefind\.nope"/);
  });

  it("stops, naming the key, when the file lacks one Starlight has", () => {
    const data = full();
    delete data["skipLink.label"];
    write("mi", data);
    assert.throws(() => interfaceStringsFor("mi", dir), /lacks "skipLink\.label"/);
  });
});

describe("interfaceStrings", () => {
  it("gives no published language a file today", () => {
    assert.deepEqual(interfaceStrings(publishedLanguages, dir), []);
    for (const { lang } of publishedLanguages) assert.ok(starlightTranslates(lang), lang);
  });
});
