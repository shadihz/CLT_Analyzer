function Sa = nlBracket(c,step,n0,Sa,Sb)
% Module: plate (private)  |  used by: nlCritical
% 10 bisections of the step fraction s (step(s) = [state, load factor, ok]) between the states Sa = {U, lambda} at s = 0 (n0 negative
% pivots of K) and Sb at s = 1 (another count) (roadmap X102): the state at the start of the final bracket of the critical point
sa = 0; sb = 1;
for i = 1:10
    sm = (sa + sb)/2; [Um,lm,ok] = step(sm);
    if ~ok, break; end
    if nlInertia(c,Um,lm) == n0, sa = sm; Sa = {Um,lm}; else, sb = sm; end
end
end
