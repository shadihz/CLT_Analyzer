function O = loPack(O,N,best,st,stopped,bound,ev)
% Module: study (private)  |  used by: layupOptimise
% result of the search at N plies: the kept designs (best.S >= best.thr) with their values, proof flag, bound and details
ok = best.S > -Inf & best.S >= best.thr; nf = nnz(ok);
O.plies = N; O.designs = zeros(nf,N/2); O.lam = best.S(ok); O.lamB = best.B(ok); O.lamF = best.F(ok); O.si = best.I(ok);
for k = 1:nf, O.designs(k,:) = reshape(st(best.D(k,:),:)',1,[]); end
O.proven = ~stopped; O.bound = max([bound; O.lam; -Inf]);
O = loDetails(O,arrayfun(@(k) [O.designs(k,:) fliplr(O.designs(k,:))],(1:nf)','UniformOutput',false),ev);
end
