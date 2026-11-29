function setStatus(fig,msg,kind)
% SETSTATUS  the one status line of the workflow GUI; kind 'ok' (green), 'warn' (orange), 'error' (red), 'info' (black).
% Module: gui (private)  |  used by: guardRun, refreshLaminate, guiMaterialLibrary
col = struct('ok',[0 0.5 0],'warn',[0.8 0.4 0],'error',[0.75 0 0],'info',[0 0 0]);
st = getappdata(fig,'statusLabel');
if isempty(st) || ~isvalid(st), return; end
st.Text = msg; st.FontColor = col.(kind);
end
