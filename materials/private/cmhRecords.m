function R = cmhRecords(V,sym,mat,env,src)
% Module: materials (private)  |  used by: cmhBlock
% records of one CMH-17 property sub-block: symbol -> property; compression moduli / Poisson and shear at 5 % strain rank second;
% the 0.2 % offset and 5 % strain shear strengths also as S02, S5 for the shear law (roadmap E8)
R = pdfRecord(); if isempty(V) || all(isnan(V.mean)), return; end
[nm,unit,off] = cmhSymbolName(sym); if isempty(nm), return; end
js = find(~isnan(V.mean));
if off                                                                 % 0.2 % offset strength: only F12s, as S02
    if strcmp(nm,'f12s'), r = arrayfun(@(jj) pdfRecord(mat,env{jj},'S02',unit,V.mean(jj),NaN,NaN,NaN,'',1),js,'UniformOutput',false); R = [R r{:}]; end
    return
end
nu = char(957);
mapS = {'f1tu','Xt',1;'f1cu','Xc',1;'f2tu','Yt',1;'f2cu','Yc',1;'f12su','S',1;'e1t','E1',1;'e2t','E2',1;'g12s','G12',1;[nu '12t'],'nu12',1;'sbs','ILSS',1; ...
    'e1c','E1',2;'e2c','E2',2;[nu '12c'],'nu12',2;'f12s5','S',2};
j = find(strcmp(mapS(:,1),nm),1); if isempty(j), return; end
for jj = js
    R(end+1) = pdfRecord(mat,env{jj},mapS{j,2},unit,V.mean(jj),V.cv(jj)/100*V.mean(jj),V.n(jj),V.B(jj),src,mapS{j,3}); %#ok<AGROW>
    if strcmp(nm,'f12s5'), R(end+1) = pdfRecord(mat,env{jj},'S5',unit,V.mean(jj),NaN,NaN,NaN,'',1); end %#ok<AGROW>
end
end
