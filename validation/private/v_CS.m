function [rows,ws] = v_CS(rows)
% CS. independent check 2026-11-13: external case studies and defects found by an independent re-implementation (Python, 377 cases)
%   CS1 CMH-17-3H Vol. 3 (SAE 2025) Table 8.3.2.2(b): in-plane Ex and bending Ebx = 12/(h^3 d11) of seven 16-ply quasi-isotropic
%       T300/934 stacking sequences (E11 20.0, E22 1.4, G12 0.65 Msi, nu12 0.31, ply 0.0056 in); printed to 3 s.f. -> 0.5 %
%   CS2 Chamis, NASA N84-27832 (1984), hygrothermal example: Tgd 420 F, M 1 %, T 270 F, T0 70 F -> Tgw 380 F, P/P0 0.56
%   CS4 cross-check case 335: the mid-plane surfaces carry only round-off mechanical stress under pure bending
ws = struct(); Msi = 6.894757;
MC = libraryMaterial('T300/5208 carbon/epoxy'); MC.name = {'T300/934'};
MC.E1 = 20.0*Msi; MC.E2 = 1.4*Msi; MC.G12 = 0.65*Msi; MC.nu12 = 0.31; MC.G13 = MC.G12; MC.G23 = MC.E2/2.8;
p = [45 -45];
lsC = {'[02/(+-45)2/902]s',[0 0 p p 90 90],12.8; '[0/+-45/90]2s',[0 p 90 0 p 90],10.1; '[+-45/02/+-45/902]s',[p 0 0 p 90 90],7.80; ...
    '[+-45/0/90]2s',[p 0 90 p 0 90],6.51; '[(+-45)2/02/902]s',[p p 0 0 90 90],4.45; '[(+-45)2/902/02]s',[p p 90 90 0 0],3.42; ...
    '[902/(+-45)2/02]s',[90 90 p p 0 0],3.25};
for k = 1:size(lsC,1)
    LC = makeLaminate(MC,MC.name{1},[lsC{k,2} fliplr(lsC{k,2})],0.0056*25.4); RC = cltAnalyze(MC,LC,zeros(6,1),0,defaultEnv());
    rows(end+1,:) = rec(sprintf('CS1 CMH-17-3H Table 8.3.2.2(b) %s: in-plane Ex [Msi]',lsC{k,1}),7.67,RC.Ex/1e3/Msi,0.005,'published, 3 s.f.');
    rows(end+1,:) = rec(sprintf('CS1 CMH-17-3H Table 8.3.2.2(b) %s: flexural Ebx [Msi]',lsC{k,1}),lsC{k,3},RC.Exf/1e3/Msi,0.005,'published, 3 s.f.');
end
F2C = @(f) (f - 32)/1.8; [fC,TgwC] = retention(F2C(270),1,F2C(420),F2C(70));
rows(end+1,:) = rec('CS2 Chamis 1984 (NASA N84-27832) hygrothermal example: retention P/P0',0.56,fC,0.01,'published, 2 digits');
rows(end+1,:) = rec('CS2 Chamis 1984 hygrothermal example: wet Tg [F]',380,1.8*TgwC + 32,0.005,'published');
rows(end+1,:) = rec('CS3 dry (M = 0): retention = sqrt((Tg0 - T)/(Tg0 - Tref)) as before',sqrt((180 - 120)/(180 - 23)),retention(120,0,180,23),1e-12,'closed form');
MP = libraryMaterial('Carbon/PPS (typical)');
LP = makeLaminate(MP,MP.name{1},[-79.656 -2.467 -75 -66.628 15 -75 -45 -4.666 -4.666 -45 -75 15 -66.628 -75 -2.467 -79.656], ...
    [0.2339 0.2225 0.7567 0.0539 0.8271 0.6757 0.3471 0.0745 0.0745 0.3471 0.6757 0.8271 0.0539 0.7567 0.2225 0.2339]);
HP = defaultEnv(); HP.on = true; HP.T = -36.28; HP.Tsf = 120; HP.Mc = 1.06;
RP = cltAnalyze(MP,LP,[0;0;0;0;-219.294;0],0,HP); FP = defaultFail(); iP = find(abs(RP.zpts) < 1e-12); sP = zeros(numel(iP),5);
for k = 1:5, [~,sk] = failCalc(RP.sigMm,RP.sigMh,RP.epsMm,RP.epsMh,RP.mrow,RP.Me,FP,k); sP(:,k) = sk(iP); end
rows(end+1,:) = rec('CS4 mid-plane under pure bending (zero mechanical stress): strength ratio Inf for criteria 1-5 (1 = yes)',1,double(numel(iP) == 2 && all(isinf(sP(:)))),0,'was 3e16 from round-off');
LS = makeLaminate(MP,1,[0 90 90 0],0.125);
rows(end+1,:) = rec('CS5 makeLaminate: one numeric material index applies to every ply (1 = yes)',1,double(isequal(LS.mat,ones(4,1))),0,'like one name or one thickness');
gS = ''; try, makeLaminate(MP,{MP.name{1},MP.name{1}},[0 90 90 0],0.125); catch eS, gS = eS.identifier; end
rows(end+1,:) = rec('CS6 makeLaminate: a name list of the wrong length is refused (1 = yes)',1,double(strcmp(gS,'makeLaminate:matCount')),0,'input check');
end
