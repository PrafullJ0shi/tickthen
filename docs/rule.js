// The same crossing rule as TickThen.sol. Prices are USD with 8 decimals, as integers.
(function (root, factory) {
  if (typeof module === "object" && module.exports) module.exports = factory();
  else root.TickThenRule = factory();
})(typeof globalThis !== "undefined" ? globalThis : this, function () {
  function crosses(price, threshold, fireWhenAbove) {
    if (price === 0n || threshold === 0n) return false;
    return fireWhenAbove ? price >= threshold : price <= threshold;
  }

  function toPrice(s) {
    const t = String(s).trim();
    if (!t) throw new Error("empty price");
    const neg = t.startsWith("-");
    const u = neg ? t.slice(1) : t;
    if ((u.match(/\./g) || []).length > 1) throw new Error("bad price: " + t);
    const [a, b = ""] = u.split(".");
    if (!/^\d+$/.test(a) || (b && !/^\d+$/.test(b))) throw new Error("bad price: " + t);
    if (b.length > 8) throw new Error("too many decimals: " + t);
    const frac = (b + "00000000").slice(0, 8);
    const n = BigInt(a) * 100000000n + BigInt(frac);
    return neg ? -n : n;
  }

  function formatPrice(n) {
    const neg = n < 0n;
    const u = neg ? -n : n;
    const whole = u / 100000000n;
    const frac = (u % 100000000n).toString().padStart(8, "0").replace(/0+$/, "");
    return (neg ? "-" : "") + whole.toString() + (frac ? "." + frac : "");
  }

  // Walk ticks in order. The stop fires once, at the first crossing tick.
  function simulate(ticks, threshold, fireWhenAbove) {
    const th = typeof threshold === "bigint" ? threshold : toPrice(threshold);
    const rows = [];
    let firedAt = -1;
    ticks.forEach((raw, i) => {
      const price = typeof raw === "bigint" ? raw : toPrice(raw);
      const would = crosses(price, th, fireWhenAbove);
      const fires = would && firedAt < 0;
      if (fires) firedAt = i;
      rows.push({ i, price, would, fires });
    });
    return { threshold: th, fireWhenAbove, firedAt, rows };
  }

  return { crosses, toPrice, formatPrice, simulate };
});
