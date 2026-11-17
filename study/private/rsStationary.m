function [xs,kind] = rsStationary(b,k)
% Module: study (private)  |  used by: rsFit
% stationary point of a quadratic surface y = b0 + x'bL + x'B x (term order of rsTerms) and its kind from the eigenvalues of B
pr = nchoosek(1:k,2); B = diag(b(end-k+1:end));
B(sub2ind([k k],pr(:,1),pr(:,2))) = b(k+2:end-k)/2; B = B + triu(B,1)';
xs = NaN(1,k); kind = 'none'; ev = eig(B);
if min(abs(ev)) <= 1e-12*max([abs(ev); eps]), return; end           % a ridge or a plane: no single stationary point
xs = -(B\b(2:k+1))'/2; kind = 'saddle';
if all(ev < 0), kind = 'maximum'; elseif all(ev > 0), kind = 'minimum'; end
end
