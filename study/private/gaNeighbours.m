function C = gaNeighbours(g,A)
% Module: study (private)  |  used by: gaLocal
% neighbours of genome g (values 1..A): every genome with one gene changed (two-gene changes and swaps were tried in X34: no
% measurable gain in the agreement of the runs, removed)
G = numel(g); C = repmat(g,G*(A-1),1); r = 0;
for i = 1:G, for a = setdiff(1:A,g(i)), r = r + 1; C(r,i) = a; end, end
end
