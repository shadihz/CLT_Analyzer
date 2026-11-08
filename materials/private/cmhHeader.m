function h = cmhHeader(B,sel,mSel)
% Module: materials (private)  |  used by: cmhBlock
% header of a CMH-17 data table: material, environment columns, sub-columns, first Mean row and the label column, the source text;
% [] when the table is the format template, filtered out by mSel, or has no environment columns or Mean rows
h = [];
t = regexp(B{1},'MATERIAL:\s*(.*?)(\s{2,}|$)','tokens','once'); mat = strtrim(t{1});
if contains(mat,'{') || (~isempty(mSel) && ~contains(lower(mat),mSel)), return; end   % '{Fiber}': the format template
[env,ec,it] = cmhColumns(B); if isempty(env), return; end
[~,ia] = regexp(B,'^\s*(Mean)\s','match','start','once'); im = find(~cellfun(@isempty,ia),1); if isempty(im), return; end
[sc,sk] = cmhSubColumns(B,it); lc = strfind(B{im},'Mean');
t = regexp(B{1},'Table\s+(\S+)','tokens','once'); tno = ''; if ~isempty(t), tno = t{1}; end
h = struct('mat',mat,'env',{env},'ec',ec,'sc',sc,'sk',{sk},'im',im,'lc',lc(1),'src',sprintf('CMH-17-2H Table %s (%s)',tno,sel));
end
