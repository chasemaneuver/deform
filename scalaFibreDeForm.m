function [colori,limiti] = scalaFibreDeForm(e)
% Colore uniforme quando i valori coincidono entro l'errore di arrotondamento.
limiti = [min(e),max(e)];
scala = max(1,max(abs(e)));
if diff(limiti) <= 16*eps(scala)
    colori = 0.5*ones(size(e));
    limiti = mean(e) + [-1 1]*1e-6*scala;
else
    colori = (e-limiti(1))/diff(limiti);
end
end
