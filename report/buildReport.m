function s = buildReport(R,L,M,ro)
% Module: report (public)  |  used by: <GUI>
% ro (optional) = [K n] per material: nonlinear in-plane shear (shearLaw, roadmap E3) in the progressive damage, plus the +-45 test block
% Sections (report/private): rpRecognition, rpEnvironment (rpEnvExtra), rpMaterial, rpStiffness, rpFailure, shearTest45,
% rpProgressive, rpPuck, rpSandwich, rpScenarios, then the trust notes of resultEvidence.
if nargin < 4, ro = []; end
n = numel(L.t); C = R.cls;
o = {'===========  CLASSICAL LAMINATE THEORY - RESULTS  ===========', sprintf('Number of plies   : %d',n), ...
    sprintf('Total thickness   : %.4f mm   (z from %.4f to %.4f mm)',R.h,R.z(1),R.z(end)), ['Layup (bottom->top): ' layupString(L,C)], ''};
o = [o rpRecognition(C) rpEnvironment(R,R.H) {'--- MATERIALS ----------------------------------------------------'}];
for i = 1:numel(M.name), o = [o rpMaterial(R,M,R.H,i)]; end %#ok<AGROW>
ty = M.name(contains(M.name,'(typical)'));   % roadmap X68: the library's name rule (report may not call materials)
if ~isempty(ty), o{end+1} = ['Library values without a traceable source: ' strjoin(ty(:)',', ')]; end
o = [o {''} rpStiffness(R,L) rpFailure(R)];
if ~isempty(ro), o = [o shearTest45(R,M,ro)]; end
if any(R.loads ~= 0) && ~any(R.Me.Ez(L.mat) > 0), o = [o rpProgressive(R,L,M,ro) rpPuck(R,L,M)]; end
o = [o rpSandwich(R,L) rpScenarios(R,L)];
evR = resultEvidence(R,L); o = [o evR.lines];
s = strjoin(o,newline);
end
