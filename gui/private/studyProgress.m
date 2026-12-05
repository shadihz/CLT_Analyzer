function stop = studyProgress(dlg,f)
% STUDYPROGRESS  progress of a Monte Carlo run in the dialog dlg (done fraction f); true when the user pressed Cancel (old GUI mcProgress).
% Module: gui (private)  |  used by: studyRun
dlg.Value = min(max(f,0),1); drawnow limitrate; stop = dlg.CancelRequested;
end
