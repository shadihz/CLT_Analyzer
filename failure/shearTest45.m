function lines = shearTest45(R,M,ro)
% SHEARTEST45  report lines of the +-45 tension test (ASTM D3518) predicted by the nonlinear shear law of each material (roadmap E3).
%   lines = shearTest45(R,M,ro)   R from cltAnalyze (environment-adjusted G12 in R.Me), M materials, ro = [K n] per material (shearLaw).
%   In a [+-45]s tension test tau12 = sx/2 and gamma12 = ex - ey exactly (row AT3), so the test curve is the ply law itself.
% Module: failure (public)  |  used by: buildReport
lines = {'--- +-45 SHEAR TEST (ASTM D3518: tau12 = sx/2, gamma12 = ex - ey; Ramberg-Osgood ply law: K, n of the material table; library values from Soden 1998) ---'};
gp = [0.005 0.01 0.02];
for i = 1:numel(M.name)
    if ~all(isfinite(ro(i,:))), continue; end
    G = R.Me.G12(i)*1e3; [t,Gs] = shearLaw(gp,G,ro(i,:));
    lines{end+1} = sprintf('  %s: tau12 = %.1f / %.1f / %.1f MPa at gamma12 = 0.5 / 1 / 2 %%; secant G12 at 1 %% = %.2f GPa (initial %.2f); strength S = %.0f MPa', ...
        M.name{i},t,Gs(2)/1e3,G/1e3,R.Me.S(i)); %#ok<AGROW>
end
if numel(lines) == 1, lines{end+1} = '  no project material has a shear law (K, n in the material table; Fit shear law... makes one from a test curve): shear stays linear.'; end
lines{end+1} = '';
end
