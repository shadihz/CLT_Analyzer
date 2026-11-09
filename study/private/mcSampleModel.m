function [Mi,Li] = mcSampleModel(M,L,rv,x,isStr)
% Module: study (private)  |  used by: mcStress, mcUltimate
% material table and layup of one sample x (1 x nr): random moduli, thicknesses and angles (angles keep their signs)
Mi = M; Li = L;
for jj = find(~isStr & ~strcmp({rv.kind},'load'))
    r = rv(jj);
    switch r.kind
        case 'mat',   Mi.(r.prop)(r.mat) = x(jj);
        case 'thick', Li.t(r.plies) = x(jj);
        case 'angle', sg = sign(L.th(r.plies)); sg(sg == 0) = 1; Li.th(r.plies) = sg*x(jj);
    end
end
end
