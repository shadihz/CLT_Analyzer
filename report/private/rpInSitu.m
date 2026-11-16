function o = rpInSitu(R)
% Module: report (private)  |  used by: rpFailure
% report lines: the transverse tensile and shear strengths every ply was checked with, when the analysis used in-situ strengths
% (R.insitu of cltAnalyze with H.insitu; roadmap X56); nothing otherwise
o = {};
if ~isfield(R,'insitu') || isempty(R.insitu), return; end
o = {' In-situ strengths (Camanho et al. 2006; H.insitu):'};
for k = 1:numel(R.insitu.Yt)
    o{end+1} = sprintf('  L%-2d Yt %7.1f MPa  S %7.1f MPa  %s',k,R.insitu.Yt(k),R.insitu.S(k),R.insitu.why{k}); %#ok<AGROW>
end
o{end+1} = '';
end
