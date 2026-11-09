function st = quadConflicts(st)
% Module: plate (private)  |  used by: quadConstraints
% conflicting frames at a node: lock both global components (owner of a component not yet owned = the conflicting constraint)
for p = 1:2
    for n = find(st.conf(:,p))'
        st.frame(n,p) = 0; st.has(n,p) = true; st.req(n,p,:) = true;
        for q = 1:2, if st.ownP(n,p,q) == 0, st.ownP(n,p,q) = st.cConf(n,p); end, end
    end
end
end
