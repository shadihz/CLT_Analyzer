function [rows,ws] = v_J(rows)
% J. probe and path values (roadmap C4)
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li; a = fx_.a; b = fx_.b;
fx_ = fixture('H'); ResH = fx_.ResH;
PJ = ssPlateInput(Ri,Li,a,b,16,16); PJ.press = [1 0 0 a b]; ResJ = plateSolve(PJ);
vlin = ResJ.X + 2*ResJ.Y;                                      % linear nodal field
o1 = plateProbe(ResJ,vlin,'node',[33.3 71.1]);
rows(end+1,:) = rec('J1 probe of a linear nodal field at (33.3, 71.1)',33.3 + 2*71.1,o1.v,1e-12,'bilinear interpolation is exact for linear fields');
o2 = plateProbe(ResJ,vlin,'node',[0 0],[a b],11);
rows(end+1,:) = rec('J2 path probe: field at the end of the diagonal',a + 2*b,o2.v(end),1e-12,'end point of the path');
rows(end+1,:) = rec('J3 path probe: path length [mm]',hypot(a,b),o2.s(end),1e-12,'distance along the path');
vcx = mean(ResJ.X(ResJ.nodes),2);                              % element field = x of the element centroid
o3 = plateProbe(ResJ,vcx,'elem',[33.3 71.1]);
rows(end+1,:) = rec('J4 element probe returns the value of the element containing the point',(floor(33.3/(a/16)) + 0.5)*(a/16),o3.v,1e-12,'centroid x of that element');
o4 = plateProbe(ResH,double(ResH.active),'elem',[a/2 b/2]);    % centre of the circular hole of check H4
rows(end+1,:) = rec('J5 probe inside a cutout gives no value (NaN)',1,double(isnan(o4.v)),0,'removed element');
o5 = plateProbe(ResJ,vlin,'node',[a + 5 b/2]);
rows(end+1,:) = rec('J6 probe outside the plate gives no value (NaN)',1,double(isnan(o5.v)),0,'outside the plate');
ws = struct();
ws.ResJ = ResJ;
end
