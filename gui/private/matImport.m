function [m,msg,last] = matImport(m,useB)
% MATIMPORT  materials with mean, SD, n and source from a CSV file or an NCAMP / CMH-17 table document (old GUI importMats);
% names already in the project get a suffix; useB: strengths as B-basis. msg = status text ('' when cancelled), last = name of
% the last imported material.
% Module: gui (private)  |  used by: libAction
msg = ''; last = '';
[f,p] = uigetfile({'*.csv;*.txt;*.pdf','CSV, layout text or PDF (*.csv, *.txt, *.pdf)'},'Import materials'); if isequal(f,0), return; end
[~,~,ext] = fileparts(f); [rw,st,inf_] = matImportRead(fullfile(p,f),ext);
if size(rw,1) > 6                                                   % a whole CMH-17 volume: choose
    [sl,ok] = listdlg('ListString',rw(:,1),'SelectionMode','multiple','ListSize',[460 320],'Name','Import materials', ...
        'PromptString',sprintf('%d complete materials found. Import:',size(rw,1)));
    if ~ok || isempty(sl), return; end
    rw = rw(sl,:); st = st(ismember(st.material,rw(:,1)),:);
end
nbB = 0;
for k = 1:size(rw,1)
    nm0 = rw{k,1}; nm = nm0; q = 2; while any(strcmp(m.mats(:,1),nm)), nm = sprintf('%s (%d)',nm0,q); q = q + 1; end
    st.material(strcmp(st.material,nm0)) = {nm}; rw{k,1} = nm;
    if useB, [rw(k,:),nb] = matBasisRow(rw(k,:),nm0,nm,st,inf_.B); nbB = nbB + nb; end
    m.mats(end+1,:) = rw(k,:);
end
m.matStats = [m.matStats; st]; last = rw{end,1};
msg = matImportMsg(f,size(rw,1),inf_,nbB);
end
