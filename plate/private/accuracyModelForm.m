function L = accuracyModelForm(Res,P,h,lin,sl)
% Module: plate (private)  |  used by: plateAccuracy, plateAccuracyQ
% report lines on the model-form limits, which a mesh study cannot detect; sl = largest surface slope [rad], used for large-deflection results
L = {'ACCURACY REPORT  (what this result can and cannot be trusted for)','Model form (a mesh study cannot detect these):'};
if isfield(Res,'nl')
    kin = {'von Karman: membrane stretching, moderate rotations', ['von Karman with finite (Green-Lagrange) membrane strain; validated before buckling (Hu 1995 Fig. 5 within 0.3 %%), ' ...
        'after buckling at large strain the curve may reach a load maximum that the load-controlled solve cannot pass (roadmap X90)']};
    L{end+1} = sprintf(['  - geometric nonlinearity INCLUDED (' kin{1 + isfield(Res.mesh,'green')} '): max |w| = %.2g x thickness, %d load steps.'],max(abs(Res.w(:)))/h,Res.nl.steps);
    if sl > 0.3
        L{end+1} = sprintf('  - WARNING: surface slopes up to %.2f rad: above about 0.3 rad the von Karman (moderate rotation) theory loses accuracy.',sl);
    else
        L{end+1} = sprintf('  - surface slopes up to %.2f rad: within the moderate-rotation range of the theory (about 0.3 rad).',sl);
    end
    L{end+1} = '  - not included: material nonlinearity, large rotations, follower pressure, post-buckling bifurcation (no imperfections).';
elseif lin.level == 0
    L{end+1} = sprintf('  - linear small-deflection theory: max |w| = %.2g x thickness, within the limit (%.2g x).',lin.ratio,lin.limits(1));
elseif lin.level == 1
    L{end+1} = sprintf('  - linear small-deflection theory: CAUTION, max |w| = %.2g x thickness (limit %.2g x): deflections and bending stresses are overestimated.',lin.ratio,lin.limits(1));
else
    L{end+1} = sprintf('  - linear small-deflection theory: NOT VALID, max |w| = %.3g x thickness (limit %.2g x): do not use the stresses or failure indices.',lin.ratio,lin.limits(2));
end
tr = h/min(P.a,P.b);
if isfield(Res,'psx')                                     % refined zigzag result (roadmap D5)
    L{end+1} = sprintf(['  - refined zigzag (RZT) plate theory: thickness / shorter side = 1/%.1f. Checked against 3-D elasticity: sandwich deflection 0.7 %% at side / h = 4, ' ...
        'stresses 0.4 %% at 10; cross-ply laminates 2 to 3 %% at side / h = 4 to 10 (closed form).'],1/tr);
elseif tr <= 1/20
    L{end+1} = sprintf('  - first-order shear (Mindlin) plate theory: thickness / shorter side = 1/%.0f, thin plate, shear deformation is small.',1/tr);
elseif tr <= 1/10
    L{end+1} = sprintf('  - first-order shear (Mindlin) plate theory: thickness / shorter side = 1/%.0f, moderately thick, shear deformation matters. Transverse shear rule: 5/6 is too stiff for thick laminates (deflection up to 13 %% low at side / h = 10); use the ABAQUS rule for pure +-theta laminates and equilibrium otherwise (within 3.5 %% of 3-D elasticity, roadmap X89).',1/tr);
else
    L{end+1} = sprintf('  - first-order shear (Mindlin) plate theory: thickness / shorter side = 1/%.1f, THICK plate, the theory loses accuracy: results are indicative only. Transverse shear rule: 5/6 is too stiff for thick laminates (deflection up to 13 %% low at side / h = 10); use the ABAQUS rule for pure +-theta laminates and equilibrium otherwise (within 3.5 %% of 3-D elasticity, roadmap X89).',1/tr);
end
L{end+1} = '  - first-ply failure only (no progressive damage); stresses at element centroids; interlaminar stresses and delamination indices are estimates.';
end
