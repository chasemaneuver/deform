function [X,edges,finale]=datiMDeForm
% Due profili a distanza 0.2 e cinque collegamenti lungo z.
profilo=[0 0 .5 1 1;0 1 .5 1 0];
X=[profilo profilo; zeros(1,5) .2*ones(1,5)];
tratti=[(1:4)' (2:5)'];
edges=[tratti;tratti+5;(1:5)' (6:10)'];
% Ordine: rotazioni x,y,z, tagli xy,xz,yz, componenti normali x,y,z.
finale=[.8 .75 .45 .9 -.35 .25 .6 -.3 .9];
end
