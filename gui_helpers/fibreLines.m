function XY = fibreLines(th,sp)
% Module: gui_helpers (public)  |  used by: <GUI>
% parallel lines at angle th (deg) clipped to the square [-.5,.5]^2
c = cosd(th); s = sind(th); nx = -s; ny = c;
pmax = 0.5*(abs(c)+abs(s));
XY = [];
for p = (-pmax+sp/2):sp:pmax
    ulo = -inf; uhi = inf;
    for comp = 1:2
        if comp == 1, d = c; o = p*nx; else, d = s; o = p*ny; end
        if abs(d) > 1e-12
            u1 = (-0.5-o)/d; u2 = (0.5-o)/d;
            ulo = max(ulo,min(u1,u2)); uhi = min(uhi,max(u1,u2));
        elseif abs(o) > 0.5
            ulo = inf; uhi = -inf;
        end
    end
    if uhi > ulo
        XY = [XY; p*nx+ulo*c, p*ny+ulo*s; p*nx+uhi*c, p*ny+uhi*s; NaN NaN]; %#ok<AGROW>
    end
end
end
