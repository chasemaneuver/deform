function dati=Animazione_letteraM(file)
% Animazione_letteraM mostra il confronto senza scrivere file.
% Animazione_letteraM('prova.mp4') esporta su un nuovo percorso.
% I campioni RGB per il controllo di decodifica sono restituiti su richiesta.
export=nargin>0;
if export
    file=convertStringsToChars(file);
    if ~ischar(file) || ~isrow(file) || ~endsWith(file,'.mp4','IgnoreCase',true)
        error('DeForm:Formato','Indicare un nome di file .mp4.');
    end
    if isfile(file) || isfolder(file)
        error('DeForm:Esistente','Il percorso esiste già. Scegliere un altro nome.');
    end
end
%% INPUT
[X,lines,finale]=datiMDeForm;
num_frames=100;
parametri=finale(:)*linspace(0,1,num_frames);
theta_x_values=parametri(1,:); theta_y_values=parametri(2,:); theta_z_values=parametri(3,:);
gamma_xy_values=parametri(4,:); gamma_xz_values=parametri(5,:); gamma_yz_values=parametri(6,:);
epsilon_xx_values=parametri(7,:); epsilon_yy_values=parametri(8,:); epsilon_zz_values=parametri(9,:);
%% Creazione della Figura
% Si interpolano gli ingressi. Le matrici di rotazione sono ricalcolate
% anche nei 99 punti intermedi, senza interpolare le coordinate.
fps=25;
ingressi=interp1(1:num_frames,parametri',1:.5:num_frames);
n=size(ingressi,1);
ripetizioni=ones(1,n); ripetizioni([1 n])=[26 52];
dati=struct('parametri',ingressi,'determinanti',zeros(n,2));
campiona=export && nargout>0;
if campiona
    dati.campioni=zeros(90,160,3,sum(ripetizioni),'uint8');
end
scena=scenaMDeForm(X,lines,export);
if export
    cf=onCleanup(@() elimina(scena.fig));
    % Codifica in un file temporaneo. Solo a chiusura riuscita viene
    % assegnato il nome richiesto, sempre nella stessa cartella.
    cartella=fileparts(file);
    if isempty(cartella), cartella=pwd; end
    if ~isfolder(cartella), error('DeForm:Cartella','Cartella di destinazione assente.'); end
    tmp=[tempname(cartella) '.mp4'];
    pulizia=onCleanup(@() rimuoviTemporaneo(tmp));
    writer=VideoWriter(tmp,'MPEG-4');
    writer.FrameRate=fps;
    writer.Quality=96;
    open(writer);
    chiudi=onCleanup(@() close(writer));
end
idx=0;
for k=1:n
    if ~isgraphics(scena.fig), return; end
    v=ingressi(k,:);
    theta_x=v(1); theta_y=v(2); theta_z=v(3);
    gamma_xy=v(4); gamma_xz=v(5); gamma_yz=v(6);
    epsilon_xx=v(7); epsilon_yy=v(8); epsilon_zz=v(9);
    % Step 1: Costruzione di epsilon
    p=[theta_x theta_y theta_z gamma_xy gamma_xz gamma_yz epsilon_xx epsilon_yy epsilon_zz];
    [x_small,x_large,F,R,H,w,epsilon,A,stato]=cinematicaMDeForm(X,p,'film');
    % Visualizzazione della Configurazione Deformata
    J=[stato.lineare.J stato.finita.J];
    dati.determinanti(k,:)=J;
    scena.aggiorna(x_small,x_large,p,J,(k-1)/(n-1));
    drawnow;
    if export
        im=getframe(scena.fig).cdata;
        if ~isequal(size(im),[720 1280 3])
            % Scala dello schermo diversa da 125%. Solo MATLAB di base.
            [u,z]=meshgrid(linspace(1,size(im,2),1280),linspace(1,size(im,1),720));
            rgb=zeros(720,1280,3,'uint8');
            for ch=1:3, rgb(:,:,ch)=uint8(interp2(double(im(:,:,ch)),u,z)); end
            im=rgb;
        end
        for r=1:ripetizioni(k)
            writeVideo(writer,im);
            idx=idx+1;
            if campiona, dati.campioni(:,:,:,idx)=im(4:8:end,4:8:end,:); end
        end
    else
        if k==1, inizio=tic; end
        idx=idx+ripetizioni(k);
        pause(max(0,idx/fps-toc(inizio)));
    end
end
if export
    clear chiudi
    if isfile(file) || isfolder(file), error('DeForm:Esistente','Percorso già utilizzato.'); end
    movefile(tmp,file);
    fprintf('Esportati %d fotogrammi a %d fps in %s\n',idx,fps,file);
end
end

function elimina(f)
if isgraphics(f), delete(f); end
end

function rimuoviTemporaneo(file)
if isfile(file), delete(file); end
end

