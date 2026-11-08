function [v,st,warn,est,notGiven] = csvMaterial(Dm,name,sch)
% Module: materials (private)  |  used by: importMaterialCSV
% table values v of one material from its records Dm, statistics rows st {material property mean sd n source}, warnings, estimated
% properties (G13 = G12, G23 = E2/2.8, as the library) and the ones not given (set to 0; a missing shear law K12, n12 means linear
% and is not reported)
[v,st,warn] = csvValues(Dm,name,sch);
csvCheck(v,name,sch);
P = {sch.prop}; ix = @(p) strcmp(P,p); est = {};
if isnan(v(ix('G13'))), v(ix('G13')) = v(ix('G12')); est{end+1} = 'G13'; end
if isnan(v(ix('G23'))), v(ix('G23')) = v(ix('E2'))/2.8; est{end+1} = 'G23'; end   % nu23 = 0.4
z = isnan(v) & ~ix('K12') & ~ix('n12'); notGiven = P(z); v(isnan(v)) = 0;
if xor(v(ix('K12')) > 0,v(ix('n12')) > 1), error('importMaterialCSV:value','%s: the shear law needs K12 > 0 and n12 > 1 together (or neither).',name); end
end
