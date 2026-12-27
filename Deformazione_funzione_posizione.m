% Campo non uniforme delle eq. 55-58, esteso ai punti interni.
cube_size=1;
num_cubes_per_side=2;
[vertices,faces]=generateCubes(num_cubes_per_side,cube_size);

% Estrai le coordinate dei nodi condivisi e applica il campo continuo.
% Questi tre valori parametrizzano B(X), non le deformazioni principali.
epsilon_xx_max = 0.2;
epsilon_yy_max = -0.1;
gamma_xy_max = 0.15;
parametri=[epsilon_xx_max epsilon_yy_max gamma_xy_max];
L=cube_size*num_cubes_per_side;
[vertices_deformed,gradiente,J_campo]=mappaPosizioneDeForm(vertices,L,parametri);

% Visualizzazione
% L'intervallo in figura e' misurato sulla griglia. Il controllo continuo
% delle due derivate diagonali avviene in mappaPosizioneDeForm.
[xx,yy]=ndgrid(linspace(0,L,21));
[~,~,J_griglia]=mappaPosizioneDeForm([xx(:) yy(:) zeros(numel(xx),1)],L,parametri);
fprintf('Campo | a = %.5g | b = %.5g | gamma = %.5g | J campionato da %.10g a %.10g\n', ...
    parametri,min(J_griglia),max(J_griglia));
fprintf('Vertice finale [%.10g %.10g %.10g] m\n',vertices_deformed(end,:));
indicatori={'Ascissa del vertice estremo',sprintf('%.6f m',vertices_deformed(end,1))
    'Ordinata del vertice estremo',sprintf('%.6f m',vertices_deformed(end,2))
    'Quota invariata',sprintf('%.3f m',vertices_deformed(end,3))};
sottotitolo=sprintf('Quattro cubi   |   Parametri assegnati   a = %.3g,   b = %.3g,   g = %.3g   |   Lato nel piano = %.4g m', ...
    parametri(1),parametri(2),parametri(3),L);
diagnosi={'Geometria nodale';sprintf('J su %d punti da %.5f a %.5f',numel(J_griglia),min(J_griglia),max(J_griglia))};
[ax,teal,gray]=confrontoCubiDeForm(vertices,faces,vertices_deformed, ...
    'Campo di deformazione non uniforme',sottotitolo,'Mappa applicata',diagnosi,indicatori);

% Il piano x-y mostra le curve della mappa, non solo le corde tra i nodi.
s=linspace(0,L,151)';
for k=0:num_cubes_per_side
    t=k*cube_size*ones(size(s));
    for coord={[s t],[t s]}
        P=coord{1};
        Q=mappaPosizioneDeForm([P zeros(size(s))],L,parametri);
        plot(ax,P(:,1),P(:,2),'--','Color',gray,'LineWidth',1.25);
        plot(ax,Q(:,1),Q(:,2),'Color',teal,'LineWidth',1.8);
    end
end
base=vertices(:,3)==0;
scatter(ax,vertices_deformed(base,1),vertices_deformed(base,2),38,teal, ...
    'filled','MarkerEdgeColor','w');
axis(ax,'equal'); grid(ax,'on');
xlabel(ax,'x (m)'); ylabel(ax,'y (m)');
title(ax,{'Proiezione x-y del campo continuo';'I punti indicano i nodi della base'},'FontSize',11,'Interpreter','none');
hold(ax,'off');

% -----------------------------

% Funzioni Ausiliarie
% -----------------------------

function [vertices, faces] = generateCubes(num_cubes_per_side, cube_size)
    % Genera i vertici e le facce per una griglia di cubi connessi

    vertices = [];
    faces = [];
    face_offset = 0;
    vertex_indices = zeros(num_cubes_per_side + 1, num_cubes_per_side + 1, 2); % Per tenere traccia dei vertici condivisi

    % Creazione dei vertici condivisi
    index = 1;
    for i = 1:(num_cubes_per_side + 1)
        for j = 1:(num_cubes_per_side + 1)
            % Calcolo della posizione del vertice
            x = (i - 1) * cube_size;
            y = (j - 1) * cube_size;
            z_bottom = 0;
            z_top = cube_size;

            % Aggiunta dei vertici inferiori e superiori
            vertices = [vertices; x, y, z_bottom]; % Vertice inferiore
            vertices = [vertices; x, y, z_top];    % Vertice superiore

            % Memorizzazione degli indici dei vertici
            vertex_indices(i, j, :) = [index, index + 1];
            index = index + 2;
        end
    end

    % Creazione delle facce per ogni cubetto
    for i = 1:num_cubes_per_side
        for j = 1:num_cubes_per_side
            % Vertici del cubetto corrente
            v1 = vertex_indices(i, j, 1);
            v2 = vertex_indices(i, j + 1, 1);
            v3 = vertex_indices(i + 1, j + 1, 1);
            v4 = vertex_indices(i + 1, j, 1);
            v5 = vertex_indices(i, j, 2);
            v6 = vertex_indices(i, j + 1, 2);
            v7 = vertex_indices(i + 1, j + 1, 2);
            v8 = vertex_indices(i + 1, j, 2);

            % Definizione delle facce del cubetto
            cube_faces = [
                v1, v2, v3, v4; % Base inferiore
                v5, v6, v7, v8; % Base superiore
                v1, v2, v6, v5; % Lato fronte
                v2, v3, v7, v6; % Lato destra
                v3, v4, v8, v7; % Lato retro
                v4, v1, v5, v8; % Lato sinistra
                ];

            % Aggiunta delle facce al vettore globale
            faces = [faces; cube_faces];
        end
    end
end
