function [rows,ws] = v_BF(rows)
% BF. material import from CSV with mean, SD, n and source (roadmap F4, stage A); NCAMP NCP-RP-2009-028 Rev B for the basis values
fx_ = fixture('AF'); sW = fx_.sW;
dF = tempname; mkdir(dF); lbF = materialLibrary(''); rF = lbF(1:3,:); rowF = rF(:,[2 materialSchema().lib]);          % three library materials as table rows
exportMaterialCSV(fullfile(dF,'rt.csv'),rowF); [rowB,~,~] = importMaterialCSV(fullfile(dF,'rt.csv'));
rows(end+1,:) = rec('BF1 export and import back: the material table rows are identical (three library materials, 24 columns) (1 = yes)',1,double(isequal(rowB,rowF)),0,'');
wF = @(f,txt) fileWriteText(fullfile(dF,f),txt);
wF('us.csv',sprintf(['material,property,value,sd,n,unit,source\nGr,E1,18.5,,,Msi,Le Riche 1995\nGr,E2,1.89,,,Msi,\nGr,G12,0.93,,,Msi,\nGr,nu12,0.3,,,,\n' ...
    'Gr,Xt,219,,,ksi,\nGr,Xc,180,,,ksi,\nGr,Yt,9.29,0.88,20,ksi,NCAMP TT RTD\nGr,Yc,40,,,ksi,\nGr,S,13,,,ksi,\nGr,rho,0.057,,,lb/in3,\nGr,alpha1,-0.3,,,1e-6/F,\nGr,GIc,1.2,,,in-lb/in2,\n']));
[rU,sU,iU] = importMaterialCSV(fullfile(dF,'us.csv')); kpi = 6.894757;
eF2 = max(abs([rU{2}/(18.5*kpi) rU{3}/(1.89*kpi) rU{6}/(219*kpi) rU{8}/(9.29*kpi) rU{16}/(0.057*27679.9) rU{11}/(-0.54) rU{19}/(1.2*175.1268)] - 1));
rows(end+1,:) = rec('BF2 US units converted to the table units: Msi -> GPa, ksi -> MPa, lb/in3 -> kg/m3, 1e-6/F -> 1e-6/K, in-lb/in2 -> J/m2 (max relative error)',0,eF2,1e-6,'');
iY = find(strcmp(sU.property,'Yt')); bY = basisFromStats(sU.mean(iY),sU.sd(iY),sU.n(iY));
rows(end+1,:) = rec('BF3 B-basis from the imported mean, SD, n (normal, STAT17 factors): NCAMP transverse tension RTD 9.29 ksi, SD 0.88, n = 20 -> 7.59 ksi (in MPa; report rounding 0.03 ksi)',7.59*kpi,bY,0.03/7.59, ...
    sprintf('source kept: %s; estimated: %s',sU.source{iY},strjoin(iU.estimated,', ')));
okF = 0; bad = {sprintf('material,property,value\nX,E2,10\nX,G12,5\nX,nu12,0.3\nX,Xt,1\nX,Xc,1\nX,Yt,1\nX,Yc,1\nX,S,1\n'), ...
    sprintf('material,property,value,sd\nX,E1,100,-1\nX,E2,10,\nX,G12,5,\nX,nu12,0.3,\nX,Xt,1,\nX,Xc,1,\nX,Yt,1,\nX,Yc,1,\nX,S,1,\n'), ...
    sprintf('material,property,value\nX,E1,100\nX,E2,10\nX,G12,5\nX,nu12,3.5\nX,Xt,1\nX,Xc,1\nX,Yt,1\nX,Yc,1\nX,S,1\n')}; idF = {'importMaterialCSV:missing','importMaterialCSV:value','importMaterialCSV:value'};
