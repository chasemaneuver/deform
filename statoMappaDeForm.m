function stato = statoMappaDeForm(F,A,H)
% Due mappe omogenee: F = R*A, con R rotazione propria, e L = I+H.
% Il segno di det(F) riguarda la cinematica. Non certifica la risposta
% costitutiva, l'equilibrio o l'accuratezza del modello linearizzato.
n = size(F,1);
if ~ismember(n,[2 3]) || ~isequal(size(F),[n n],size(A),size(H)) || ...
        ~isreal(F) || ~isreal(A) || ~isreal(H) || ~all(isfinite([F A H]),'all')
    error('DeForm:DatiNonValidi','Servono matrici reali finite 2x2 o 3x3 della stessa dimensione.');
end
stato.finita = orientamento(F,'det F');
stato.lineare = orientamento(eye(n)+H,'det(I+H)');

% Dato F=R*A con R propria, A coincide con lo stretch destro U solo se
% simmetrica e definita positiva. Due autovalori negativi danno anche J>0.
stato.fattorePolare = false;
if issymmetric(A) && strcmp(stato.finita.tipo,'positivo')
    [~,flag] = chol(A);
    stato.fattorePolare = (flag==0);
end
if stato.fattorePolare
    stato.descrizioneA = 'A coincide con il tensore di allungamento destro U';
elseif strcmp(stato.finita.tipo,'incerto')
    stato.descrizioneA = 'Interpretazione polare di A numericamente incerta';
else
    stato.descrizioneA = 'A non soddisfa i requisiti per uno stretch polare definito positivo';
end
end

function s = orientamento(B,nome)
s.J = det(B);
v = svd(B);
% Soglia relativa alla scala della matrice, non al valore assoluto di J.
s.invertibile = false;
if v(1)==0 || (v(end)<=size(B,1)*eps(v(1)) && s.J==0)
    s.tipo = 'singolare';
    nota = 'collasso, mappa singolare';
elseif v(end)<=size(B,1)*eps(v(1)) || ~isfinite(s.J) || s.J==0
    s.tipo = 'incerto';
    nota = 'inversa numericamente inaffidabile';
elseif s.J<0
    s.tipo = 'negativo';
    s.invertibile = true;
    nota = 'prova affine, orientamento invertito';
else
    s.tipo = 'positivo';
    s.invertibile = true;
    nota = 'orientamento conservato';
end
s.testo = sprintf('%s = %.6g | %s',nome,s.J,nota);
end
