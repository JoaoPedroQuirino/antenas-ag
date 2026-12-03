import json
import time
from dataclasses import replace

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

from ag_antenas import P, ag, cobertura_area, cobertura_mask

p = P()
OUT = "../figuras/"
t0 = time.time()

# ---------------- 10 execucoes (configuracao padrao) ----------------
runs = [ag(p, semente=e) for e in range(1, 11)]
fits = np.array([r["fit"] for r in runs])
ib = int(np.argmax(fits))
rb = runs[ib]
areaF, pctF = cobertura_area(rb["x"], rb["y"], p, G=1000)

resumo = dict(
    runs=[{k: r[k] for k in ("n", "area", "pct", "fit", "conv", "x", "y")} for r in runs],
    melhor=ib + 1, areaF=areaF, pctF=pctF,
)

# ---------------- experimentos de parametros ----------------
grids = {
    "tam_pop": [10, 30, 60, 120],
    "taxa_cruz": [0.2, 0.5, 0.8, 0.95],
    "taxa_mut": [0.01, 0.05, 0.10, 0.30],
    "n_elite": [0, 2, 6],
    "n_ger": [20, 50, 100, 200],
}
exper = {}
for campo, vals in grids.items():
    exper[campo] = []
    for v in vals:
        pp = replace(p, **{campo: v})
        S = [ag(pp, semente=e) for e in range(1, 11)]
        exper[campo].append(dict(
            valor=v,
            fit_m=float(np.mean([s["fit"] for s in S])), fit_s=float(np.std([s["fit"] for s in S], ddof=1)),
            pct_m=float(np.mean([s["pct"] for s in S])),
            n_m=float(np.mean([s["n"] for s in S])),
            conv_m=float(np.mean([s["conv"] for s in S])),
            fit_min=float(np.min([s["fit"] for s in S])),
        ))
resumo["exper"] = exper
json.dump(resumo, open("../resultados/resultados.json", "w"), indent=1)

# ---------------- Figuras ----------------
plt.rcParams.update({"font.size": 10})

# Fig 1: melhor solucao + evolucao
fig = plt.figure(figsize=(12, 7.5))
ax = fig.add_subplot(1, 2, 1)
G = 100
mask = cobertura_mask(rb["x"], rb["y"], p)
ax.imshow(mask, origin="lower", extent=[0, p.L, 0, p.L], cmap=matplotlib.colors.ListedColormap(["white", "#c7e4ff"]), vmin=0, vmax=1)
t = np.linspace(0, 2 * np.pi, 300)
for i, (x, y) in enumerate(zip(rb["x"], rb["y"]), 1):
    ax.plot(x + p.R * np.cos(t), y + p.R * np.sin(t), "b-", lw=1.2)
    ax.plot(x, y, "r^", ms=9)
    ax.text(x + 0.2, y + 0.3, f"A{i}", fontweight="bold")
ax.add_patch(plt.Rectangle((0, 0), p.L, p.L, fill=False, ec="k", lw=2))
ax.set_xlim(-p.R - 1, p.L + p.R + 1); ax.set_ylim(-p.R - 1, p.L + p.R + 1)
ax.set_aspect("equal"); ax.grid(alpha=.3)
ax.set_xlabel("x (km)"); ax.set_ylabel("y (km)")
ax.set_title(f"Melhor solução: {rb['n']} antena(s), cobertura {rb['pct']:.2f}%")

ax2 = fig.add_subplot(2, 2, 2)
ax2.plot(rb["h_best"], "b-", lw=1.8, label="Melhor")
ax2.plot(rb["h_mean"], "r--", lw=1.2, label="Média")
ax2.set_xlabel("Geração"); ax2.set_ylabel("Fitness"); ax2.grid(alpha=.3); ax2.legend(loc="lower right")
ax2.set_title("Evolução do fitness")

ax3 = fig.add_subplot(2, 2, 4)
ax3.plot(np.array(rb["h_pct"]) * p.area_total / 100, "b-", lw=1.8)
ax3.set_xlabel("Geração"); ax3.set_ylabel("Área coberta (km²)", color="b"); ax3.grid(alpha=.3)
ax3b = ax3.twinx()
ax3b.step(range(len(rb["h_n"])), rb["h_n"], "r-", lw=1.2, where="post")
ax3b.set_ylabel("Nº de antenas", color="r"); ax3b.set_ylim(0, p.n_max + 1)
ax3.set_title("Área coberta e nº de antenas (melhor indivíduo)")
fig.tight_layout(); fig.savefig(OUT + "fig_melhor_solucao.png", dpi=170); plt.close(fig)

