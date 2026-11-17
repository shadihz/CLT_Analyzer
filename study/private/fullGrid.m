function D = fullGrid(k,v)
% Module: study (private)  |  used by: doeDesign
% every combination of the levels v for k factors, the first factor changing fastest (Yates order for v = [-1 1])
g = cell(1,k); [g{:}] = ndgrid(v);
D = reshape(cat(k+1,g{:}),[],k);
end
