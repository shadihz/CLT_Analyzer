function [best,fb,nev] = gaRun(fit,G,A,o,seed)
% Module: study (private)  |  used by: stackSearch
% one genetic-algorithm run (roadmap X34; operators as Le Riche and Haftka 1993): integer genomes of G genes in 1..A, fitness
% fit(rows) (larger is better, vectorised); tournament selection of two, one-point crossover (0.9), gene mutation (1/G), swap of two
% genes (0.1, the permutation operator), two elites; stops after o.gens generations or o.stall without improvement. Private random
% stream with the given seed (reproducible); then a local search from the best (gaLocal). best: genome, fb: its fitness, nev:
% fitness evaluations
rs = RandStream('mt19937ar','Seed',seed); P = o.pop; pop = randi(rs,A,P,G); f = fit(pop); nev = P; [fb,i] = max(f); best = pop(i,:); s = 0;
for gen = 1:o.gens
    [~,ord] = sort(f,'descend'); kid = pop(ord(1:2),:);
    while size(kid,1) < P
        a = gaPick(rs,f); b = gaPick(rs,f); c = pop(a,:); d = pop(b,:);
        if rand(rs) < 0.9 && G > 1, x = randi(rs,G-1); c = [c(1:x) d(x+1:end)]; end
        m = rand(rs,1,G) < o.mut/G; c(m) = randi(rs,A,1,nnz(m));
        if rand(rs) < 0.1 && G > 1, q = randperm(rs,G,2); c(q) = c(fliplr(q)); end
        kid(end+1,:) = c; %#ok<AGROW>
    end
    pop = kid; f = fit(pop); nev = nev + P; [fm,i] = max(f);
    if fm > fb + 1e-12*abs(fb), fb = fm; best = pop(i,:); s = 0; else, s = s + 1; end
    if s >= o.stall, break; end
end
[best,fb,n] = gaLocal(fit,best,fb,A); nev = nev + n;                % local search from the best (memetic step)
end
