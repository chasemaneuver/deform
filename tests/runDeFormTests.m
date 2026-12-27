function runDeFormTests
% Avviare dalla radice del progetto in una sessione MATLAB dedicata.
assert(isempty(findall(groot,'Type','figure')), ...
    'Usare una sessione senza figure aperte. Gli esempi chiudono le figure.');
src=fileparts(mfilename('fullpath'));
p=path; cp=onCleanup(@()path(p));
addpath(fileparts(src),src);
vis=get(groot,'DefaultFigureVisible');
cv=onCleanup(@()set(groot,'DefaultFigureVisible',vis));
set(groot,'DefaultFigureVisible','off');
fprintf('DeForm | MATLAB %s\n',version);
verificaNumeri;
verificaEsempi;
verificaAvvio;
verificaApp;
verificaVideo;
disp('DeForm | all checks passed');
end

function verificaEsempi
% Esercizio di rotazione della sezione I-D.
[X,e]=datiMDeForm;
[L,F]=cinematicaMDeForm(X,[0 0 .5 zeros(1,6)],'app');
lung=@(Y) vecnorm(Y(:,e(:,1))-Y(:,e(:,2)),2,1);
assert(max(abs(lung(F)./lung(X)-1))<1e-12);
assert(max(abs(lung(L)./lung(X)-[sqrt(1.25)*ones(1,8) ones(1,5)]))<1e-12);
fprintf('OK | Rotazione z 0.5 rad | L: 8 aste con fattore %.9f e 5 invariate | F: 13 invariate\n',sqrt(1.25));
% Figura 31 ed eq. 72. Geometria simmetrica di prova, carichi unitari.
A=[0 0;1 1;2 1;3 0];
P=[0 1;0 -1;0 -1;0 1];
aste=[1 2;2 3;3 4;1 4]; N=[-sqrt(2) -1 -sqrt(2) 1];
interne=zeros(4,2);
for k=1:4
    i=aste(k,1); j=aste(k,2); d=A(j,:)-A(i,:);
    beta=atan2(d(2),d(1));
    f=N(k)*[cos(beta) sin(beta)];
    interne(i,:)=interne(i,:)+f; interne(j,:)=interne(j,:)-f;
end
assert(max(abs(vecnorm(interne,2,2)-1))<1e-12);
err=max(abs(interne+P),[],'all');
assert(err<1e-12);
fprintf('OK | Equazione (72) | 4 nodi caricati, residuo massimo per componente %.4g\n',err);
end
