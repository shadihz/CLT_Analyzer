function o = ptQuadModel(Res)
% PTQUADMODEL  model line of a general-mesh result: V-notch, free outline, four-sided plate or circular hole (old GUI quadModelLine).
% Module: gui (private)  |  used by: ptQuadHeader
if isfield(Res,'notch')
    o = sprintf('Plate %g x %g mm with a V-notch (root at %g, %g; opening %g deg; root radius %g), MAPPED mesh: %d quadrilateral elements, %d DOF, minimum element angle %.1f deg, FSDT/MITC4, solve %.2f s', ...
        Res.a,Res.b,Res.notch,Res.mesh.E,Res.nd,Res.quality.minAngle,Res.tt);
elseif isfield(Res,'tri') && Res.tri
    o = sprintf('Free outline (bounding box %g x %g mm), TRIANGLE mesh: %d elements (%s), %d DOF, element angles %.1f..%.1f deg, FSDT, solve %.2f s', ...
        Res.a,Res.b,Res.mesh.E,ternary(isfield(Res.mesh,'plus') && Res.mesh.plus,'MITC3+','MITC3'),Res.nd,Res.quality.minAngle,Res.quality.maxAngle,Res.tt);
elseif isempty(Res.hole)
    o = sprintf('Quadrilateral plate (bounding box %g x %g mm): %d quadrilateral elements, %d DOF, element angles %.1f..%.1f deg, FSDT/MITC4, solve %.2f s', ...
        Res.a,Res.b,Res.mesh.E,Res.nd,Res.quality.minAngle,Res.quality.maxAngle,Res.tt);
else
    o = sprintf('Plate %g x %g mm with a circular hole (centre %g, %g; radius %g), MAPPED mesh: %d quadrilateral elements, %d DOF, minimum element angle %.1f deg, FSDT/MITC4, solve %.2f s', ...
        Res.a,Res.b,Res.hole,Res.mesh.E,Res.nd,Res.quality.minAngle,Res.tt);
end
if isfield(Res.mesh,'type') && strcmp(Res.mesh.type,'quad9'), o = strrep(o,'FSDT/MITC4','FSDT/MITC9'); end   % nine-node mesh (X94)
end
