(function () {
  const sample = "1800\n1750\n1720\n1690\n1680\n1650\n1640";
  const $ = (id) => document.getElementById(id);

  function linesOf(text) {
    return text.split(/\r?\n/).map((s) => s.trim()).filter(Boolean);
  }

  function run() {
    $("error").textContent = "";
    $("verdict").textContent = "";
    $("verdict").className = "";
    $("rows").replaceChildren();
    try {
      const ticks = linesOf($("ticks").value);
      if (!ticks.length) throw new Error("Add at least one tick.");
      const r = TickThenRule.simulate(ticks, $("threshold").value, $("dir").value === "above");
      if (r.firedAt < 0) {
        $("verdict").textContent = "The stop has not fired.";
      } else {
        const p = TickThenRule.formatPrice(r.rows[r.firedAt].price);
        $("verdict").textContent = "The stop fired at tick " + (r.firedAt + 1) + ", at $" + p + ".";
        $("verdict").className = "fired";
      }
      const frag = document.createDocumentFragment();
      r.rows.forEach((row) => {
        const tr = document.createElement("tr");
        const n = document.createElement("td"); n.className = "num"; n.textContent = String(row.i + 1);
        const pr = document.createElement("td"); pr.className = "num"; pr.textContent = TickThenRule.formatPrice(row.price);
        const res = document.createElement("td");
        if (row.fires) { res.textContent = "Fired"; res.className = "hit"; }
        else if (row.would) res.textContent = "Would cross, already fired";
        else res.textContent = "No cross";
        tr.append(n, pr, res);
        frag.append(tr);
      });
      $("rows").append(frag);
    } catch (err) {
      $("error").textContent = err.message || String(err);
    }
  }

  $("run").addEventListener("click", run);
  $("reset").addEventListener("click", () => {
    $("threshold").value = "1680";
    $("dir").value = "below";
    $("ticks").value = sample;
    run();
  });
  run();
})();
