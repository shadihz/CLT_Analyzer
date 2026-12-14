function nlStop(lam)
% Module: plate (private)  |  used by: nlLoadPath, nlArcPath
% the large-deflection solve gives up at load factor lam (step or arc length below its limit)
error(['The nonlinear solution did not converge (load factor %.3g of the full load). The load may be too large for ' ...
    'the model (snap-through or buckling) - reduce the load or increase the number of load steps, or use the arc-length path.'],lam);
end
