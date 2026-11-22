function [rows,ws] = v_DU(rows)
% DU. H.-T. Hu, C.-H. Yang, F.-M. Lin 2006 skew plates (roadmap X84, plan docs/plans/X84.md, benchmarks/x84.source.txt): Hu's load
%   and displacement definitions (N per unit plate height, u = mean x-displacement of the loaded edge), tested on figures digitised
%   before the model was run on them (held out), with the other readings shown to miss. Tolerances fixed in the plan before the first run.
al = [50 70 90]; th = 0:15:90; ws = struct();
F = {@(t) repmat([t -t],1,10),0.5,[5.349 5.557 5.658 5.041 4.067 3.235 2.873; 4.463 4.269 3.705 2.879 2.054 1.490 1.287; 4.302 4.027 3.295 2.429 1.705 1.168 0.913];   % Fig. 6a
     @(t) repmat([t -t],1,10),2,[2.027 2.479 3.097 3.362 2.787 1.982 1.587; 1.160 1.544 2.236 2.375 1.971 1.378 1.075; 0.987 1.329 2.039 2.129 1.751 1.203 0.924];     % Fig. 8a
     @(t) repmat([t -t 90 0],1,5),0.5,[5.081 5.148 5.208 4.950 4.497 4.084 3.920; 3.645 3.571 3.309 2.893 2.463 2.141 2.015; 3.363 3.256 2.920 2.450 2.021 1.712 1.564]; % Fig. 10a
     @(t) repmat([t -t 90 0],1,5),1,[2.895 3.021 3.213 3.282 3.194 2.979 2.832; 1.768 1.869 2.054 2.130 2.075 1.932 1.854; 1.517 1.626 1.786 1.862 1.786 1.618 1.509];   % Fig. 11a
     @(t) repmat([t -t 90 0],1,5),2,[2.566 2.747 3.087 3.164 2.855 2.479 2.287; 1.718 1.848 2.067 2.175 2.005 1.691 1.546; 1.530 1.646 1.843 1.924 1.799 1.485 1.333]};  % Fig. 12a
E = zeros(0,4);                                                   % [skew, error per height, error per inclined-edge length, ratio error]
for f = 1:size(F,1)
    for j = 1:7
        Nh = zeros(1,3);
        for i = 1:3
            P = duPlate(F{f,1}(th(j)),F{f,2},al(i),sind(al(i)),[]); P.analysis = 'buckle'; P.nmodes = 1;
            Nh(i) = plateSolveSkew(P).buck.lambda(1)*1e-3;                           % N per height [MN/m]; per edge length = Nh sin(al)
        end
        Hu = F{f,3}(:,j)'; E = [E; al', (Nh./Hu - 1)', (Nh.*sind(al)./Hu - 1)', ((Nh/Nh(3))./(Hu/Hu(3)) - 1)']; %#ok<AGROW>
    end
end
c = E(:,1) < 90; m50 = median(E(E(:,1) == 50,3)); s = @(k,a) 100*[min(E(E(:,1) == a,k)) max(E(E(:,1) == a,k))];
rows(end+1,:) = rec('DU1 held-out linearized buckling loads of Hu, Yang, Lin 2006 Figs. 6a, 8a, 10a, 11a, 12a (a/b = 0.5, 1, 2; [+-theta]10S and [+-theta/90/0]5S; 105 markers at skew 50, 70, 90): N per unit plate height with the ABAQUS shear rule, absolute (max |error|)',0, ...
    max(abs(E(:,2))),0.05,sprintf('roadmap X85, restated (user decision 2026-11-22, plan X85 B1a): with K = 0.83 sum(G dz) (Hu 2006 eq. 4) up to +9.9 %%, with the ABAQUS rule (which Hu''s values follow): skew 50 %+.1f ... %+.1f %%, 70 %+.1f ... %+.1f %%, 90 %+.1f ... %+.1f %%',[s(2,50) s(2,70) s(2,90)]));
rows(end+1,:) = rec('DU8 the same 70 markers at skew 50 and 70 as the ratio to the same plate at skew 90 against Hu''s ratio (max |error|; the X84 form of DU1)',0, ...
    max(abs(E(c,4))),0.05,sprintf('roadmap X84 / X85: ratio skew 50 %+.1f ... %+.1f %%, 70 %+.1f ... %+.1f %%',[s(4,50) s(4,70)]));
rows(end+1,:) = rec('DU6 the other reading misses: N per unit inclined-edge length gives a median skew-50 error of the DU1 markers below -15 % (1 = yes)',1, ...
    double(m50 < -0.15),0,sprintf('roadmap X84: median %+.1f %%',100*m50));