# Fig 2: convergencia das 10 execucoes
fig, axs = plt.subplots(1, 2, figsize=(11, 4))
for r in runs:
    axs[0].plot(r["h_best"], lw=1)
    axs[1].plot(np.array(r["h_pct"]) * p.area_total / 100, lw=1)
axs[0].set_xlabel("Geração"); axs[0].set_ylabel("Melhor fitness"); axs[0].set_title("Fitness – 10 execuções")
axs[1].set_xlabel("Geração"); axs[1].set_ylabel("Área coberta (km²)"); axs[1].set_title("Área coberta – 10 execuções")
for a in axs: a.grid(alpha=.3)
fig.tight_layout(); fig.savefig(OUT + "fig_10_execucoes.png", dpi=170); plt.close(fig)

# Fig 3: todas as 10 solucoes finais
fig, axs = plt.subplots(2, 5, figsize=(14, 6))
for r, a in zip(runs, axs.ravel()):
    m = cobertura_mask(r["x"], r["y"], p)
    a.imshow(m, origin="lower", extent=[0, p.L, 0, p.L], cmap=matplotlib.colors.ListedColormap(["white", "#c7e4ff"]), vmin=0, vmax=1)
    for x, y in zip(r["x"], r["y"]):
        a.plot(x + p.R * np.cos(t), y + p.R * np.sin(t), "b-", lw=.8)
        a.plot(x, y, "r^", ms=6)
    a.add_patch(plt.Rectangle((0, 0), p.L, p.L, fill=False, ec="k", lw=1.5))
    a.set_xlim(-p.R, p.L + p.R); a.set_ylim(-p.R, p.L + p.R); a.set_aspect("equal")
    a.set_title(f"Exec. {runs.index(r)+1}: {r['n']} ant., {r['pct']:.1f}%", fontsize=9)
    a.tick_params(labelsize=7)
fig.tight_layout(); fig.savefig(OUT + "fig_solucoes_10.png", dpi=150); plt.close(fig)

# Fig 4: sensibilidade
nomes = {"tam_pop": "Tamanho da população", "taxa_cruz": "Taxa de cruzamento",
         "taxa_mut": "Taxa de mutação", "n_elite": "Nº de indivíduos de elite", "n_ger": "Nº de gerações"}
fig, axs = plt.subplots(2, 3, figsize=(13, 7))
for a, (campo, lst) in zip(axs.ravel(), exper.items()):
    xs = [str(d["valor"]) for d in lst]
    a.bar(xs, [d["fit_m"] for d in lst], yerr=[d["fit_s"] for d in lst], capsize=4, color="#4c8bd6")
    lo = min(d["fit_m"] - d["fit_s"] for d in lst)
    a.set_ylim(max(0, lo - 0.05), 1.0)
    a.set_title(nomes[campo]); a.set_ylabel("Fitness médio (±dp)"); a.grid(axis="y", alpha=.3)
axs.ravel()[-1].axis("off")
fig.tight_layout(); fig.savefig(OUT + "fig_parametros.png", dpi=170); plt.close(fig)

# Fig 5: ilustracao geometrica (1 antena central)
c = p.L / 2
fig, ax = plt.subplots(figsize=(5, 5))
ax.add_patch(plt.Rectangle((0, 0), p.L, p.L, fc="#c7e4ff", ec="k", lw=2))
ax.plot(c + p.R * np.cos(t), c + p.R * np.sin(t), "b-")
ax.plot(c, c, "r^", ms=10)
ax.plot([c, 0], [c, 0], "g--"); ax.text(2.2, 3.6, "R = 10 km", color="g")
ax.set_xlim(-2, p.L + 2); ax.set_ylim(-2, p.L + 2); ax.set_aspect("equal"); ax.grid(alpha=.3)
ax.set_title("Antena no centro: distância ao canto = 10 km")
ax.set_xlabel("x (km)"); ax.set_ylabel("y (km)")
fig.tight_layout(); fig.savefig(OUT + "fig_geometria.png", dpi=170); plt.close(fig)

print("tempo:", round(time.time() - t0, 1), "s")
print("melhor exec:", ib + 1, rb["n"], rb["pct"], rb["fit"], "| grade fina:", pctF)
