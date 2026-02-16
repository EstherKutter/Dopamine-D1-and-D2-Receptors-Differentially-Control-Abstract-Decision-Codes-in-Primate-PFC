% F7_codingDynamics

clear
clc

load('neuronalData.mat','codingDynamics')

%% ----- Visualization Parameters -----------------------------------------

% ... paradigm ...

drugLabel     = {'D1','D2'};
nDrugs        = numel(drugLabel);
drugCondLabel = {'BL','Drug'};
nDrugConds    = numel(drugCondLabel);

task.phaseNames    = {'Fix',     '1st Num','Del1',   '2nd Num','Del2',   'Resp'};
nPhases            = numel(task.phaseNames);
task.phaseDuration = [ 500        500       1000      500       1000      200];
task.phaseInterval = [1 cumsum(task.phaseDuration)];
task.totalWindow   = [task.phaseInterval(1) , task.phaseInterval(end)];

xlims  = [1851 3700];
steps  = xlims(1)+25 : 50 : xlims(2);
nSteps = numel(steps);

% ... colors ...

color_drug     = [150 230 150 ; 230 140 200] / 255; ... % green (D1) | pink (D2)

color_shade = [.85 .85 .85 ; .9 .75 .9]; % gray (testN phase) | pinkish (response phase)

color_drugCond = [0 0 1 ; ... % blue (baseline)
    1 0 0 ; ... % red (drug)
    1 0 1];     % magenta (both)

% ... panel sizes % positions ...

% crosstemporal matrices
sizeMat = [3.5 3.5];
posMat  = [1.5 2.5 , sizeMat];

gapX    = 1.5;
gapY    = 2.5;
shiftX  = [sizeMat(1)+gapX 0              0 0];
shiftY  = [0              sizeMat(1)+gapY   0 0];

posDrug = [posMat(1) posMat(2)+sizeMat(2)+.8 , sizeMat(1) .5];
posCond = [posMat(1) posMat(2)+sizeMat(2)+.2 , nDrugs*sizeMat(1)+gapX .5];

sizeLeg = [3.5 .2];
posLeg  = [posCond(1)+posCond(3)-sizeLeg(1) posMat(1)-.2-sizeLeg(2) , sizeLeg];

posFCT  = [3 3 , 2*(sizeMat(1)+gapX)+.5 3*(sizeMat(2)+gapY)+2];

% histogram
posHist = [1 1 , 6 4];
posFH   = [3 3 , 7.5 5.5];

% ----- Visualization -----------------------------------------------------

% ..... cross-temporal matrices ...........................................

close all
figH = figure('Units','centimeters', 'Position',posFCT, 'Color',[1 1 1]);

