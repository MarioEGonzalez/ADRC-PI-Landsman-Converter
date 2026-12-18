function landsman_fase2(modo, factor, raiz)
% Fase 2: rediseno incremental del ESO NO LINEAL, sin guardar cambios al SLX.
% Colocar en la raiz del repositorio usado en fase 1.
% landsman_fase2('rapido')       : 6 factores x 2 niveles de ruido.
% landsman_fase2('ruido',25)     : ejemplo, factor 25 x 3 niveles x 5 semillas (sin ruido una vez).
% landsman_fase2('ablacion',25)  : ejemplo, factor elegido x 4 arquitecturas x 2 niveles.
% El factor 25 es solo un ejemplo; elegir despues de analizar los resultados.
if nargin<1, modo='rapido'; end
if nargin<2, factor=1; end
if nargin<3, raiz=fileparts(mfilename('fullpath')); end
if ~isfile(fullfile(raiz,'02_scripts','initialize_model.m'))
    raiz=uigetdir(raiz,'Seleccione la raiz del repositorio Landsman');
    assert(~isequal(raiz,0),'No se selecciono repositorio.');
end
assert(isfile(fullfile(raiz,'02_scripts','initialize_model.m')),'No se encontro initialize_model.m');
addpath(fullfile(raiz,'02_scripts'));
mdl=initialize_model(1.7);
cleanup=onCleanup(@() closeWithoutSave(mdl)); %#ok<NASGU>
eso=[mdl '/ESO'];
B={ [eso '/bt01'], [eso '/bt02'], [eso '/bt03'] };
piBlock=[mdl '/PID Controller3']; intBlock=[mdl '/Ki_ADRC'];
noiseBlock=[mdl '/Band-Limited' newline 'White Noise'];
compBlock=[mdl '/Gain']; fbBlock=[mdl '/Gain_u0'];
paths=[B,{piBlock,intBlock,noiseBlock,compBlock,fbBlock,[eso '/b0']}];
for j=1:numel(paths), assert(getSimulinkBlockHandle(paths{j})>0,'No se encontro %s',paths{j}); end
old=zeros(1,3);
for j=1:3, old(j)=str2double(get_param(B{j},'Gain')); end
assert(isequal(old,[90 35 4]),'El ESO archivado no tiene las ganancias esperadas.');
assert(abs(str2double(get_param(piBlock,'P'))-1.47e-4)<1e-10,'Kp inesperado.');
assert(abs(str2double(get_param([eso '/b0'],'Gain'))-30)<1e-10,'b0 inesperado.');
assert(abs(str2double(get_param(compBlock,'Gain'))-1/30)<1e-10 && ...
    abs(str2double(get_param(fbBlock,'Gain'))-1/30)<1e-10,'Escalas de compensacion inesperadas.');
Ts=str2double(get_param(noiseBlock,'Ts')); assert(abs(Ts-.001)<1e-10,'Ts inesperado.');
% Los puertos del ESO archivado son 1=z3, 2=z2, 3=z1.
% Agregar observabilidad temporal en memoria; no se guarda el modelo.
for j=1:3
    name=sprintf('Fase2_log_z%d',j); path=[mdl '/' name];
    add_block('simulink/Sinks/To Workspace',path,'VariableName',sprintf('fase2_z%d',j),...
        'SaveFormat','Structure With Time','SampleTime','1e-6','MaxDataPoints','inf',...
        'Position',[100 100+50*j 230 125+50*j]);
    add_line(mdl,sprintf('ESO/%d',4-j),[name '/1'],'autorouting','on');
end
r=roots([1 old]); p=r(imag(r)>0); assert(numel(p)==1,'Par complejo inesperado.');
a=-real(p); w=imag(p);
valid=[1 5 10 25 50 100];
switch lower(char(modo))
    case 'rapido', factors=valid; sigmas=[0 .002]; variants={'full'}; seeds=23341;
    case 'ruido', assert(ismember(factor,valid),'Factor no evaluado.'); factors=factor; sigmas=[0 .002 .02]; variants={'full'}; seeds=[23341 11 22 33 44];
    case 'ablacion', assert(ismember(factor,valid),'Factor no evaluado.'); factors=factor; sigmas=[0 .002]; variants={'full','no_extra_integral','integral_only','no_z3_compensation'}; seeds=23341;
    otherwise, error('Modo: rapido, ruido o ablacion.');
end
folder=fullfile(raiz,'reproduced',['fase2_' char(modo) '_' datestr(now,'yyyymmdd_HHMMSS_FFF')]); mkdir(folder);
R=table(); D=table();
for F=factors
    af=F*a; wf=F*w; pf=90-2*af;
    beta=[90,2*af*pf+af^2+wf^2,pf*(af^2+wf^2)];
    if F==1, beta=old; end
    assert(pf>0 && all(real(roots([1 beta]))<0),'Polos locales no estables.');
    row=table(F,beta(1),beta(2),beta(3),-pf,-af,wf,1/af,...
        'VariableNames',{'Factor','Beta1','Beta2','Beta3','RealPole','PairReal','PairImag','PairTau_s'});
    if isempty(D), D=row; else, D=[D;row]; end
