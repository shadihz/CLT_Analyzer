function [as,at,why] = quadSideAttract(C,c)
% Module: plate (private)  |  used by: quadAttract
% attractors in (s, t) of the fixed or clamped edge constraints c that lie on a side of the four-sided plate with corners C: side 1
% (C1-C2) t = 0, side 2 s = 1, side 3 t = 1, side 4 s = 0 (inclined sides included)
as = zeros(0,2); at = zeros(0,2); why = {}; L = max(max(C) - min(C)); val = [0 1 1 0];
for r = 1:numel(c)
    if ~((c(r).dof(4) && c(r).dof(5)) || (c(r).dof(1) && c(r).dof(2))), continue; end
    for j = 1:4
        sd = [C(j,:) C(mod(j,4) + 1,:)];
        if max(ptSegDist([c(r).x1 c(r).y1],sd),ptSegDist([c(r).x2 c(r).y2],sd)) < 1e-6*L
            if mod(j,2), at(end+1,:) = val([j j]); else, as(end+1,:) = val([j j]); end %#ok<AGROW>
            why{end+1} = sprintf('fixed or clamped side %d',j); %#ok<AGROW>
        end
    end
end
end
