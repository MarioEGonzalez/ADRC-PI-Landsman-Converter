"""Compute independent metrics and plots from one regenerated paired run."""
import argparse
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.integrate import trapezoid, cumulative_trapezoid
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def read(folder, name):
    d = pd.read_csv(folder / f"{name}.csv")
    if {"Time_s", "Value"} <= set(d.columns):
        t, y = d.Time_s.to_numpy(), d.Value.to_numpy()
    else:
        t, y = d.Tiempo_s.to_numpy(), d.Valor_1.to_numpy()
    assert len(t) == len(y) > 1 and np.all(np.diff(t)>0)
    assert np.isfinite(t).all() and np.isfinite(y).all()
    assert np.isclose(t[0], 0) and np.isclose(t[-1], .1)
    return t, y

def post(t, y, t0):
    keep = t > t0
    return np.r_[t0, t[keep]], np.r_[np.interp(t0,t,y), y[keep]]

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("run", type=Path)
    p.add_argument("--output", type=Path)
    args = p.parse_args()
    out = args.output or args.run / "analysis"
    out.mkdir(parents=True, exist_ok=True)
    records = []
    colors = {"PI":"#245B91", "ADRC":"#B54A25"}
    data = {}
    for c, yn, un in [("PI","pidatos","controlpid"), ("ADRC","adrcdatos","controladrc")]:
        t,y = read(args.run,yn)
        tu,u = read(args.run,un)
        e = 48-y
        tp,ep = post(t,e,.05)
        _,up = post(tu,u,.05)
        terms = {"IAE":abs(e), "ISE":e**2, "ITAE":t*abs(e), "ITSE":t*e**2}
        row = {"Controller":c, **{k:trapezoid(v,t) for k,v in terms.items()},
               "IAEpost":trapezoid(abs(ep),tp), "ISEpost":trapezoid(ep**2,tp),
               "RMSEpost":np.sqrt(trapezoid(ep**2,tp)/.05), "TV":abs(np.diff(u)).sum(),
               "TVpost":abs(np.diff(up)).sum()}
        records.append(row)
        data[c] = (t,y,tu,u,terms)
    pd.DataFrame(records).to_csv(out/"metrics_recomputed.csv",index=False)
    plt.rcParams.update({"font.size":9,"pdf.fonttype":42})
    def save(fig,name):
        for ext in ["pdf","png"]:
            fig.savefig(out/f"{name}.{ext}",dpi=200,bbox_inches="tight")
        plt.close(fig)
    for name, limits, command in [("output_voltage",(0,100),False),("disturbance_response",(45,100),False),
                                  ("control_signals",(0,100),True)]:
        fig, ax = plt.subplots(figsize=(6.5,3.1),layout="constrained")
        for c,(t,y,tu,u,_) in data.items():
            x,v = (tu,u) if command else (t,y)
            ax.plot(1000*x,v,color=colors[c],label=c,lw=.9)
        if not command: ax.axhline(48,color="gray",ls="--",label="Reference")
        ax.axvline(50,color="gray",ls=":")
        ax.set(xlim=limits,xlabel="Time (ms)",ylabel="Recorded command" if command else "Measured output voltage (V)")
        ax.grid(alpha=.2);ax.legend()
        save(fig,name)
    fig,axes=plt.subplots(2,2,figsize=(7,4.5),layout="constrained")
    for ax,key in zip(axes.flat,["IAE","ISE","ITAE","ITSE"]):
        for c,(t,_,_,__,terms) in data.items():
            ax.plot(1000*t,cumulative_trapezoid(terms[key],t,initial=0),color=colors[c],label=c)
        ax.set(xlabel="Time (ms)",ylabel=key)
        ax.axvline(50,color="gray",ls=":");ax.grid(alpha=.2)
    axes[0,0].legend()
    save(fig,"cumulative_error_indices")

if __name__ == "__main__":
    main()