end
writetable(D,fullfile(folder,'observer_design.csv'));
for i=1:height(D)
    F=D.Factor(i); beta=[D.Beta1(i),D.Beta2(i),D.Beta3(i)];
    for sigma=sigmas
        currentSeeds=seeds; if sigma==0, currentSeeds=seeds(1); end
        for seed=currentSeeds
            for v=1:numel(variants)
                variant=variants{v}; KiA=1.7; gcomp=1/30; gfb=1/30;
                switch variant
                    case 'no_extra_integral', KiA=0;
                    case 'integral_only', gcomp=0; gfb=0;
                    case 'no_z3_compensation', gcomp=0;
                end
                tag=sprintf('F%d_%s_sigma_%g_seed_%d',F,variant,sigma,seed);
                fprintf('\n%s\n',tag);
                try
                    s=Simulink.SimulationInput(mdl);
                    for j=1:3, s=s.setBlockParameter(B{j},'Gain',num2str(beta(j),17)); end
                    s=s.setBlockParameter(piBlock,'I','1.7');
                    s=s.setBlockParameter(intBlock,'Gain',num2str(KiA,17));
                    s=s.setBlockParameter(compBlock,'Gain',num2str(gcomp,17));
                    s=s.setBlockParameter(fbBlock,'Gain',num2str(gfb,17));
                    s=s.setBlockParameter(noiseBlock,'Cov',num2str(sigma^2*Ts,17));
                    s=s.setBlockParameter(noiseBlock,'seed',num2str(seed));
                    s=s.setModelParameter('StopTime','0.1','ReturnWorkspaceOutputs','on');
                    out=sim(s);
                    runfolder=fullfile(folder,tag); mkdir(runfolder);
                    names={'pidatos','adrcdatos','controlpid','controladrc','fase2_z1','fase2_z2','fase2_z3'};
                    ts=cell(1,7); ys=cell(1,7);
                    for j=1:7
                        [ts{j},ys{j}]=readSignal(out.get(names{j}));
                        assert(abs(ts{j}(1))<1e-8 && abs(ts{j}(end)-.1)<1e-8,'Horizonte inesperado.');
                        writetable(table(ts{j},ys{j},'VariableNames',{'Time_s','Value'}),fullfile(runfolder,[names{j} '.csv']));
                    end
                    labels={'PI','ADRC'};
                    for j=1:2
                        t=ts{j}; y=ys{j}; tu=ts{j+2}; u=ys{j+2}; e=48-y; tp=.05;
                        ip=t>tp; tpost=[tp;t(ip)]; epost=[interp1(t,e,tp);e(ip)];
                        iu=tu>tp; upost=[interp1(tu,u,tp);u(iu)];
                        IAE=trapz(t,abs(e)); ISE=trapz(t,e.^2); ITAE=trapz(t,t.*abs(e)); ITSE=trapz(t,t.*e.^2);
                        IAEpost=trapz(tpost,abs(epost)); ISEpost=trapz(tpost,epost.^2); RMSEpost=sqrt(ISEpost/(tpost(end)-tp));
                        TV=sum(abs(diff(u))); TVpost=sum(abs(diff(upost))); Umin=min(u); Umax=max(u); Vmin=min(y); Vmax=max(y);
                        Z3max=NaN; Z3rms=NaN;
                        if j==2, Z3max=max(abs(ys{7})); Z3rms=sqrt(trapz(ts{7},ys{7}.^2)/.1); end
                        row=table(F,beta(1),beta(2),beta(3),1.7,KiA,sigma,seed,string(variant),string(labels{j}),IAE,ISE,ITAE,ITSE,IAEpost,ISEpost,RMSEpost,TV,TVpost,Umin,Umax,Vmin,Vmax,Z3max,Z3rms,...
                            'VariableNames',{'Factor','Beta1','Beta2','Beta3','Ki_PI','Ki_ADRC','Sigma','Seed','Variant','Controller','IAE','ISE','ITAE','ITSE','IAEpost','ISEpost','RMSEpost','TV','TVpost','Umin','Umax','Vmin','Vmax','Z3max','Z3rms'});
                        if isempty(R), R=row; else, R=[R;row]; end
                    end
                    writetable(R,fullfile(folder,'metrics_fase2.csv'));
                catch ME
                    fid=fopen(fullfile(folder,'errors.txt'),'a');
                    if fid>0, fprintf(fid,'%s\n%s\n\n',tag,getReport(ME,'extended','hyperlinks','off')); fclose(fid); end
                    warning('Corrida fallida %s: %s',tag,ME.message);
                end
            end
        end
    end
end
fprintf('\nResultados: %s\n',folder);
if ~isempty(R), disp(R(:,{'Factor','Sigma','Variant','Controller','ISE','RMSEpost','TV','Z3max'})); end
end

function [t,y]=readSignal(x)
if isa(x,'timeseries'), t=x.Time(:); y=x.Data;
elseif isstruct(x)&&isfield(x,'time'), t=x.time(:); y=x.signals.values;
else, error('Formato de senal no compatible.'); end
y=y(:); assert(numel(t)==numel(y)&&numel(t)>1&&all(isfinite(t))&&all(isfinite(y))&&all(diff(t)>0),'Senal invalida');
end

function closeWithoutSave(mdl)
if bdIsLoaded(mdl), close_system(mdl,0); end
end
