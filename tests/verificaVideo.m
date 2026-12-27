function verificaVideo
% Decodifica completa del filmato e verifica delle geometrie di scena.
root=fileparts(fileparts(mfilename('fullpath')));
op=path; cp=onCleanup(@()path(op));
addpath(root);
provaScena;
file=fullfile(root,'media','DeForm-M.mp4');
v=VideoReader(file);
fprintf('MP4 | %d x %d | %.8g fps | %.6f s\n',v.Width,v.Height,v.FrameRate,v.Duration);
assert(isequal([v.Width v.Height],[1280 720]));
assert(abs(v.FrameRate-25)<.01 && abs(v.Duration-11)<.04);
frame=0; cambi=zeros(275,1);
while hasFrame(v)
    im=readFrame(v);
    frame=frame+1;
    assert(isequal(size(im),[720 1280 3]));
    r=double(im(100:615,100:724,:)); d=max(r,[],3)-min(r,[],3);
    assert(nnz(d>80)>800,'Assenza di profili al fotogramma %d',frame);
    if frame>1
        cambi(frame)=mean(abs(r-prima),'all');
    end
    prima=r;
end
fprintf('Decodificati %d fotogrammi | variazioni nel moto %d / 198\n',frame,nnz(cambi(27:224)>.02));
assert(frame==275 && nnz(cambi(27:224)>.02)>=196);
assert(mean(cambi(27:224))>5*mean(cambi([2:26 225:275])));
disp('OK file MP4 e continuita della scena');
end

function provaScena
[X,edges,finale]=datiMDeForm;
sc=scenaMDeForm(X,edges,true); cf=onCleanup(@()delete(sc.fig));
ax=sc.assi; h=sc.profili;
assert(isequal(size(h),[13 3]) && numel(findobj(sc.fig,'Type','axes'))==1);
assert(isempty(findobj(sc.fig,'Type','patch')));
assert(strcmp(ax.FontName,get(groot,'defaultAxesFontName')));
col={'b','g','r'}; st={'-','--','-'}; C=[0 0 1;0 1 0;1 0 0];
for j=1:3
    for i=1:13
        assert(isequal(h(i,j).Color,C(j,:)) && strcmp(h(i,j).LineStyle,st{j}),col{j});
    end
end
lim=[xlim(ax);ylim(ax);zlim(ax)]; ang=ax.View;
ks=1:199;
errore=0;
for k=ks
    t=(k-1)/198; p=t*finale;
    [L,F,~,~,~,~,~,~,stato]=cinematicaMDeForm(X,p,'film');
    J=[stato.lineare.J stato.finita.J]; assert(all(J>0));
    sc.aggiorna(L,F,p,J,t);
    [Xt,Lt,Ft,e]=riferimentoM(p,'film'); Q={Xt,Lt,Ft};
    assert(isequal([xlim(ax);ylim(ax);zlim(ax)],lim) && isequal(ax.View,ang));
    for j=1:3
        assert(all(Q{j}>=lim(:,1) & Q{j}<=lim(:,2),'all'));
        for i=1:13
            a=h(i,j);
            T=[a.XData;a.YData;a.ZData];
            errore=max(errore,max(abs(T-Q{j}(:,e(i,:))),[],'all'));
        end
    end
end
assert(errore<1e-12);
fprintf('OK | %d stati | 39 segmenti | vista fissa | font MATLAB %s | errore %.6g\n',numel(ks),ax.FontName,errore);
end
