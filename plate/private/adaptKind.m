function kind = adaptKind(P)
% Module: plate (private)  |  used by: plateMeshAdapt, plateMeshAdaptQ
% mesh family of a GUI plate input: 1 free outline (triOn), 2 four-sided plate (quadOn), 3 exact hole / notch mesh (mapOn), 0 grid
kind = find([isfield(P,'triOn') && P.triOn, isfield(P,'quadOn') && P.quadOn, isfield(P,'mapOn') && P.mapOn],1);
if isempty(kind), kind = 0; end
end
