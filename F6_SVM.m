% F6_SVM

clear
clc

load('neuronalData.mat','SVM')

%% ----- Visualization Parameters -----------------------------------------

% ... paradigm ...

drugLabel     = {'D1','D2'};
nDrugs        = numel(drugLabel);
drugCondLabel = {'BL','Drug'};
nDrugConds    = numel(drugCondLabel);
decLabel      = {'=','\neq'};
nDecs         = numel(decLabel);

task.phaseNames    = {'Fix',     '1st Num','Del1',   '2nd Num','Del2',   'Resp'};
nPhases            = numel(task.phaseNames);
task.phaseDuration = [ 500        500       1000      500       1000      200];
task.phaseInterval = [1 cumsum(task.phaseDuration)];
task.totalWindow   = [task.phaseInterval(1) , task.phaseInterval(end)];

xlims  = task.totalWindow;
steps  = xlims(1) : 20 : xlims(2);
nSteps = numel(steps);

% ... colors ...

color_drug  = {[150 230 150 ; 230 140 200] / 255; ... % light (BL): green (D1) | pink (D2)
               [  0 150   0 ; 210  30 140] / 255};    % dark (drug)

color_shade = [.85 .85 .85 ; .9 .75 .9]; % gray (testN phase) | pinkish (response phase)