for kF = 1:3, wF('b.csv',bad{kF}); try, importMaterialCSV(fullfile(dF,'b.csv')); catch ME, okF = okF + strcmp(ME.identifier,idF{kF}); end, end
wF('cv.csv',sprintf('material,property,value,cov\nX,E1,100,\nX,E2,10,\nX,G12,5,\nX,nu12,0.3,\nX,Xt,1000,25\nX,Xc,800,\nX,Yt,40,\nX,Yc,150,\nX,S,60,\n')); [~,sC,iC] = importMaterialCSV(fullfile(dF,'cv.csv'));
rows(end+1,:) = rec('BF4 checks: missing E1, negative SD, nu12 above sqrt(E1/E2) refused; CoV 25 % flagged; SD from CoV; G13, G23 estimated and listed (1 = yes)',1, ...
    double(okF == 3 && any(contains(iC.warnings,'CoV')) && abs(sC.sd(strcmp(sC.property,'Xt')) - 250) < 1e-9 && all(ismember({'G13','G23'},iC.estimated))),0,strjoin(iC.warnings,' | '));
rv = rvFromStats(sU,{'Gr'}); kE = find(strcmp({rv.prop},'Yt'));
rows(end+1,:) = rec('BF5 Monte Carlo inputs from the imported SD: Yt Weibull with CoV = SD / mean, one input per property with an SD (1 = yes)',1, ...
    double(numel(rv) == 1 && strcmp(rv(kE).dist,'weibull') && abs(rv(kE).cov - 0.88/9.29) < 1e-12 && rv(kE).mat == 1),0,'');
wF('w.csv',sprintf(['name;E1;E2;G12;nu12;Xt;Xc;Yt;Yc;S;Yt_sd;Yt_n;source\nGr;127,553;13,031;6,412;0,3;1510;1241;64,05;275,8;89,63;6,067;20;wide test\n']));
wF('l.csv',sprintf(['material,property,value,sd,n,source\nGr,E1,127.553,,,wide test\nGr,E2,13.031,,,\nGr,G12,6.412,,,\nGr,nu12,0.3,,,\nGr,Xt,1510,,,\nGr,Xc,1241,,,\n' ...
    'Gr,Yt,64.05,6.067,20,\nGr,Yc,275.8,,,\nGr,S,89.63,,,\n'])); [rW,sW] = importMaterialCSV(fullfile(dF,'w.csv')); [rL,sL] = importMaterialCSV(fullfile(dF,'l.csv'));
rows(end+1,:) = rec('BF6 wide layout with semicolons and decimal commas = long layout with commas (rows and statistics) (1 = yes)',1, ...
    double(isequal(rW,rL) && isequal(sW.sd(~isnan(sW.sd)),sL.sd(~isnan(sL.sd))) && strcmp(sW.source{1},'wide test')),0,'');
wF('e.csv',sprintf('material,environment,property,value\nGr,RTD,E1,127\nGr,RTD,E2,13\nGr,RTD,G12,6.4\nGr,RTD,nu12,0.3\nGr,RTD,Xt,1500\nGr,RTD,Xc,1200\nGr,RTD,Yt,64\nGr,RTD,Yc,270\nGr,RTD,S,90\nGr,ETW,E1,125\nGr,ETW,E2,9\nGr,ETW,G12,3.5\nGr,ETW,nu12,0.3\nGr,ETW,Xt,1450\nGr,ETW,Xc,900\nGr,ETW,Yt,24\nGr,ETW,Yc,150\nGr,ETW,S,55\n'));
[rE,sE] = importMaterialCSV(fullfile(dF,'e.csv')); uF = fullfile(dF,'user.csv'); exportMaterialCSV(uF,rE,sE); lbU = materialLibrary(uF); iL = find(strcmp(lbU(:,2),'Gr (ETW)'));
rows(end+1,:) = rec('BF7 one material per environment (Gr (RTD), Gr (ETW)); saved to a user library file they appear in the library with their values (1 = yes)',1, ...
    double(isequal(rE(:,1)',{'Gr (RTD)','Gr (ETW)'}) && ~isempty(iL) && lbU{iL,5} == 3.5 && strcmp(lbU{iL,1},'User library') && size(lbU,1) == size(lbF,1) + 2),0,'');
rmdir(dF,'s');
ws = struct();
end
