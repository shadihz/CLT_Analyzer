function [T,useT] = quadFrameT(st,nd)
% Module: plate (private)  |  used by: plateSolveQ
% frame transformation U = T*U' to the edge frames of the constrained nodes (identity, useT false, without inclined constraints)
frame = st.frame; has = st.has;
rotN = find(any(abs(frame) > 1e-12,2),1); Ti = 1:nd; Tj = 1:nd; Tv = ones(1,nd);
for p = 1:2
    for n = find(abs(frame(:,p)) > 1e-12 & has(:,p))'
        i1 = 5*(n - 1) + 3*(p - 1) + 1; i2 = i1 + 1; cs = cos(frame(n,p)); sn = sin(frame(n,p));
        Tv([i1 i2]) = cs; Ti = [Ti i1 i2]; Tj = [Tj i2 i1]; Tv = [Tv -sn sn]; %#ok<AGROW>
    end
end
useT = ~isempty(rotN); T = sparse(Ti,Tj,Tv,nd,nd);
end
