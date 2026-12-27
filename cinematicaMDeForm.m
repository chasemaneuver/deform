function [x_small,x_large,F,R,H,w,epsilon,A,stato]=cinematicaMDeForm(X,p,modello)
% Le due leggi finite condividono la geometria e il confronto I + epsilon + w.
% Nel modello app un taglio semplice contiene anche una parte antisimmetrica.
% Il confronto simmetrico non e' in generale la sua tangente in presenza di taglio.
tx=p(1); ty=p(2); tz=p(3);
g=p(4:6); n=p(7:9);
epsilon=[n(1) g(1)/2 g(2)/2;g(1)/2 n(2) g(3)/2;g(2)/2 g(3)/2 n(3)];
w=[0 -tz ty;tz 0 -tx;-ty tx 0];
H=epsilon+w;
Rx=[1 0 0;0 cos(tx) -sin(tx);0 sin(tx) cos(tx)];
Ry=[cos(ty) 0 sin(ty);0 1 0;-sin(ty) 0 cos(ty)];
Rz=[cos(tz) -sin(tz) 0;sin(tz) cos(tz) 0;0 0 1];
R=Rz*Ry*Rx;
switch modello
    case 'app'
        xy=eye(3); xy(1,2)=tan(g(1));
        xz=eye(3); xz(1,3)=tan(g(2));
        yz=eye(3); yz(2,3)=tan(g(3));
        A=diag(exp(n))*xy*xz*yz;
    case 'film'
        A=eye(3)+epsilon;
    otherwise
        error('DeForm:Legge','Scegliere app oppure film.');
end
F=R*A;
stato=statoMappaDeForm(F,A,H);
x_small=X+H*X;
x_large=F*X;
end
