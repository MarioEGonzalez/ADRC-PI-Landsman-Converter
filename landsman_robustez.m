function landsman_robustez(sigma, raiz)
% Mapa de sensibilidad operativa: 25 simulaciones pareadas PI/ADRC.
% landsman_robustez          : sigma=0.002, semilla 23341.
% landsman_robustez(0)       : misma matriz sin ruido (opcional).
% Se usa el modelo archivado Ki_1.7; no se guarda ningun cambio al SLX.
% Vs cambia nominalmente de 36 V a Vf a los 50 ms. Carga R constante
% durante cada corrida; porcentaje referido a potencia a 48 V, no a R.
if nargin<1, sigma=.002; end
if nargin<2, raiz=fileparts(mfilename('fullpath')); end
validateattributes(sigma,{'numeric'},{'scalar','real','finite','nonnegative'});
if ~isfile(fullfile(raiz,'02_scripts','initialize_model.m'))
    raiz=uigetdir(raiz,'Seleccione la raiz del repositorio Landsman');
    assert(~isequal(raiz,0),'No se selecciono repositorio.');
end
assert(isfile(fullfile(raiz,'02_scripts','initialize_model.m')),'No se encontro initialize_model.m');
addpath(fullfile(raiz,'02_scripts'));
mdl=initialize_model(1.7);
cleanup=onCleanup(@() closeWithoutSave(mdl)); %#ok<NASGU>
piB=[mdl '/PID Controller3']; aB=[mdl '/Ki_ADRC'];
nB=[mdl '/Band-Limited' newline 'White Noise'];
eso=[mdl '/ESO']; betaB={[eso '/bt01'],[eso '/bt02'],[eso '/bt03']};
branches={'LANDSMAN','LANDSMAN1'};
stepB=cellfun(@(b)[mdl '/' b '/Step1'],branches,'UniformOutput',false);
loadB=cellfun(@(b)[mdl '/' b '/Series RLC Branch4'],branches,'UniformOutput',false);
paths=[{piB,aB,nB,[eso '/b0']},betaB,stepB,loadB];
for k=1:numel(paths), assert(getSimulinkBlockHandle(paths{k})>0,'No se encontro %s',paths{k}); end
for k=1:2
    assert(strcmp(get_param(loadB{k},'BranchType'),'R'),'La carga no es resistiva.');
    assert(abs(str2double(get_param(loadB{k},'Resistance'))-1.152)<1e-10,'R nominal inesperada.');
    assert(abs(str2double(get_param(stepB{k},'Before'))-36)<1e-10,'Vs inicial inesperada.');
