function Funzione_DeForm
% Confronto della M. Ogni finestra possiede i propri cursori e la propria vista.
[X,edges,finale]=datiMDeForm;
nero=[0 0 0]; teal=[0 .44 .42]; orange=[.78 .29 .07];
paper=[.94 .96 .97];
f=figure('Name','DeForm  |  Lettera M','NumberTitle','off','Color','white', ...
    'Units','pixels','Position',[60 60 1050 640],'MenuBar','none','ToolBar','none');
movegui(f,'center');
% Stesso carattere degli assi MATLAB, limitato a questa finestra.
set(f,'DefaultUicontrolFontName',get(groot,'DefaultAxesFontName'), ...
    'DefaultUicontrolFontWeight','normal','DefaultUicontrolForegroundColor',nero);
panel=uipanel(f,'Units','normalized','Position',[0 0 .315 1], ...
    'BackgroundColor',paper,'BorderType','none');
etichetta('DeForm',[.065 .90 .86 .075],19);
etichetta('Modello finito',[.07 .845 .85 .04],11);
modello=uicontrol(panel,'Style','popupmenu','Units','normalized', ...
    'Position',[.065 .79 .87 .055],'BackgroundColor','white', ...
    'String',{'App  |  Tagli semplici','Filmato  |  Fattore simmetrico'}, ...
    'FontSize',10,'Tag','DeFormModello','Callback',@aggiorna);
gruppi={'Rotazioni (rad)','Tagli (rad)','Componenti normali'};
nomi={'x','y','z','xy','xz','yz','xx','yy','zz'};
limiti=[pi pi pi ones(1,6)];
s=gobjects(1,9); valori=gobjects(1,9);
for j=1:9
    g=floor((j-1)/3);
    y=.695-.215*g-.05*mod(j-1,3);
    if mod(j-1,3)==0
        etichetta(gruppi{g+1},[.07 y+.052 .9 .04],11);
    end
    etichetta(nomi{j},[.07 y .12 .045],10);
    s(j)=uicontrol(panel,'Style','slider','Units','normalized','Position',[.19 y+.009 .535 .035], ...
        'Min',-limiti(j),'Max',limiti(j),'Value',0,'SliderStep',[.005 .05], ...
        'Callback',@aggiorna,'Tag',['DeForm' num2str(j)]);
    valori(j)=etichetta('0.00',[.73 y .19 .045],10);
    valori(j).HorizontalAlignment='right';
end
pulsante('Finale del filmato','DeFormFilm',.54,.395,@carica);
pulsante('Ripristina','DeFormReset',.065,.435,@azzera);
ax=axes(f,'Units','normalized','Position',[.40 .17 .53 .64], ...
    'FontSize',9,'XColor',nero,'YColor',nero,'ZColor',nero,'GridAlpha',.15);
hold(ax,'on'); grid(ax,'on'); daspect(ax,[1 1 1]); view(ax,18,55);
xlabel(ax,'x'); ylabel(ax,'y'); zlabel(ax,'z');
colore=[.48 .55 .62;orange;teal]; stile={':','--','-'}; peso=[1.35 2 2.15];
h=gobjects(13,3);
for m=1:3
    for i=1:13
        k=edges(i,:);
        h(i,m)=plot3(ax,X(1,k),X(2,k),X(3,k),stile{m}, ...
            'LineWidth',peso(m),'Color',colore(m,:));
    end
end
lg=legend(ax,h(1,:),{'Riferimento','Linearizzata','Finita'}, ...
    'Orientation','horizontal','Box','off','FontSize',10,'AutoUpdate','off');
lg.Units='normalized'; lg.Position=[.39 .045 .54 .055];
aggiorna([],[]);

    function t=etichetta(label,pos,sz)
        t=uicontrol(panel,'Style','text','String',label,'Units','normalized', ...
            'Position',pos,'HorizontalAlignment','left','FontSize',sz, ...
            'BackgroundColor',paper);
    end
    function pulsante(label,tag,x,width,cb)
        uicontrol(panel,'Style','pushbutton','String',label,'Units','normalized', ...
            'Position',[x .055 width .065],'Tag',tag,'Callback',cb,'FontSize',9, ...
            'BackgroundColor','white');
    end
    function azzera(~,~)
        modello.Value=1;
        set(s,'Value',0);
        view(ax,18,55);
        aggiorna([],[]);
    end
    function carica(~,~)
        modello.Value=2;
        for r=1:9, s(r).Value=finale(r); end
        aggiorna([],[]);
    end
    function aggiorna(~,~)
        v=cell2mat(get(s,'Value'))';
        for r=1:9, valori(r).String=sprintf('%.3f',v(r)); end
        if modello.Value==1
            theta_x=v(1); theta_y=v(2); theta_z=v(3);
            gamma_xy=v(4); gamma_xz=v(5); gamma_yz=v(6);
            epsilon_xx=v(7); epsilon_yy=v(8); epsilon_zz=v(9);
            % Step 1: Costruzione di epsilon
            p=[theta_x theta_y theta_z gamma_xy gamma_xz gamma_yz epsilon_xx epsilon_yy epsilon_zz];
            [x_small,x_large,F,R,H,w,epsilon,A,stato]=cinematicaMDeForm(X,p,'app');
            % Visualizzazione della Configurazione Deformata
        else
            [x_small,x_large,~,~,~,~,~,~,stato]=cinematicaMDeForm(X,v,'film');
        end
        punti={X,x_small,x_large};
        for gruppo=2:3
            q=punti{gruppo};
            for tratto=1:13
                nodi=edges(tratto,:);
                set(h(tratto,gruppo),'XData',q(1,nodi),'YData',q(2,nodi),'ZData',q(3,nodi));
            end
        end
        Q=[punti{:}]; estremi=[min(Q,[],2),max(Q,[],2)];
        bordo=.10*max(diff(estremi,1,2));
        lim=estremi+[-bordo bordo];
        set(ax,'XLim',lim(1,:),'YLim',lim(2,:),'ZLim',lim(3,:));
        col=nero;
        if ~strcmp(stato.finita.tipo,'positivo') || ~strcmp(stato.lineare.tipo,'positivo')
            col=[.70 .16 .08];
        end
        title(ax,{stato.finita.testo;stato.lineare.testo},'Interpreter','none', ...
            'FontWeight','normal','FontSize',10,'Color',col);
    end
end
