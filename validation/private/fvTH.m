function f = fvTH(s,S)
% Tsai-Hill written out row by row (group FV): X, Y follow the stress signs
X = S(:,1); X(s(:,1) < 0) = S(s(:,1) < 0,2); Y = S(:,3); Y(s(:,2) < 0) = S(s(:,2) < 0,4);
f = s(:,1).^2./X.^2 - s(:,1).*s(:,2)./X.^2 + s(:,2).^2./Y.^2 + s(:,3).^2./S(:,5).^2;
end