% colorbar 0-blue -> white -> red-100
pr = 20; % how fine-grained steps are
colormapRedBlue = ...
    [[linspace(0,255*pr/(pr+1),pr); linspace(0,255*pr/(pr+1),pr); repmat(255,1,pr)]';...
    [255 255 255];...
    flip([repmat(255,1,pr); linspace(0,255*pr/(pr+1),pr); linspace(0,255*pr/(pr+1),pr)]')] / 255;

% ... panel sizes & positions ...

sizeBar     = [2 3];
posBar      = [1.5 1 , sizeBar];

sizeConfMat = [2 2];
posConfMat  = [posBar(1)+sizeBar(1)+1.5  posBar(2)+sizeBar(2)+.5-sizeConfMat(2) , sizeConfMat];
sizeLegend  = [2.5 .2];
posLegend   = [posConfMat(1)+sizeConfMat(1)-sizeLegend(1)  posConfMat(2)-1-sizeLegend(2) , sizeLegend];

sizeCurve   = [sizeBar(1)+1.5+sizeConfMat(1)  3];
posCurve    = [posBar(1)  posConfMat(2)+sizeConfMat(2)+1.5 , sizeCurve];

shiftX      = [posCurve(1)+sizeCurve(1) 0 0 0];

posF        = [3 3 , nDrugs*(posCurve(1)+sizeCurve(1))+.5  posCurve(2)+sizeCurve(2)+1];

% ----- Visualization -----------------------------------------------------

close all
figure('Units','centimeters', 'Position',posF, 'Color',[1 1 1])

for d = 1:nDrugs
    currD = drugLabel{d};

    % ... phase annotations ...

    ax_annotC = axes('Units','centimeters','Position',posCurve+[0 0 0 .3]+(d-1)*shiftX, 'Visible','off');
    hold on;
    % shaded areas: sampN | testN | Resp
    rectangle('Position',[task.phaseInterval(2) 0 task.phaseDuration(2) 1], 'FaceColor',color_shade(1,:), 'EdgeColor','none');
    rectangle('Position',[task.phaseInterval(4) 0 task.phaseDuration(4) 1], 'FaceColor',color_shade(1,:), 'EdgeColor','none');
    rectangle('Position',[task.phaseInterval(6) 0 task.phaseDuration(6) 1], 'FaceColor',color_shade(2,:), 'EdgeColor','none');
    % phase names
    for ph = 1:numel(task.phaseDuration)
        if xlims(1) <= task.phaseInterval(ph) && task.phaseInterval(ph) < xlims(2)
            text(task.phaseInterval(ph)+.5*task.phaseDuration(ph),1,...
                task.phaseNames{ph},...
                'FontSize',6, 'FontAngle','italic', 'HorizontalAlignment','center', 'VerticalAlignment','top')
        end
    end % p phases
    % axis stuff
    axis([xlims , 0 1])

    % ..... accuracy curve .....

    ax_curve(d) = axes('Units','centimeters', 'Position',posCurve+(d-1)*shiftX, 'Box','off', 'Color','none');
    hold on
    % data
    for dc = 1:2
        % true values
        pl(dc) = plot(steps, SVM.(currD).curve.true_MEAN(dc,:),...
            'Color',color_drug{dc}(d,:), 'LineWidth',1.5);
        fo = fill([steps flip(steps)],...
            [SVM.(currD).curve.true_MEAN(dc,:) + SVM.(currD).curve.true_SEM(dc,:)  ,  flip(SVM.(currD).curve.true_MEAN(dc,:) - SVM.(currD).curve.true_SEM(dc,:))],...
            color_drug{dc}(d,:), 'FaceAlpha',.2, 'EdgeColor','none');
        uistack(fo,'bottom')
        % shuffled values
        plot(steps, SVM.(currD).curve.rand_MEAN(dc,:),...
            'Color','k', 'LineStyle','--', 'LineWidth',1.5);
        fo = fill([steps flip(steps)],...
            [SVM.(currD).curve.rand_MEAN(dc,:) + SVM.(currD).curve.rand_P99(dc,:)  ,  flip(SVM.(currD).curve.rand_MEAN(dc,:) - SVM.(currD).curve.rand_P99(dc,:))],...
            'k', 'FaceAlpha',.05, 'EdgeColor','none');
        uistack(fo,'bottom')
        % significance above chance level
        scatter(steps(SVM.(currD).curve.aboveChance), 98*ones(1,sum(SVM.(currD).curve.aboveChance)),...
            10, 'k', 'square', 'filled');
        % significant drug differences
        scatter(steps(SVM.(currD).curve.drugDifference),95*ones(1,sum(SVM.(currD).curve.drugDifference)),...
            10, [.5 .5 .5], 'square', 'filled');
        rectangle('Position',[SVM.(currD).window(1)+10 40 diff(SVM.(currD).window) 58],...
            'EdgeColor','k', 'FaceColor','none', 'LineStyle',':');
    end % dc drugConds
    % axis stuff
    set(ax_curve(d),...
        'xlim',xlims, 'xtick',0:1000:task.totalWindow(2), ...
        'ylim',[40 100], 'ytick',0:20:100, ...
        'FontSize',7)
    xlabel('Time (ms)',    'FontSize',9)
    ylabel('Accuracy (%)', 'FontSize',9)
    title({[currD,'R agonist (n=',num2str(SVM.(currD).nUnits),')'],[]}, 'FontSize',10)
    % legend
    legend(pl,drugCondLabel,...
        'Location','NorthWest', 'FontSize',7)

    % ..... average accuracy .....

    ax_bar(d) = axes('Units','centimeters', 'Position',posBar+(d-1)*shiftX,'Box','off', 'Color','none');
    hold on
    % data
    for dc = 1:nDrugConds
        bar(dc,SVM.(currD).average.MEAN(dc), 'FaceColor',color_drug{dc}(d,:), 'LineWidth',1)
        errorbar(dc,SVM.(currD).average.MEAN(dc),SVM.(currD).average.SEM(dc), 'Color','k', 'LineWidth',1)
    end
    % axis stuff
    set(ax_bar(d),...
        'xlim',[.5 2.5], 'XTick',1:2, 'XTickLabel',drugCondLabel,...
        'ylim',[50 100], 'ytick',0:20:100,...
        'FontSize',7)
    ylabel('Accuracy (%)')
    title({[upper(SVM.(currD).when),' significance:'],[num2str(SVM.(currD).window(1)),'-',num2str(SVM.(currD).window(2)),'ms']},...
        'FontSize',8)

    % ..... confusion matrix .....

    ax_confMat(d) = axes('Units','centimeters', 'Position',posConfMat+(d-1)*shiftX,'Box','off', 'Color','none');
    hold on
    % data
    imagesc(SVM.(currD).confusionMatrix_difference, [-10 10])
    colormap(colormapRedBlue)
    % axis stuff
    set(ax_confMat(d),...
        'xlim',[.5 2.5], 'xtick',1:2, 'xtickLabel',decLabel,...
        'ylim',[.5 2.5], 'ytick',1:2, 'ytickLabel',decLabel, 'ydir','reverse',...
        'FontSize',7)
        xlabel('Pred.class', 'FontSize',9)
        ylabel('True class', 'FontSize',9)

end % d drugs

% ... legend: colorbar ...

ax_legend = colorbar;
set(ax_legend, 'Units','centimeters', 'Position',posLegend+shiftX,...
    'Limits',[-10 10], 'Ticks',-10:5:10, 'TickLength',.05, 'Orientation','horizontal',...
    'FontSize',6)
xlabel(ax_legend, '\Delta P(class) (%)  (Drug-BL)', 'FontSize',7);

