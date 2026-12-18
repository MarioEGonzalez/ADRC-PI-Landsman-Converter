"""Reproduce the ideal averaged-model calculations (not switched simulation)."""
from pathlib import Path
import argparse
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
L1, L2, C1, C2, R, VM = 14.1e-6, 2.5e-6, 238.2e-6, 25e-6, 1.152, 48.0


def operating_point(vs):
    duty = VM / (vs + VM)
    i2 = -VM / R
    i1 = -i2 / (1 - duty)
    v1, v2 = vs + VM, -VM
    A = np.array([[0, 0, -(1-duty)/L1, 0],
                  [0, 0, -1/L2, -1/L2],
                  [(1-duty)/C1, 1/C1, 0, 0],
                  [0, 1/C2, 0, -1/(R*C2)]])
    B = np.array([v1/L1, 0, -i1/C1, 0])
    Bg = np.array([1/L1, 1/L2, 0, 0])
    C = np.array([0, 0, 0, -1])  # positive voltage measurement
    den = np.poly(A).real
    # Relative degree three: first two Markov coefficients are zero.
    np.testing.assert_allclose([C@B, C@A@B], [0, 0], atol=1e-8)
    n1 = C @ A @ A @ B
    n0 = C @ A @ A @ A @ B + den[1]*n1
    z = vs/(L1*i1)
    gd = -C @ np.linalg.solve(A, B)
    gg = -C @ np.linalg.solve(A, Bg)
    np.testing.assert_allclose([-n0/n1, n0/den[-1], gd, gg],
                               [z, vs/(1-duty)**2, vs/(1-duty)**2, duty/(1-duty)], rtol=1e-10)
    np.testing.assert_allclose(vs*(i1+i2), VM**2/R, rtol=1e-12)
    row = dict(Vs_V=vs, duty=duty, iL1_A=i1, iL2_A=i2, source_current_A=i1+i2,
               vC1_V=v1, vC2_V=v2, output_power_W=VM**2/R,
               stored_energy_J=0.5*(L1*i1**2+L2*i2**2+C1*v1**2+C2*v2**2),
               duty_DC_gain=gd, supply_DC_gain=gg, RHP_zero_rad_s=z)
    poles = sorted(np.linalg.eigvals(A), key=lambda p: (abs(p.imag), p.imag))
    assert all(p.real < 0 for p in poles)
    return row, poles, np.array([n1,n0]), den


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT/'reproduced/analytical')
    out = parser.parse_args().output
    out.mkdir(parents=True, exist_ok=True)
    points, pole_rows, tf_rows = [], [], []
    for vs in (36., 28.):
        row, poles, num, den = operating_point(vs)
        points.append(row)
        pole_rows.extend(dict(Vs_V=vs, real_rad_s=p.real, imag_rad_s=p.imag) for p in poles)
        tf_rows.append(dict(Vs_V=vs, n1=num[0], n0=num[1], **{f'a{4-j}':v for j,v in enumerate(den)}))
    pd.DataFrame(points).to_csv(out/'operating_points.csv',index=False)
    pd.DataFrame(pole_rows).to_csv(out/'plant_poles.csv',index=False)
    pd.DataFrame(tf_rows).to_csv(out/'derived_transfer_functions.csv',index=False)
    # Reported polynomial from the earlier converter study, kept separate.
    n = np.array([-6.785e49,1.781e54]); d = np.array([1.04e34,3.61e38,1.84e44,6.25e47,9.1e51])
    p = np.roots(d/d[0]); z = -n[1]/n[0]
    pd.DataFrame([dict(real_rad_s=x.real,imag_rad_s=x.imag) for x in p]).to_csv(out/'reported_poles.csv',index=False)
    pd.DataFrame([dict(RHP_zero_rad_s=z,DC_gain=n[1]/d[-1])]).to_csv(out/'reported_static_characteristics.csv',index=False)
    # Local observer error model only; no closed-loop stability assertion.
    p = np.roots([1,90,35,4]); assert all(x.real<0 for x in p)
    pd.DataFrame([dict(real_rad_s=x.real,imag_rad_s=x.imag) for x in p]).to_csv(out/'local_observer_poles.csv',index=False)
    print(pd.DataFrame(points).to_string(index=False))
    print('Ideal RHP zero reduction (%):',100*(1-points[1]['RHP_zero_rad_s']/points[0]['RHP_zero_rad_s']))

if __name__ == '__main__':
    main()
