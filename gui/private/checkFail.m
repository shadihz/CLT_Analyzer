function checkFail(F)
% CHECKFAIL  failure settings must be physical: |F12*| < 1 and the mechanism scenario parameters (old GUI readFail, checkScenario).
% Module: gui (private)  |  used by: modelLaminate
if abs(F.f12) >= 1, error('Tsai-Wu F12* must satisfy |F12*| < 1.'); end
mc = F.mech;
if any([mc.d mc.ifss mc.le mc.vf mc.eta] <= 0) || mc.vf > 1 || any([mc.phi0 mc.zl] < 0)
    error('Scenario parameters: d, IFSS, l_e > 0, 0 < Vf <= 1, phi0 >= 0, process zone >= 0, BK exponent > 0.');
end
end