end
assert(abs(str2double(get_param(piB,'P'))-1.47e-4)<1e-10,'Kp inesperado.');
assert(abs(str2double(get_param([eso '/b0'],'Gain'))-30)<1e-10,'b0 inesperado.');
beta=[90 35 4];
for k=1:3, assert(str2double(get_param(betaB{k},'Gain'))==beta(k),'ESO distinto del original.'); end
Ts=str2double(get_param(nB,'Ts')); assert(abs(Ts-.001)<1e-10,'Ts ruido inesperado.');
Vs=[28 32 36 38 40]; loads=[50 75 100 110 120];
seed=23341; T=.1; tp=.05; tail=.09; ref=48; Rnom=1.152; band=.02*ref;
folder=fullfile(raiz,'reproduced',['robustez_' datestr(now,'yyyymmdd_HHMMSS_FFF')]); mkdir(folder);
M=table(); S=table();
for v=Vs
    for pct=loads
        R=Rnom/(pct/100); Pnom=ref^2/R;
        tag=sprintf('Vs_%g_load_%g',v,pct);
        fprintf('\n%s: R=%.6g ohm, sigma=%g\n',tag,R,sigma);
        status="OK"; msg="";
        try
            s=Simulink.SimulationInput(mdl);
            s=s.setBlockParameter(piB,'I','1.7');
            s=s.setBlockParameter(aB,'Gain','1.7');
            s=s.setBlockParameter(nB,'Cov',num2str(sigma^2*Ts,17));
            s=s.setBlockParameter(nB,'seed',num2str(seed));
            for k=1:2
                s=s.setBlockParameter(stepB{k},'Before','36');
                s=s.setBlockParameter(stepB{k},'After',num2str(v,17));
                s=s.setBlockParameter(stepB{k},'Time','0.05');
                s=s.setBlockParameter(loadB{k},'Resistance',num2str(R,17));
            end
            s=s.setModelParameter('StopTime','0.1','ReturnWorkspaceOutputs','on');
            out=sim(s);
            names={'pidatos','adrcdatos','controlpid','controladrc'};
            ts=cell(1,4); ys=cell(1,4);
            runfolder=fullfile(folder,tag); mkdir(runfolder);
            for k=1:4
                [ts{k},ys{k}]=readSignal(out.get(names{k}));
                assert(abs(ts{k}(1))<1e-8 && abs(ts{k}(end)-T)<1e-8,'Horizonte incompleto.');
                writetable(table(ts{k},ys{k},'VariableNames',{'Time_s','Value'}),fullfile(runfolder,[names{k} '.csv']));
            end
            pair=table(); labels={'PI','ADRC'};
            for k=1:2
                t=ts{k}; e=ref-ys{k}; tu=ts{k+2}; u=ys{k+2};
                [tpost,epost]=windowSignal(t,e,tp); [~,upost]=windowSignal(tu,u,tp);
                [tt,et]=windowSignal(t,e,tail);
                IAE=trapz(t,abs(e)); ISE=trapz(t,e.^2);
                ITAE=trapz(t,t.*abs(e)); ITSE=trapz(t,t.*e.^2);
                IAEpost=trapz(tpost,abs(epost)); ISEpost=trapz(tpost,epost.^2);
                RMSEpost=sqrt(ISEpost/(T-tp)); RMSEtail=sqrt(trapz(tt,et.^2)/(T-tail));
                BiasTail=-trapz(tt,et)/(T-tail); PeakErrorPost=max(abs(epost));
                % Fraccion temporal dentro de +/-2% en los ultimos 10 ms.
                InBandTail_pct=100*trapz(tt,double(abs(et)<=band))/(T-tail);
                TV=sum(abs(diff(u))); TVpost=sum(abs(diff(upost)));
                VminPost=ref-max(epost); VmaxPost=ref-min(epost);
                Umin=min(u); Umax=max(u);
                row=table(v,pct,R,Pnom,sigma,seed,string(labels{k}),IAE,ISE,ITAE,ITSE,IAEpost,ISEpost,RMSEpost,RMSEtail,BiasTail,PeakErrorPost,InBandTail_pct,TV,TVpost,VminPost,VmaxPost,Umin,Umax,...
                    'VariableNames',{'Vs_final_V','Load_pct','R_ohm','P_at_48V_W','Sigma','Seed','Controller','IAE','ISE','ITAE','ITSE','IAEpost','ISEpost','RMSEpost','RMSEtail','BiasTail','PeakErrorPost','InBandTail_pct','TV','TVpost','VminPost','VmaxPost','Umin','Umax'});
                if isempty(pair), pair=row; else, pair=[pair;row]; end
            end
            if isempty(M), M=pair; else, M=[M;pair]; end
            writetable(M,fullfile(folder,'metrics_robustez.csv'));
        catch ME
            status="FAILED"; msg=string(ME.message);
            fid=fopen(fullfile(folder,'errors.txt'),'a');
            if fid>0, fprintf(fid,'%s\n%s\n\n',tag,getReport(ME,'extended','hyperlinks','off')); fclose(fid); end
            warning('Corrida fallida %s: %s',tag,ME.message);
        end
        row=table(v,pct,R,Pnom,sigma,seed,status,msg,'VariableNames',{'Vs_final_V','Load_pct','R_ohm','P_at_48V_W','Sigma','Seed','Status','Message'});
        if isempty(S), S=row; else, S=[S;row]; end
        writetable(S,fullfile(folder,'status_robustez.csv'));
    end
end
fprintf('\nResultados: %s\nCompletadas %d de %d simulaciones pareadas.\n',folder,sum(S.Status=="OK"),height(S));
if ~isempty(M), disp(M(:,{'Vs_final_V','Load_pct','Controller','RMSEpost','RMSEtail','TV'})); end
end

function [t,y]=readSignal(x)
if isa(x,'timeseries'), t=x.Time(:); y=x.Data;
elseif isstruct(x)&&isfield(x,'time'), t=x.time(:); y=x.signals.values;
else, error('Formato de senal no compatible.'); end
y=y(:); assert(numel(t)==numel(y)&&numel(t)>1&&all(isfinite(t))&&all(isfinite(y))&&all(diff(t)>0),'Senal invalida');
end

function [tw,yw]=windowSignal(t,y,t0)
i=t>t0; tw=[t0;t(i)]; yw=[interp1(t,y,t0);y(i)];
end

function closeWithoutSave(mdl)
if bdIsLoaded(mdl), close_system(mdl,0); end
end
