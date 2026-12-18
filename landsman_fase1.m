function landsman_fase1(modo, raiz)
% FASE 1: comparación controlada usando el modelo archivado original.
% Colocar este archivo en la raíz del repositorio o indicar su ruta.
% landsman_fase1('rapido')  : 2 ganancias PI x 3 niveles de ruido.
% landsman_fase1('completo'): 8 ganancias PI x 3 niveles de ruido.
% ADRC permanece en Ki_A=1.7. No rediseña el ESO ni modifica el .slx.
if nargin<1, modo='rapido'; end
if nargin<2, raiz=fileparts(mfilename('fullpath')); end
if ~isfile(fullfile(raiz,'02_scripts','initialize_model.m'))
    raiz=uigetdir(raiz,'Seleccione la raiz de ADRC-PI-Landsman-Converter');
    assert(~isequal(raiz,0),'No se selecciono repositorio.');
end
assert(isfile(fullfile(raiz,'02_scripts','initialize_model.m')),'No se encontro initialize_model.m');
addpath(fullfile(raiz,'02_scripts'));
mdl=initialize_model(1.7);
piBlock=[mdl '/PID Controller3'];
aBlock=[mdl '/Ki_ADRC'];
noiseBlock=[mdl '/Band-Limited' newline 'White Noise'];
assert(getSimulinkBlockHandle(piBlock)>0,'No se encontro el PI.');
assert(getSimulinkBlockHandle(aBlock)>0,'No se encontro Ki_ADRC.');
assert(getSimulinkBlockHandle(noiseBlock)>0,'No se encontro el ruido.');
assert(abs(str2double(get_param(piBlock,'P'))-1.47e-4)<1e-10,'Kp inesperado');
Ts=str2double(get_param(noiseBlock,'Ts'));
assert(isfinite(Ts)&&Ts>0,'Ts de ruido invalido');
switch lower(char(modo))
    case 'rapido', ganancias=[1.03 1.7];
    case 'completo', ganancias=[1 1.03 1.1 1.2 1.3 1.7 2 3];
    otherwise, error('Modo: rapido o completo.');
end
sigmas=[0 .002 .02];
folder=fullfile(raiz,'reproduced',['fase1_' datestr(now,'yyyymmdd_HHMMSS_FFF')]);
mkdir(folder);
R=table();
for sigma=sigmas
    covNoise=sigma^2*Ts;
    for Ki=ganancias
        tag=sprintf('PI_%g_sigma_%g',Ki,sigma);
        fprintf('\n%s\n',tag);
        try
            s=Simulink.SimulationInput(mdl);
            s=s.setBlockParameter(piBlock,'I',num2str(Ki,17));
            s=s.setBlockParameter(aBlock,'Gain','1.7');
            s=s.setBlockParameter(noiseBlock,'Cov',num2str(covNoise,17));
            s=s.setBlockParameter(noiseBlock,'seed','23341');
            s=s.setModelParameter('StopTime','0.1','ReturnWorkspaceOutputs','on');
            out=sim(s);
            runfolder=fullfile(folder,tag); mkdir(runfolder);
            names={'pidatos','adrcdatos','controlpid','controladrc'};
            ts=cell(1,4); ys=cell(1,4);
            for j=1:4
                [ts{j},ys{j}]=readSignal(out.get(names{j}));
                writetable(table(ts{j},ys{j},'VariableNames',{'Time_s','Value'}),fullfile(runfolder,[names{j} '.csv']));
            end
            for j=1:2
                t=ts{j}; y=ys{j}; tu=ts{j+2}; u=ys{j+2};
                assert(abs(t(1))<1e-8 && abs(t(end)-.1)<1e-8,'Horizonte de voltaje inesperado');
                assert(abs(tu(1))<1e-8 && abs(tu(end)-.1)<1e-8,'Horizonte de comando inesperado');
                e=48-y;
                tp=.05;
                ip=t>tp; tpost=[tp;t(ip)]; epost=[interp1(t,e,tp);e(ip)];
                iu=tu>tp; upost=[interp1(tu,u,tp);u(iu)];
                IAE=trapz(t,abs(e)); ISE=trapz(t,e.^2);
                ITAE=trapz(t,t.*abs(e)); ITSE=trapz(t,t.*e.^2);
                IAEpost=trapz(tpost,abs(epost)); ISEpost=trapz(tpost,epost.^2);
                RMSEpost=sqrt(ISEpost/(tpost(end)-tp));
                TV=sum(abs(diff(u))); TVpost=sum(abs(diff(upost)));
                Umin=min(u); Umax=max(u); Vmin=min(y); Vmax=max(y);
                labels={'PI','ADRC'}; Controller=string(labels{j});
                row=table(Ki,1.7,sigma,covNoise,Controller,IAE,ISE,ITAE,ITSE,IAEpost,ISEpost,RMSEpost,TV,TVpost,Umin,Umax,Vmin,Vmax,...
                    'VariableNames',{'Ki_PI','Ki_ADRC','Sigma','NoisePower','Controller','IAE','ISE','ITAE','ITSE','IAEpost','ISEpost','RMSEpost','TV','TVpost','Umin','Umax','Vmin','Vmax'});
                if isempty(R), R=row; else, R=[R;row]; end
            end
            writetable(R,fullfile(folder,'metrics_fase1.csv'));
        catch ME
            fid=fopen(fullfile(folder,'errors.txt'),'a');
            if fid>0, fprintf(fid,'%s\n%s\n\n',tag,getReport(ME,'extended','hyperlinks','off')); fclose(fid); end
            warning('Corrida fallida %s: %s',tag,ME.message);
        end
    end
end
fprintf('\nResultados: %s\n',folder);
if ~isempty(R), disp(R(:,{'Ki_PI','Sigma','Controller','ISE','RMSEpost','TV'})); end
end

function [t,y]=readSignal(x)
if isa(x,'timeseries'), t=x.Time(:); y=x.Data;
elseif isstruct(x)&&isfield(x,'time'), t=x.time(:); y=x.signals.values;
else, error('Formato de senal no compatible.'); end
y=y(:);
assert(numel(t)==numel(y)&&numel(t)>1&&all(isfinite(t))&&all(isfinite(y))&&all(diff(t)>0),'Senal invalida');
end
