function [rows,ws] = v_DQ(rows)
% DQ. Hanson-Koopmans basis values with ties at the bottom (roadmap X74, user decision 2026-11-19): no value, and the reason is given.
%   CMH-17-1H Vol. 1 (2022) 8.3.6.6.4.2: the B-basis equation "should not be employed if x(r) = x(1)"; the A-basis equation with
%   x(n) = x(1) (all values equal) is refused the same way (no scatter in the sample: the formula would return x(1), not conservative).
tB = basisValues([5 5 5 5 5 5 6 7 8 9]);                       % n = 10: r = 6 (Table 8.5.14), x(6) = x(1); x(10) > x(1)
tA = basisValues(5*ones(6,1));                                  % all equal: x(r) = x(n) = x(1)
t0 = basisValues([5 5.5 5 6 7 8 9 5.2 6.1 7.3]);                % no tie at the bottom
c = ~(tB.nonpar.rB == 6 && isnan(tB.nonpar.B) && isfinite(tB.nonpar.A)) + ~(isnan(tA.nonpar.B) && isnan(tA.nonpar.A)) + ...
    ~(contains(tB.nonpar.note,'x(r) = x(1)') && contains(tB.nonpar.note,'8.3.6.6.4.2') && ~contains(tB.nonpar.note,'A-basis')) + ...
    ~(contains(tA.nonpar.note,'B-basis') && contains(tA.nonpar.note,'A-basis')) + ~isempty(t0.nonpar.note) + ~isfinite(t0.nonpar.B);
rows(end+1,:) = rec('DQ1 Hanson-Koopmans with ties at the bottom: x(r) = x(1) gives no B-basis, all values equal give no B- or A-basis, and the result says why (CMH-17-1H 8.3.6.6.4.2); a sample without ties has a value and no note (violations)', ...
    0,c,0,sprintf('roadmap X74: "%s"',tA.nonpar.note));
ws = struct();
end
