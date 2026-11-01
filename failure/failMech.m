function [FI,SR,mode,FIm] = failMech(sM,sH,eM,eH,mrow,Me,F)
% Module: failure (public)  |  used by: failAll, failCalc, plateRecover
% mechanism-based first-ply assessment (in-plane mechanisms 1-5 and 7)
nr = size(sM,1); mn = mechNames();
FIm = mechFI(sM+sH,eM+eH,mrow,Me,F);
[FI,im] = max(FIm,[],2);
mode = reshape(mn(im),[],1); mode(FI <= 0) = {'none'};
if ~any(sH(:)) && ~any(eH(:))
    SR = 1./FI; SR(FI <= 0) = Inf;
else
    f0 = max(mechFI(sH,eH,mrow,Me,F),[],2); act = f0 < 1;
    lo = zeros(nr,1); hi = ones(nr,1);
    for it = 1:40
        fh = max(mechFI(hi.*sM+sH,hi.*eM+eH,mrow,Me,F),[],2);
        grow = act & fh < 1 & hi < 1e8;
        if ~any(grow), break; end
        lo(grow) = hi(grow); hi(grow) = 2*hi(grow);
    end
    fh = max(mechFI(hi.*sM+sH,hi.*eM+eH,mrow,Me,F),[],2); never = act & fh < 1;
    for it = 1:40
        mid = 0.5*(lo+hi);
        fm = max(mechFI(mid.*sM+sH,mid.*eM+eH,mrow,Me,F),[],2);
        up = fm >= 1; hi(up) = mid(up); lo(~up) = mid(~up);
    end
    SR = 0.5*(lo+hi); SR(~act) = 0; SR(never) = Inf;
end
end
