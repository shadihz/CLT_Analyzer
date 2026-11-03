function F = plateAnimFrames(kind,n,lam)
% PLATEANIMFRAMES  frames of an animation (roadmap C3).
%   F = plateAnimFrames('mode',n)       one cycle of a vibration mode: F.f = cos(2 pi k/n), k = 0..n-1 (the last frame does not repeat the first)
%   F = plateAnimFrames('grow',n)       a buckling mode growing, or a linear result ramped: F.f from 0 to 1 in n frames
%   F = plateAnimFrames('steps',n,lam)  a large-deflection result: load factors F.lam from 0 to the last solved step lam(end), n evenly spaced
%                                       values plus every solved step (no extrapolation); draw each frame with plateAtStep.
% Module: plate (public)  |  used by: <GUI>, validation
if n < 2, error('plateAnimFrames:n','Use at least 2 frames.'); end
switch kind
    case 'mode',  F.f = cos(2*pi*(0:n-1)'/n);
    case 'grow',  F.f = linspace(0,1,n)';
    case 'steps', F.lam = unique([linspace(0,lam(end),n)'; lam(:)]);
    otherwise,    error('plateAnimFrames:kind','kind must be ''mode'', ''grow'' or ''steps''.');
end
end
