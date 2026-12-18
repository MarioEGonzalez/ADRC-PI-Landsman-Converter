"""Recalculate paired reductions and draw summary plots from stored metrics."""
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "04_results"
METRICS = ["IAE", "ISE", "ITAE", "ITSE", "RMSEpost", "RMSEtail", "TV", "TVpost", "PeakErrorPost"]
KEYS = ["Vs_final_V", "Load_pct"]

def operating_grid():
    d = pd.read_csv(RESULTS / "metrics_robustez.csv")
    p = d[d.Controller == "PI"].set_index(KEYS).sort_index()
    a = d[d.Controller == "ADRC"].set_index(KEYS).sort_index()
    assert len(p) == len(a) == 25 and p.index.equals(a.index)
    assert not p.index.has_duplicates and not a.index.has_duplicates
    red = 100 * (1 - a[METRICS] / p[METRICS])
    summary = pd.DataFrame({
        "metric": METRICS,
        "ADRC_lower_count": (red > 0).sum().values,
        "mean_reduction_pct": red.mean().values,
        "min_reduction_pct": red.min().values,
        "max_reduction_pct": red.max().values,
        "PI_mean": p[METRICS].mean().values,
        "ADRC_mean": a[METRICS].mean().values,
    })
    return red.reset_index(), summary

def save(fig, out, name):
    for ext in ("pdf", "png"):
        fig.savefig(out / f"{name}.{ext}", dpi=200, bbox_inches="tight")
    plt.close(fig)

def main():
    out = ROOT / "reproduced" / "summary"
    out.mkdir(parents=True, exist_ok=True)
    red, summary = operating_grid()
    red.to_csv(out / "Mapa_robustez.csv", index=False)
    summary.to_csv(out / "Resumen_robustez.csv", index=False)
    print(summary.to_string(index=False))
    plt.rcParams.update({"font.size": 10, "axes.spines.top": False, "axes.spines.right": False, "pdf.fonttype": 42})
    colors = {"PI": "#245B91", "ADRC": "#B54A25"}

    fig, axes = plt.subplots(1, 3, figsize=(11, 3.8), layout="constrained")
    for ax, metric, title in zip(axes, ["ISE", "TV", "TVpost"], ["ISE reduction (%)", "Total variation reduction (%)", "Post-step TV reduction (%)"]):
        m = red.pivot(index="Load_pct", columns="Vs_final_V", values=metric)
        im = ax.imshow(m.values, cmap="YlGnBu", aspect="auto", origin="lower")
        ax.set_xticks(range(len(m.columns)), m.columns)
        ax.set_yticks(range(len(m.index)), m.index)
        ax.set_xlabel("Final supply voltage (V)")
        ax.set_ylabel("Nominal load (%)")
        ax.set_title(title, fontsize=10)
        for i in range(len(m.index)):
            for j in range(len(m.columns)):
                v = m.iloc[i,j]
                ax.text(j,i,f"{v:.1f}",ha="center",va="center",fontsize=8,
                        color="white" if im.norm(v) > .65 else "black")
        fig.colorbar(im, ax=ax, shrink=.75)
    save(fig, out, "operating_grid")

    d = pd.read_csv(RESULTS / "metrics_fase1.csv")
    d = d[(d.Ki_PI == 1.7) & (d.Ki_ADRC == 1.7)]
    fig, axes = plt.subplots(1, 2, figsize=(7, 3.1), layout="constrained")
    for ax, metric, label in zip(axes, ["ISE", "TV"], ["ISE (V² s)", "Total variation"]):
        for c in colors:
            sub = d[d.Controller == c].sort_values("Sigma")
            ax.plot(sub.Sigma, sub[metric], "-o", color=colors[c], label=c)
        ax.set(xlabel="Command-noise standard deviation", ylabel=label)
        ax.grid(alpha=.25)
    axes[0].legend()
    save(fig, out, "noise_sensitivity")

    d = pd.read_csv(RESULTS / "metrics_fase2.csv")
    d = d[d.Controller == "ADRC"]
    fig, axes = plt.subplots(1, 2, figsize=(7, 3.1), layout="constrained")
    for ax, metric, label in zip(axes, ["ISE", "Z3max"], ["ISE (V² s)", "Peak absolute z₃"]):
        for sigma, sub in d.groupby("Sigma"):
            sub = sub.sort_values("Factor")
            ax.plot(sub.Factor, sub[metric], "-o", label=f"σ = {sigma:g}")
        ax.set(xscale="log", xlabel="Observer pole factor", ylabel=label)
        ax.grid(alpha=.25)
    axes[0].legend()
    save(fig, out, "observer_sensitivity")

    nominal = d[(d.Factor == 1) & np.isclose(d.Sigma, .002)]
    all_ = pd.read_csv(RESULTS / "metrics_fase2.csv")
    pi = all_[(all_.Controller == "PI") & (all_.Factor == 1) & np.isclose(all_.Sigma, .002)]
    keys = ["IAE", "ISE", "ITAE", "ITSE", "RMSEpost", "TV", "TVpost"]
    ratios = 100 * nominal[keys].iloc[0] / pi[keys].iloc[0]
    fig, ax = plt.subplots(figsize=(6,3.5), layout="constrained")
    ax.barh(keys, ratios, color=colors["ADRC"])
    ax.axvline(100, color=colors["PI"], linestyle="--", label="PI baseline")
    ax.invert_yaxis()
    ax.set_xlabel("Metric relative to PI (%)")
    ax.legend()
    save(fig,out,"nominal_performance")

if __name__ == "__main__":
    main()
