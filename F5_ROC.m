% F4_ROC

clear
clc

load('neuronalData.mat', 'ROC');

%% ----- Visualization Parameters -----------------------------------------

% ... paradigm ...

drugLabel     = {'D1','D2'};
nDrugs        = numel(drugLabel);
drugCondLabel = {'BL','Drug'};
nDrugConds    = numel(drugCondLabel);
decLabel      = {'Same','Different'};
nDecs         = numel(decLabel);

% ... colors ...

color_drug     = {[150 230 150 ; 230 140 200] / 255; ... % light (BL): green (D1) | pink (D2)
                  [  0 150   0 ; 210  30 140] / 255};    % dark (drug)
color_dec      = [0 0 1 ; 1 0 0];                        % blue (same) | red (different)

% ... panel sizes & positions ...

sizeBis   = [3.5 3.5];
sizeLeg   = [1.5  .7];
sizeBar   = [2   sizeBis(2)];

posBis    = [1.5                          1.5                             , sizeBis];
posLeg    = [posBis(1)+.1                 posBis(2)+sizeBis(2)-sizeLeg(2) , sizeLeg];
posBar    = [posBis(1)+sizeBis(1)+1       posBis(2)                       , sizeBar];
posTitle  = [posBis(1)                    posBis(2)+sizeBis(2)+.5         , sizeBis(1)+1+sizeBar(1) .5];

shiftPx   = [sizeBis(1)+1+sizeBar(1)+1.5  0                               , 0                       0];

posF      = [1 2 , posBis(1)+nDrugs*(sizeBis(1)+1+sizeBar(1)+.5)+1 posBar(2)+sizeBar(2)+1];

% ----- Visualization -----------------------------------------------------

close all
figure('Units','centimeters', 'Position',posF, 'Color',[1 1 1])

for d = 1:nDrugs
    currD = drugLabel{d};

    annotation('textbox',...
        'String',{[currD,'R agonist'],['(n=',num2str(ROC.(currD).nUnits),')']},...
        'Units','centimeters', 'Position',posTitle+(d-1)*shiftPx,...
        'HorizontalAlignment','center',...
        'FontWeight','bold', 'FontSize',10, 'EdgeColor','none');

    % ..... bisection plot .....

    ax_bis(d) = axes('Units','centimeters', 'Position',posBis+(d-1)*shiftPx,'Box','off', 'Color','none');
    hold on
    % data
    ctrlData  = ROC.(currD).perUnit(:,1);
    drugData  = ROC.(currD).perUnit(:,2);
    pref_same = ROC.(currD).pref_same;
    colorPref               = repmat(color_dec(1,:),numel(pref_same),1);
    colorPref(~pref_same,:) = repmat(color_dec(2,:),sum(~pref_same),1);
    % scatterplot
    scatter(ctrlData,drugData, ...
        36, colorPref, 'filled','o', 'MarkerFaceAlpha',.5, ...
        'MarkerEdgeColor','w');
    % highlight example units
    idxE      = ROC.(currD).examples;
    scatter(ctrlData(idxE),drugData(idxE), ...
        36, colorPref(idxE,:), 'filled','o', 'MarkerFaceAlpha',.5, 'LineWidth',1.5, ...
        'MarkerEdgeColor','k');
    % chance level
    line([0.45 1],[0.45 1], 'Color',[0 0 0], 'LineStyle','--');
    % axis stuff
    set(ax_bis(d),...
        'XLim',[0.49 1], 'XTick',0.5:0.1:1,...
        'YLim',[0.49 1], 'YTick',0.5:0.1:1,...
        'FontSize',7);
    xlabel('AUROC baseline', 'FontSize',9)
    ylabel('AUROC drug',     'FontSize',9)
    
    % ..... legend .....

    ax_leg(d) = axes('Units','centimeters', 'Position',posLeg+(d-1)*shiftPx,'Box','off', 'Color','none');
    hold on
    for dec = 1:nDecs
        scatter(1,dec, 36,color_dec(dec,:), 'filled','o', 'MarkerFaceAlpha',.5)
        text(1.5,dec, decLabel{dec}, 'FontSize',6)
    end
    set(ax_leg(d),...
        'xlim',[.5 3], 'xtick',[], ...
        'ylim',[.25 2.75], 'ytick',[],...
        'FontSize',7)
    box on

    % ...... population average .....

    ax_bar(d) = axes('Units','centimeters', 'Position',posBar+(d-1)*shiftPx,'Box','off', 'Color','none');
    hold on
    % data
    for dc = 1:nDrugConds
        bar(dc,ROC.(currD).MEAN(dc), 'FaceColor',color_drug{dc}(d,:), 'LineWidth',1.5, 'BarWidth',.6)
        errorbar(dc,ROC.(currD).MEAN(dc),ROC.(currD).SEM(dc), 'Color','k', 'LineWidth',1.5)
    end
    % chance level
    plot([0 3],[.5 .5], 'Color',[0 0 0]);
    % axis stuff
    set(gca,'XLim',[0.5 2.5], 'xtick',[1 2], 'xticklabel',drugCondLabel,...
        'YLim',[0.5 .7], 'YTick',0.5:0.1:1);
    ylabel('AUROC', 'FontSize',9)

end % d drugs