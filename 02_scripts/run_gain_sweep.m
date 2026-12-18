function run_gain_sweep
% Re-execute the five saved model snapshots; no new optimization is implied.
for Ki=[1,1.1,1.2,1.3,1.7], run_simulation(Ki); end
end
