function replayPins(pinDir,mode,only)
% mode 'ref': save outputs next to each pin (*.ref.mat); 'cmp': compare with them. only: cellstr of function names (optional)
if nargin < 3, only = {}; end
fs = dir(fullfile(pinDir,'*.mat')); fs = fs(~endsWith({fs.name},'.ref.mat'));
nOk = 0; nBad = 0; warning('off','all');
for k = 1:numel(fs)
    S = load(fullfile(pinDir,fs(k).name));
    if ~isempty(only) && ~any(strcmp(S.name,only)), continue; end
    rng(S.rs); out = cell(1,max(1,S.nout)); err = '';
    try, [out{:}] = feval(S.name,S.args{:}); catch e, err = [e.identifier ' | ' e.message]; out = {}; end
    close all force;
    rf = fullfile(pinDir,strrep(fs(k).name,'.mat','.ref.mat'));
    if strcmp(mode,'ref'), save(rf,'out','err','-v7'); continue; end
    R = load(rf);
    if strcmp(err,R.err) && isequaln(out,R.out), nOk = nOk + 1;
    else, nBad = nBad + 1; fprintf('MISMATCH %s (%s): %s\n',fs(k).name,S.sig,firstDiff(out,R.out,'out')); if ~strcmp(err,R.err), fprintf('   err now "%s" was "%s"\n',err,R.err); end
    end
end
fprintf('REPLAY %s: %d same, %d different\n',mode,nOk,nBad);
end

