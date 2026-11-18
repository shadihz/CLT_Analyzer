function lam = djFl(Res,R,L,F)
% first-ply failure load factor of a plate result (plateFailureLoad on its recovery; linear: strength ratio, nonlinear: load history)
z6 = zeros(6,1); lam = plateFailureLoad(Res,plateRecover(Res,R,L,F,z6),R,L,F,z6).lambda;
end
