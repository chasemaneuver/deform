function verificaNumeri
% Confronti indipendenti e regressioni dei valori nelle tabelle III-IX.
src=fileparts(mfilename('fullpath'));
codice=fileparts(src);
tab=fullfile(src,'fixtures');
precedente=path;
ripristina=onCleanup(@()path(precedente)); %#ok<NASGU>
addpath(codice,'-begin');
for nome={'statoMappaDeForm','mappaPosizioneDeForm','datiMDeForm','cinematicaMDeForm'}
    assert(strcmpi(which(nome{1}),fullfile(codice,[nome{1} '.m'])), ...
        'Percorso inatteso per %s',nome{1});
end
fprintf('MATLAB %s\n',version);
fibre=csv(tab,'V');
vicino(fibre,[(1:6)' [1 2;2 3;3 4;4 1;1 3;2 4]],0,'V');
p2=[leggiInput(tab,'III');leggiInput(tab,'IV')];
p3=[leggiInput(tab,'VIII');leggiInput(tab,'IX')];
vicino(p2,[.05 .02 .01 -.005;pi/4 2 .3 -.4],1e-14,'III-IV');
vicino(p3,[.05 .03 .04 .02 -.015 .01 .01 -.005 .02; ...
    pi/6 pi/4 pi/8 2 1.5 2.3 .3 -.2 .15],1e-14,'VIII-IX');

sq=blocco(codice,'Deformazioni_quadrato_2D','%% Sezione 1:','%% Sezione 4:');
nomi={'VI','VII'};
for k=1:2
    [L,F,T]=quadrato(sq,p2(k,:),fibre);
    nome=nomi{k};
    vicino(T,csv(tab,nome),1e-12,nome);
    Z=csv(tab,[nome '-stampa']);
    vicino(T(:,1),Z(:,1),0,'ID fibre');
    % Cinque cifre significative, inclusi i casi a meta' intervallo.
    scarto=abs(T(:,2:5)-Z(:,2:5));
    passo=10.^(floor(log10(abs(T(:,2:5))))-4);
    assert(all(scarto<=.5*passo+1e-14,'all'),'Arrotondamento %s',nome);
    if k==1
        vicino([det(L) det(F)],[1.00735 1.00485],1e-13,'J quadrato piccolo');
        S=(L+L')/2-eye(2);
        vicino((F'*F-eye(2))/2-S,1e-5*[10 2.5;2.5 6.25],1e-13,'Termine quadratico piccolo');
        assert(all(T(5,2:3)>max(T([1:4 6],2:3),[],1)));
        riportati(T(5,2)-T(5,3),{'0.000864'});
    else
        riportati([det(L) det(F) T(5,5)-T(5,4) T(5,3)-1 T(5,2)-T(5,3) ...
            100*(T(6,2)-1) 100*(1-T(6,3))], ...
            {'0.39685','-0.22','0.46448','0.98116','0.01686','13.65','64.64'});
        assert(det(F)<0 && T(6,2)>1 && T(6,3)<1);
        vicino(T(6,2:3).^2,[sum(([.3 .4]+pi/4).^2)/2 .125],1e-13,'Diagonale 6');
        collasso(L,'0.90132');
    end
    fprintf('%s | 6 fibre | det L %.10g | det F %.10g | fibra 6 %.9f %.9f\n', ...
        nome,det(L),det(F),T(6,2),T(6,3));
end
for theta=[.05 pi/4]
    [L,F,T]=quadrato(sq,[theta 0 0 0],fibre);
    vicino(T(:,2:3),repmat([hypot(1,theta) 1],6,1),1e-13,'Rigida');
    vicino(F'*F,eye(2),1e-13,'Rigida finita');
    vicino((L-L')/2,[0 -theta;theta 0],1e-14,'Angolo fisico');
end
[~,~,Ta]=quadrato(sq,[0 0 .3 0],fibre);
[~,Fs]=quadrato(sq,[0 .2 0 0],fibre);
angolo=acos(dot(Fs(:,1),Fs(:,2))/prod(vecnorm(Fs)));
riportati([T(1,2) Ta(1,5) Ta(1,5)-Ta(1,4) angolo pi/2-.2], ...
    {'1.27155','0.345','0.045','1.37146','1.37080'});
fprintf('H, sym H, E, rotazioni rigide, trazione e taglio 2D verificati\n');

img=blocco(codice,'Deformazione_immagine_2D','%% Creazione della Griglia','%% Sezione 7:');
I=immagineTest;
assert(isequal(size(I),[247 300 3]));
immagine(img,I,p2(1,:),false);
immagine(img,I,[pi/4 .7 .2 -.3],true);
cubo=blocco(codice,'Deformazione_cubo_3D','%% Sezione 1:','% Step 12:');
statica=blocco(codice,'Deformazione_letteraM_3D','%% Sezione 1:','%% Step 8:');
for k=1:2
    [L,F,E]=spazio(cubo,p3(k,:),false);
    [Lm,Fm]=spazio(statica,p3(k,:),true);
    vicino([Lm Fm],[L F],1e-13,'Cubo e M statica');
    if k==1
        riportati([det(L) det(F)],{'1.02993','1.02487'});
        riportati(det(F),{'1.024865'});
    else
        riportati([det(L) det(F) E(1,1)-p3(k,7)],{'2.46925','-0.39825','0.82625'});
        riportati(det(F),{'-0.39825'});
        assert(det(F)<0 && det(L)>0);
        collasso(L,'0.79042');
    end
    fprintf('Cubo e M statica %d | det L %.10g | det F %.10g\n',k,det(L),det(F));
end
% Riduzione piana del cubo con la sola rotazione attorno a z.
for p=p2'
    [L,F]=quadrato(sq,p,fibre);
    [L3,F3]=spazio(cubo,[0 0 p(1) p(2) 0 0 p(3) p(4) 0],false);
    vicino([L3 F3],[blkdiag(L,1) blkdiag(F,1)],1e-13,'Riduzione 3D a 2D');
end
poisson(blocco(codice,'Effetto_Poisson','%% Definizione delle Propriet','%% Visualizzazione'));
campo(blocco(codice,'Deformazione_funzione_posizione','% Estrai le coordinate','% Visualizzazione'));
film(blocco(codice,'Animazione_letteraM','%% INPUT','dati=struct('));
fprintf('DeForm | verifiche numeriche superate\n');
end

function collasso(L,stampato)
I=eye(size(L));
S=(L+L')/2-I;
mu=eig(S);
r=-1/min(mu);
assert(sum(mu<-1)==1 && all(1+r*mu>=-1e-14));
vicino(det(I+r*S),0,1e-13,'Primo collasso');
riportati(r,{stampato});
if size(S,1)==3
    riportati(min(mu),{'-1.26514'});
end
fprintf('Percorso %dD | primo collasso a r = %.9f\n',size(S,1),r);
end

function T=csv(tab,nome)
T=readmatrix(fullfile(tab,[nome '.csv']),'NumHeaderLines',1);
end

function p=leggiInput(tab,nome)
T=readtable(fullfile(tab,[nome '.csv']));
p=T.value(:)';
end

function s=blocco(cartella,nome,inizio,fine)
% Solo le sezioni numeriche selezionate dei sorgenti MATLAB.
s=fileread(fullfile(cartella,[nome '.m']));
a=strfind(s,inizio); b=strfind(s,fine);
assert(isscalar(a) && isscalar(b) && a<b,'Sezione inattesa in %s',nome);
s=s(a:b-1);
end

function vicino(x,y,tol,nome)
assert(isequal(size(x),size(y)),'Dimensioni diverse in %s',nome);
err=max(abs(x-y),[],'all');
assert(isfinite(err) && err<=tol,'%s | errore %.12g oltre %.12g',nome,err,tol);
end

function riportati(valori,stampe)
% Confronto alla precisione dell’ultima cifra decimale.
assert(numel(valori)==numel(stampe));
for j=1:numel(valori)
    s=stampe{j};
    d=numel(s)-strfind(s,'.');
    vicino(valori(j),str2double(s),.5*10^(-d)+1e-14,['Valore ' s]);
end
end

function [L,F]=piano(p)
t=p(1); g=p(2)/2;
A=[1+p(3) g;g 1+p(4)];
L=A+[0 -t;t 0];
F=[cos(t) -sin(t);sin(t) cos(t)]*A;
end

function [L,F,T]=quadrato(sezione,p,v)
theta=p(1); gamma=p(2); epsilon_xx=p(3); epsilon_yy=p(4);
eval(sezione);
[L,Fatt]=piano(p);
vicino(F,Fatt,1e-13,'Mappa finita 2D');
tensori(X,x_small,x_large,L,F,H,epsilon,w,R,A,E,stato);
vicino(fibers,v(:,2:3),0,'Connessioni fibre');
d=X(:,v(:,3))-X(:,v(:,2));
d=d./vecnorm(d);
ll=vecnorm(L*d)'; lf=vecnorm(F*d)';
T=[v(:,1) ll lf ll-1 sum(d.*(E*d),1)'];
vicino(T(:,2:5),[Lambda_small Lambda_large e_nominal_small e_direct_large],1e-13,'Fibre');
end

function tensori(X,xl,xf,L,F,Hlin,S,w,R,A,E,stato)
% H nei sorgenti MATLAB e' H_lin nel testo. Qui H e' quello esatto.
I=eye(size(F));
H=F-I;
symH=(H+H')/2;
vicino(xf-X,H*X,1e-13,'u = H X');
vicino(xl,L*X,1e-13,'x_lin = L X');
vicino([L Hlin A F],[I+Hlin S+w I+S R*A],1e-13,'L e F');
vicino((Hlin+Hlin')/2,S,1e-13,'sym H_lin');
vicino((Hlin-Hlin')/2,w,1e-13,'skew H_lin');
vicino(symH+(H-H')/2,H,1e-13,'Decomposizione di H');
vicino(R'*R,I,1e-13,'Ortogonalita');
vicino(det(R),1,1e-13,'Rotazione propria');
vicino(E,(F'*F-I)/2,1e-13,'Green-Lagrange');
vicino(E-symH,H'*H/2,1e-13,'E - sym H');
vicino(E-S,S*S/2,1e-13,'E - S');
vicino([stato.finita.J stato.lineare.J det(A)],[det(F) det(L) det(F)],1e-13,'Orientamento');
assert(stato.fattorePolare==all(eig(A)>0));
assert(strcmp(stato.finita.tipo,'negativo')==(det(F)<0));
end

function immagine(sezione,I,p,grande)
theta=p(1); gamma=p(2); epsilon_xx=p(3); epsilon_yy=p(4);
[rows,cols,channels]=size(I);
eval(sezione);
[L,Fatt]=piano(p);
vicino([A_small F],[L Fatt],1e-13,'Matrici immagine');
if grande
    riportati([det(L) det(F)],{'1.33435','0.7175'});
    vicino([x_min x_max y_min y_max],[-107 360 1 514],0,'Limiti immagine');
    assert(isequal(size(I_small),[514 468 3]));
else
    riportati([det(L) det(F)],{'1.00735','1.00485'});
end
vicino(Xq_small_coords,Xq_large_coords,0,'Griglia comune');
residuo=max(abs([L*orig_coords_small-Xq_small_coords, ...
    Fatt*orig_coords_large-Xq_large_coords]),[],'all');
assert(residuo<1e-12,'Errore inversione immagine %.12g px',residuo);
ritorno=max(abs([(L\x_small)-X_coords,(F\x_large)-X_coords]),[],'all');
assert(size(X_coords,2)==74100 && ritorno<1e-12,'Andata e ritorno immagine');
fprintf('Centri di 74100 pixel | ritorno max %.4g px\n',ritorno);
bilineare(I,I_small,orig_x_small,orig_y_small);
bilineare(I,I_large,orig_x_large,orig_y_large);
fprintf('Immagine %d x %d | residuo inversa %.4g px | RGB verificato\n', ...
    size(I_large,1),size(I_large,2),residuo);
end

function bilineare(I,output,x,y)
[r,c,n]=size(I);
dentro=x>=1 & x<=c & y>=1 & y<=r;
u=x(dentro); v=y(dentro);
a=min(floor(u),c-1); b=min(floor(v),r-1);
i=sub2ind([r c],b,a);
du=u-a; dv=v-b;
for k=1:n
    img=I(:,:,k); z=output(:,:,k);
    atteso=(1-dv).*((1-du).*img(i)+du.*img(i+r))+ ...
        dv.*((1-du).*img(i+1)+du.*img(i+r+1));
    vicino(z(dentro),atteso,1e-12,'Interpolazione RGB');
    assert(all(z(~dentro)==0),'Colore esterno al dominio');
end
end

function [L,F,E]=spazio(sezione,p,lettera)
theta_x=p(1); theta_y=p(2); theta_z=p(3);
gamma_xy=p(4); gamma_xz=p(5); gamma_yz=p(6);
epsilon_xx=p(7); epsilon_yy=p(8); epsilon_zz=p(9);
lines=[];
eval(sezione);
if lettera
    [profilo,archi]=datiMDeForm;
    vicino(X,profilo,0,'Profilo M');
    vicino(lines,archi,0,'Tratti M');
    E=(F'*F-eye(3))/2;
else
    vicino(X,[0 1 1 0 0 1 1 0;0 0 1 1 0 0 1 1;zeros(1,4) ones(1,4)],0,'Cubo');
end
[L,attesa]=indipendente(eye(3),p,false);
vicino(F,attesa,1e-13,'Rotazioni successive xyz');
tensori(X,x_small,x_large,L,F,H,epsilon,w,R,A,E,stato);
end

function [xl,xf]=indipendente(X,p,app)
% Riferimento per componenti. La rotazione linearizzata usa il prodotto
% vettoriale, quella finita tre rotazioni successive delle coordinate.
a=p(4); b=p(5); c=p(6); n=p(7:9)';
x=X(1,:); y=X(2,:); z=X(3,:);
base=X+n.*X+.5*[a*y+b*z;a*x+c*z;b*x+c*y];
xl=base+cross(repmat(p(1:3)',1,size(X,2)),X,1);
if app
    y=y+tan(c)*z;
    x=x+tan(b)*z+tan(a)*y;
    xf=exp(n).*[x;y;z];
else
    xf=base;
end
for j=1:3
    k=mod(j,3)+1; h=mod(j+1,3)+1;
    v=xf(k,:); u=xf(h,:);
    xf(k,:)=v*cos(p(j))-u*sin(p(j));
    xf(h,:)=u*cos(p(j))+v*sin(p(j));
end
end

function poisson(sezione)
cube_size=1; num_cubes_per_side=2;
[x,y,z]=ndgrid(0:2,0:2,0:1);
vertices=[x(:) y(:) z(:)];
eval(sezione);
vicino([A F E nu sigma_z],[4 -1e6 1e9 .35 -250000],1e-12,'Carico e materiale');
vicino([epsilon_x epsilon_y epsilon_z],[8.75e-5 8.75e-5 -2.5e-4],1e-16,'Poisson');
vicino([amplification limite_scala],[1000 4000],1e-12,'Fattore e limite');
vicino(vertices_deformed,vertices.*[1.0000875 1.0000875 .99975],1e-13,'Geometria reale');
vicino(vertices_deformed_amplified,vertices+1000*u,1e-13,'Geometria grafica');
vicino([J_materiale J_grafico],[1.0000875^2*.99975 1.0875^2*.75],1e-13,'J materiale e grafico');
riportati([-1e3*epsilon_z 1e3*L*epsilon_x max(vertices_deformed(:,3)) ...
    max(vertices_deformed_amplified(:,3))],{'0.250','0.175','0.99975','0.75'});
fprintf('Poisson | sigma %.0f Pa | altezza reale %.5f m | grafica %.2f m\n', ...
    sigma_z,max(vertices_deformed(:,3)),max(vertices_deformed_amplified(:,3)));
end

function campo(sezione)
cube_size=1; num_cubes_per_side=2;
[x,y,z]=ndgrid(0:2,0:2,0:1);
vertices=[x(:) y(:) z(:)];
eval(sezione);
vicino(parametri,[.2 -.1 .15],1e-14,'Parametri campo');
riportati(vertices_deformed(end,1:2),{'2.742806','1.809675'});
vicino(vertices_deformed(:,3),vertices(:,3),0,'Quota invariata');
% Ai bordi la differenza centrata usa il prolungamento liscio della formula.
[x,y]=ndgrid(0:.1:2,0:.1:2);
P=[x(:) y(:) .5*ones(numel(x),1)];
[Q,G,J]=mappaPosizioneDeForm(P,L,parametri);
riportati([G(1,1,21) Q(21,1)/L],{'1.46568','1.22140'});
vicino(Q(211,1),Q(end-20,1)/4,1e-14,'Punto intermedio del bordo X=0');
u=P(:,1); v=P(:,2);
s=.1*u; t=-.05*v; c=.0375;
vicino(Q,[u.*exp(s)+c*(u+v).*v v.*exp(t) P(:,3)],1e-13,'Mappa continua');
h=5e-6*L;
D=zeros(size(G));
for j=1:3
    d=zeros(1,3); d(j)=h;
    piu=mappaPosizioneDeForm(P+d,L,parametri);
    meno=mappaPosizioneDeForm(P-d,L,parametri);
    D(:,j,:)=reshape(((piu-meno)/(2*h))',3,1,[]);
end
for k=1:size(P,1)
    atteso=[exp(s(k))*(1+s(k))+c*v(k) c*(u(k)+2*v(k)) 0; ...
        0 exp(t(k))*(1+t(k)) 0;0 0 1];
    vicino(G(:,:,k),atteso,1e-13,'Gradiente campo');
    vicino(J(k),det(atteso),1e-13,'J campo');
end
assert(all(J>=.9*exp(-.1)) && all(J_campo>=.9*exp(-.1)));
riportati([min(J) max(J)],{'0.875430','1.465683'});
errore=max(abs(G-D),[],'all');
fprintf('Campo | 441 punti | J %.9f - %.9f | h %.2g m | errore max %.12g\n', ...
    min(J),max(J),h,errore);
assert(errore<1e-9,'Errore del gradiente numerico');
end

function film(sezione)
% Prende la sequenza dal generatore, arrestandosi prima della scena.
% Controlla le due leggi cinematiche senza aprire GUI o codificare video.
lines=[];
eval(sezione);
assert(isequal(size(X),[3 10]) && isequal(size(lines),[13 2]));
vicino(finale,[.8 .75 .45 .9 -.35 .25 .6 -.3 .9],1e-14,'Parametri M');
vicino(ingressi,linspace(0,1,199)'*finale,1e-14,'Percorso M');
assert(size(unique(ingressi,'rows'),1)==199 && sum(ripetizioni)==275 && fps==25);
assert(isequal(ripetizioni([1 n]),[26 52]) && all(ripetizioni(2:end-1)==1));
errore=0;
for k=1:n
    p=ingressi(k,:);
    [xl,xf,F,R,H,~,~,~,stato]=cinematicaMDeForm(X,p,'film');
    [la,fa]=indipendente(X,p,false);
    errore=max(errore,max(abs([xl-la xf-fa]),[],'all'));
    vicino(R'*R,eye(3),1e-13,'Rotazione filmato');
    J=[det(eye(3)+H) det(F)];
    vicino(J,[stato.lineare.J stato.finita.J],1e-13,'Determinanti M');
    assert(all(J>0),'Perdita di orientamento allo stato %d',k);
    [xa,ya,Fa]=cinematicaMDeForm(X,p,'app');
    [la,fa]=indipendente(X,p,true);
    vicino([xa ya],[la fa],1e-13,'App con tagli successivi');
    vicino(det(Fa),exp(sum(p(7:9))),1e-13,'Determinante app');
end
riportati([J det(Fa)],{'3.978','1.677125','3.32012'});
fprintf('M | %d stati | det L %.9g | det F %.9g | errore max %.12g\n', ...
    n,J(1),J(2),errore);
assert(errore<1e-12,'Errore coordinate M');
end
