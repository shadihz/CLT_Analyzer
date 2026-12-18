function Pw = deadWeightCase(P)
% Module: plate (private)  |  used by: plateBuckling, quadBuckle
% the weight alone as a static load case (roadmap X105, dead weight in the buckling analysis): the other loads, the hygrothermal
% resultants and the prescribed support motions removed; supports, masses and gravity kept
Pw = P; Pw.analysis = 'static'; Pw.gravDead = false;
for f = {'press','pts','ipatch','lines'}, if isfield(Pw,f{1}), Pw.(f{1}) = Pw.(f{1})([],:); end, end
if isfield(Pw,'NM'), Pw.NM = zeros(size(Pw.NM)); end
if isfield(Pw.cons,'disp'), [Pw.cons.disp] = deal([]); end
end
