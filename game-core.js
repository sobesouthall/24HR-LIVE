export const clamp = (value, min = 0, max = 100) => Math.max(min, Math.min(max, value));

export function createInitialState() {
  return {
    viewers: 1248, peakViewers: 1248, hype: 62, stamina: 78,
    controversy: 12, quality: 84, money: 24, appeal: 76,
    chaos: 0, clips: 0, combo: 0, ended: false
  };
}

export function applyEffects(state, effects = {}) {
  const next = { ...state };
  for (const key of ["hype", "stamina", "controversy", "quality", "appeal", "chaos"]) {
    if (effects[key]) next[key] = clamp(next[key] + effects[key]);
  }
  if (effects.viewers) next.viewers = Math.max(0, Math.round(next.viewers + effects.viewers));
  if (effects.money) next.money = Math.max(0, next.money + effects.money);
  if (effects.clips) next.clips += effects.clips;
  next.peakViewers = Math.max(next.peakViewers, next.viewers);
  return next;
}

export function getEnding(state, elapsed, duration) {
  if (state.stamina <= 0) return "collapse";
  if (state.controversy >= 100) return "cancelled";
  if (state.hype <= 0 || state.viewers < 50) return "bored";
  if (state.quality <= 0) return "offline";
  if (elapsed >= duration) return "success";
  return null;
}
