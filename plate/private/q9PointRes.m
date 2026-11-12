function [rh,xp] = q9PointRes(m,Ue,PQ,xi,et)
% Module: plate (private)  |  used by: plateErrorQ
% finite element resultants of a 9-node mesh at the natural points (xi(i), et(i)) of every element: rh{i} E x 6 (E x 8 with the
% shear forces when PQ.As is given), xp{i} E x 2 their coordinates; the element field itself, not only its centre (roadmap X61)
sh = isfield(PQ,'As') && ~isempty(PQ.As); NM = zeros(1,6); if isfield(PQ,'NM') && ~isempty(PQ.NM), NM = PQ.NM(:)'; end
rh = repmat({zeros(m.E,6 + 2*sh)},1,numel(xi)); xp = repmat({zeros(m.E,2)},1,numel(xi));
for e = 1:m.E
    xy = m.X(m.elems(e,:),:); ue = Ue(e,:)';
    for i = 1:numel(xi)
        [B,Bs,~,N] = plateQ9B(xy,xi(i),et(i)); r = (PQ.ABD*B*ue)' - NM;
        if sh, r = [r (PQ.As*Bs*ue)']; end %#ok<AGROW>
        rh{i}(e,:) = r; xp{i}(e,:) = N*xy;
    end
end
end
