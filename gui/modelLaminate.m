function [R,L,M,H,F] = modelLaminate(m)
% MODELLAMINATE  laminate analysis of a GUI model; reads only the model (plan W2b: replaces the old GUI's readInputs / readEnv /
% readFail / analyze). R = cltAnalyze result with R.cls and R.fail; L, M = layers and materials (struct units); H, F = the
% environment and failure settings used.
% Module: gui (public)  |  used by: refreshLaminate, validation
[M,L] = lamInputs(m.mats,m.layers);
H = lamEnv(m.env,M,L); F = m.fail; checkFail(F);
R = cltAnalyze(M,L,m.loads(:),0,H);
R.cls = classifyLaminate(R,L);
R.fail = failAll(R,F);
end
