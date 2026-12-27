function verificaApp
% Ispezione della tipografia e dei tre gruppi di linee nell'app.
root=fileparts(fileparts(mfilename('fullpath')));
op=path; cp=onCleanup(@()path(op));
addpath(root);
old=get(groot,'DefaultFigureVisible'); cv=onCleanup(@()set(groot,'DefaultFigureVisible',old));
set(groot,'DefaultFigureVisible','off');
fprintf('MATLAB %s\n',version);
tipi={'DefaultUicontrolFontName','DefaultUicontrolFontWeight','DefaultUicontrolForegroundColor'};
prima=get(groot,tipi);
Funzione_DeForm;
f=gcf; cf=onCleanup(@()delete(f)); drawnow;
ax=findobj(f,'Type','axes');
nome=get(groot,'DefaultAxesFontName');
assert(strcmp(ax.FontName,nome));
intestazioni={'Modello finito','Rotazioni (rad)','Tagli (rad)','Componenti normali'};
for k=1:numel(intestazioni)
    assert(isscalar(findobj(f,'Style','text','String',intestazioni{k})));
end
t=findall(f,'Type','uicontrol','-not','Style','slider');
assert(numel(t)==26);
for k=1:numel(t)
    assert(strcmp(t(k).FontName,nome) && strcmp(t(k).FontWeight,'normal'));
    assert(isequal(t(k).ForegroundColor,[0 0 0]));
    if strcmp(t(k).Style,'text')
        ps=getpixelposition(t(k));
        sz=hgconvertunits(f,t(k).Extent,t(k).Units,'pixels',t(k).Parent);
        assert(all(sz(3:4)<=ps(3:4)+1),'Controllo troppo piccolo per %s',t(k).String);
    end
end
assert(isequal(ax.Title.Color,[0 0 0]) && strcmp(ax.Title.FontWeight,'normal'));
assert(isequal(prima,get(groot,tipi)));
fprintf('OK | %d controlli | font degli assi %s | nero | peso normale | nessuna variazione globale\n',numel(t),nome);
h=reshape(flipud(findobj(ax,'Type','line')),13,3);
rgb=[.48 .55 .62;.78 .29 .07;0 .44 .42];
stili={':','--','-'}; pesi=[1.35 2 2.15];
for k=1:3
    assert(isequal(cell2mat(get(h(:,k),'Color')),repmat(rgb(k,:),13,1)));
    assert(all(strcmp(get(h(:,k),'LineStyle'),stili{k})));
    assert(all(cell2mat(get(h(:,k),'LineWidth'))==pesi(k)));
end
fprintf('OK | Colori e stili invariati per i 39 segmenti\n');
clear cf
[ok,nomi]=controllaApp;
disp(nomi(~ok));assert(all(ok));
fprintf('OK | %d / %d prove funzionali\n',sum(ok),numel(ok));
provaPercorso;
end

function [ok,nomi]=controllaApp
% Verifica che la finestra preesistente non venga chiusa dall’app.
guard=figure('Visible','off','Tag','ControlloDeForm');
Funzione_DeForm;
f=gcf;
cf=onCleanup(@() chiudi(f,guard));
ax=findall(f,'Type','axes');
[~,idx]=max(arrayfun(@(a) numel(findobj(a,'Type','line')),ax)); ax=ax(idx);
s=findall(f,'Style','slider');
assert(numel(s)==9);
pos=cell2mat(get(s,'Position'));
[~,idx]=sort(pos(:,2),'descend'); s=s(idx);
maxima=[pi pi pi ones(1,6)];
ok=[]; nomi={};
nota('Altre figure della sessione conservate',isgraphics(guard));
nota('Nove slider con limiti e valori iniziali', ...
    isequal(cell2mat(get(s,'Max'))',maxima) && isequal(cell2mat(get(s,'Min'))',-maxima) ...
    && all(cell2mat(get(s,'Value'))==0));
