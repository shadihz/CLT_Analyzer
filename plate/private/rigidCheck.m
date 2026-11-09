function rigidCheck(Uf,wmsg)
% Module: plate (private)  |  used by: plateStaticSolve
% refuse a solution of an under-constrained model: non-finite or huge displacements, or a singular-matrix warning wmsg
if any(~isfinite(Uf)) || max(abs(Uf)) > 1e9 || contains(lower(wmsg),'singular')
    error(['Model is under-constrained (rigid-body motion). Provide w-supports at >= 3 non-collinear ' ...
        'points (or an edge + a point) and restrain in-plane motion, or keep in-plane stabilisation on.']);
end
end
