function [ax,ay,why] = meshAttractCut(P)
% Module: plate (private)  |  used by: plateMeshAdvice
% grading attractors [from to] of the cutouts: rectangle edges, circular hole span, V-notch root
ax = zeros(0,2); ay = zeros(0,2); why = {};
if ~isfield(P,'cut'), return; end
for r = 1:size(P.cut,1)
    c = P.cut(r,:);
    if c(1) == 1
        ax = [ax; c([2 2]); c([4 4])]; ay = [ay; c([3 3]); c([5 5])]; why{end+1} = sprintf('rectangular cutout %g..%g x %g..%g',c(2),c(4),c(3),c(5)); %#ok<AGROW>
    elseif c(1) == 2
        ax(end+1,:) = c(2) + [-1 1]*c(4); ay(end+1,:) = c(3) + [-1 1]*c(4); why{end+1} = sprintf('circular hole at (%g, %g)',c(2),c(3)); %#ok<AGROW>
    else
        ax(end+1,:) = c([2 2]); ay(end+1,:) = c([3 3]); why{end+1} = sprintf('V-notch root at (%g, %g)',c(2),c(3)); %#ok<AGROW>
    end
end
end
