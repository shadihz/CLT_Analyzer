function g = plateNotchOutline(a,b,xt,yt,alpha,rho,edge)
% PLATENOTCHOUTLINE  geometry of a symmetric V-notch in the rectangle a x b (roadmap B7): axis normal to the notched plate edge.
%   g = plateNotchOutline(a,b,xt,yt,alpha,rho,edge)  (xt,yt) = deepest point of the notch, alpha = full opening angle [deg], rho = root radius [mm], 0 = sharp,
%   edge = notched edge 1 bottom, 2 right, 3 top, 4 left (omitted, empty or 0: the nearest edge).
%   g.C (4 x 2 plate corners, counter-clockwise, C1 -> C2 = notched edge), g.tE, g.nA (unit vectors along the edge and into the plate),
%   g.ct (root centre), g.M1, g.M2 (mouth), g.tg1, g.tg2 (flank tangent points on the root arc), g.depth, g.edge (1 bottom, 2 right, 3 top, 4 left),
%   g.poly (n x 2 outline of the removed region: mouth, flank, root, flank).
% Module: plate (public)  |  used by: plateSolve, plateNotchMesh, plateSingularities, <GUI>
if ~(alpha >= 0 && alpha <= 170), error('plateNotchOutline:alpha','The opening angle must be in 0 ... 170 degrees.'); end
if ~(rho >= 0), error('plateNotchOutline:rho','The root radius must not be negative.'); end
tip = [xt yt]; dE = [yt a - xt b - yt xt];
if nargin < 7 || isempty(edge) || edge == 0, [depth,edge] = min(dE); else, depth = dE(edge); end
if ~(min(dE) > 0), error('plateNotchOutline:place','The notch root must lie inside the plate.'); end
if rho >= depth, error('plateNotchOutline:rho','The root radius must be smaller than the notch depth.'); end
corners = [0 0; a 0; a b; 0 b]; C = corners(mod(edge - 1 + (0:3),4) + 1,:);
tE = (C(2,:) - C(1,:))/norm(C(2,:) - C(1,:)); nA = [-tE(2) tE(1)];
ha = alpha/2; ct = tip - rho*nA;
tg2 = ct + rho*(cosd(ha)*tE + sind(ha)*nA); tg1 = ct + rho*(-cosd(ha)*tE + sind(ha)*nA);
wM = rho*cosd(ha) + (depth - rho + rho*sind(ha))*tand(ha); mc = tip - depth*nA;
M2 = mc + wM*tE; M1 = mc - wM*tE; Le = norm(C(2,:) - C(1,:));
if min(dot(M1 - C(1,:),tE),dot(C(2,:) - M2,tE)) <= 0.02*Le, error('plateNotchOutline:mouth','The notch mouth reaches the corner of the notched edge: depth %.3g mm at %.3g deg gives a mouth %.3g mm wide on a %.3g mm edge. Reduce the depth or the angle.',depth,alpha,2*wM,Le); end
th = deg2rad(linspace(ha,180 - ha,37))';
g = struct('C',C,'tE',tE,'nA',nA,'ct',ct,'tip',tip,'M1',M1,'M2',M2,'tg1',tg1,'tg2',tg2,'depth',depth,'edge',edge,'alpha',alpha,'rho',rho, ...
    'poly',[M2; ct + rho*(cos(th).*tE + sin(th).*nA); M1]);
end
