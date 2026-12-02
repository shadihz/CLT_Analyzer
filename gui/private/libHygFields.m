function libHygFields(fig,lib,gt,q0)
% LIBHYGFIELDS  the per-material environment fields k3, D3, Mm (Tags libH_<prop>) after the q0 schema fields of the Thermal &
% moisture tab grid gt; 0 = not given (plan W2b S2: the comma lists of the old loads tab).
% Module: gui (private)  |  used by: libFormPanel
spec = {'k3','conductivity k3 [W/mK] (0 = equal)';'D3','diffusivity D3 [mm^2/s] (0 = published)';'Mm','saturation moisture Mm [% mass] (0 = published)'};
for k = 1:3
    q = q0 + k; r = 2*ceil(q/3) - 1; c = mod(q-1,3) + 1;
    lb = uilabel(gt,'Text',spec{k,2}); lb.Layout.Row = r; lb.Layout.Column = c;
    ed = uieditfield(gt,'numeric','Tag',['libH_' spec{k,1}],'Limits',[0 Inf],'ValueChangedFcn',guarded(fig,@() libHyg(fig,lib,spec{k,1})));
    ed.Layout.Row = r + 1; ed.Layout.Column = c;
end
end
