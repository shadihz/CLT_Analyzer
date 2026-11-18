function [rows,ws] = v_BH(rows)
% BH. user nonlinear shear law: Ramberg-Osgood K, n per material, fit tool (roadmap E8); sources in benchmarks/shearlaw.source.txt
ML = libraryMaterial('T300/5208 carbon/epoxy'); HZ = defaultEnv(); ks = 6.894757;   % own start values: the group runs alone in seconds
fN = fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','sources','NCP-RP-2009-028-Rev-B-HEXCEL-8552-IM7-Uni-SAR-4-16-2019.pdf');
GH = 5000; roH = [100 5]; tH = linspace(5,140,12)'; gH = tH/GH + (tH/roH(1)).^roH(2);
r1H = fitShearLaw([gH tH],GH); [r2H,i2H] = fitShearLaw([gH tH],GH,struct('G','free'));
rows(end+1,:) = rec('BH1 exact Ramberg-Osgood data: the fit returns K, n (G fixed) and K, n, G (G free) (max relative error)',0, ...
    max(abs([r1H./roH, r2H./roH, i2H.G/GH] - 1)),1e-6,'');
dSH = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','soden1998_shear.csv'),'Delimiter',',');
nmH = {'AS4','T300','MY750','LY556'}; GSH = [6600 5500 5830 5830]; roSH = shearLawData({'AS4/3501-6','T300/BSL914C','E-glass/MY750','E-glass/LY556'}); eH2 = zeros(1,4); nH2 = cell(1,4);
for kH = 1:4
    qH = strcmp(dSH.set,nmH{kH}) & dSH.gamma_pct > 0; gqH = dSH.gamma_pct(qH)/100; tqH = dSH.tau(qH);
    [rH,iH] = fitShearLaw([gqH tqH],GSH(kH)); rmsH = sqrt(mean((shearLaw(gqH,GSH(kH),roSH(kH,:)) - tqH).^2));
    eH2(kH) = iH.rms/rmsH; nH2{kH} = sprintf('%s K %.1f n %.2f (stored %.1f %.2f)',nmH{kH},rH,roSH(kH,:));
end
rows(end+1,:) = rec('BH2 refit of the four Soden 1998 shear curves, G fixed at their Table 1: RMS error not above the stored fits (largest ratio fit / stored, minus 1)',0, ...
    max(0,max(eH2) - 1),1e-6,strjoin(nH2,'; '));
MH = libraryMaterial('AS4/3501-6 carbon/epoxy'); roA = shearLawData(MH.name); LH = makeLaminate(MH,MH.name{1},[45 -45 -45 45],0.25); NxH = linspace(10,70,8); dH = zeros(8,3);
for kH = 1:8, RH = cltSecant(MH,LH,[NxH(kH);0;0;0;0;0],HZ,roA); dH(kH,:) = [NxH(kH) RH.eps0(1) RH.eps0(2)]; end   % h = 1 mm: sx = Nx
rH3 = fitShearLaw(dH,MH.G12*1e3);
rows(end+1,:) = rec('BH3 ASTM D3518 input (sx, ex, ey of a [+-45]s analysed with the AS4/3501-6 law): the fit returns that law (max relative error)',0,max(abs(rH3./roA - 1)),1e-6,'tau12 = sx/2, gamma12 = ex - ey');
sH = @(m) (roH(1)^roH(2)*(1/m - 1)/GH)^(1/(roH(2) - 1)); s1H = sH(0.7); s2H = sH(0.85);    % secant yield strengths: secant modulus 0.7 G, 0.85 G
nRO = 1 + log(0.85/0.7*(1 - 0.7)/(1 - 0.85))/log(s1H/s2H); r4H = fitShearLaw([s1H/(0.7*GH) s1H; s2H/(0.85*GH) s2H],GH);   % Ramberg, Osgood 1943, Eq. 27
rows(end+1,:) = rec('BH4 two points: K, n exact through both; Ramberg and Osgood (NACA TN 902) Eq. 27 from the secant yield strengths at 0.7 G and 0.85 G gives the same n (max relative error)',0, ...
    max(abs([r4H./roH, nRO/roH(2)] - 1)),1e-9,sprintf('s0.7 = %.2f MPa, s0.85 = %.2f MPa',s1H,s2H));
psH = 6.894757e-3; S66H = 0.125e-5/psH; S6666H = 1.53e-14/psH^3;                            % Hahn, Tsai 1973 Eq. 33, boron/epoxy Narmco 5505 [1/MPa], [1/MPa^3]
MB = ML; MB.name = {'B5505'}; MB.E1 = 30.1e3*psH; MB.E2 = 2.87e3*psH; MB.nu12 = 0.225; MB.G12 = 1/S66H/1e3;  % Eq. 34 [GPa]
roB = [S6666H^(-1/3) 3]; sgH = 16e3*psH; tB = linspace(1,200,9)'; eH5 = max(abs(shearLaw(S66H*tB + S6666H*tB.^3,1/S66H,roB) - tB)./tB);
for thH = [15 30 45 60 75]
    LBH = makeLaminate(MB,'B5505',thH,1); R0H = cltAnalyze(MB,LBH,[sgH;0;0;0;0;0],0,HZ); R1H = cltSecant(MB,LBH,[sgH;0;0;0;0;0],HZ,roB);
    dNH = (1 - cosd(4*thH))^2/64*S6666H*sgH^3;                                                  % Eq. 31: nonlinear parts of e1', e2'
    eH5(end+1) = max(abs([R1H.eps0(1) - R0H.eps0(1) - dNH, R1H.eps0(2) - R0H.eps0(2) + dNH]))/dNH; %#ok<AGROW>
