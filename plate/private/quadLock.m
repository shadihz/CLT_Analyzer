function [owner,fixed] = quadLock(st,owner,fixed)
% Module: plate (private)  |  used by: quadConstraints
% fix the requested components of each pair (in the frame of the node) and record their owners
for p = 1:2
    for q = 1:2
        nodes = find(st.has(:,p) & st.req(:,p,q)); dd = 5*(nodes - 1) + (p == 1)*q + (p == 2)*(3 + q);
        owner(dd) = squeeze(st.ownP(nodes,p,q)); fixed(dd) = true;
    end
end
end
