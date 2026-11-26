function [rows,ws] = v_DZ(rows)
% DZ. transverse-shear rule advice (roadmap X89, plan docs/plans/X89.md, benchmarks/x89.source.txt): our 3-D angle-ply strip solution
%   against Pagano 1970 (J. Compos. Mater. 4, 330-343), FSDT with the rules against it, and the accuracy-report advice. 5/6 stays the
%   default (stage A: no rule wins everywhere; user decision 2026-11-26, B3).
ws = struct(); z6 = zeros(6,1); H = defaultEnv(); th = 0:15:90; Qr = @(t) dzQ(paganoC6(t)/1e3);
% DZ1 Table 1: plane-stress Q11 of one Pagano layer at theta (x 10^6 psi, E_T = 10^6 psi); paganoC6 is in MPa with E_T = 1 GPa
T1 = [25.063 21.978 14.629 7.1416 2.5993 1.1415 1.0025]; q = arrayfun(Qr,th);
rows(end+1,:) = rec('DZ1 Pagano 1970 Table 1: reduced stiffness Q11 of one layer at theta = 0 ... 90 deg (max relative error)',0,max(abs(q./T1 - 1)),1e-4, ...
    sprintf('roadmap X89: %s',mat2str(round(q,4))));
% DZ2 Fig. 8: three-layer +t/-t/+t (h/4, h/2, h/4), w* = w(3-D) / w(CPT), w(CPT) = 12 S^4 / (pi^4 Q11); digitised before the run
R8 = [4 15 4.163; 4 30 3.922; 4 45 3.014; 4 60 1.911; 4 75 1.368; 10 15 1.534; 10 30 1.534; 10 45 1.370; 10 60 1.161]; e8 = zeros(1,9);
for i = 1:9
    S = R8(i,1); t = R8(i,2);
    e8(i) = cylBend3D({paganoC6(t),paganoC6(-t),paganoC6(t)},[0.25 0.5 0.25],S)/(12e-3*S^4/(pi^4*Qr(t)))/R8(i,3) - 1;   % Q11 in GPa, C6 in MPa
end
rows(end+1,:) = rec('DZ2 Pagano 1970 Fig. 8 (three-layer +theta/-theta/+theta, theta = 15 ... 75, S = 4 and 10): our 3-D strip deflection w* within 3 % of the digitised curves (max relative error)',0, ...
    max(abs(e8)),0.03,sprintf('roadmap X89: %s %% (15 / 30 merged at S = 10)',mat2str(round(100*e8,1))));
% DZ3 the advised rule (ABAQUS rule for pure +-theta laminates, equilibrium otherwise) against 3-D at S = 10 and 20, 11 laminates
Mp = isotropicMaterial('dzP',25,0.25,1000); Mp.E2 = 1; Mp.G12 = 0.5; Mp.G13 = 0.5; Mp.G23 = 0.2;
lam = {[15 -15 15 -15 -15 15 -15 15],[30 -30 30 -30 -30 30 -30 30],[45 -45 45 -45 -45 45 -45 45],[60 -60 60 -60 -60 60 -60 60],[75 -75 75 -75 -75 75 -75 75], ...
       [0 90 90 0],[0 90 0],[0 45 -45 90 90 -45 45 0],[45 -45 0 90 90 0 -45 45],[90 0 0 90],[30 -30 0 0 -30 30]};
ea = []; e6 = [];
for c = 1:numel(lam)
    a = lam{c}; n = numel(a); L = makeLaminate(Mp,'dzP',a,1/n); R = cltAnalyze(Mp,L,z6,0,H); rule = 'equilibrium'; if c <= 5, rule = 'abaqus'; end
    for S = [10 20]
        w3 = cylBend3D(arrayfun(@paganoC6,a,'UniformOutput',false),ones(1,n)/n,S);
        ea(end+1) = cylBendFSDT(R.D,shearStiffness(R,L,rule),S)/w3 - 1; e6(end+1) = cylBendFSDT(R.D,shearStiffness(R,L,5/6),S)/w3 - 1; %#ok<AGROW>
    end
end
rows(end+1,:) = rec('DZ3 advised transverse-shear rule (ABAQUS rule for pure +-theta laminates, equilibrium otherwise) against 3-D cylindrical bending, 11 laminates at side / h = 10 and 20 (max |error|)',0, ...
    max(abs(ea)),0.035,sprintf('roadmap X89, tolerance set from the stage A numbers (not blind): advised %+.1f ... %+.1f %%, 5/6 %+.1f ... %+.1f %%',100*min(ea),100*max(ea),100*min(e6),100*max(e6)));
% DZ4 the accuracy report of a moderately thick plate gives the advice and no longer claims the factor 5/6
L = makeLaminate(Mp,'dzP',[0 90 90 0],0.5); R = cltAnalyze(Mp,L,z6,0,H); P = ssPlateInput(R,L,30,30,6,6); P.press = [0.01 0 0 30 30];
Res = plateSolve(P); acc = plateAccuracy(P,Res,R.h,plateLinearityCheck(Res,R.h,false),[]); t = strjoin(acc.lines,' ');
rows(end+1,:) = rec('DZ4 accuracy report of a moderately thick plate (side / h = 15) advises the transverse-shear rule and does not claim 5/6 (1 = yes)',1, ...
    double(contains(t,'ABAQUS rule for pure') && contains(t,'equilibrium') && ~contains(t,'(shear factor 5/6)')),0,'roadmap X89');
end

function q = dzQ(C)
% plane-stress reduced stiffness Q11 from a 3-D stiffness [x y z yz xz xy]
S = inv(C); Q = inv(S([1 2 6],[1 2 6])); q = Q(1,1);
end
