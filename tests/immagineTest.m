function I=immagineTest
% Immagine sintetica con gradienti distinti e un canale non affine.
[x,y]=meshgrid(0:299,0:246);
I=cat(3,x/299,y/246,mod(x.*y+17*x+37*y,251)/250);
end
