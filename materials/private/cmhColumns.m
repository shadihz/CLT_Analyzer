function [env,ec,it] = cmhColumns(B)
% Module: materials (private)  |  used by: cmhBlock
% environment columns of a CMH-17 table: names 'T F/A' (ambient / dry) or 'T F/W' (wet), else 'T F/column k'; centre columns ec;
% it = the Temperature line ({} when the table has none)
env = {}; ec = []; it = find(startsWith(strtrim(B),'Temperature ('),1); if isempty(it), return; end
o1 = strfind(B{it},')'); [tv,ec] = numbersAt(B{it}(o1(1)+1:end)); ec = ec + o1(1); if isempty(tv), return; end
cls = cmhMoisture(B,it,ec);
env = arrayfun(@(j) sprintf('%gF/%s',tv(j),cls{j}),1:numel(tv),'UniformOutput',false);
for j = find(strcmp(cls,'?')), env{j} = sprintf('%gF/column %d',tv(j),j); end
end
