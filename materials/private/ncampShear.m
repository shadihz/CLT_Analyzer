function R = ncampShear(mat,tk,g,gn,js,V,pri)
% Module: materials (private)  |  used by: ncampTable
% the NCAMP in-plane shear table's two strengths for the shear law (roadmap E8): 5 % strain (columns js) as S5, 0.2 % offset as S02
R = pdfRecord();
for j = js, R(end+1) = pdfRecord(mat,tk{j},'S5','ksi',V.mean(j),NaN,NaN,NaN,'',pri); end %#ok<AGROW>
go = find(contains(gn,'0.2%'),1); if isempty(go), return; end
for j = find(g == go & ~isnan(V.mean)), R(end+1) = pdfRecord(mat,tk{j},'S02','ksi',V.mean(j),NaN,NaN,NaN,'',pri); end %#ok<AGROW>
end
