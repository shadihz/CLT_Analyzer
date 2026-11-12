function W = q9Weights()
% Module: plate (private)  |  used by: plateErrorQ
% 9 x 9 weights of the integral of a product of two biquadratic interpolations over a parallelogram, divided by its area
% (3 x 3 Gauss rule, exact for degree 4 per direction): integral(f g) = area * f' W g with f, g the nodal values
g = [-sqrt(3/5) 0 sqrt(3/5)]; w = [5 8 5]/9; W = zeros(9);
for i = 1:3, for j = 1:3, N = plateQ9Shape(g(i),g(j)); W = W + w(i)*w(j)/4*(N'*N); end, end
end
