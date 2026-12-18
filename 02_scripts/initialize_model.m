function mdl = initialize_model(Ki)
% Load the saved snapshot corresponding to a tested integral gain.
if nargin==0, Ki=1.7; end
assert(ismember(Ki,[1,1.1,1.2,1.3,1.7]),'Select an archived gain.');
root=fileparts(fileparts(mfilename('fullpath')));
base=fullfile(root,'01_model'); addpath(base);
folder=fullfile(base,'snapshots',sprintf('Ki_%.1f',Ki));
mdl='LANDSMAN_simulink';
if bdIsLoaded(mdl)
    assert(strcmp(get_param(mdl,'Dirty'),'off'),'Save or close your edited model first.');
    close_system(mdl,0);
end
p=jsondecode(fileread(fullfile(folder,'base_parameters.json')));
fn=fieldnames(p);
for k=1:numel(fn), assignin('base',fn{k},p.(fn{k})); end
load_system(fullfile(folder,[mdl '.slx']));
% The embedded model workspace is already stored in the snapshot.
assert(strcmp(get_param(mdl,'Solver'),'ode23t'));
assert(abs(str2double(get_param(mdl,'StopTime'))-.1)<1e-10);
end
