function C = gaNeighbours(g,A)
% Module: study (private)  |  used by: gaLocal
% neighbours of genome g (values 1..A): one gene changed, two genes changed (every pair of new values), two genes swapped
G = numel(g); C = zeros(0,G);
for i = 1:G
    for a = setdiff(1:A,g(i)), c = g; c(i) = a; C(end+1,:) = c; end %#ok<AGROW>
    for j = i+1:G
        c = g; c([i j]) = g([j i]); C(end+1,:) = c; %#ok<AGROW>
        [p,q] = ndgrid(setdiff(1:A,g(i)),setdiff(1:A,g(j))); D = repmat(g,numel(p),1); D(:,i) = p(:); D(:,j) = q(:); C = [C; D]; %#ok<AGROW>
    end
end
end
