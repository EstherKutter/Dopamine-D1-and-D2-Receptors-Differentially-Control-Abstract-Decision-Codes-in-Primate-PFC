% F3_LME

clear
clc

load('neuronalData.mat', 'LME');

%% ----- Visualization Parametes ------------------------------------------

% ... paradigm ...

factors = {'decision','protocol','1st number','2nd number'};
nFacs   = numel(factors);

task.phaseNames    = {'Fix',     '1st Num','Del1',   '2nd Num','Del2',   'Resp'};
nPhases            = numel(task.phaseNames);
task.phaseDuration = [ 500        500       1000      500       1000      200];
task.phaseInterval = [1 cumsum(task.phaseDuration)];
task.totalWindow   = [task.phaseInterval(1) , task.phaseInterval(end)];

xlims  = task.totalWindow;
steps  = xlims(1) : 20 : xlims(2);
nSteps = numel(steps);

% ... colors ...

color_factors  = [130   0 170;...      % dec: dark purple
                    0 175 220;...      % prot: yellow
                  155 188  35;...      % 1stNum: green
                  245 140  30] / 255;  % 2ndNum: blue

color_shade    = [.85 .85 .85 ; .9 .75 .9]; % gray (testN phase) | pinkish (response phase)

colmap = hot; colmap(end,:) = [1 1 1];
cmap   = flip(colmap);

% ... panel sizes & positions ...

sizeP     = [7 7];
posP      = [1.2 1.8 , sizeP];
posFac    = [posP(1)-1 posP(2)+sizeP(2)+.4 sizeP(1) .5];
    
sizeLegP  = [3 .2];
posLegP   = [posP(1)+sizeP(1)+.6-sizeLegP(1) posP(2)-.6-sizeLegP(2) , sizeLegP];

sizeSig   = [sizeP(1) 3];
posSig    = [posP(1) posP(2)+sizeP(2)+2.5 , sizeSig];

sizeLegS  = [3 1];
posLegS   = [posSig(1)+sizeSig(1)+.6-sizeLegS(1) posSig(2)-.6-sizeLegS(2) , sizeLegS];

posAnnot = [posSig(1) posSig(2) , sizeSig(1) sizeSig(2)+.3];

posF   = [3 3 , posP(1)+posP(3)+.8 posAnnot(2)+posAnnot(4)+.5];

% ----- Visualization -----------------------------------------------------

close all
figure('Units','centimeters', 'Position',posF, 'Color',[1 1 1])

% ..... sigUnits across Time ..............................................

% ... phase annotations ...

ax_annotC = axes('Units','centimeters','Position',posSig+[0 0 0 .3],'Visible','off');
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

% ... sigUnits across Time ...

ax_sig = axes('Units','centimeters','Position',posSig, 'Color','none');
hold on
% data
for f = 1:nFacs
    plot(steps,LME.propUnitsPerFac(f,:), 'Color',color_factors(f,:), 'LineWidth',1.5)
end
% axis stuff
set(ax_sig,...
    'xlim',xlims, 'xtick',0:1000:task.totalWindow(2), ...
    'ylim',[0 35], 'ytick',0:10:100)
xlabel('Time (ms)',            'FontSize',9)
ylabel('Prop.sel.neurons (%)', 'FontSize',9)

% ... legend ...

ax_legS = axes('Units','centimeters','Position',posLegS, 'Color','none');
hold on
xShift = [0 0 2 2];
for f = 1:nFacs
    plot([ceil(f/2) ceil(f/2)+.5]+xShift(f), repmat(mod(f,2),1,2), 'Color',color_factors(f,:), 'LineWidth',1.5)
    text(ceil(f/2)+.6+xShift(f), mod(f,2), factors{f},...
        'HorizontalAlignment','left', 'VerticalAlignment','middle',...
        'FontSize',7)
end
set(ax_legS, 'xlim',[.5 8], 'xtick',[], 'ylim',[-.5 1.5], 'ytick',[])
box on

% ... time-resolved p-values from LME .....................................

annotation('textbox',...
    'String','Decision-selective neurons:',...
    'Units','centimeters', 'Position',posFac,...
    'HorizontalAlignment','left',...
    'FontSize',10, 'EdgeColor','none');

% ... p-values ...

ax_pvals = axes('Units','centimeters','Position',posP,'Visible','on');
hold on
% data
imagesc(steps, [-LME.D1.nUnits : LME.D2.nUnits], [flip(LME.D1.pVals) ; nan(1,nSteps) ; LME.D2.pVals],[0 0.06])
colormap(cmap)
% axis stuff
set(ax_pvals,...
    'xlim',xlims, 'xtick',0:1000:task.totalWindow(2), ...
    'ylim',[-LME.D1.nUnits LME.D2.nUnits], 'YTick',-200:40:200, 'YTickLabel',abs(-200:40:200),...
    'YDir','reverse')
xlabel('Time (ms)',     'FontSize',9)
ylabel('D2R < | > D1R', 'FontSize',9)

% ... legend ...

cb = colorbar;
set(cb, 'Units','centimeter', 'Position',posLegP, 'Orientation','horizontal',...
    'Limits',[0 .06], 'Ticks',0:.01:.06, 'XTickLabel',{'','.01','','.03','','.05',''}, 'TickLength',.05, ...
    'FontSize',6)
xlabel(cb,'p-value', 'FontSize',7)

% ... phase annotations ...

ax_annotP = axes('Units','centimeters','Position',posP+[0 0 0 .3],'Visible','off');
hold on;
% shaded areas: 1stN | 2ndN | Resp
rectangle('Position',[task.phaseInterval(2) 0 task.phaseDuration(2) 1], 'EdgeColor',color_shade(1,:), 'FaceColor','none');
rectangle('Position',[task.phaseInterval(4) 0 task.phaseDuration(4) 1], 'EdgeColor',color_shade(1,:), 'FaceColor','none');
rectangle('Position',[task.phaseInterval(6) 0 task.phaseDuration(6) 1], 'EdgeColor',color_shade(2,:), 'FaceColor','none');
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

