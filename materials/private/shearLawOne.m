function r = shearLawOne(G)
% Module: materials (private)  |  used by: shearLawRecords
% K12, n12 records of one material and environment G: (to/K)^n = 0.002, (t5/K)^n = 0.05 - t5/G12; none when a strength or G12 is
% missing or no law with n > 1 fits
r = pdfRecord(); p = {G.prop}; a = G(strcmp(p,'S02')); b = G(strcmp(p,'S5')); c = G(strcmp(p,'G12'));
if ~isequal([numel(a) numel(b) numel(c)],[1 1 1]) || ~isequal({c.unit,a.unit},{'Msi','ksi'}), return; end
d5 = 0.05 - b.mean/(c.mean*1e3); if ~(d5 > 0.002 && b.mean > a.mean), return; end
n = log(0.002/d5)/log(a.mean/b.mean); if ~(n > 1), return; end
src = 'shear law through the 0.2 % offset and 5 % strain strengths'; s = G(strcmp(p,'S')); if ~isempty(s), src = [s.src '; ' src]; end
r = [pdfRecord(a.mat,a.env,'K12','ksi',a.mean/0.002^(1/n),NaN,NaN,NaN,src,1) pdfRecord(a.mat,a.env,'n12','',n,NaN,NaN,NaN,src,1)];
end
