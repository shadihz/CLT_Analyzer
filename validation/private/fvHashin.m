function f = fvHashin(s,S)
% Hashin 2-D written out (group FV), S23 = Yc / (2 tan 53 deg) as failCalc
S23 = S(:,4)/(2*tand(53)); t = (s(:,3)./S(:,5)).^2;
f1 = (s(:,1) >= 0).*((s(:,1)./S(:,1)).^2 + t) + (s(:,1) < 0).*(s(:,1)./S(:,2)).^2;
f2 = (s(:,2) >= 0).*((s(:,2)./S(:,3)).^2 + t) + (s(:,2) < 0).*((s(:,2)./(2*S23)).^2 + ((S(:,4)./(2*S23)).^2 - 1).*s(:,2)./S(:,4) + t);
f = max(f1,f2);
end
