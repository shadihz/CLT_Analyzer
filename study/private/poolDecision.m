function d = poolDecision(E,pooled)
% Module: study (private)  |  used by: basisPooled
% how the basis values of one environment are obtained, with the reason
if pooled, d = 'pooled across environments';
elseif ~E.adk.pass, d = 'single point: batches differ (k-sample Anderson-Darling test); ANOVA basis values';
else, d = 'single point: its variance differs from the other environments (Levene test)';
end
end
