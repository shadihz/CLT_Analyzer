function [base,name,isStr] = mcBase(r,M,L,loads)
% Module: study (private)  |  used by: monteCarlo
% current value, display name and strength flag of one random input r (kind mat, load, thick or angle); bad inputs are refused
if ~hasField(r,'kind'), error('monteCarlo:rv','Random input without a kind.'); end
isStr = false;
switch r.kind
    case 'mat'
        [base,name,isStr] = mcMatBase(r,M);
    case 'load'
        if ~hasField(r,'comp') || ~ismember(r.comp,1:6), error('monteCarlo:rv','Load component must be 1 to 6.'); end
        ldNames = {'Nx','Ny','Nxy','Mx','My','Mxy'};
        base = loads(r.comp); name = ['load ' ldNames{r.comp}];
    case {'thick','angle'}
        [base,name] = mcPlyBase(r,L);
    otherwise, error('monteCarlo:rv','%s',sprintf('Unknown random input kind ''%s''.',r.kind));
end
end
