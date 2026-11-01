function h = modelHash(inputs)
% MODELHASH  SHA-256 fingerprint of the model INPUTS: equal hash = identical inputs.
%   Notes, dates and results are not part of the hash, so a validated run can always be re-identified.
% Module: modelio (public)
txt = jsonencode(inputs);
try
    md = java.security.MessageDigest.getInstance('SHA-256');
    md.update(uint8(txt));
    d = typecast(md.digest,'uint8');
    h = lower(reshape(dec2hex(d,2).',1,[]));
catch                                                   % no Java: simple checksum
    h = sprintf('chk%08x',mod(sum(double(txt).*(1:numel(txt))),2^32));
end
end
