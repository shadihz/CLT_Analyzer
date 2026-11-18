function y0 = fwZero(y,s)
% first sign change of the curve s(y) beyond y = 0.5 (linear interpolation)
i = find(s(1:end-1).*s(2:end) < 0 & y(1:end-1) > 0.5,1); y0 = y(i) - s(i)*(y(i+1) - y(i))/(s(i+1) - s(i));
end
