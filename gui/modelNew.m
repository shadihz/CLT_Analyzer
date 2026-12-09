function m = modelNew()
% MODELNEW  default model of the workflow GUI (plan W2b): the start-up state of the old GUI (T300 and E-glass, example 1,
% default loads, environment and failure settings).
%   Fields: version, mats (material table in table units, materialSchema order after the name), layers (material / angle / t),
%   loads (Nx Ny Nxy Mx My Mxy), env (environment inputs), matHyg (per-material k3 [W/mK], D3 [mm^2/s], Mm [% mass] by
%   material name, 0 = not given), fail (failure settings), nlShear, fe.b (free-edge strip half width / laminate thickness),
%   plate (plate inputs: the old model file's plate part, plateDefault), matStats (imported statistics),
%   study (study settings: the old model file's study part, studyDefault), lo (layup optimisation settings: its lo part, loDefault),
%   view (the old GUI's view choices colour / envView, kept for the model file and its input hash),
%   res (results of the last successful analysis: R, L, M, H, F, report; plate = last plate analysis, plateCv = last convergence study;
%   study = last study, dropped when the inputs change; lo = last layup optimisation, kept while its inputs are unchanged).
% Module: gui (public)  |  used by: guiShell, validation
lib = materialLibrary(); nm = matNames(); sch = materialSchema();
row = @(n) lib(strcmp(lib(:,2),n),[2 sch.lib]);
env = struct('on',false,'T',23,'Tsf',177,'Mc',0,'degrade',true,'insitu',false,'dTz',0,'moist','uniform','RH',85,'days',365,'faces','both');
st = table(cell(0,1),cell(0,1),zeros(0,1),zeros(0,1),zeros(0,1),cell(0,1),'VariableNames',{'material','property','mean','sd','n','source'});
hy = table(cell(0,1),zeros(0,1),zeros(0,1),zeros(0,1),'VariableNames',{'name','k3','D3','Mm'});
m = struct('version',3,'mats',{[row(nm.T300); row(nm.Egl)]},'layers',{cell(0,3)},'loads',[100;0;0;0;0;0],'env',env,'matHyg',hy, ...
    'fail',defaultFail(),'nlShear',false,'fe',struct('b',10),'plate',plateDefault(),'study',studyDefault(),'lo',loDefault(),'view',struct('colour',1,'envView',1),'matStats',st,'res',struct('R',[],'L',[],'M',[],'H',[],'F',[],'report',{{}},'plate',[],'plateCv',[],'study',[],'lo',[]));
m = modelExample(m,1);
end
