function [Gx,Gy] = plateQuadGradient(m)
% Module: plate (private)  |  used by: plateRecover, plateSolveQ
% sparse operators (E x E) that give the x and y gradient of an element-centre field on a quadrilateral mesh: weighted least-squares fit of a
% plane through the centre value of the element and of all elements that share a node with it (weights 1/distance^2). Exact for linear fields.
E = m.E; nn = m.nn; q = m.quads;
inc = sparse(repmat(transpose(1:E),1,4),q,1,E,nn); nb = (inc*transpose(inc)) > 0;          % elements sharing at least one node
I = zeros(0,1); J = I; Vx = I; Vy = I;
for e = 1:E
    j = find(nb(e,:)); j(j == e) = [];
    dx = m.xc(j) - m.xc(e); dy = m.yc(j) - m.yc(e); w = 1./(dx.^2 + dy.^2);
    A = [dx(:) dy(:)]; At = transpose(A); Wd = diag(w(:)); N2 = At*Wd*A;
    if rcond(N2) < 1e-12, error('plateQuadGradient:degenerate','Element %d has too few neighbours to fit a gradient.',e); end
    M = N2\(At*Wd);                                                      % 2 x nj: gradient = M*(f_j - f_e)
    I = [I; e*ones(numel(j)+1,1)]; J = [J; j(:); e]; %#ok<AGROW>
    Vx = [Vx; transpose(M(1,:)); -sum(M(1,:))]; Vy = [Vy; transpose(M(2,:)); -sum(M(2,:))]; %#ok<AGROW>
end
Gx = sparse(I,J,Vx,E,E); Gy = sparse(I,J,Vy,E,E);
end
