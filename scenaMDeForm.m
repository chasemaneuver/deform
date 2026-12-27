function scena=scenaMDeForm(X,edges,nascosta)
% Scena MATLAB a tre profili sovrapposti, come nell'animazione originale.
% La vista, la scala metrica e i limiti sono fissi per tutta la sequenza.
vis=get(groot,'DefaultFigureVisible');
if nascosta, vis='off'; end
f=figure('Name','Deformazione della lettera M','NumberTitle','off', ...
    'Units','pixels','Position',[30 30 1024 576],'MenuBar','none', ...
    'ToolBar','none','Resize','off','Visible',vis);
if ~nascosta, movegui(f,'center'); end
ax=axes('Parent',f,'Units','normalized','Position',[.055 .105 .565 .795]);
hold(ax,'on'); grid(ax,'on'); ax.Toolbar.Visible='off';
xlabel(ax,'X'); ylabel(ax,'Y'); zlabel(ax,'Z');
title(ax,'Deformazione della lettera ''M'' in 3D');
view(ax,18,38); daspect(ax,[1 1 1]); ax.Projection='orthographic';
xlim(ax,[-.10 1.85]); ylim(ax,[-.25 1.75]); zlim(ax,[-1.02 1.4]);
ax.XTick=0:.5:1.75; ax.YTick=0:.5:1.75; ax.ZTick=-1:.5:1.4;
stili={'b-','g--','r-'}; pesi=[1.3 2 2];
h=gobjects(size(edges,1),3);
for m=1:3
    for i=1:size(edges,1)
        idx=edges(i,:);
        h(i,m)=plot3(ax,X(1,idx),X(2,idx),X(3,idx),stili{m},'LineWidth',pesi(m));
    end
end
lg=legend(ax,h(1,:),{'Configurazione originale','Piccole deformazioni (L)', ...
    'Grandi deformazioni (F)'},'AutoUpdate','off','Box','on','FontSize',11);
lg.Units='normalized'; lg.Position=[.622 .645 .335 .165];
dati=annotation(f,'textbox',[.622 .215 .335 .387],'String','', ...
    'FitBoxToText','off','BackgroundColor','w','EdgeColor','k', ...
    'Interpreter','tex','HorizontalAlignment','center', ...
    'VerticalAlignment','middle','FontSize',11);
scena=struct('fig',f,'aggiorna',@aggiorna,'profili',h,'assi',ax);

    function aggiorna(L,F,p,J,t)
        forme={L,F};
        for j=1:2
            q=forme{j};
            for r=1:size(edges,1)
                k=edges(r,:);
                set(h(r,j+1),'XData',q(1,k),'YData',q(2,k),'ZData',q(3,k));
            end
        end
        % All'identita' esiste un solo profilo visibile.
        if t==0
            set(h(:,2:3),'Visible','off');
        else
            set(h(:,2:3),'Visible','on');
        end
        p(p==0)=0;
        dati.String={sprintf('Avanzamento: %.1f%%',100*t);' '; ...
            sprintf('\\theta_x = %.3f,  \\theta_y = %.3f,  \\theta_z = %.3f rad',p(1:3)); ...
            sprintf('\\gamma_{xy} = %.3f,  \\gamma_{xz} = %.3f,  \\gamma_{yz} = %.3f',p(4:6)); ...
            sprintf('\\epsilon_{xx} = %.3f,  \\epsilon_{yy} = %.3f,  \\epsilon_{zz} = %.3f',p(7:9)); ...
            ' ';sprintf('det L = %.6f',J(1));sprintf('det F = %.6f',J(2))};
    end
end
