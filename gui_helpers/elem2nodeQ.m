function N = elem2nodeQ(v,quads,nn)
% Module: gui_helpers (public)  |  used by: <GUI>
% average the values of the elements around each node of a quadrilateral mesh (v: E x 1, quads: E x 4 node numbers, nn nodes); NaN ignored
v = v(:); ok = ~isnan(v); q = quads(ok,:); vv = repmat(v(ok),1,4);
S = accumarray(q(:),vv(:),[nn 1]); C = accumarray(q(:),1,[nn 1]); N = S./C; N(C == 0) = NaN;
end
