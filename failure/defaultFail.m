function F = defaultFail(crit)
% DEFAULTFAIL  failure settings used by failAll / failEnvelope / plateRecover.
%   crit: 1 max stress, 2 max strain, 3 Tsai-Hill, 4 Tsai-Wu (default), 5 Hashin, 6 mechanism-based, 7 Puck (action plane, X56).
%   F.mech holds the scenario settings (mechanisms on/off, their criterion and parameters).
% Module: failure (public)
if nargin < 1, crit = 4; end
F.crit = crit; F.f12 = -0.5;
F.mech = struct('on',true(1,7),'crit',ones(1,7),'phi0',2,'d',7,'ifss',60,'vf',0.6,'le',0.1, ...
    'geo',false,'zl',0,'eta',1.45);
end