txt=findall(f,'Style','text');
labels=string(get(txt,'String'));
nota('Etichette senza comandi TeX grezzi',~any(contains(labels,'\')));
[err,out,hl]=lettura(ax,zeros(1,9),'app');
nota('Identita iniziale e 39 segmenti',err<1e-12 && ~out && numel(hl)==39);
view(ax,47,38);
aggiorna(s,[.2 zeros(1,8)],1);
[a,b]=view(ax);
nota('Vista scelta conservata durante una modifica',max(abs([a b]-[47 38]))<1e-10);
nota('Aggiornamento dei segmenti senza ricreare la scena',all(isgraphics(hl)));
view(ax,30,20);
V=[diag(maxima);-diag(maxima);.42 -.24 .67 .5 -.4 .28 .4 -.2 .05; ...
    0 0 0 1 0 0 -1 0 0;maxima;-maxima;pi -pi pi -1 1 -1 1 -1 1];
err=zeros(size(V,1),1); out=false(size(err)); nline=zeros(size(err));
for j=1:size(V,1)
    p=V(j,:);
    aggiorna(s,p,mod(j-1,9)+1);
    [err(j),out(j),h]=lettura(ax,p,'app'); nline(j)=numel(h);
    if j==20
        titleText=strjoin(string(get(get(ax,'Title'),'String')),' ');
        nota('Avviso distinto per segni opposti',contains(titleText,'det F') && ...
            contains(titleText,'det(I+H)') && contains(titleText,'invertito'));
    end
end
fprintf('App | %d stati | scarto massimo %.12g | stati fuori scala %d\n',size(V,1),max(err),nnz(out));
nota('Coordinate ai due estremi di tutti i cursori',max(err(1:18))<1e-12);
nota('Coordinate per input misti e rotazioni composte',max(err(19:end))<1e-12);
nota('Nessun segmento fuori dagli assi',~any(out));
nota('Numero di segmenti stabile',all(nline==39));
btn=findall(f,'Style','pushbutton','Tag','DeFormReset');
resetOK=false;
if isscalar(btn)
    feval(get(btn,'Callback'),btn,[]); drawnow;
    resetOK=all(cell2mat(get(s,'Value'))==0) && lettura(ax,zeros(1,9),'app')<1e-12;
end
nota('Ripristino dei valori e della configurazione iniziali',resetOK);
movie=findall(f,'Style','pushbutton','Tag','DeFormFilm');
match=false;
if isscalar(movie)
    feval(get(movie,'Callback'),movie,[]); drawnow;
    v=[.8 .75 .45 .9 -.35 .25 .6 -.3 .9];
    match=max(abs(cell2mat(get(s,'Value'))'-v))<1e-12 && lettura(ax,v,'film')<1e-12;
end
nota('Richiamo della geometria finale del filmato',match);
if isscalar(btn)
    feval(get(btn,'Callback'),btn,[]); drawnow;
    aggiorna(s,V(19,:),6);
    resetOK=lettura(ax,V(19,:),'app')<1e-12;
end
nota('Ripristino della legge originale dopo il confronto',resetOK);
    function nota(label,value)
        ok(end+1)=logical(value);
        nomi{end+1}=label;
    end
end

function aggiorna(s,p,k)
for j=1:9, s(j).Value=p(j); end
feval(get(s(k),'Callback'),s(k),[]); drawnow;
end

function [err,out,hl]=lettura(ax,p,modo)
[X,L,F,e]=riferimentoM(p,modo);
hl=flipud(findobj(ax,'Type','line'));
err=Inf; out=true;
if numel(hl)~=39, return; end
lo=[ax.XLim(1);ax.YLim(1);ax.ZLim(1)]; hi=[ax.XLim(2);ax.YLim(2);ax.ZLim(2)];
err=0; out=false;
for k=1:39
    G={X,L,F}; g=G{ceil(k/13)};
    expected=g(:,e(1+mod(k-1,13),:));
    actual=[hl(k).XData;hl(k).YData;hl(k).ZData];
    err=max(err,max(abs(actual-expected),[],'all'));
    out=out || any(actual<lo-1e-9 | actual>hi+1e-9,'all');
end
end

function chiudi(f,g)
if isgraphics(f), close(f); end
if isgraphics(g), close(g); end
end

function provaPercorso
Funzione_DeForm; f=gcf; cf=onCleanup(@()delete(f));
scelta=findobj(f,'Tag','DeFormModello'); scelta.Value=2;
s=gobjects(1,9);
for j=1:9, s(j)=findobj(f,'Tag',sprintf('DeForm%d',j));end
ax=findobj(f,'Type','axes'); h=reshape(flipud(findobj(ax,'Type','line')),13,3);
[~,~,finale]=datiMDeForm;
percorso=interp1(1:100,(finale(:)*linspace(0,1,100))',1:.5:100);
err=0; errJ=0; J_min=[Inf Inf];
for k=1:size(percorso,1)
    p=percorso(k,:);
    for j=1:9, s(j).Value=p(j); end
    feval(s(1).Callback,s(1),[]);
    [X,L,F,e]=riferimentoM(p,'film'); b=[5 2 6];
    J=[det(F(:,b)/X(:,b)) det(L(:,b)/X(:,b))]; J_min=min(J,J_min);
    val=str2double(extractBefore(extractAfter(string(ax.Title.String),' = '),' |'));
    assert(all(isfinite(val)));
    errJ=max(errJ,max(abs(val(:)'-J))); q={X,L,F};
    for j=1:3
        for i=1:13
            a=h(i,j);
            err=max(err,max(abs([a.XData;a.YData;a.ZData]-q{j}(:,e(i,:))),[],'all'));
        end
    end
end
fprintf('App / percorso | 199 stati, 39 segmenti | errore %.12g | errore det arrotondati %.12g | minimi F %.10g e L %.10g\n',err,errJ,J_min(1),J_min(2));
assert(err<1e-12 && errJ<=5.001e-6 && all(J_min>0));
end
