function ok = ddRealOk(r)
% Module: study (private)  |  used by: ddRefuse
% opt.real of ddSearch is 'auto' or a whole number of blocks 0 to 64 (0 = homogenized)
ok = isequal(r,'auto') || (isnumeric(r) && isscalar(r) && all([r >= 0, r <= 64, r == round(r)]));
end
