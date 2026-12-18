"""Verify archived table consistency (does not execute MATLAB)."""
from pathlib import Path
import sys, zipfile
import numpy as np
import pandas as pd
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/"02_scripts"))
from analyze_results import operating_grid, KEYS
r=root/"04_results"

for name, keys, n in [
    ("metrics_fase1.csv", ["Ki_PI","Ki_ADRC","Sigma"], 6),
    ("metrics_fase2.csv", ["Factor","Sigma","Seed","Variant"], 12),
    ("metrics_robustez.csv", KEYS,25)
]:
    d=pd.read_csv(r/name)
    assert len(d)==2*n
    assert d.groupby(keys).Controller.agg(lambda x: sorted(x)==["ADRC","PI"]).all()
    assert np.isfinite(d[["IAE","ISE","ITAE","ITSE","RMSEpost","TV","TVpost"]]).all().all()
    np.testing.assert_allclose(d.RMSEpost**2,d.ISEpost/.05,rtol=1e-10)
status=pd.read_csv(r/"status_robustez.csv")
assert len(status)==25 and (status.Status=="OK").all()
assert set(map(tuple,status[KEYS].to_numpy()))==set(map(tuple,pd.read_csv(r/"Mapa_robustez.csv")[KEYS].to_numpy()))
red,s=operating_grid()
for got,fn,idx in [(red,"Mapa_robustez.csv",KEYS),(s,"Resumen_robustez.csv",["metric"])]:
    actual=got.set_index(idx).sort_index()
    expected=pd.read_csv(r/fn).set_index(idx).sort_index()
    assert actual.index.equals(expected.index)
    np.testing.assert_allclose(actual[expected.columns],expected,rtol=1e-8,atol=1e-9)
for path in (root/"01_model/snapshots").glob("*/LANDSMAN_simulink.slx"):
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
assert len(list((root/"01_model/snapshots").glob("*/LANDSMAN_simulink.slx")))==5
print("All 43 paired experiments, operating-grid reductions and five model archive structures verified.")
