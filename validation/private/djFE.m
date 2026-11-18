function e = djFE(ABD,As,a,b,lines,n0)
% FE buckling factor (plateEigQ, nine-node elements) of the simply supported (hard) a x b plate under edge line loads 'lines', on three
% meshes n0, 2 n0, 4 n0 elements along b (along a in proportion); e = richardsonEstimate of the three factors, plus e.f (the factors)
cons = blSS(a,b,'Simply supported (hard)'); f = zeros(1,3);
for q = 1:3
    ny = n0*2^(q - 1); nx = round(ny*a/b); [X,Qe] = blGrid(a,b,nx,ny);
    R = plateEigQ(struct('mesh',plateQuad9(plateQuadMesh(X,Qe)),'ABD',ABD,'As',As,'cons',cons,'lines',lines,'analysis','buckle','nmodes',2));
    f(q) = min(abs(R.buck.lambda));
end
e = richardsonEstimate(f,2); e.f = f;
end
