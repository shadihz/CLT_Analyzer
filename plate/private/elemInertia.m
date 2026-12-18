function Ie = elemInertia(P,Ib,xg,yg,wg,Ae,id)
% Module: plate (private)  |  used by: plateMass, quadMass
% mass per area of every element (E x 3, [I0 I1 I2] as plateInertia, roadmap X105): Ib (the plate's, or its zone's) plus the mass
% patches P.mpatch, rows [mu x1 y1 x2 y2] [tonne/mm2], on the share of the element's integration points (xg, yg, weights wg: E x
% points) inside the rectangle, as the patch loads count them; a patch adds mass on the mid-plane (I0 only). A sixth column 1 makes
% mu the total mass [tonne], spread over the material inside the rectangle (Ae: element areas, 0 for removed ones). id: error prefix
Ie = Ib; if ~isfield(P,'mpatch'), return; end
for r = 1:size(P.mpatch,1)
    q = P.mpatch(r,:); massCheck(q(1),id,r,'mass patch');
    in = xg >= q(2) & xg <= q(4) & yg >= q(3) & yg <= q(5);
    sh = sum(wg.*in,2)./sum(wg,2); mu = q(1);
    if numel(q) > 5 && q(6), Ain = sum(Ae(:).*sh); if ~(Ain > 0), error([id ':mass'],'Mass patch %d covers no material: move it onto the plate.',r); end, mu = mu/Ain; end
    Ie(:,1) = Ie(:,1) + mu*sh;
end
end
