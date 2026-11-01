function [P,names,im] = sandwichBeamCollapse(b,tf,c,L,Ef,sf,Ec,Gc,sc,tc)
% SANDWICHBEAMCOLLAPSE  collapse loads of a sandwich beam in three-point bending (Steeves and Fleck, Int. J. Mech. Sci. 46 (2004) 585-608, eqs 4-7).
%   [P,names,im] = sandwichBeamCollapse(b,tf,c,L,Ef,sf,Ec,Gc,sc,tc)  width b, face thickness tf, core thickness c, span L [mm]; face modulus Ef and compressive strength sf,
%   core modulus Ec, shear modulus Gc, compressive strength sc, shear strength tc [MPa].  P [N] per mode: microbuckling, core shear, wrinkling, indentation; im = index of the lowest.
%   Central roller load only: this is the one sandwich mode the plate analysis cannot see, because a point load has no contact width there.
% Module: failure (public)  |  used by: validation
d = c + tf; names = {'Face microbuckling','Core shear','Face wrinkling','Indentation'};
P = [4*sf*b*tf*d/L, 2*tc*b*d, 2*b*tf*d/L*(Ef*Ec*Gc)^(1/3), b*tf*(pi^2*sc^2*Ef*d/(3*L))^(1/3)];
[~,im] = min(P);
end