for d = 1:nDrugs
    currD = drugLabel{d};
    annotation('textbox',...
        'String',[currD,'R agonist'],...
        'Units','centimeters', 'Position',posDrug+(d-1)*shiftX+2*shiftY,...
        'HorizontalAlignment','center',...
        'FontSize',10, 'FontWeight','bold', 'EdgeColor','none');

    for dc = 1:nDrugConds

        if d==1
            annotation('textbox',...
                'String',[drugCondLabel{dc},' condition'],...
                'Units','centimeters', 'Position',posCond+(3-dc)*shiftY,...
                'HorizontalAlignment','center',...
                'FontSize',9, 'FontAngle','italic', 'EdgeColor','none');
        end

        ax_CT(d,dc) = axes('Units','centimeters','Position',posMat+(d-1)*shiftX+(3-dc)*shiftY);
        hold on;
        % data
        imagesc(steps,steps,codingDynamics.(currD).crossTemporalMatrix(:,:,dc), [50 80])
        contour(steps,steps,codingDynamics.(currD).aboveChance(:,:,dc), 'Color',color_drugCond(dc,:), 'LineWidth',1)
        colormap(ax_CT(d,dc), flip(summer))
        % phase annotations
        % testing time
        rectangle('Position',[task.phaseInterval(4) xlims(1) task.phaseDuration(4) diff(xlims)], 'FaceColor','none', 'EdgeColor',color_shade(1,:), 'LineStyle','--');
        rectangle('Position',[task.phaseInterval(4) xlims(1)-50 task.phaseDuration(4) 50], 'EdgeColor','none', 'FaceColor',color_shade(1,:), 'LineStyle','-', 'Clipping','off');
        rectangle('Position',[task.phaseInterval(6) xlims(1) task.phaseDuration(6) diff(xlims)], 'FaceColor','none', 'EdgeColor',color_shade(2,:), 'LineStyle','--');
        rectangle('Position',[task.phaseInterval(6) xlims(1)-50 task.phaseDuration(6) 50], 'EdgeColor','none', 'FaceColor',color_shade(2,:), 'LineStyle','-', 'Clipping','off');
        % training time
        rectangle('Position',[xlims(1) task.phaseInterval(4) diff(xlims) task.phaseDuration(4)], 'FaceColor','none', 'EdgeColor',color_shade(1,:), 'LineStyle','--');
        rectangle('Position',[xlims(1)-50 task.phaseInterval(4) 50 task.phaseDuration(4)], 'EdgeColor','none', 'FaceColor',color_shade(1,:), 'LineStyle','-', 'Clipping','off');
        rectangle('Position',[xlims(1) task.phaseInterval(6) diff(xlims) task.phaseDuration(6)], 'FaceColor','none', 'EdgeColor',color_shade(2,:), 'LineStyle','--');
        rectangle('Position',[xlims(1)-50 task.phaseInterval(6) 50 task.phaseDuration(6)], 'EdgeColor','none', 'FaceColor',color_shade(2,:), 'LineStyle','-', 'Clipping','off');
        % axis stuff
        set(ax_CT(d,dc),...
            'xlim',xlims, 'xtick',[2000 2500 3500], ...
            'ylim',xlims, 'ytick',[2000 2500 3500], ...
            'FontSize',7)
        xlabel('Testing time (ms)', 'FontSize',9)
        ylabel('Training time (ms)', 'FontSize',9)

    end % dc drugConds

    if d==1
        annotation('textbox',...
            'String','Areas of generalizability',...
            'Units','centimeters', 'Position',posCond,...
            'HorizontalAlignment','center',...
            'FontSize',9, 'FontAngle','italic', 'EdgeColor','none');
    end

    ax_diff(d) = axes('Units','centimeters','Position',posMat+(d-1)*shiftX);
    hold on;
    % data
    imagesc(steps,steps, codingDynamics.(currD).delta_generalizableArea, [-1 2])
    colormap(ax_diff(d), [1 1 1; color_drugCond([2 3 1],:)])
    % phase annotations
    % testing time
    rectangle('Position',[task.phaseInterval(4) xlims(1) task.phaseDuration(4) diff(xlims)], 'FaceColor','none', 'EdgeColor',color_shade(1,:), 'LineStyle','--');
    rectangle('Position',[task.phaseInterval(4) xlims(1)-50 task.phaseDuration(4) 50], 'EdgeColor','none', 'FaceColor',color_shade(1,:), 'LineStyle','-', 'Clipping','off');
    rectangle('Position',[task.phaseInterval(6) xlims(1) task.phaseDuration(6) diff(xlims)], 'FaceColor','none', 'EdgeColor',color_shade(2,:), 'LineStyle','--');
    rectangle('Position',[task.phaseInterval(6) xlims(1)-50 task.phaseDuration(6) 50], 'EdgeColor','none', 'FaceColor',color_shade(2,:), 'LineStyle','-', 'Clipping','off');
    % training time
    rectangle('Position',[xlims(1) task.phaseInterval(4) diff(xlims) task.phaseDuration(4)], 'FaceColor','none', 'EdgeColor',color_shade(1,:), 'LineStyle','--');
    rectangle('Position',[xlims(1)-50 task.phaseInterval(4) 50 task.phaseDuration(4)], 'EdgeColor','none', 'FaceColor',color_shade(1,:), 'LineStyle','-', 'Clipping','off');
    rectangle('Position',[xlims(1) task.phaseInterval(6) diff(xlims) task.phaseDuration(6)], 'FaceColor','none', 'EdgeColor',color_shade(2,:), 'LineStyle','--');
    rectangle('Position',[xlims(1)-50 task.phaseInterval(6) 50 task.phaseDuration(6)], 'EdgeColor','none', 'FaceColor',color_shade(2,:), 'LineStyle','-', 'Clipping','off');
    % axis stuff
    set(ax_diff(d),...
        'xlim',xlims, 'xtick',[2000 2500 3500], ...
        'ylim',xlims, 'ytick',[2000 2500 3500], ...
        'FontSize',7)
    xlabel('Testing time (ms)', 'FontSize',9)
    ylabel('Training time (ms)', 'FontSize',9)

end % d drugs

% ... legend: accuracies ...

axes(ax_CT(1,1))
ax_legend = colorbar;
set(ax_legend, 'Units','centimeters', 'Position',posLeg+shiftY+[0 .2 0 0],...
    'Limits',[50 80], 'Ticks',0:10:100, 'TickLength',.05, 'Orientation','horizontal',...
    'FontSize',6)
xlabel(ax_legend, 'Accuracy (%)', 'FontSize',7);

% ... legend: delta GA ...

axes(ax_diff(1))
ax_legGA = colorbar;
set(ax_legGA, 'Units','centimeters', 'Position',posLeg,...
    'Limits',[-1 2], 'Ticks',-.625:.75:2, 'TickLabels',{'chance\newlinelevel','only\newlineBL','BL+\newlinedrug','only\newlinedrug'}, 'TickLength',.001, 'Orientation','horizontal',...
    'FontSize',6)

%% ..... histogram .........................................................

figH = figure('Units','centimeters', 'Position',posFH, 'Color',[1 1 1]);

ax_hist = axes('Units','centimeters','Position',posHist);
hold on;
% data
for d = 1:nDrugs
    currD = drugLabel{d};
    h(d) = histogram(codingDynamics.(currD).deltaGA.perBootstrap, -200:10:200,...
        'FaceColor',color_drug(d,:), 'FaceAlpha',.5);
    plot(repmat(codingDynamics.(currD).deltaGA.MEAN,1,2),[0 10], 'Color',color_drug(d,:),'LineStyle','--', 'LineWidth',1)
    plot([0 0],[0 10], 'Color','k', 'LineWidth',1)
end % d drugs
% axis stuff
set(ax_hist,...
    'xlim',[-200 200], 'xtick',-200:100:200,...
    'ylim',[0 15], 'ytick',0:5:15,...
    'FontSize',7)
ylabel('Proportion of bootstraps (%)')
xlabel('Change in temporal dynamics (Drug-BL)')
% legend
legend(h,{'D1R','D2R'}, 'Location','NorthEast', 'FontSize',8)
