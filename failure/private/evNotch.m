function it = evNotch(L,n,isUD,notUD)
% Module: failure (private)  |  used by: resultEvidence
% evidence row for the notched strength, notch n = [d s0 d0 a0 off]: ply blocks, ply type, hole position and size, 0 degree plies,
% fitted d0, a0
blk = plyBlock(L,isUD);
if blk > 0.4, it = {'NOT VALIDATED',sprintf('Notched strength: ply blocks of %.2f mm. Such laminates can delaminate and then strength rises with hole size (Wisnom and Hallett), the opposite of this criterion.',blk)};
elseif notUD, it = {'NOT VALIDATED','Notched strength with metal, fabric or mat plies: the 16 open-hole tests were on unidirectional laminates.'};
elseif numel(n) >= 5 && n(5) > 0.1*n(1), it = {'NOT VALIDATED','Notched strength: the hole is not on the centre line of the plate. The formula assumes a central hole, so it overstates the strength near an edge.'};
elseif n(1) < 2.5 || n(1) > 26, it = {'NOT VALIDATED',sprintf('Notched strength: hole %.3g mm is outside the tested 2.5 to 26 mm.',n(1))};
elseif ~any(abs(L.th) < 1e-9), it = {'NOT VALIDATED','Notched strength: no 0 degree plies. The tested laminates all had them; angle-ply laminates fail differently.'};
elseif isequal(n(3:4),[1 4]), it = {'NOT VALIDATED','Notched strength: d0, a0 are the default values, not fitted to this laminate. Expect errors of 10 percent on average and up to 45 percent in the tests.'};
else, it = {'TESTED','Notched strength: 16 open-hole tests, mean error 8 to 11 percent; d0, a0 from a test on this laminate are assumed.'};
end
end
