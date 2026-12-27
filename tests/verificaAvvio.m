function verificaAvvio
% Avvio dei sei esempi in una sessione dedicata. L'unico file temporaneo
% e' l'immagine sintetica, eliminata anche in caso di errore.
root=fileparts(fileparts(mfilename('fullpath')));
file=[tempname '.png'];
imwrite(immagineTest,file);
cleanup=onCleanup(@()delete(file));
scripts={'Deformazioni_quadrato_2D','Deformazione_cubo_3D','Deformazione_funzione_posizione','Effetto_Poisson','Deformazione_immagine_2D','Deformazione_letteraM_3D'};
fprintf('MATLAB %s | avvio diretto di sei esempi\n',version);
for k=1:numel(scripts)
    s=scripts{k};
    assert(strcmpi(which(s),fullfile(root,[s '.m'])));
    if k==5
        % Sostituisce in memoria solo il dialogo di scelta del file.
        testo=fileread(which(s));
        a=strfind(testo,'[image_file, image_folder] = uigetfile');
        b=strfind(testo,'if isequal(image_file, 0)');
        assert(isscalar(a) && isscalar(b) && a<b);
        scelta=sprintf("image_file='%s'; image_folder='';",strrep(file,"'","''"));
        avvia([testo(1:a-1) char(scelta) newline testo(b:end)]);
    else
        avvia(s);
    end
    figs=findall(groot,'Type','figure');
    assert(~isempty(figs),'Nessuna figura per %s',s);
    fprintf('OK | %s | %d figure\n',s,numel(figs));
    delete(figs);
end
txt=fileread(which(scripts{end}));
assert(isscalar(strfind(txt,'casoGrande = false;')));
attesi=[1.02992953125 1.02486503125;2.469247042568 -0.39825];
for i=1:2
    testo=txt;
    if i==2, testo=strrep(testo,'casoGrande = false;','casoGrande = true;'); end
    J=provaM(testo);
    assert(max(abs(J-attesi(i,:)))<1e-10);
    fprintf('OK | M, casoGrande %d | det L %.12g | det F %.12g\n',i-1,J);
    delete(findall(groot,'Type','figure'));
end
disp('OK | avvio 6/6 e due casi della figura 24');
end
function avvia(nome)
evalc(nome);
end
function J=provaM(testo)
evalc(testo);
J=[det(eye(3)+H) det(F)];
end
