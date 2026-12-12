function st = quadConflicts(st)
% Module: plate (private)  |  used by: quadConstraints
% conflicting frames at a node: lock both global components (owner of a component not yet owned = the conflicting constraint).
% st.split rows [node pair row1 angle1 row2 angle2]: two rows that hold one direction each (angle of the held direction), X88
st.split = zeros(0,6);
for p = 1:2
    for n = find(st.conf(:,p))'
        r1 = squeeze(st.req(n,p,:)); r2 = squeeze(st.lfC(n,p,:));
        if nnz(r1) == 1 && nnz(r2) == 1, st.split(end+1,:) = [n p st.ownP(n,p,r1) st.frame(n,p) + (find(r1) - 1)*pi/2 st.cConf(n,p) st.phiC(n,p) + (find(r2) - 1)*pi/2]; end
        st.frame(n,p) = 0; st.has(n,p) = true; st.req(n,p,:) = true;
        for q = 1:2, if st.ownP(n,p,q) == 0, st.ownP(n,p,q) = st.cConf(n,p); end, end
    end
end
end
