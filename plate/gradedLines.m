function t = gradedLines(L,n,ratio,where)
% GRADEDLINES  node coordinates (1 x n+1, from 0 to L) of n elements with geometric grading (roadmap B1).
%   t = gradedLines(L,n,ratio,where)
%   ratio  largest element / smallest element (>= 1; 1 gives a uniform mesh)
%   where  'uniform' | 'start' (small elements at 0) | 'end' (small elements at L) | 'ends' (small at both ends, large in
%          the middle) | 'centre' (small in the middle, large at both ends)
% Use the result as P.xs (with L = a, n = nx) or P.ys (with L = b, n = ny) of plateSolve.
% Module: plate (public)  |  used by: <GUI>
if nargin < 4, where = 'uniform'; end
if ratio < 1, error('gradedLines:ratio','ratio must be >= 1.'); end
k = (1:n)';
switch lower(where)
    case 'uniform', e = zeros(n,1);                         % exponent of the size of each element (0 = smallest, 1 = largest)
    case 'start',   e = (k-1)/max(n-1,1);
    case 'end',     e = (n-k)/max(n-1,1);
    case {'ends','centre','center'}
        d = min(k-1,n-k)/max(floor((n-1)/2),1);              % 0 at the plate ends ... 1 in the middle
        if strcmpi(where,'ends'), e = d; else, e = 1 - d; end
    otherwise, error('gradedLines:where','where must be uniform, start, end, ends or centre.');
end
s = ratio.^e; s = s*(L/sum(s));
t = [0; cumsum(s)]'; t(end) = L;
end
