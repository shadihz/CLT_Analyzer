function [ax,ay,why] = meshAttractPts(P)
% Module: plate (private)  |  used by: plateMeshAdvice
% grading attractors of the point loads with a non-zero force or moment, and of the constraints (consAttract)
ax = zeros(0,2); ay = zeros(0,2); why = {};
if isfield(P,'pts')
    for r = find(any(abs(P.pts(:,3:7)) > 0,2))'
        ax(end+1,:) = P.pts(r,[1 1]); ay(end+1,:) = P.pts(r,[2 2]); why{end+1} = sprintf('point load at (%g, %g)',P.pts(r,1),P.pts(r,2)); %#ok<AGROW>
    end
end
if ~isfield(P,'cons'), return; end
for r = 1:numel(P.cons)
    [axr,ayr,w] = consAttract(P.cons(r)); ax = [ax; axr]; ay = [ay; ayr]; why = [why w]; %#ok<AGROW>
end
end
