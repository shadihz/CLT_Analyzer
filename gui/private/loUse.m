function loUse(fig)
% LOUSE  Use this layup: the selected (or first) design into the layer table with the optimised material and ply t, the laminate
% analysed and step 1 shown; the optimisation stays (it does not depend on the layers) (old GUI useLayup).
% Module: gui (private)  |  used by: resultsPages
m = getappdata(fig,'model'); r = m.res.lo;
if isempty(r) || ~r.ok, error('Run the layup optimisation first.'); end
k = plateSel(fig,'v3OpTab'); if isempty(k), k = 1; end
if isfield(r,'row2cand'), k = r.row2cand(k(1)); end                     % FE re-ranked table (X32b)
if isfield(r,'full'), full = r.full(k(1),1:r.np(k(1))); else, full = [r.designs(k(1),:) fliplr(r.designs(k(1),:))]; end   % DD: repeated, not mirrored
n = numel(full);
m.layers = [repmat(m.mats(r.mat,1),n,1) num2cell(full(:)) repmat({r.t},n,1)];
setappdata(fig,'model',m); refreshLaminate(fig); goStep(fig,1);
end
