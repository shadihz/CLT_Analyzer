function [z,zm,g] = poolNorm(E)
% Module: study (private)  |  used by: poolSelect
% the values of the environments E normalised by their means (z), the same after the modified-CV transformation (zm, modTransform,
% NCAMP 2.1.4.1), and the environment index of each value (g)
z = []; zm = []; g = [];
for j = 1:numel(E)
    z = [z; E(j).x/E(j).mean]; zm = [zm; modTransform(E(j).x,E(j).b)/E(j).mean]; g = [g; j*ones(E(j).n,1)]; %#ok<AGROW>
end
end
