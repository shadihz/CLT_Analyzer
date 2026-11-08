function [nm,unit,off] = cmhSymbolName(sym)
% Module: materials (private)  |  used by: cmhRecords
% property symbol of a CMH-17 sub-block as one lower-case name (F12 + su -> 'f12su', s(5%) -> 's5', any SBS -> 'sbs'), its unit
% (ksi / Msi / ''), and whether it is the 0.2 % offset shear strength; nm = '' when there is no symbol
u = sym(~cellfun(@isempty,regexp(sym,'^\((ksi|Msi)\)$','once'))); unit = ''; if ~isempty(u), unit = u{1}(2:end-1); end
off = any(strcmp(sym,'0.2%')); nm = '';
mainS = sym(~cellfun(@isempty,regexp(sym,['^[FEG' char(957) ']\d'],'once'))); if isempty(mainS), return; end
sy = regexprep(sym,'^s\(5%\)$','s5');
sup = sy(~cellfun(@isempty,regexp(sy,'^[a-z]{1,4}5?$','once'))); nm = lower([mainS{1} sup{:}]);
if contains(nm,'sbs'), nm = 'sbs'; end
end
