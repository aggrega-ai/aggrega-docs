// Checks where each published language's search-dialog messages come from:
// Pagefind's table when it has one, else the ten `pagefind.*` messages of the
// docs' own interface-strings file, and that a missing, empty or stray message,
// or one dropping a placeholder, stops the build.
//   node --test src/pagefind-strings.test.mjs        (from site/)
import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { KEYS, pagefindStrings, pagefindTableFor, pagefindTables } from "./pagefind-strings.mjs";

const english = () => pagefindTables().get("en");
const messages = () => Object.fromEntries(KEYS.map((key) => [`pagefind.${key}`, english()[key]]));
const run = (lang, strings) => pagefindStrings([{ lang }], new Map(strings ? [[lang, strings]] : []));

describe("pagefindStrings", () => {
  it("takes Pagefind's table for a language it translates", () => {
    assert.ok(pagefindTableFor("bn"));
    const [[lang, data]] = run("bn");
    assert.equal(lang, "bn");
    assert.equal(data["pagefind.load_more"], pagefindTableFor("bn").load_more);
  });

  it("stops, naming the key, when a file for a translated language holds a pagefind key", () => {
    assert.throws(() => run("bn", { "pagefind.load_more": "x" }), /bn hold "pagefind\.load_more"/);
  });

  it("takes the ten messages from the file of a language Pagefind lacks", () => {
    assert.equal(pagefindTableFor("xx"), undefined);
    const [[, data]] = run("xx", { ...messages(), "skipLink.label": "x" });
    assert.deepEqual(data, messages());
  });

  it("stops, naming the key, when one message is missing", () => {
    const data = messages();
    delete data["pagefind.searching"];
    assert.throws(() => run("xx", data), /xx lack "pagefind\.searching"/);
  });

  it("stops, naming the key, when one message is empty", () => {
    assert.throws(() => run("xx", { ...messages(), "pagefind.load_more": "" }), /xx lack "pagefind\.load_more"/);
  });

  it("stops, naming the key, when a message drops [COUNT]", () => {
    const data = { ...messages(), "pagefind.many_results": english().many_results.replaceAll("[COUNT]", "N") };
    assert.throws(() => run("xx", data), /"pagefind\.many_results" of xx drops \[COUNT\]/);
  });

  it("stops, naming the key, when a message drops [DIFFERENT_TERM]", () => {
    const data = { ...messages(), "pagefind.alt_search": english().alt_search.replaceAll("[DIFFERENT_TERM]", "x") };
    assert.throws(() => run("xx", data), /"pagefind\.alt_search" of xx drops \[DIFFERENT_TERM\]/);
  });

  it("stops, naming the language, when it has neither a table nor messages", () => {
    assert.throws(() => run("yy", { "skipLink.label": "x" }), /no translated messages for yy/);
    assert.throws(() => run("yy"), /no translated messages for yy/);
  });

  it("loads the published list", () => {
    assert.ok(pagefindStrings().length > 0);
  });
});
