function R = ncampTable(L,e,isEnv,mat,rid,sel)
% Module: materials (private)  |  used by: parseNcamp
% records of one NCAMP statistics table whose Env line is L{e}; the 5 % and 0.2 % offset shear strengths also as S5, S02 (roadmap E8)
R = pdfRecord();
[tk,c,g,gn] = ncampHeader(L,e);
[cap,last] = ncampCaption(L,e,isEnv); if isempty(cap), return; end
[p,pri] = ncampProperty(cap{2}); if isempty(p), return; end
V = ncampValues(L,e,last,c);
gi = ncampGroup(gn,p,sel); if isempty(gi), return; end
unit = 'ksi'; if any(strcmp(p,{'E1','E2','G12'})), unit = 'Msi'; end
src = sprintf('%s Table %s (%s)',rid,cap{1},lower(gn{gi})); js = find(g == gi & ~isnan(V.mean));
for j = js, R(end+1) = pdfRecord(mat,tk{j},p,unit,V.mean(j),V.sd(j),V.n(j),V.B(j),src,pri); end %#ok<AGROW>
if strcmp(p,'S'), R = [R ncampShear(mat,tk,g,gn,js,V,pri)]; end
end
