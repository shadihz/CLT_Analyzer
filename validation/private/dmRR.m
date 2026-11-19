function [fl,fn] = dmRR(th,crit,flN)
% Reddy and Reddy 1992 Table 4 (SS1): 229 x 127 mm plate of Kam's Table 3 material, 16 plies of 0.127 mm (th = half lay-up), simply
% supported with immovable edges, uniform load, 9 x 5 nine-node mesh, 2 x 2 Gauss points: linear fl and nonlinear fn first-ply failure
% loads as FLD = (q/E2)(a/h)^4; flN = largest FLD of the nonlinear run. Module: validation (private)  |  used by: v_DM
m = matNames(); M = libraryMaterial({m.T300});
v = {'E1',132.5;'E2',10.8;'G12',5.7;'G13',5.7;'G23',3.4;'nu12',0.24;'Xt',1515;'Xc',1697;'Yt',43.8;'Yc',43.8;'S',86.9};
for k = 1:size(v,1), M.(v{k,1}) = v{k,2}; end
H = defaultEnv(); H.on = false; z6 = zeros(6,1); a = 229; b = 127; u = 10.8e3*(16*0.127/a)^4;   % pressure of FLD = 1
L = makeLaminate(M,1,[th fliplr(th)],0.127); R = cltAnalyze(M,L,z6,0,H);
P = ssPlateInput(R,L,a,b,9,5); Pf = ssPlateInput(R,L,a,b,9,5,'In-plane fixed (u,v)'); P.cons = [P.cons Pf.cons];
P.corners = [0 0; a 0; a b; 0 b]; P.map = [9 5]; P.order = 9; P.press = [u 0 0 a b];
Rl = plateSolveSkew(P); P.press(1) = flN*u; P.nlin = struct('on',true,'steps',25,'tol',1e-6,'maxit',30); Rn = plateSolveSkew(P);
g = 1/sqrt(3); gp = [-g -g; g -g; g g; -g g]; fl = zeros(1,numel(crit)); fn = fl;
for c = 1:numel(crit)
    F = defaultFail(crit(c)); fl(c) = plateFailurePoints(Rl,R,L,F,z6,gp).lambda; fn(c) = flN*plateFailurePoints(Rn,R,L,F,z6,gp).lambda;
end
end
