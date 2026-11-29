function guardRun(fig,fn,args)
% GUARDRUN  run fn(args{:}); an error is shown on the status line (red, 'Warning: <message>') instead of reaching the command window.
% Module: gui (private)  |  used by: guarded, guiShell
try
    fn(args{:});
catch ME
    if isvalid(fig), setStatus(fig,['Warning: ' ME.message],'error'); end
end
end
