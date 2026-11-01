function FIm = mechFI(s,e,mrow,Me,F)
% Module: failure (private)  |  used by: failMech
% linearised failure index of every mechanism for stresses s and strains e (ply axes), nr x 7
mrow = mrow(:); nr = size(s,1); FIm = zeros(nr,7); mc = F.mech;
s1 = s(:,1); s2 = s(:,2); t = abs(s(:,3)); e1 = e(:,1); e2 = e(:,2); g = abs(e(:,3));
Xt = Me.Xt(mrow); Xc = Me.Xc(mrow); Yt = Me.Yt(mrow); Yc = Me.Yc(mrow); Ss = Me.S(mrow);
E1 = Me.E1(mrow)*1e3; E2 = Me.E2(mrow)*1e3; G12 = Me.G12(mrow)*1e3;
if mc.on(1)
    switch mc.crit(1)
        case 1, v = max(s1,0)./Xt;
        case 2, v = max(e1,0)./(Xt./E1);
        otherwise, v = (s1 > 0).*sqrt((s1./Xt).^2 + (t./Ss).^2);
    end
    FIm(:,1) = v;
end
if mc.on(2)
    switch mc.crit(2)
        case 1, v = max(-s1,0)./Xc;
        case 2, v = max(-e1,0)./(Xc./E1);
        otherwise                                   % Budiansky-Fleck kinking with shear
            gy = Ss./G12; phi0 = mc.phi0*pi/180;
            v = (s1 < 0).*(max(-s1,0).*(gy + phi0) + t)./Ss;
    end
    FIm(:,2) = v;
end
if mc.on(3)
    switch mc.crit(3)
        case 1, v = max(s2,0)./Yt;
        case 2, v = max(e2,0)./(Yt./E2);
        otherwise, v = (s2 > 0).*sqrt((s2./Yt).^2 + (t./Ss).^2);
    end
    FIm(:,3) = v;
end
if mc.on(4)
    switch mc.crit(4)
        case 1, v = max(-s2,0)./Yc;
        case 2, v = max(-e2,0)./(Yc./E2);
        otherwise, v = (s2 < 0).*sqrt((s2./Yc).^2 + (t./Ss).^2);
    end
    FIm(:,4) = v;
end
if mc.on(5)
    if mc.crit(5) == 1, v = t./Ss; else, v = g./(Ss./G12); end
    FIm(:,5) = v;
end
if mc.on(7)                                         % shear-lag development-length check
    le = mc.le*ones(nr,1);
    if isfield(mc,'leVec') && numel(mc.leVec) == nr, le = mc.leVec(:); end
    cap = 4*mc.ifss*max(le,1e-9)./(mc.d*1e-3);      % fibre stress that the interface can transfer [MPa]
    FIm(:,7) = (Me.Tg0(mrow) > 0).*(max(s1,0)./mc.vf)./cap;
end
end
