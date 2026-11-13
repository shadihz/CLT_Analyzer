function lam = cornerLambda(alpha,pair,nu)
% Module: plate (private)  |  used by: quadAttract
% smallest corner exponent lambda (moments ~ r^(lambda - 1)) of Reissner's plate at a corner of angle alpha (rad) with the edge pair
% 'CC', 'CF', 'CS', 'FF', 'FS' or 'SS' (C clamped, F free, S hard simply supported), Burton and Sinclair 1986 Table 1, both
% symmetric and anti-symmetric fields (k = 1, 2); complex roots by their real part; the trivial roots 0 and 1 are skipped; Inf if
% no root lies below 1.6 (the clamped / clamped C2 is read as (-1/kappa)^(k+1) sin(alpha), as printed)
ka = (3 - nu)/(1 + nu);
eq = struct('FF',@(l,k) sin(l*alpha) - (-1)^k*sin(alpha)*l, 'CC',@(l,k) sin(l*alpha) - (-1/ka)^(k + 1)*sin(alpha)*l, ...
    'CF',@(l,k) sin(l*alpha).^2 - 4/(ka*(1 + nu)^2) + sin(alpha)^2/ka*l.^2, 'FS',@(l,k) sin(2*l*alpha) - sin(2*alpha)*l, ...
    'CS',@(l,k) sin(2*l*alpha) + sin(2*alpha)/ka*l, 'SS',@(l,k) cos(l*alpha) - (-1)^k*cos(alpha));
f0 = eq.(pair); [R,I] = ndgrid(0.02:0.1:1.6,0:0.25:2); lam = Inf;
for k = 1:2
    f = @(l) f0(l,k);
    for l0 = (R(:) + 1i*I(:)).'
        l = l0;
        for it = 1:60, d = (f(l + 1e-7) - f(l))/1e-7; if d == 0, break; end; l = l - f(l)/d; end   % Newton (analytic: a real step serves)
        if abs(f(l)) < 1e-10 && real(l) > 1e-6 && abs(l - 1) > 1e-6, lam = min(lam,real(l)); end
    end
end
end
