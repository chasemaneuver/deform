function [ax,teal,gray]=confrontoCubiDeForm(V,faces,W,nome,descrizione,etichetta,diagnosi,indicatori)
% La vista 3D collega i nodi con facce piane. L'asse destro e' una sezione
% o una proiezione, completata dal chiamante.
teal=[0.00 0.45 0.44]; gray=[0.36 0.42 0.52]; ink=[0.09 0.17 0.27];
fig=figure('Color','w','Position',[60 60 1120 650],'Name',nome,'NumberTitle','off');
annotation(fig,'textbox',[.052 .90 .90 .078],'String',nome,'FontWeight','bold', ...
    'FontSize',18,'Color',ink,'EdgeColor','none','Interpreter','none');
annotation(fig,'textbox',[.052 .835 .92 .065],'String',descrizione, ...
    'FontSize',11,'Color',gray,'EdgeColor','none','Interpreter','none');
annotation(fig,'line',[.055 .95],[.831 .831],'Color',[.79 .84 .86]);
left=axes('Parent',fig,'Position',[.065 .285 .41 .405]);
hold(left,'on');
% Le facce delle interfacce sono condivise. Disegnare solo la superficie esterna.
[~,~,id]=unique(sort(faces,2),'rows');
counts=accumarray(id,1);
esterno=faces(counts(id)==1,:);
h1=patch(left,'Vertices',V,'Faces',esterno,'FaceColor','none', ...
    'EdgeColor',gray,'LineStyle','--','LineWidth',1.25);
h2=patch(left,'Vertices',W,'Faces',esterno,'FaceColor',teal, ...
    'FaceAlpha',.15,'EdgeColor',teal,'LineWidth',1.45);
axis(left,'equal'); view(left,32,24); grid(left,'on');
limiti=[min([V;W]);max([V;W])];
margine=.07*diff(limiti);
limiti=limiti+[-margine;margine];
xlim(left,limiti(:,1)'); ylim(left,limiti(:,2)'); zlim(left,limiti(:,3)');
xlabel(left,'x (m)'); ylabel(left,'y (m)'); zlabel(left,'z (m)');
title(left,diagnosi,'Color',ink,'FontSize',11,'Interpreter','none');
lg=legend(left,[h1 h2],{'Iniziale',etichetta},'Orientation','horizontal', ...
    'Box','off','FontSize',10,'Location','southoutside');
left.Position=[.065 .285 .41 .405];
lg.Units='normalized'; pos=lg.Position;
lg.Position=[.27-pos(3)/2 .166 pos(3:4)];
ax=axes('Parent',fig,'Position',[.56 .27 .375 .425]);
hold(ax,'on');
for a=[left ax]
    set(a,'FontName','Arial','FontSize',10,'TickDir','out', ...
        'XColor',ink,'YColor',ink,'ZColor',ink,'GridAlpha',.12);
end
annotation(fig,'line',[.055 .95],[.146 .146],'Color',[.79 .84 .86]);
for k=1:3
    x=.052+(k-1)*.304;
    annotation(fig,'textbox',[x .078 .298 .06],'String',indicatori{k,1}, ...
        'EdgeColor','none','Color',gray,'FontSize',10,'Interpreter','none');
    annotation(fig,'textbox',[x .012 .298 .071],'String',indicatori{k,2}, ...
        'EdgeColor','none','Color',ink,'FontWeight','bold','FontSize',13,'Interpreter','none');
end
end
