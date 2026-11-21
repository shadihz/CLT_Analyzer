function [rows,ws] = v_DW(rows)
% DW. small-strain range of the large-deflection model (roadmap X83, plan docs/plans/X83.md stage B1b, benchmarks/x83.source.txt): a
%   result warns when its largest membrane strain exceeds 2 % (Hu 1995 Fig. 5 softens beyond it: finite membrane strain, not modelled).
%   Tolerances fixed in the plan before the first run.
ws = struct(); ln = @(N) [1 0 0 N 0 0; 2 0 0 -N 0 0]; nl = struct('on',true,'steps',10,'tol',1e-8,'maxit',30);
P = dsHu([45 -45 45 -45 -45 45 -45 45],16,[]); P.nlin = nl;                % Hu's [45/-45]2s plate of DS6 (strain about N / 1640 %)
N = [7400 4100 2460 1640 -4100]; hit = false(2,5);                        % u about -0.45 / -0.25 / -0.15 / -0.10 cm; tension 2.5 %
for k = 1:5
    Q = P; Q.lines = ln(N(k)); hit(1,k) = any(contains(plateSolve(Q).warn,'small-strain range'));
    if k == 2 || k == 3, hit(2,k) = any(contains(plateSolveQ(drPQ(Q,drMesh(Q.a,Q.b,8,8,9,0))).warn,'small-strain range')); end
end
rows(end+1,:) = rec('DW1 large deflection warns above 2 % membrane strain: Hu 1995 Fig. 5 plate at compressive strains of about 4.4 / 2.5 % warns, at 1.5 / 1.0 % not, in tension at 2.5 % warns (grid), and the nine-node general mesh at 2.5 % warns, at 1.5 % not (1 = all as expected)',1, ...
    double(isequal(hit,logical([1 1 0 0 1; 0 1 0 0 0]))),0,sprintf('roadmap X83: grid %s, general mesh %s (tension case added after the mutation lever)',mat2str(hit(1,:)),mat2str(hit(2,2:3))));
end
