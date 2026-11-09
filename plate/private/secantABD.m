function ABDe = secantABD(T,ratio)
% Module: plate (private)  |  used by: secantStep, secantRecover
% ABD of every element (E x 36, column-major 6 x 6) for the ply secant ratios (E x n); ratio 1 gives the initial ABD exactly
ABDe = T.ABD0 + (ratio - 1)*T.C';
end
