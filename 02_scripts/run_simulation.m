function folder = run_simulation(Ki)
% Run one archived configuration and export independent signal timestamps.
% Requires MATLAB, Simulink and Simscape Electrical Specialized Power Systems.
if nargin==0, Ki=1.7; end
mdl=initialize_model(Ki);
root=fileparts(fileparts(mfilename('fullpath')));
folder=fullfile(root,'reproduced','simulations',sprintf('Ki_%.1f',Ki));
if ~isfolder(folder), mkdir(folder); end
out=sim(mdl,'ReturnWorkspaceOutputs','on');
names={'pidatos','adrcdatos','controlpid','controladrc','IAEPI','IAEADRC','ISEPI','ISEADRC','ITAEPI','ITAEADRC','ITSEPI','ITSEADRC'};
for k=1:numel(names)
    n=names{k}; x=out.get(n);
    if isa(x,'timeseries'), t=x.Time(:); y=x.Data;
    elseif isstruct(x)&&isfield(x,'time'), t=x.time(:); y=x.signals.values;
    else, error('Unsupported format for %s',n); end
    y=reshape(y,[],1); assert(numel(y)==numel(t),'Unexpected dimensions for %s',n);
    assert(all(isfinite(t))&&all(isfinite(y))&&all(diff(t)>0),'Invalid signal %s',n);
    writetable(table(t,y,'VariableNames',{'Tiempo_s','Valor_1'}),fullfile(folder,[n '.csv']));
end
copyfile(fullfile(root,'01_model','snapshots',sprintf('Ki_%.1f',Ki),'LANDSMAN_simulink.slx'),fullfile(folder,'LANDSMAN_simulink.slx'));
fprintf('Exported rerun to %s\n',folder);
end
