function ref = plateGroupRef(code,Res,Rec)
% Module: gui_helpers (public)  |  used by: <GUI>
% largest magnitude among the fields that share units with field "code"
am = @(a) max([0; abs(a(:))]);
ref = 0;
switch code
    case {1,2,3},    ref = max([am(Res.w) am(Res.u) am(Res.v)]);
    case {4,5},      ref = max([am(Res.bx) am(Res.by)]);
    case {6,7,8},    if ~isempty(Rec), ref = max([am(Rec.Nx) am(Rec.Ny) am(Rec.Nxy)]); end
    case {9,10,11},  if ~isempty(Rec), ref = max([am(Rec.Mx) am(Rec.My) am(Rec.Mxy)]); end
    case {12,13,14,15,16,17}
        if ~isempty(Rec)
            ref = max([am(Rec.sg1) am(Rec.sg2) am(Rec.st12) am(Rec.sgx) am(Rec.sgy) am(Rec.stxy)]);
        end
    case {24,25,26}, if ~isempty(Rec), ref = max([am(Rec.txz) am(Rec.tyz) am(Rec.sz)]); end
end
end
