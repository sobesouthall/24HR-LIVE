import assert from "node:assert/strict";
import { applyEffects, createInitialState, getEnding } from "../game-core.js";

const start = createInitialState();
const boosted = applyEffects(start, { hype: 50, viewers: 250, controversy: -30, money: 10 });
assert.equal(boosted.hype, 100, "stats clamp at 100");
assert.equal(boosted.controversy, 0, "stats clamp at zero");
assert.equal(boosted.viewers, 1498, "viewer changes apply");
assert.equal(boosted.money, 34, "donations apply");
assert.equal(getEnding({ ...start, stamina: 0 }, 0, 10), "collapse");
assert.equal(getEnding({ ...start, controversy: 100 }, 0, 10), "cancelled");
assert.equal(getEnding({ ...start, hype: 0 }, 0, 10), "bored");
assert.equal(getEnding({ ...start, quality: 0 }, 0, 10), "offline");
assert.equal(getEnding(start, 10, 10), "success");
assert.equal(getEnding(start, 9, 10), null);
console.log("All 24HR LIVE state tests passed.");
