function [as,at,why] = cornerAttract(C,c,nu)
% Module: plate (private)  |  used by: quadAttract
% attractors in (s, t) of the singular corners of the four-sided plate with corners C and edge constraints c (X66): a side is free
% (no constraint on it), clamped (w and both rotations held) or hard simply supported (w and one rotation); a corner is graded when
% the Burton-Sinclair exponent of its pair of sides is below 1 (cornerLambda). Any other side (soft support, partial): every corner
% above 90 deg is graded, as before X66
S = onSide(C,c); code = repmat('F',1,4); as = zeros(0,2); at = zeros(0,2); why = {}; sc = [0 1 1 0]; tc = [0 0 1 1];
for r = 1:numel(c), code(S(r,:)) = edgeCode(c(r).dof); end
for k = 1:4
    e1 = C(mod(k - 2,4) + 1,:) - C(k,:); e2 = C(mod(k,4) + 1,:) - C(k,:); ang = acosd(dot(e1,e2)/norm(e1)/norm(e2));
    pr = sort(code([mod(k - 2,4) + 1 k]));
    if any(pr == 'U'), lam = 1 - (ang > 90 + 1e-6); txt = sprintf('obtuse corner (%.0f deg)',ang);
    else, lam = cornerLambda(ang*pi/180,pr,nu); txt = sprintf('singular corner (%.0f deg, %s, lambda %.2f)',ang,pr,lam); end
    if lam < 1, as(end+1,:) = sc([k k]); at(end+1,:) = tc([k k]); why{end+1} = txt; end %#ok<AGROW>
end
end
