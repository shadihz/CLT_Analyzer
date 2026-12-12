function [rows,ws] = v_EB(rows)
% EB. Nemeth 1990 (NASA TP-3007) Table 8: analytic buckling loads of the square plates without a cutout (loaded edges clamped and
%   uniformly shortened, unloaded edges simply supported, 9.5 x 9.5 in, nominal ply data and thickness). The paper's analysis is
%   classical plate theory without D16 / D26 and with free Poisson expansion (its P / end shortening / t equals E1 for [0_10]s);
%   the aluminium row matches E = 10.0e6 psi (the text gives 11.0e6). GUI model path (modelPlateSolve): loaded ends Clamped + Roller
%   (u), v held at one point; transverse shear moduli x 100 (classical limit), 40 x 40 grid (30 x 30: +0.7 to +1.0 %, converging to
%   the classical Ritz values). D16 / D26 stay in (-0.3 to -0.5 % against Table 8). Without the Poisson-free ends and the 9.5 in
%   length (the first case-study model: 10 in, one end fixed in u, v) the loads were up to 17 % low (case study 2026-12-10).
ws = struct(); psi = 6.894757e-6; in = 25.4; lb = 4.448222;
lam = {zeros(1,10),0.11; 90*ones(1,10),0.11; repmat([0 90],1,5),0.11; repmat([30 -30],1,6),0.1176; repmat([45 -45],1,6),0.13; repmat([60 -60],1,6),0.1176};
t8 = [9272 2473 6544 9898 10962 5944]; e = zeros(1,6);
for k = 1:6, e(k) = ebLoad(lam{k,1},lam{k,2},[18.5e6*psi 1.6e6*psi 0.832e6*psi 0.35],in,lb)/t8(k) - 1; end
rows(end+1,:) = rec('EB1 Nemeth 1990 Table 8, square plates without a cutout ([0_10]s, [90_10]s, [(0/90)5]s, [(+-30/45/60)6]s): buckling load against the paper''s analysis (max |relative error|)',0, ...
    max(abs(e)),0.01,sprintf('NASA TP-3007 Table 8: %s',mat2str(e,2)));
ea = ebLoad(0,0.0647,[10e6*psi 10e6*psi 10e6*psi/2.66 0.33],in,lb)/1773 - 1;
rows(end+1,:) = rec('EB2 Nemeth 1990 Table 8, aluminium plate (E 10.0e6 psi, nu 0.33, t 0.0647 in): buckling load against the paper''s analysis (relative error)',0, ...
    abs(ea),0.01,sprintf('NASA TP-3007 Table 8: %.4f',ea));
end

function P = ebLoad(half,t,E,in,lb)
% buckling load [lb] of the 9.5 in square plate: half = ply angles of one half of the symmetric layup (scalar 0 = one isotropic layer),
% t = thickness [in], E = [E1 E2 G12 nu12] (GPa, -)
m = modelNew(); S = materialSchema(); j = @(p) find(strcmp({S.prop},p)) + 1; r = m.mats(1,:); r{1} = 'Nemeth 1990 (EB)';
r{j('E1')} = E(1); r{j('E2')} = E(2); r{j('G12')} = E(3); r{j('nu12')} = E(4); r{j('G13')} = 100*E(3); r{j('G23')} = 100*E(3);
ang = [half fliplr(half)]; if isscalar(half), ang = half; end
n = numel(ang); m.mats = r; m.layers = [repmat(r(1),n,1) num2cell(ang(:)) repmat({t*in/n},n,1)];
[m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
a = 9.5*in; m.plate.a = a; m.plate.b = a; m.plate.nx = 40; m.plate.ny = 40; m.plate.p = 0; m.plate.nmodes = 1;
C = @(ty,rg,xy,f) [{true,ty,rg} num2cell(xy) num2cell(logical(f))];
m.plate.constraints = [C('Clamped','Left edge (x=0)',[0 0 0 a],[0 0 1 1 1]); C('Roller (in-plane normal)','Left edge (x=0)',[0 0 0 a],[1 0 0 0 0]); ...
    C('Clamped','Right edge (x=a)',[a 0 a a],[0 0 1 1 1]); C('Pinned / soft SS (w only)','Bottom edge (y=0)',[0 0 a 0],[0 0 1 0 0]); ...
    C('Pinned / soft SS (w only)','Top edge (y=b)',[0 a a a],[0 0 1 0 0]); C('Custom (use DOF flags)','Segment / point',[0 a/2 0 a/2],[0 1 0 0 0])];
m.plate.distLoads = {true,'Edge line load (q [N/mm])','Right',0,0,0,0,-10,0,0};
pr = modelPlateSolve(m,'buckle'); P = pr.eig.val(1)*10*a/lb;
end
