function O = inSituStrength(M,L,beta)
% INSITUSTRENGTH  transverse tensile and in-plane shear strength of each ply as it sits in the laminate (roadmap X1 stage B).
%   O = inSituStrength(M,L,beta)   Camanho, Davila, Pinho, Iannucci, Robinson 2006 (after Dvorak and Laws 1987): a matrix crack
%   in a ply is held by the neighbouring plies, so the ply cracks later than the unidirectional strengths Yt and S say, and the
%   thinner it is, the later. Needs M.GIc and M.GIIc [N/mm]. beta [1/MPa^3] = shear nonlinearity of gamma = tau/G12 + beta tau^3
%   (scalar or one value per material row; default 0 = linear shear).
%   Adjacent plies of the same material and angle count as one ply of their total thickness t. With L22 = 2 (1/E2 - nu21^2/E1):
%     embedded, thick: Yt = 1.12 sqrt(2) Yt (Eq. 41), S from phi = 12 S^2/G12 + 18 beta S^4 (Eq. 49; linear: sqrt(2) S)
%     embedded, thin:  Yt = sqrt(8 GIc/(pi t L22)) (Eq. 43), phi = 48 GIIc/(pi t)
%     outer, thin:     Yt = 1.79 sqrt(GIc/(pi t L22)) (Pinho 2005 Eq. 3.62), phi = 24 GIIc/(pi t)
%     outer, thick, and a laminate of one angle only: the unidirectional values
%     S = sqrt((sqrt(1 + beta phi G12^2) - 1)/(3 beta G12)) (Eq. 48; linear: sqrt(phi G12/6))
%   A ply is taken as thin where the thin-ply formula gives the higher strength (our rule: it makes the strength continuous in t;
%   the papers give the two formulas and a transition near 0.7 mm).
%   O.Yt, O.S [MPa] per ply, O.t thickness of the ply's block [mm], O.outer (true for the two surface blocks). An estimate: the
%   stiffness is not adjusted for the environment, and the toughness of a crack inside a ply is taken as the delamination value.
% Module: core (public)  |  used by: core/private/inSituEnv, failure/private/pfInSitu, validation
if nargin < 3, beta = 0; end
m = L.mat(:); v = @(f) reshape(f(m),[],1);
if ~all(isfield(M,{'GIc','GIIc'})) || ~all(v(M.GIc) > 0 & v(M.GIIc) > 0)
    error('inSituStrength:toughness','In-situ strengths need the fracture toughness GIc and GIIc [N/mm] of every ply material.');
end
b = cumsum([true; diff(m) ~= 0 | abs(diff(L.th(:))) > 1e-9]); tb = accumarray(b,L.t(:)); t = tb(b); o = b == 1 | b == b(end);
E1 = 1e3*v(M.E1); E2 = 1e3*v(M.E2); G = 1e3*v(M.G12); Yt = v(M.Yt); S = v(M.S); GI = v(M.GIc); GII = v(M.GIIc);
be = reshape(beta(min(m,numel(beta))),[],1);
L22 = 2*(1./E2 - (v(M.nu12).*E2./E1).^2./E1); pU = 6*S.^2./G + 9*be.*S.^4;               % pU: phi that returns S itself
O.Yt = max(1.12*sqrt(2)*Yt,sqrt(8*GI./(pi*t.*L22))); phi = max(2*pU,48*GII./(pi*t));
O.Yt(o) = max(Yt(o),1.79*sqrt(GI(o)./(pi*t(o).*L22(o)))); phi(o) = max(pU(o),24*GII(o)./(pi*t(o)));
if b(end) == 1, O.Yt = Yt; phi = pU; end
O.S = sqrt(phi.*G/6); c = be > 0;
O.S(c) = sqrt((sqrt(1 + be(c).*phi(c).*G(c).^2) - 1)./(3*be(c).*G(c)));
O.t = t; O.outer = o;
end
