function R = cmhBlock(B,sel,mSel)
% Module: materials (private)  |  used by: parseCmh
% records of one CMH-17 data table (lines B from its MATERIAL: line): property sub-blocks each start at a Mean row; row labels
% Mean, CV(%), B-value, No. Specimens; the property symbol sits left of the labels; footnotes end the table
R = pdfRecord(); h = cmhHeader(B,sel,mSel); if isempty(h), return; end
sym = {}; V = [];
for k = h.im:numel(B)
    s = B{k}; fin = ~isempty(regexp(s,'^\s{0,15}\(\d+\)\s+\S','once')) || contains(s,'Copyright');
    [lb,la,le] = regexp(s,'(Mean|CV\(%\)|B-value|No\. Specimens)','match','start','end','once');
    if fin || (strcmp(lb,'Mean') && k > h.im), R = [R cmhRecords(V,sym,h.mat,h.env,h.src)]; sym = {}; V = []; end %#ok<AGROW>
    if fin, return; end
    sym = [sym cmhSymbols(s,lb,la,h.lc)]; %#ok<AGROW>
    if isempty(lb), continue; end
    V = cmhRow(V,s,lb,le,h.ec,h.sc,h.sk,sel);
end
R = [R cmhRecords(V,sym,h.mat,h.env,h.src)];                           % the table's last property
end
