function [tr,Uf,ftp] = plateTransient(P,g,Kf,Ff,free,map,U0,KU0,varargin)
% Module: plate (private)  |  used by: plateStaticSolve
% linear transient response (roadmap E7, Newmark average acceleration) with the w history at the probe node (default: plate centre);
% U0 prescribed support motion (X96) and K U0: its mass and damping coupling enters the free DOF (X99, nmLoad)
Mm = plateMass(P,g);
pr_ = [g.a g.b]/2; if isfield(P.trans,'probe') && ~isempty(P.trans.probe), pr_ = P.trans.probe; end
[~,np_] = min((g.X(:) - pr_(1)).^2 + (g.Y(:) - pr_(2)).^2); ip_ = map(5*(np_ - 1) + 3);
U0_ = zeros(numel(free),1); if isfield(P.trans,'U0') && ~isempty(P.trans.U0), U0_ = P.trans.U0(free); end
o = P.trans; if isfield(o,'Fw'), o.Fw = o.Fw(free); Ff = Ff - o.Fw; end   % the weight: a dead load (X105)
if any(U0), o.pc = struct('m',Mm(free,:)*U0(1:size(Mm,2)),'k',KU0(free)); end
[tr,Uf,ftp] = plateNewmark(Kf,Mm(free,free),Ff,U0_,ip_,o,varargin{:});   % varargin: nl (large deflection, X60)
end
