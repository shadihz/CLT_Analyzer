function [rows,ws] = v_BF8(rows)
% BF8-BF11. material tables from NCAMP reports and CMH-17 Vol. 2 (roadmap F4 stage C); PDFs in benchmarks/sources (not in git)
fx_ = fixture('A'); s = fx_.s;
sF = fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','sources'); fN = fullfile(sF,'NCP-RP-2009-028-Rev-B-HEXCEL-8552-IM7-Uni-SAR-4-16-2019.pdf');
fC = fullfile(sF,'Polymer_Matrix_Composites_Materials_Properties.pdf'); ks = 6.894757; nS = 'source PDF not in benchmarks/sources: SKIPPED';
if isfile(fN)
    [rN,sN,iN] = importMaterialPDF(fN); kR = find(endsWith(rN(:,1),'(RTD)')); [rNn,~,~] = importMaterialPDF(fN,struct('data','normalized'));
    vN = [23.51 1.30 0.68 0.316 371.08 251.13 9.29 41.44 13.22].*[ks ks ks 1 ks ks ks ks ks]; gN = cell2mat(rN(kR,2:10));   % Table 3-3, RTD as measured
    bN = iN.B.B(strcmp(iN.B.material,rN{kR,1}) & strcmp(iN.B.property,'Xt')); qN = strcmp(sN.material,rN{kR,1}) & strcmp(sN.property,'Xt');
    eN = max([abs(gN./vN - 1), abs(bN/(345.66*ks) - 1), abs(rNn{endsWith(rNn(:,1),'(RTD)'),6}/(362.69*ks) - 1), abs(rN{kR,18}/(17.13*ks) - 1)]);
    okN = isequal(sort(rN(:,1))',sort(strcat('Hexcel 8552 IM7 Unidirectional (',{'CTD','RTD','ETW'},')'))) && any(contains(iN.skipped,'ETD')) && strcmp(iN.format,'NCAMP');
    rows(end+1,:) = rec('BF8 NCAMP NCP-RP-2009-028 PDF: RTD as measured E1 E2 G12 nu12 Xt (LT) Xc Yt Yc S, SBS, B-basis of Xt, normalized Xt = the report''s summary Table 3-3 (max relative error; CTD, RTD, ETW imported, ETD left out)',0, ...
        eN + ~okN,1e-6,sprintf('SD of Xt %.1f MPa, n %d (Table 4-3)',sN.sd(qN),sN.n(qN)));
else
    rows(end+1,:) = rec('BF8 NCAMP NCP-RP-2009-028 PDF = its summary Table 3-3',0,0,1e-6,nS);
end
if isfile(fC)
    [rC,sC,iC] = importMaterialPDF(fC,struct('material','T700GC 12k/2510')); kC = find(endsWith(rC(:,1),'(75F/A)'));   % Tables 2.2.1.1(a), (c), (d), (f), (g), read from the page images
    vC = [18.1*ks 1.22*ks 0.61*ks 0.309 314*ks 210*ks 7.09*ks 28.8*ks 22.4*ks]; gC = cell2mat(rC(kC,2:10)); qC = @(p) strcmp(sC.material,rC{kC,1}) & strcmp(sC.property,p);
    bC = arrayfun(@(p) iC.B.B(strcmp(iC.B.material,rC{kC,1}) & strcmp(iC.B.property,p{1})),{'Xt','Yt','Xc','Yc','S'})./([274 6.23 184 26.3 21.1]*ks);
    eC = max(abs([gC./vC, bC, sC.sd(qC('Xt'))/(0.0756*314*ks), sC.n(qC('Yt'))/146] - 1));
    okC = size(rC,1) == 3 && any(contains(iC.skipped,'-65F/A (missing E2 G12)')) && strcmp(iC.format,'CMH-17');
    rows(end+1,:) = rec('BF9 CMH-17-2H T700GC/2510 tape PDF, 75F/A as measured: E1 E2 G12 nu12 Xt Xc Yt Yc S, five B-values, SD (CV x mean), n = Tables 2.2.1.1(a)-(g) (max relative error; -65F/A left out: no E2, G12)',0, ...
        eC + ~okC,1e-9,'75F/A, 180F/A, 180F/W imported');
    rI = importMaterialPDF(fC,struct('material','IM7 12k/8552')); kI = endsWith(rI(:,1),'(70F/A)');
    if isfile(fN), eI = max(abs(cell2mat(rI(kI,2:10))./gN - 1)); else, eI = 0; end
    rows(end+1,:) = rec('BF10 CMH-17-2H IM7/8552 tape 70F/A (three figures) = the NCAMP report RTD (same test data, other document and parser path) (max relative difference)',0,eI,0.003, ...
        'E1, E2, G12, nu12, Xt, Xc, Yt, Yc, S');
else
    rows(end+1,:) = rec('BF9 CMH-17-2H T700GC/2510 tape = Tables 2.2.1.1(a)-(g)',0,0,1e-9,nS);
    rows(end+1,:) = rec('BF10 CMH-17-2H IM7/8552 = NCAMP report RTD',0,0,0.003,nS);
end
dP = tempname; mkdir(dP); fP = fullfile(dP,'n.txt'); fileWriteText(fP,sprintf(['Prepreg Material: Test tape\n\n                 Normalized        As Measured\n   Env        RTD     ETW     RTD     ETW\n   Mean      300.0   310.0   290.0   300.0\n' ...
    '   Stdev      10.0    11.0     9.0    10.0\n   No. Spec.   18      18      18      18\n   B-basis Value 280.0 290.0 270.0 280.0\n      Table 4-1: Statistics and Basis values for F1tu from LT strength\n']));
fQ = fullfile(dP,'c.csv'); fileWriteText(fQ,sprintf('material,property,value\nA,E1,100\n')); okP = 0;
try, importMaterialPDF(fP); catch ME, okP = okP + strcmp(ME.identifier,'importMaterialPDF:missing'); end
try, importMaterialPDF(fQ); catch ME, okP = okP + strcmp(ME.identifier,'importMaterialPDF:format'); end
try, importMaterialPDF(fullfile(dP,'none.pdf')); catch ME, okP = okP + strcmp(ME.identifier,'importMaterialPDF:file'); end
rows(end+1,:) = rec('BF11 layout text with only Xt is refused as incomplete (the missing properties named), a CSV file as not a table document, a missing PDF as not found (refused)',3,okP,0,'');
rmdir(dP,'s');
ws = struct();
ws.fN = fN;
ws.ks = ks;
end
