% Solido didattico isotropo, elastico lineare. Equazioni 59 e 60.
% Compressione uniforme lungo z con superfici laterali libere.
cube_size=1;                       % m
num_cubes_per_side=2;
[vertices,faces]=generateCubes(num_cubes_per_side,cube_size);

%% Definizione delle Proprietà del Materiale e del Carico
E = 1e9;                            % Pa
nu = 0.35;
F = -1e6;                           % Forza assiale in N, compressione negativa
amplification = 1000;               % Solo per il grafico

validateattributes(E,{'numeric'},{'scalar','real','finite'});
validateattributes(nu,{'numeric'},{'scalar','real','finite'});
validateattributes(F,{'numeric'},{'scalar','real','finite'});
validateattributes(amplification,{'numeric'},{'scalar','real','finite'});
if E<=0 || nu<=-1 || nu>=0.5
    error('DeForm:Materiale','Per il materiale isotropo servono E > 0 e -1 < nu < 0.5.');
end
L=cube_size*num_cubes_per_side;
A=L^2;
sigma_z=F/A;
epsilon_z=sigma_z/E;
epsilon_x=-nu*epsilon_z;
epsilon_y=epsilon_x;
epsilon=diag([epsilon_x epsilon_y epsilon_z]);

% Spostamenti e posizioni fisiche indipendenti dall'ingrandimento.
if any(1+diag(epsilon)<=0) || any(~isfinite(diag(epsilon)))
    error('DeForm:CollassoMateriale','La legge lineare produce una lunghezza fisica non positiva o non finita.');
end
u=vertices*epsilon';
vertices_deformed=vertices+u;
J_materiale=det(eye(3)+epsilon);

% Ogni lunghezza disegnata deve essere positiva, anche in trazione.
contrazioni=diag(epsilon);
contrazioni=contrazioni(contrazioni<0);
limite_scala=min([Inf;-1./contrazioni]);
rapporti=1+amplification*diag(epsilon);
if amplification<=0 || amplification>=limite_scala || any(rapporti<=0) || any(~isfinite(rapporti))
    error('DeForm:Amplificazione', ...
        'Scala grafica non valida. Usare un fattore positivo strettamente inferiore a %.12g.',limite_scala);
end
vertices_deformed_amplified=vertices+amplification*u;
J_grafico=prod(rapporti);

%% Visualizzazione
fprintf('E = %.6g Pa | sigma_z = %.9g Pa | deformazioni [%.9g %.9g %.9g]\n', ...
    E,sigma_z,epsilon_x,epsilon_y,epsilon_z);
fprintf('J materiale = %.12g | J grafico = %.12g | fattore %.8g | limite %.8g\n', ...
    J_materiale,J_grafico,amplification,limite_scala);
indicatori={'Spostamento verticale reale',sprintf('%+.3f mm',1e3*cube_size*epsilon_z)
    'Variazione reale del lato',sprintf('%+.3f mm',1e3*L*epsilon_x)
    'Tensione assiale',sprintf('%.3f MPa',sigma_z/1e6)};
sottotitolo=sprintf('Solido isotropo   |   E = %.4g GPa   |   Poisson = %.3g   |   Forza assiale = %.4g MN   |   Area = %.4g m²', ...
    E/1e9,nu,F/1e6,A);
diagnosi={sprintf('Spostamenti amplificati ×%g',amplification); ...
    sprintf('J materiale = %.8f   |   J grafico = %.6f',J_materiale,J_grafico)};
[ax,teal,gray]=confrontoCubiDeForm(vertices,faces,vertices_deformed_amplified, ...
    'Effetto di Poisson',sottotitolo,'Vista amplificata',diagnosi,indicatori);
% Sezione x-z. Le due sagome condividono la stessa origine.
w=L*rapporti(1); h=cube_size*rapporti(3);
plot(ax,[0 L L 0 0],[0 0 cube_size cube_size 0],'--','Color',gray,'LineWidth',1.7);
plot(ax,[L/2 L/2],[0 cube_size],'--','Color',gray,'LineWidth',1.1);
patch(ax,[0 w w 0],[0 0 h h],teal,'FaceAlpha',.13,'EdgeColor',teal,'LineWidth',2);
plot(ax,[w/2 w/2],[0 h],'Color',teal,'LineWidth',1.4);
axis(ax,'equal'); grid(ax,'on');
xlim(ax,[-.06 1.06]*max(L,w)); ylim(ax,[-.10 1.22]*max(cube_size,h));
xlabel(ax,'x (m)'); ylabel(ax,'z (m)');
title(ax,{'Sezione x-z della vista amplificata'; ...
    sprintf('Altezza fisica = %.6f m',cube_size*(1+epsilon_z))},'FontSize',11,'Interpreter','none');
hold(ax,'off');

%% Funzioni Ausiliarie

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
