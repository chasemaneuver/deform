function pannelloDeForm(ax,lg,righe)
% Lascia spazio alle due diagnosi sopra il grafico e ai parametri sotto.
lg.Units = 'normalized';
lg.Orientation = 'horizontal';
lg.Box = 'off';
lg.FontSize = 10;
lg.Location = 'southoutside';
ax.Units = 'normalized';
ax.Position = [0.09 0.315 0.82 0.48];
pos = lg.Position;
lg.Position = [(1-pos(3))/2 0.155 pos(3:4)];
annotation(ancestor(ax,'figure'),'textbox',[0.035 0.005 0.93 0.146], ...
    'String',righe,'HorizontalAlignment','center','VerticalAlignment','middle', ...
    'Interpreter','tex','FitBoxToText','off','EdgeColor','none','FontSize',10);
end
