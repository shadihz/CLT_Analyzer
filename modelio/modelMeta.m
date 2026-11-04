function meta = modelMeta(inputs)
% MODELMETA  metadata of a model: format version, program and its version, time, MATLAB release, SHA-256 hash of the inputs.
% Module: modelio (public)  |  used by: saveModel, <GUI> (report export)
meta = struct('format',modelFormatVersion(),'tool','CLT Laminate Analyzer (modular)','version',appVersion(), ...
    'saved',datestr(now,31),'matlab',version,'hash',modelHash(inputs)); %#ok<TNOW1,DATST>
end
