function md = fvHashinMode(s,S)
% Hashin mode written out (group FV): the larger of the fibre and matrix indices names the mode, its sign the tension / compression
S23 = S(:,4)/(2*tand(53)); t = (s(:,3)./S(:,5)).^2; n = size(s,1); md = cell(n,1);
for r = 1:n
    if s(r,1) >= 0, f1 = (s(r,1)/S(r,1))^2 + t(r); m1 = 'Fibre tension'; else, f1 = (s(r,1)/S(r,2))^2; m1 = 'Fibre compression'; end
    if s(r,2) >= 0, f2 = (s(r,2)/S(r,3))^2 + t(r); m2 = 'Matrix tension'; else, f2 = (s(r,2)/(2*S23(r)))^2 + ((S(r,4)/(2*S23(r)))^2 - 1)*s(r,2)/S(r,4) + t(r); m2 = 'Matrix compression'; end
    md{r} = m2; if f1 >= f2, md{r} = m1; end
end
end
