function [pin,mv] = railPin(p,xy,type,mv)
% RAILPIN  pin of a rigid rail row (segment xy) and its prescribed motion in the plate frame (roadmap X98): pin = edge middle +
% e n + h t (p.railArm = [e h], n outward from the plate centre, t = n turned counter-clockwise), motion u0 n + v0 t (p.rigidDisp).
% Any other support type: pin = [], motion mv unchanged.
% Module: gui (private)  |  used by: plateSupports
pin = []; if ~strcmp(type,'Rigid rail (free rotation)'), return; end
mid = (xy(1:2) + xy(3:4))/2; t = (xy(3:4) - xy(1:2))/max(norm(xy(3:4) - xy(1:2)),eps); n = [t(2) -t(1)];
if dot(n,mid - [p.a p.b]/2) < 0, n = -n; end
tc = [-n(2) n(1)]; pin = mid + p.railArm(1)*n + p.railArm(2)*tc;
mv = [p.rigidDisp(1)*n + p.rigidDisp(2)*tc 0 0 0];
end
