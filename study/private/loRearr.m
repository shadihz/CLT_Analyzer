function u = loRearr(C,rem,ww)
% Module: study (private)  |  used by: layupOptimise, loCountBounds
% rearrangement bound per buckling mode: the best remaining stacks (counts rem) on the outermost positions (bending weights ww)
u = zeros(size(C,1),1); if isempty(ww), return; end
Cs = C(:,repelem(1:size(C,2),rem)); u = sort(Cs,2,'descend')*ww(:);
end
