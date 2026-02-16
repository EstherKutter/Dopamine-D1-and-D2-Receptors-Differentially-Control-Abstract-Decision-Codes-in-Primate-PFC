% F1_behavior
% Visualize behavioral accuracy and reaction times for rule-dicision combinations per monkey.
% Last edited: January 2026 by EFK

clear
clc

load('behavioralData.mat', 'behav_results');

%% ----- Visualization Parameters -----------------------------------------

% ... paradigm ...

ruleLabel = {'Red','Blue'};
nRule     = numel(ruleLabel);
decLabel  = {'Different','Same'};
nDec      = numel(decLabel);

% ... colors ...

color_ruleDec  = {[1 0 0], [245 140 30]/255; ...
                  [0 175 220]/255, [0 0 1]};

% ... panel sizes & positions ...

sizeC           = [2.5 4];
shiftC          = [1.5+sizeC(1)];
posF_perf_conds = [1 10 .5+3*(sizeC(1)+1.5) 5.5];
posF_RT_conds   = [1 18 .5+2*(sizeC(1)+1.5) 5.5];

posC_prot       = [1.5 1 sizeC];
posC_rule       = [posC_prot(1)+shiftC 1 sizeC];
posC_dec        = [posC_rule(1)+shiftC 1 sizeC];

sizeN           = [4 4];
posF_tunCurves  = [1 2 .5+2*(sizeN(1)+1.75) 5.5];
posN            = [1.75 1 sizeN];
posN_prot       = [posN(1)+1.75+sizeN(1) 1 sizeN];

posA_monkey     = [.05 .1 .5 .5];
posF_monkey     = zeros(2,4); posF_monkey(2,2) = 8.5;

% ----- Visualization -----------------------------------------------------

% close all

for m = 1:2 % monkey
    mID = "M"+num2str(m);

    nSess = behav_results.(mID).nSessions;
    
    fig_final(m) = figure('Units','centimeters', 'Position',[2 2 9.5 6]+posF_monkey(m,:), 'Color',[1 1 1], 'PaperSize',posF_RT_conds([3,4])+1);
    % monkey label
    annotation('textbox','String',strcat('M',num2str(m)),...
        'Units','centimeters', 'Position',posA_monkey,...
        'FontWeight','bold', 'EdgeColor','none')

    % ... performance ... decision/rule ...................................

    ax_final_perf = axes('Units','centimeters', 'Position',[1.5 1.5 4 4]);
    hold on
    % data
    currData = behav_results.(mID).ruleDecision;
    facXX = [1 4 ; 2 5];
    for r = 1:nRule
        for d = 1:nDec
            % individual data points (per session)
            xx = facXX(r,d) .* ones(nSess,1)+(rand(nSess,1)/4)-.125;
            if r==d
                scatter(xx,squeeze(currData.perSession(r,d,:)),...
                    9,color_ruleDec{r,r},'MarkerFaceColor','white')
            else
                scatter(xx,squeeze(currData.perSession(r,d,:)),...
                    9,color_ruleDec{r,r},'filled', 'MarkerEdgeColor','white')
            end
            % population average
            errorbar(facXX(r,d), currData.MEAN(r,d), currData.SEM(r,d), ... 
                'Color','k', 'LineStyle','none', 'LineWidth',1.5);
        end % d dec
    end % r rule
    % axis stuff
    set(ax_final_perf, ...
        'xlim',[0 5.5], 'xtick',[1,2 , 4,5], 'XTickLabel',{'Red','Blue','Red','Blue'}, ...
        'ylim',[50 100], 'YTick',0:10:100,...
        'FontSize',7)
    xlabel('  Different           Same', 'FontSize',9)
    ylabel('Performance (%)', 'FontSize',9)


    % ... reacion times ...................................................

    ax_final_rt = axes('Units','centimeters', 'Position',[1.5+4+1.5 1.5 2 4]);
    hold on
    % data
    currData   = behav_results.(mID).RT;
    currLabels = ones(size(currData.perSession)); currLabels(:,2) = 2;
    % individual data points (per session)
    for d = 1:nDec
        xx = d .* ones(nSess,1)+(rand(nSess,1)/4)-.125;
        scatter(xx,currData.perSession(:,d),...                        
            9,color_ruleDec{d,d},'MarkerFaceColor','white')
    end % d dec
    % median + 25%-75% CI
    boxplot(reshape(currData.perSession,numel(currData.perSession),1), ...
        reshape(currLabels,numel(currData.perSession),1),...
        'Colors','k', 'PlotStyle','traditional', 'Symbol','');
    clear hBx
    hBx = findobj('Tag','boxplot'); % the boxplot group handle
    for nBx = 1:numel(hBx)
        for nBxC = 1:numel(hBx(nBx).Children)
            set(hBx(nBx).Children(nBxC),'LineWidth',1.5, 'LineStyle','-')
        end
    end
    % axis stuff
    labelArray = cellfun(@(x) x(1), [ruleLabel; decLabel], 'UniformOutput',0);
    combiLabel = strtrim(sprintf('%s+%s\n', labelArray{:}));
    set(ax_final_rt, ...
        'Xlim',[.5 2.5],  'XTick',[1,2], 'XTickLabel',combiLabel,...
        'Ylim',[200 400], 'ytick',0:100:1000, 'yticklabel',0:100:1000, ...
        'FontSize',7)
    xlabel('Rule+Decision',     'FontSize',9)
    ylabel('Reaction time (ms)','FontSize',9)
  
end % m monkey