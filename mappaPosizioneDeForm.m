function [x,gradiente,J] = mappaPosizioneDeForm(X,L,p)
% Campo continuo delle eq. 55-58. X contiene un punto [X,Y,Z] per riga.
% L e' il lato nel piano, p = [epsilon_xx_max epsilon_yy_max gamma_xy_max].
% I parametri nella matrice nodale B dipendono da X. Il gradiente e' dx/dX.
validateattributes(X,{'double'},{'real','finite','2d','ncols',3,'nonempty'});
validateattributes(L,{'double'},{'real','finite','scalar','positive'});
validateattributes(p,{'double'},{'real','finite','vector','numel',3});
a=p(1); b=p(2); g=p(3);

% Controllo continuo su [0,L]^2, indipendente dai punti campionati.
% Per t in [0,1] e a > -1, exp(a*t)*(1+a*t) ha minimo a un estremo.
% Il contributo del taglio a F11 e' g*Y/(2*L). F22 resta positivo se b > -1.
if a<=-1 || b<=-1 || min(1,exp(a)*(1+a))+min(0,g/2)<=0
    error('DeForm:CampoNonAmmissibile', ...
        'Il campo raggiunge un collasso o una inversione nel dominio di riferimento.');
end

u=X(:,1); v=X(:,2);
s=a*u/L; t=b*v/L; c=g/(2*L);
lx=exp(s); ly=exp(t);
x=[u.*lx+c*v.*(u+v), v.*ly, X(:,3)];
f11=lx.*(1+s)+c*v;
f12=c*(u+2*v);
f22=ly.*(1+t);
J=f11.*f22;
if any(~isfinite([x f11 f12 f22 J]),'all') || any(J<=0)
    error('DeForm:CampoNonAmmissibile','Controllare la scala numerica e il dominio dei punti.');
end
if nargout>=2
    gradiente=zeros(3,3,size(X,1));
    gradiente(1,1,:)=f11;
    gradiente(1,2,:)=f12;
    gradiente(2,2,:)=f22;
    gradiente(3,3,:)=1;
end
end
