function [ult,N] = mcUltimate(M,L,H,F,LD,X,rv,isStr,prog)
% Module: study (private)  |  used by: monteCarlo
% ultimate load factor of every sample by progressive damage (NaN where it fails); progress may stop it every 50 samples, N = the
% number of samples done
N = size(X,1); ult = NaN(N,1);
for i = 1:N
    [Mi,Li] = mcSampleModel(M,L,rv,X(i,:),isStr); for j = find(isStr), Mi.(rv(j).prop)(rv(j).mat) = X(i,j); end
    try, P = progressiveFailure(Mi,Li,LD(i,:)',H,F,F.crit); ult(i) = P.ult; catch, end
    if ~isempty(prog) && mod(i,50) == 0 && prog(0.5 + 0.5*i/N), N = i; ult = ult(1:N); break; end
end
end
