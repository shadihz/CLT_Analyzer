function st = quadConsPairs(st,s,idx,phi,c)
% Module: plate (private)  |  used by: quadConstraints
% record the in-plane (dof 1,2) and rotation (dof 4,5) requests of constraint c at nodes idx in the frame angle phi; a node already
% held in another frame becomes a conflict (lfC, phiC: the components and frame of the conflicting row; all true after a second conflict, X88)
frame = st.frame; has = st.has; req = st.req; conf = st.conf; ownP = st.ownP; cConf = st.cConf; lfC = st.lfC; phiC = st.phiC;
for p = 1:2
    lf = logical(s.dof(3*p - 2 + (0:1)));                    % pair 1: dof 1,2 ; pair 2: dof 4,5
    if ~any(lf), continue; end
    for n = idx'
        if ~has(n,p)
            has(n,p) = true; frame(n,p) = phi; req(n,p,:) = lf; ownP(n,p,lf) = c;
        elseif abs(frame(n,p) - phi) < 1e-9
            nw = lf(:) & ~squeeze(req(n,p,:)); req(n,p,:) = squeeze(req(n,p,:)) | lf(:); ownP(n,p,nw) = c;
        else
            lfC(n,p,:) = lf(:) | conf(n,p); phiC(n,p) = phi; conf(n,p) = true; cConf(n,p) = c;
        end
    end
end
st = struct('frame',frame,'has',has,'req',req,'conf',conf,'ownP',ownP,'cConf',cConf,'lfC',lfC,'phiC',phiC);
end
