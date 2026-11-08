function [sc,sk] = cmhSubColumns(B,it)
% Module: materials (private)  |  used by: cmhBlock
% Normalized / Measured sub-column centres sc and kinds sk (empty when the table has one value per environment)
sc = []; sk = {};
for k = it+1:min(numel(B),it+6)
    [w,a,b] = regexp(B{k},'(Normalized|Measured)','match','start','end'); if ~isempty(w), sc = (a + b)/2; sk = lower(w); return; end
end
end
