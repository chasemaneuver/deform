function [X,L,F,e]=riferimentoM(p,modello)
% Independent coordinate check: componentwise stretches, cross product and
% elementary rotations on columns. Both models receive the same nine inputs.
x=[0 0 .5 1 1]; y=[0 1 .5 1 0];
X=[x x;y y;zeros(1,5) .2*ones(1,5)];
e=[1 2;2 3;3 4;4 5;6 7;7 8;8 9;9 10;1 6;2 7;3 8;4 9;5 10];
a=p(4); b=p(5); c=p(6); n=p(7:9);
v=X(1,:); u=X(2,:); z=X(3,:);
S=X+n(:).*X+.5*[a*u+b*z;a*v+c*z;b*v+c*u];
L=S+cross(repmat(p(1:3)',1,10),X,1);
if strcmp(modello,'app')
    y1=u+tan(c)*z;
    x1=v+tan(b)*z+tan(a)*y1;
    F=exp(n(:)).*[x1;y1;z];
else
    F=S;
end
for j=1:3
    k=mod(j,3)+1; h=mod(j+1,3)+1;
    v=F(k,:); u=F(h,:);
    F(k,:)=v*cos(p(j))-u*sin(p(j));
    F(h,:)=u*cos(p(j))+v*sin(p(j));
end
end
