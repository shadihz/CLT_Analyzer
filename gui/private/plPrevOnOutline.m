function [lx,ly] = plPrevOnOutline(p,xy)
% PLPREVONOUTLINE  the drawn part of support segment xy = [x1 y1 x2 y2]: all of it, except on the free outline, where only the
% parts that lie on an outline edge are kept (sampled, gaps as NaN; review finding V5).
% Module: gui (private)  |  used by: plPrevCons
lx = xy([1 3]); ly = xy([2 4]);
if ~p.tri(1), return; end
C = reshape(cell2mat(p.outline),[],2); nC = size(C,1); t = linspace(0,1,201)'; P = xy(1:2) + t*(xy(3:4) - xy(1:2));
on = false(numel(t),1); tol = 1e-6*max(p.a,p.b);
for e = 1:nC, on = on | arrayfun(@(i) ptSegDist(P(i,:),[C(e,:) C(mod(e,nC) + 1,:)]) < tol,(1:numel(t))'); end
P(~on,:) = NaN; lx = P(:,1)'; ly = P(:,2)';
end
