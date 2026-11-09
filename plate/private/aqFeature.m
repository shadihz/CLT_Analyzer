function L = aqFeature(L,Res,hole,isNotch)
% Module: plate (private)  |  used by: plateAccuracyQ
% singular-location line of the mesh feature: V-notch root, circular hole, or acute outline corners
L{end+1} = 'Singular or mesh-dependent locations (local values there must not be quoted):';
if isNotch, L{end+1} = sprintf('  - V-notch root at (%.1f, %.1f), opening %g deg, root radius %g mm: the peak depends on the radius and tends to infinity for a sharp tip. Quote the edge value only with a converged study; never quote a centroid peak.',Res.notch); elseif ~isinf(hole(1)), L{end+1} = sprintf('  - circular hole at (%.1f, %.1f), radius %.1f: exact geometry, no staircase; the stress concentration at the edge is resolved only if enough elements surround the hole (see the convergence study).',hole(1),hole(2),hole(3)); else, L{end+1} = '  - acute corners of the outline (below about 60 degrees) are stress singularities for simple supports and clamps: values next to them are mesh dependent.'; end
end
