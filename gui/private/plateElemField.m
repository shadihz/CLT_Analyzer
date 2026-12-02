function v = plateElemField(Res,Rec,code,k,sf)
% PLATEELEMFIELD  element field of the plate result by the field code of the Show list (6-30): recovered resultants, ply stresses
% of layer k (0 = critical ply) on surface sf, failure indices, interface stresses, energy release rates, secant ratio
% (old GUI elemField with elemPly, elemInterface, elemEnergy, elemSecant).
% Module: gui (private)  |  used by: ptWorst (S4b: the field maps)
E = numel(Rec.Nx);
fd = struct('c6','Nx','c7','Ny','c8','Nxy','c9','Mx','c10','My','c11','Mxy','c19','FImax','c20','crit','c23','delMax','c27','mechGov');
cf = sprintf('c%d',code); if isfield(fd,cf), v = Rec.(fd.(cf)); return; end
switch code
    case {12,13,14,15,16,17}
        ply = k*ones(E,1); if k == 0, ply = Rec.crit; end
        arr = {Rec.sg1,Rec.sg2,Rec.st12,Rec.sgx,Rec.sgy,Rec.stxy}; a = arr{code-11}; v = a(sub2ind([E size(Rec.sg1,2)],(1:E)',2*(ply-1)+sf));
    case 18
        v = Rec.FImax; if k > 0, v = Rec.FIply(:,k); end
    case {24,25,26,28,29}, v = plateIfField(Rec,code,E);
    case 30, v = plateSecantField(Res,k,E);
    otherwise, v = min(Rec.SRmin,10);
end
end
