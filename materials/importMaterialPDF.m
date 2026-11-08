function [rows,stats,info] = importMaterialPDF(file,opt)
% IMPORTMATERIALPDF  materials from NCAMP statistical analysis reports and CMH-17 Volume 2 data tables (roadmap F4 stage C).
%   [rows,stats,info] = importMaterialPDF(file,opt)  file: the PDF (read with pdftotext -layout: poppler on the path or Calibre's
%   copy) or its layout text (.txt).
%   NCAMP: the 'Statistics and Basis Values' tables (Env columns; Mean, Stdev, No. Spec., B-basis or B-estimate) of the lamina
%   properties: F1tu (from LT, else from UNT0), E1t, F1cu, TT, TC and IPS strength (at 5 % strain) and modulus, SBS; nu12 (mean only)
%   from the lamina property summary. CMH-17 Vol. 2: the data tables (MATERIAL:, Temperature and Moisture columns; Mean, CV, B-value,
%   No. Specimens) of F1tu F1cu F2tu F2cu F12su E1t E2t G12s nu12t and SBS; environments 'T F/A' (ambient or dry) and 'T F/W'
%   (a moisture content); fluid soaks and other columns get their own names.
%   One material per environment, named 'name (env)' as importMaterialCSV; environments without all of E1 E2 G12 nu12 Xt Xc Yt Yc S
%   are left out (info.skipped). For each (material, environment, property) the first table wins (F1tu: LT before UNT0).
%   Where the 0.2 % offset and the 5 % strain shear strengths and G12 are given, the Ramberg-Osgood shear law K12, n12 through both
%   points (roadmap E8): (tau_0.2/K)^n = 0.002, (tau_5/K)^n = 0.05 - tau_5/G12.
%   opt.data 'measured' (default) or 'normalized' (where a table gives both); opt.material: text the material name must contain.
%   Outputs as importMaterialCSV (values in table units, SD = Stdev or CV x mean, n = specimens, source = document and table), plus
%   info.format ('NCAMP' | 'CMH-17') and info.B: table material, property, B (table units) as printed in the document.
% Module: materials (public)  |  used by: <GUI>, validation
if nargin < 2, opt = struct(); end
[sel,mSel] = pdfOptions(opt);
txt = pdfLayoutText(file); L = regexp(txt,'\r?\n','split')';
isEnv = ~cellfun(@isempty,regexp(L,'^\s*Env(\s+[A-Z]{3})+\s*$','once'));
if any(isEnv)
    fmt = 'NCAMP'; R = parseNcamp(L,txt,isEnv,sel,mSel);
elseif any(startsWith(strtrim(L),'MATERIAL:')) && any(contains(L,'Temperature ('))
    fmt = 'CMH-17'; R = parseCmh(L,sel,mSel);
else
    error('importMaterialPDF:format','%s: no NCAMP statistics tables or CMH-17 data tables found.',file);
end
if isempty(R), error('importMaterialPDF:format','%s: no lamina property tables found.',file); end

% first table per (material, environment, property), lowest priority number first
key = strcat({R.mat},'|',{R.env},'|',{R.prop}); [~,o] = sort([R.pri]); R = R(o); key = key(o); [~,u] = unique(key,'stable'); R = R(sort(u));
R = shearLawRecords(R);                                               % K12, n12 from the two shear strengths (roadmap E8)
[R,skipped] = completeSets(R);
if isempty(R), error('importMaterialPDF:missing','%s: no environment has all of E1 E2 G12 nu12 Xt Xc Yt Yc S: %s.',file,strjoin(skipped,'; ')); end

[rows,stats,info] = recordsToMaterials(R);
info.format = fmt; info.skipped = strrep(skipped,'|',' ');
end
