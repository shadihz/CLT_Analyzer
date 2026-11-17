function lam = relLaminate(M,L,loads,H,F,rv,x)
% Module: study (private)  |  used by: reliability
% first-ply load factor of the laminate at the input values x (1 x nr): sampled material (strengths included), layup and load
% components, one lamination analysis and one failure evaluation
[Mi,Li] = mcSampleModel(M,L,rv,x,false(1,numel(rv)));
ld = loads(:); j = find(strcmp({rv.kind},'load'));
for k = j, ld(rv(k).comp) = x(k); end
Ri = cltAnalyze(Mi,Li,ld,0,H);
[~,SR] = failCalc(Ri.sigMm,Ri.sigMh,Ri.epsMm,Ri.epsMh,Ri.mrow,Ri.Me,F,F.crit); lam = min(SR);
end
