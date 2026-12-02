function o = plateConvQty(cv,k)
% PLATECONVQTY  report lines of quantity k of a convergence study: values, Richardson estimate, verdict (old GUI convText loop).
% Module: gui (private)  |  used by: plateConvText
e = cv.est(k);
o = {sprintf('%s  (%s quantity, target %.0f %%)',cv.name{k},cv.kind{k},100*cv.target(k)),sprintf('   values on the three meshes: %.6g   %.6g   %.6g',cv.val(k,:))};
if e.ok
    o{end+1} = sprintf('   observed order %.2f, extrapolated value %.6g, estimated error of the finest mesh %.2g %%',e.p,e.fext,100*e.err);
else
    o{end+1} = sprintf('   no Richardson estimate: %s (%s)',e.status,e.msg);
    if strcmp(e.status,'oscillating'), o{end+1} = sprintf('   spread of the three values: %.2g %%',100*e.bound); end
end
if ~isempty(e.msg) && e.ok, o{end+1} = ['   note: ' e.msg]; end
if cv.pass(k), o{end+1} = '   VERDICT: converged within the target'; else, o{end+1} = '   VERDICT: NOT converged within the target - refine the mesh or do not quote this value'; end
o{end+1} = '';
end