G = {[0 0 90 0],2.6,[-0.2 -0.4 -0.6],[0.756 1.505 2.250]; [45 -45 90 0],3.0,[-0.5 -1 -1.5],[0.945 1.882 2.802]; [90 -90 90 0],2.6,[-0.5 -1 -1.5],[0.772 1.531 2.280]};
nl = struct('on',true,'steps',20,'tol',1e-8,'maxit',30,'imp',0.025); e2 = zeros(2,0);
for g = 1:3
    P = duPlate(repmat(G{g,1},1,5),1,50,G{g,2}*1e3*sind(50),[]); P.nlin = nl; S = plateSolveSkew(P);
    e2 = [e2, [duCurve(S,P.corners,G{g,2},G{g,3},false); duCurve(S,P.corners,G{g,2},G{g,3},true)]./G{g,4} - 1]; %#ok<AGROW>
end
rows(end+1,:) = rec('DU2 held-out Fig. 9 ([0/-0/90/0]5S, [45/-45/90/0]5S, [90/-90/90/0]5S, a/b = 1, skew 50, linear shear, imperfection 0.005 h): N at three u of each curve with u = mean x-displacement of the loaded edge (max |error|)',0, ...
    max(abs(e2(1,:))),0.05,sprintf('roadmap X84: %s %%',mat2str(round(100*e2(1,:),1))));
rows(end+1,:) = rec('DU7 the other reading misses: u = displacement of the loaded corner is off by more than 10 % at every DU2 point (1 = yes)',1, ...
    double(min(abs(e2(2,:))) > 0.10),0,sprintf('roadmap X84: corner %s %%',mat2str(round(100*e2(2,:),1))));
H7 = [2.276 2.604 3.071 3.236 2.978 2.178 1.827; 1.662 1.849 2.160 2.267 2.031 1.400 1.133; 1.52 1.733 1.960 2.044 1.782 1.178 0.91]; e3 = zeros(3,7);
for i = 1:3
    for j = 1:7
        P = duPlate(repmat([th(j) -th(j)],1,10),1,al(i),sind(al(i)),[]); P.analysis = 'buckle'; P.nmodes = 1;
        e3(i,j) = plateSolveSkew(P).buck.lambda(1)*1e-3/H7(i,j) - 1;
    end
end
rows(end+1,:) = rec('DU3 Fig. 7a (a/b = 1, [+-theta]10S, skew 50 / 70 / 90, 21 markers): linearized buckling loads with N per unit plate height (max |error|; not blind: seen in the X80 run)',0, ...
    max(abs(e3(:))),0.07,sprintf('roadmap X84: skew 50 %+.1f ... %+.1f %%, 70 %+.1f ... %+.1f %%, 90 %+.1f ... %+.1f %%',100*[min(e3,[],2) max(e3,[],2)]'));
uq = [-0.75 -1.5 -2.25 -3]; ro = [515.4 3];                       % Hahn-Tsai S6666 = 7.31 GPa^-3: K = S6666^(-1/3) [MPa], n = 3
C5 = {30,4.3,uq,[1.258 2.541 3.442 3.985],3.9,[-2.25 -3],[3.174 3.610]; 45,1.9,uq,[0.452 0.885 1.323 1.755],1.3,[-2.25 -2.93],[0.987 1.189]; ...
      60,1.3,uq,[0.311 0.609 0.901 1.193],1.1,[-2.25 -3],[0.836 1.057]};   % redigitised at 600 dpi: -0.75 of 45 / 60 (planned), 60 at -1.5 / -3 (after the first run; x84.source.txt)
e4 = []; e5 = [];
for g = 1:3
    a = repmat([C5{g,1} -C5{g,1}],1,10); P = duPlate(a,1,50,C5{g,2}*1e3*sind(50),[]); P.nlin = nl; S = plateSolveSkew(P);
    e4 = [e4, duCurve(S,P.corners,C5{g,2},C5{g,3},false)./C5{g,4} - 1]; %#ok<AGROW>
    P = duPlate(a,1,50,C5{g,5}*1e3*sind(50),ro); P.nlin = nl; S = plateSolveSkew(P);
    e5 = [e5, duCurve(S,P.corners,C5{g,5},C5{g,6},false)./C5{g,7} - 1]; %#ok<AGROW>
end
rows(end+1,:) = rec('DU4 Fig. 5 (a/b = 1, skew 50, [30/-30]10S, [45/-45]10S, [60/-60]10S), linear shear: N at u = -0.75 ... -3 mm, u = mean x-displacement of the loaded edge (max |error|; not blind)',0, ...
    max(abs(e4)),0.05,sprintf('roadmap X84: %s %%',mat2str(round(100*e4,1))));
rows(end+1,:) = rec('DU5 Fig. 5 nonlinear shear (S6666 = 7.31 GPa^-3, option 7) where the curve stands clear of the linear one: N at u = -2.25 / -3 mm (max |error|)',0, ...
    max(abs(e5)),0.05,sprintf('roadmap X84: %s %%',mat2str(round(100*e5,1))));
end
