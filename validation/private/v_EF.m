function [rows,ws] = v_EF(rows)
% EF. Adams et al. 2003 (DOT/FAA/AR-03/63) V-notched rail shear, apparent gauge modulus (roadmap X98, docs/plans/X98.md): the case-study
%   model (test section 28 x 56.4 mm, two 90 deg notches 12.7 mm deep, left rail fixed, right rail a rigid edge moved v = 0.05 mm with u
%   held) on a 160 x 352 grid. Ratio = (rail force / (31.0 mm x 2.0 mm)) / gauge shear strain / G12, the strain from the nodal
%   displacement gradient on the centre line, averaged over the gauge length (Adams sec. 4.8). References: CalculiX 2.24 runs of the
%   same section in plane stress and of the full specimen bonded to steel rails in 3-D (benchmarks/adams2003_x98.source.txt).
%   The paper's own FE (1.07-1.11 for [0]16, about 1.007 for [0/90]4S) is not reproduced by any of these models (X98 outcome C).
ws = struct(); h = repmat([0 90],1,4);
g = [efGauges(zeros(1,16)); efGauges([h fliplr(h)])];   % [0]16, [0/90]4S
rows(end+1,:) = rec('EF1 V-notched rail shear (Adams 2003 case-study model, 160 x 352 grid): full notch-to-notch gauge against equilibrium, ratio 1 ([0]16, [0/90]4S; max |ratio - 1|)',0, ...
    max(abs(g(:,4) - 1)),0.02,sprintf('roadmap X98: full gauge %s',mat2str(g(:,4)',4)));
d1 = [1.1927 1.1888 1.1510; 1.0700 1.0677 1.0476];   % CalculiX CPS6 plane stress, same section, rigid edges, 46 510 elements
e2 = g(:,1:3)./d1 - 1;
rows(end+1,:) = rec('EF2 V-notched rail shear: centre, 6.4 and 19.1 mm gauge ratios against an independent plane-stress model (CalculiX CPS6, same section; max |relative difference|)',0, ...
    max(abs(e2(:))),0.01,sprintf('roadmap X98: tool %s, CalculiX %s',mat2str(g(:,1:3),4),mat2str(d1,5)));
d3 = [1.1846 1.1813 1.1500; 1.0670 1.0649 1.0469];   % CalculiX C3D15, 76.2 mm specimen bonded to steel rails, 25.4 mm section, mid-plane
e5 = g(:,1:3)./d3 - 1;
rows(end+1,:) = rec('EF5 V-notched rail shear: centre, 6.4 and 19.1 mm gauge ratios against a 3-D model of the specimen bonded to elastic steel rails (CalculiX C3D15; max |relative difference|)',0, ...
    max(abs(e5(:))),0.015,sprintf('roadmap X98: CalculiX 3-D %s (paper FE 1.07-1.11 and 1.007 not reproduced)',mat2str(d3,5)));
end

function r = efGauges(ang)
% gauge ratios [centre 6.4 19.1 full] of the case-study model with ply angles ang (AS4/3501-6, Adams Table 2, 0.125 mm plies)
m = modelNew(); S = materialSchema(); j = @(p) find(strcmp({S.prop},p)) + 1; q = m.mats(1,:); q{1} = 'AS4/3501-6 (Adams 2003, EF)';
q{j('E1')} = 141.34; q{j('E2')} = 9.17; q{j('G12')} = 6.07; q{j('nu12')} = 0.25; q{j('G13')} = 6.07; q{j('G23')} = 3.59;
n = numel(ang); m.mats = q; m.layers = [repmat(q(1),n,1) num2cell(ang(:)) repmat({0.125},n,1)];
[m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
a = 28; b = 56.4; m.plate.a = a; m.plate.b = b; m.plate.nx = 160; m.plate.ny = 352; m.plate.p = 0; m.plate.rigidDisp = [0 0.05];
C = @(ty,rg,xy,f) [{true,ty,rg} num2cell(xy) num2cell(logical(f))];
m.plate.constraints = [C('Fixed (all DOF)','Left edge (x=0)',[0 0 0 b],[1 1 1 1 1]); C('Custom (use DOF flags)','Right edge (x=a)',[a 0 a b],[0 0 1 1 1]); ...
    C('Rigid edge (prescribed u, v)','Right edge (x=a)',[a 0 a b],[1 1 0 0 0])];
m.plate.cutouts = {true,'V-notch bottom',14,12.7,90,0.2; true,'V-notch top',14,43.7,90,0.2};
pr = modelPlateSolve(m,'static'); R = pr.Res;
tau = abs(R.react(3,2))/(31*2); xs = R.X(:,1)'; ys = R.Y(1,:)';
[~,gu] = gradient(R.u',xs,ys); [gv,~] = gradient(R.v',xs,ys); k = abs(xs - 14) < 1e-9; gc = gu(:,k) + gv(:,k);
ga = @(L) efMean(ys,gc,abs(ys - b/2) <= L/2 + 1e-9);
r = tau/6070./[interp1(ys,gc,b/2) ga(6.4) ga(19.1) ga(31)];
end

function v = efMean(y,g,k)
% mean of g over the nodes k by the trapezoid rule
v = trapz(y(k),g(k))/(max(y(k)) - min(y(k)));
end
