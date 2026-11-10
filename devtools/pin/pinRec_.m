function pinRec_(name,nout,nin,names)
% records the inputs of one call (deduplicated, capped per signature) for replay
persistent seen cnt
if isempty(seen), seen = containers.Map(); cnt = containers.Map(); end
dir_ = getenv('CLT_PIN'); if isempty(dir_), return; end
varargin = cell(1,nin); for k_ = 1:nin, varargin{k_} = evalin("caller",names{k_}); end
try
    h = java.security.MessageDigest.getInstance('MD5'); h.update(getByteStreamFromArray(varargin));
    key = [name '_' sprintf('%02x',typecast(h.digest(),'uint8'))];
    if isKey(seen,key), return; end
    seen(key) = true;
    sig = name;
    if any(strcmp(name,{'plateSolve','plateSolveQ'})) && isstruct(varargin{1})
        P = varargin{1}; f = @(n) isfield(P,n) && ~isempty(P.(n));
        an = 'static'; if isfield(P,'analysis'), an = P.analysis; end
        th = ''; if isfield(P,'theory'), th = P.theory; end
        nl = isfield(P,'nlin') && ~isempty(P.nlin) && isfield(P.nlin,'on') && P.nlin.on;
        sig = sprintf('%s|%s|%s|%d%d%d%d%d|%d|%d|%d|%d',name,an,th,f('press'),f('ipatch'),f('lines'),f('pts'),f('cut'),min(numel(P.cons),3),isfield(P,'NM') && any(P.NM(:) ~= 0),isfield(P,'stab') && P.stab,nl);
        cap = 4;
    else
        cap = 25;
    end
    if ~isKey(cnt,sig), cnt(sig) = 0; end
    if cnt(sig) >= cap, return; end
    cnt(sig) = cnt(sig) + 1;
    args = varargin; rs = rng; %#ok<NASGU>
    save(fullfile(dir_,[key '.mat']),'name','nout','args','rs','sig','-v7');
catch e
    warning('pinRec:fail','%s',e.message);
end
end
