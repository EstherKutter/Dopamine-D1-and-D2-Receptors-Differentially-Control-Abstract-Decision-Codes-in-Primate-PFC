% F2_spontaneousActivity
% Visualize comparison of firing rates in D1/D2 vs. control trials during 
% the fixation period.
% Last edited: January 2026 by EFK

clear
clc

load('neuronalData.mat', 'spontaneousActivity');

%% ----- Visualization Parameters ------------------------------------------

% ... paradigm ...

drugLabel     = {'D1','D2'};
nDrugs        = numel(drugLabel);
drugCondLabel = {'BL','Drug'};
nDrugConds    = numel(drugCondLabel);

% ... colors ...

color_drug     = {[150 230 150 ; 230 140 200] / 255; ... % light (BL): green (D1) | pink (D2)
                  [  0 150   0 ; 210  30 140] / 255};    % dark (drug)

% ... panel sizes & positions ...

sizeP  = [4 4];
shiftP = [1.5+sizeP(1) 0 0 0];
posF   = [1 1 .5+2*(sizeP(1)+1.5) 6];
posP   = [1.5 1 sizeP];

% ----- Visualization -----------------------------------------------------

close all
fig_fixation = figure('Units','centimeters', 'Position',posF, 'Color',[1 1 1], 'PaperSize',posF([3,4])+1);

for d = 1:nDrugs
    currD = drugLabel{d};

    ax_drug(d) = axes('Units','centimeters', 'Position',posP+(d-1)*shiftP);
    hold on

    % data
    for dc = 1:nDrugConds
        bar(dc,spontaneousActivity.(currD).MEAN(dc), 'FaceColor',color_drug{dc}(d,:), 'LineWidth',1.5, 'BarWidth',.6)
        errorbar(dc,spontaneousActivity.(currD).MEAN(dc),spontaneousActivity.(currD).SEM(dc),'k', 'LineWidth',1.5)
    end
    % axis stuff
    set(ax_drug(d),...
        'Xlim',[.5 2.5], 'xtick',[1,2], 'xticklabel',drugCondLabel,...
        'ylim',[0 8],...
        'FontSize',7)
    ylabel('Firing rate (Hz)', 'FontSize',9)
    title({[currD,'R agonist'],['(n=',num2str(spontaneousActivity.(currD).nNeurons),')']},...
        'FontSize',9)

end % d drugs