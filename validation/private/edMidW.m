function w = edMidW(R,L)
% Module: validation (private)  |  used by: v_ED, v_EF
% midspan deflection of a result
x = R.X(:); if size(R.X,2) == 2 && size(R.X,1) == numel(R.w), x = R.X(:,1); end
w = mean(R.w(abs(x - L/2) < 1e-9));
end
