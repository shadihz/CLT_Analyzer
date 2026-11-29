function Lt = layerMaterials(Lt,Mt,dl,n)
    % material row of every layer; the interlaminar values of the used materials must be given (readInputs)
    % Module: gui (public)  |  used by: modelLaminate, the old GUI (readInputs); moved from CLT_Laminate_Analyzer in plan W2b S1
    for q = 1:n
        id = find(strcmp(Mt.name,dl{q,1}),1);
        if isempty(id), error('Layer %d uses an unknown material.',q); end
        Lt.mat(q) = id;
    end
    u_ = unique(Lt.mat); zG = [Mt.Zt(u_) Mt.ILSS(u_) Mt.GIc(u_) Mt.GIIc(u_)] <= 0;   % 0 = not given (imported materials): only an unused material may lack them
    if any(zG(:))
        kG = find(any(zG,2),1); nG = {'Zt','ILSS','GIc','GIIc'};
        error('Material %s: %s not given (0). The interlaminar checks need them: enter values in the material table.',Mt.name{u_(kG)},strjoin(nG(zG(kG,:)),', '));
    end
end
