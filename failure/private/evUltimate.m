function it = evUltimate(R,L,isPl,notUD)
% Module: failure (private)  |  used by: resultEvidence
% evidence row for the laminate ultimate load (ply discount); none for plate reports or zero loads (no ultimate load computed)
Me = R.Me; it = cell(0,2);
if any(Me.Ez(L.mat) > 0), it = {'NOT VALIDATED','Progressive damage is not available for sandwich: the ply discount was tested on laminates only.'};
elseif isPl || all(R.loads == 0)
elseif notUD, it = {'NOT VALIDATED','Laminate ultimate load (ply discount) with metal, fabric or mat plies: every test was on unidirectional plies, and the crack and fibre states mean nothing in a metal. Do not use it as a limit.'};
elseif any(R.loads(4:6) ~= 0), it = {'NOT VALIDATED','Laminate ultimate load (ply discount) with bending: every test is a tube under membrane load, and a ply is discounted through its whole thickness. Do not use it as a limit.'};
elseif any(R.loads(1:2) < 0), it = {'NOT VALIDATED','Laminate ultimate load (ply discount) with compression: on WWFE tubes up to 2.2 times too high, and tube or ply buckling is outside it. Do not use it as a limit.'};
else, it = {'TESTED','Laminate ultimate load (ply discount), tension: World-Wide Failure Exercise tubes, 3 laminates. Quasi-isotropic carbon about 20 percent mean error; (90/+-30) glass about 30 percent; +-55 glass about 65 percent, up to 10 times too LOW away from the fibre angle, because a cracked matrix carries nothing here.'};
end
end