end
rows(end+1,:) = rec('BH5 Hahn and Tsai 1973: their cubic shear law = Ramberg-Osgood n = 3, K = S6666^(-1/3); off-axis boron/epoxy plies (15-75 deg) at 16 ksi: nonlinear strains = Eq. 31 (max relative error)',0, ...
    max(eH5),1e-6,sprintf('G12 = %.0f MPa, K = %.1f MPa',1/S66H,roB(1)));
gV = [0.005 0.01 0.015 0.02 0.03 0.04 0.05 0.06]'; tV = [20 34 40.7 45.3 49.8 51.3 51.9 52.5]';   % Fig. 3, mean of tests IH3, IG2, IH4, read at 300 dpi
[rV,iV] = fitShearLaw([gV tV],5820,struct('G','free')); [~,iV0] = fitShearLaw([gV tV],5820);
rows(end+1,:) = rec('BH6 Van Paepegem et al. 2006 glass/epoxy [+-45]2s tests (Part II Fig. 3, read), up to gamma 0.06, G fitted too: largest fit error [MPa] (reading accuracy about 1 MPa)',0,iV.maxErr,2, ...
    sprintf('K = %.1f MPa, n = %.2f, G = %.0f MPa, RMS %.2f MPa; with G fixed at their 5.82 GPa the law misses by %.1f MPa (toe at the origin, plateau)',rV,iV.G,iV.rms,iV0.maxErr));
bH = {[0.01 50], [gH flipud(tH)], [gH(1:5) GH*gH(1:5)], [gH(1:5) 1.2*GH*gH(1:5)]}; okH = 0;
for kH = 1:4, try, fitShearLaw(bH{kH},GH); catch ME, okH = okH + any(strcmp(ME.identifier,{'fitShearLaw:data','fitShearLaw:linear'})); end, end
rows(end+1,:) = rec('BH7 one point, falling stress, linear data, data above the linear line are refused (refused)',4,okH,0,'');
lbH = materialLibrary(''); kAH = find(strcmp(lbH(:,2),'AS4/3501-6 carbon/epoxy')); oth = find(~contains(lbH(:,2),'3501'));   % X68: the WWFE-I row shares the curve
okL = size(lbH,2) == 32 && isequal(cell2mat(lbH(kAH,27:28)),roA) && all(cell2mat(lbH(oth,27)) == 0);
dH8 = tempname; mkdir(dH8); fH8 = fullfile(dH8,'k.csv'); rwH = lbH(kAH,[2 materialSchema().lib]); exportMaterialCSV(fH8,rwH); rwH2 = importMaterialCSV(fH8); rmdir(dH8,'s');
eH8 = double(~(okL && isequal(rwH2(2:end),rwH(2:end))));
if isfile(fN)
    rN2 = importMaterialPDF(fN); kR2 = find(endsWith(rN2(:,1),'(RTD)')); GR = rN2{kR2,4}*1e3; tO = 7.76*ks; t5 = 13.22*ks; roR = [rN2{kR2,25} rN2{kR2,26}];   % 0.2 % offset and 5 % strain, RTD
    eH8 = eH8 + max(abs([shearLaw(tO/GR + 0.002,GR,roR)/tO, shearLaw(0.05,GR,roR)/t5] - 1)); nH8 = sprintf('NCAMP IM7/8552 RTD: K = %.1f MPa, n = %.2f',roR);
else
    nH8 = 'NCAMP PDF not in benchmarks/sources: that part SKIPPED';
end
rows(end+1,:) = rec('BH8 K, n as material columns: library AS4/3501-6 carries the Soden fit (others 0 = linear), CSV export / import keeps them, NCAMP import: the law passes through the 0.2 % offset and 5 % strain shear strengths (error)',0,eH8,1e-9,nH8);
b9 = {{[gH(1:4) [tH(1:3); Inf]]},{[gH tH tH tH]},{[gH(1:3) tH(1:3)],struct('G','free')},{[10/GH + 0.001 10; 20/GH + 0.0015 20]}, ...
    {[gH(1:3) [10; 10; 20]]},{[10/GH + 0.001 10; 20/GH + 0.002 20]}}; ok9 = 0;   % review finding 7
for k9 = 1:numel(b9), try, fitShearLaw(b9{k9}{1},GH,b9{k9}{2:end}); catch ME, ok9 = ok9 + strcmp(ME.identifier,'fitShearLaw:data'); end, end
rows(end+1,:) = rec('BH9 fitShearLaw input guards: non-finite data, four columns, three points with G fitted, two points with n < 1 or exactly n = 1, equal consecutive stresses are refused (refused)',6,ok9,0,'mutation survivors of the 2026-11-05 review');
ws = struct();
end
