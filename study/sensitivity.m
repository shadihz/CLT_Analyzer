function T = sensitivity(M,L,loads,H,F,delta,opt)
% SENSITIVITY  one-at-a-time sensitivity of the laminate results (roadmap F2 stage A).
%   T = sensitivity(M,L,loads,H,F,delta,opt)  every input x is set to x(1 - delta) and x(1 + delta) (default delta = 0.05);
%   the normalised sensitivity d ln(out) / d ln(x) = (out+ - out-) / (2 delta out) by central difference.
%   Inputs: E1 E2 G12 nu12 Xt Xc Yt Yc S of every material used (a1 a2 b1 b2 too with the environment on), the thickness of all
%   plies together, and each angle group |theta| > 0 (signs kept). Inputs that are zero are skipped (no relative change).
%   T: table input, base, Ex, Ey, Gxy, nuxy, fpf, ult (sensitivities). opt is passed to progressiveFailure.
% Module: study (public)  |  used by: <GUI>, validation
if nargin < 6 || isempty(delta), delta = 0.05; end
if nargin < 7, opt = struct(); end
props = {'E1','E2','G12','nu12','Xt','Xc','Yt','Yc','S'}; if H.on, props = [props {'a1','a2','b1','b2'}]; end
cs = cell(0,6);                                    % name, base value, M+, L+, M-, L-
for k = unique(L.mat(:))'
    for p = props
        x = M.(p{1})(k); if x == 0, continue; end
        Mp = M; Mp.(p{1})(k) = x*(1 + delta); Mm = M; Mm.(p{1})(k) = x*(1 - delta);
        cs(end+1,:) = {[M.name{k} ' ' p{1}],x,Mp,L,Mm,L}; %#ok<AGROW>
    end
end
Lp = L; Lp.t = L.t*(1 + delta); Lm = L; Lm.t = L.t*(1 - delta); cs(end+1,:) = {'thickness (all plies)',sum(L.t),M,Lp,M,Lm};
for g = unique(abs(L.th(L.th ~= 0)))'
    i = abs(L.th) == g; Lp = L; Lp.th(i) = L.th(i)*(1 + delta); Lm = L; Lm.th(i) = L.th(i)*(1 - delta);
    pm = ''; if any(L.th == g) && any(L.th == -g), pm = '+-'; end
    cs(end+1,:) = {sprintf('angle of the %s%g plies',pm,g),g,M,Lp,M,Lm}; %#ok<AGROW>
end
o0 = studyCase(M,L,loads,H,F,opt); S = zeros(size(cs,1),6);
for k = 1:size(cs,1)
    op = studyCase(cs{k,3},cs{k,4},loads,H,F,opt); om = studyCase(cs{k,5},cs{k,6},loads,H,F,opt);
    S(k,:) = (op(1:6) - om(1:6))./(2*delta*o0(1:6));
end
T = [table(cs(:,1),[cs{:,2}]','VariableNames',{'input','base'}) array2table(S,'VariableNames',{'Ex','Ey','Gxy','nuxy','fpf','ult'})];
end
