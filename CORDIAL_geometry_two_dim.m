clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';
% subject 9, 14, bad data, 19 no trialinfo
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};

% settings.subjects           = {'08', '09', '10', '11', '13', '14', '15', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '30', '31', '32', '34', '35', '36', '37', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '54', '55', '56', '57'};


settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];
settings.save_dir           = [settings.base_path,'RSA_output/'];

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422/external'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/MVPA-Light-master'))
addpath(genpath([settings.base_path,'ripple_project_publication_for_replication/main_analyses/Slythm']))
addpath([settings.base_path,'ripple_project_publication_for_replication/subfunctions'])
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/help_functions'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/plotting'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/toolbox'))
settings.colour_scheme_1 = brewermap(30,'RdBu');

% smoothing options
settings.do_smoothdata          = 1; % use matlabs smoothdata function for running average
settings.smooth_win             = .2; % .100, [] running average time window in seconds;

settings.phase_names = {'rev'};

settings.dimensions = {[1,2],[1,3],[2,3]};

%% settings

% data preprocessing
settings.ori_fsample            = 250; % original sample frequency
settings.do_resample            = []; % [] or sample frequency

settings.TOI                    = [-1 4]; % time in trial
settings.timesteps              = .020; % for TFR

settings.FOI       = [3:1:30,40:5:100];
settings.cycles                         = ceil(settings.FOI * 0.5); % ~ 500 ms for each frequency
settings.cycles(settings.cycles < 5)    = 5;
settings.bs_period              = []; % for option 1 above
settings.timesteps              = .020; % for TFR

settings.TFR_padding = ceil(max((1./settings.FOI).*settings.cycles)/2); % to ensure sufficient time for spectral resolution is available

settings.theta     = 3:7;
settings.alphabeta = 8:30;
settings.gamma     = 40:100;

settings.z_score            = 0; % zscore original data
settings.noise_normalise    = 1;
settings.cocktail           = 1;
settings.withinclasscorrect = 0; % subtract within-condition distances from between-condition distances to isolate condition-specific components ( removes signal and noise unrelated to condition differences)

% Channel sel
settings.pick_channels  = 1;
settings.combine_planar = 1;

settings.frontal_channel = {'MEG0522+0523','MEG0812+0813', 'MEG0912+0913','MEG0512+0513','MEG0922+0923'...
    , 'MEG0532+0533','MEG0822+0823', 'MEG0942+0943'...
    ,'MEG0312+0313', 'MEG0542+0543', 'MEG0612+0613', 'MEG1012+1013', 'MEG1022+1023', 'MEG0932+0933','MEG1212+1213'...
    ,'MEG0122+0123','MEG0342+0343', 'MEG0322+0323','MEG0332+0333','MEG0642+0643','MEG0622+0623','MEG1032+1033','MEG1242+1243','MEG1232+1233','MEG1222+1223','MEG1412+1413'...
    'MEG0112+0113','MEG0132+0133','MEG0212+0213','MEG0222+0223','MEG0412+0413','MEG0422+0423','MEG0632+0633','MEG1042+1043','MEG1112+1113','MEG1122+1123','MEG1312+1313','MEG1322+1323','MEG1442+1443'...
    'MEG0142+0143','MEG1512+1513','MEG0242+0243','MEG0232+0233','MEG0442+0443','MEG0432+0433','MEG0712+0713','MEG0722+0723','MEG1142+1143','MEG1132+1133','MEG1342+1343','MEG1332+1333','MEG2612+2613','MEG1432+1433'};

settings.channels_to_SVD = {'MEG0222+0223','MEG0242+0243','MEG0322+0323','MEG0412+0413','MEG0422+0423','MEG0432+0433',...
    'MEG0442+0443','MEG0622+0623','MEG0632+0633','MEG0642+0643','MEG0712+0713','MEG0722+0723',...
    'MEG0742+0743','MEG0912+0913','MEG0922+0923','MEG0942+0943','MEG1022+1023','MEG1032+1033',...
    'MEG1042+1043','MEG1132+1133','MEG1142+1143','MEG1212+1213','MEG1222+1223','MEG1232+1233',...
    'MEG1242+1243','MEG1312+1313','MEG1332+1333','MEG1342+1343','MEG1412+1413','MEG1422+1423',...
    'MEG1432+1433','MEG1442+1443','MEG1512+1513','MEG1612+1613','MEG1622+1623','MEG1632+1633',...
    'MEG1642+1643','MEG1712+1713','MEG1722+1723','MEG1732+1733','MEG1812+1813','MEG1822+1823',...
    'MEG1832+1833','MEG1842+1843','MEG1912+1913','MEG1922+1923','MEG1932+1933','MEG1942+1943',...
    'MEG2012+2013','MEG2032+2033','MEG2042+2043','MEG2112+2113','MEG2122+2123','MEG2132+2133',...
    'MEG2142+2143','MEG2212+2213','MEG2222+2223','MEG2312+2313','MEG2322+2323','MEG2332+2333',...
    'MEG2342+2343','MEG2412+2413','MEG2422+2423','MEG2432+2433','MEG2442+2443','MEG2512+2513',...
    'MEG2522+2523','MEG2532+2533','MEG2542+2543','MEG2612+2613','MEG2632+2633','MEG2642+2643'};


numWorkers = 2; %

parpool('local', numWorkers);


perf    = cell(1,numel(settings.subjects));

parfor isubject = 1:numel(settings.subjects)

    % isubject = 15;

    isubject
    tmp         = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    trialinfo   = tmp.data_tmp.trialinfo;
    data_tmp    = tmp.data_tmp;

    if any(settings.do_resample)
        cfg             = [];
        cfg.resamplefs  = settings.do_resample;
        data_tmp        = ft_resampledata(cfg, data_tmp);
    end


    trlinfo = cell2mat(data_tmp.trialinfo);

    % Channel selection

    if settings.pick_channels == 1
        cfg             = [];
        cfg.channel     = {'MEGGRAD'};
        data_tmp            = ft_preprocessing(cfg, data_tmp);

        if settings.combine_planar == 1
            cfg         = [];
            cfg.method  = 'sum';
            data_tmp        = ft_combineplanar(cfg,data_tmp);
        end

    elseif settings.pick_channels == 2
        cfg             = [];
        cfg.channel     = {'MEGMAG'};
        data_tmp            = ft_preprocessing(cfg, data_tmp);
    end

    %% Time-lock data

    cfg             = [];
    cfg.keeptrials  = 'yes';
%     cfg.channel     = setdiff(data_tmp.label, settings.channels_to_SVD);  % exclude frontal channels
%     cfg.channel     = settings.channels_to_SVD;  % exclude frontal channels
    cfg.removemean  = 'no';

    data_tmp    = ft_timelockanalysis(cfg, data_tmp);

    fsample         = round(1/(data_tmp.time(2)-data_tmp.time(1)));

    %% Optional running mean filter

    if ~isempty(settings.smooth_win)
        data_tmp.trial = smoothdata(data_tmp.trial,3,'movmean',settings.smooth_win*fsample);
    end

    %% get reward structure
    % for each trial, get the stimulus that was shown and the reward
    % structure

    reward_structure = [trlinfo.reward_structure];
    reward_structure = strsplit(reward_structure);
    reward_structure(1) = [];

    for itrial = 1:numel(trialinfo)

        which_first_stimulus        = trialinfo{itrial}.which_first_stimulus;
        which_second_stimulus       = trialinfo{itrial}.which_second_stimulus;
        stimulus_numbers_first      = str2double(regexp(which_first_stimulus, '\d+', 'match'));
        stimulus_numbers_second     = str2double(regexp(which_second_stimulus, '\d+', 'match'));

        trialinfo{itrial}.first_stim_identity   = {stimulus_numbers_first};
        trialinfo{itrial}.sec_stim_identity     = {stimulus_numbers_second};

        digits = str2double(regexp(reward_structure{itrial}, '\d', 'match')); % Extract digits
        letters = regexp(reward_structure{itrial}, '[A-Za-z]', 'match'); % Extract letters

        if  numel(digits)<2
            trialinfo{itrial}.dimensions = 1;
            % Create a row cell array
            row_cell = {NaN, ''}; % Initialize with NaN and empty strings
            if ~isempty(digits)
                row_cell{1} = digits(1); % Assign the first digit
            end
            if ~isempty(letters)
                row_cell{2} = letters{1}; % Assign the first letter
            end
        elseif numel(digits) ==2
            trialinfo{itrial}.dimensions = 2;
            row_cell = {NaN, '', NaN, ''}; % Initialize with NaN and empty strings
            if ~isempty(digits)
                row_cell{1} = digits(1); % Assign the first digit
                if numel(digits) >= 2
                    row_cell{3} = digits(2); % Assign the second digit
                end
            end
            if ~isempty(letters)
                row_cell{2} = letters{1}; % Assign the first letter
                if numel(letters) >= 2
                    row_cell{4} = letters{2}; % Assign the second letter
                end
            end
        end
        trialinfo{itrial}.digits = row_cell;

    end

    data_tmp.trialinfo = trialinfo;

    %     %% take only correct trials
    %
    %     trlinfo = cell2mat(data_tmp.trialinfo);
    %
    %     idx = [trlinfo.dimensions] == 3;
    %
    %
    % %     idx = [trlinfo.accuracy]==1;
    %
    %     cfg         = [];
    %     cfg.trials  = idx;
    %     data_tmp        = ft_selectdata(cfg,data_tmp);

    trlinfo = cell2mat(data_tmp.trialinfo);

    %% Do Multivariate noise normalisation

    if settings.noise_normalise == 1

        [nTrials, nChannels, nTimePoints] = size(data_tmp.trial);
        reshaped_data = reshape(permute(data_tmp.trial, [2, 1, 3]), nChannels, []);

        P_shrink = cov1Para(reshaped_data');

        [V, D] = eig(P_shrink);
        P_inv_sqrt = V * diag(1./sqrt(diag(D))) * V';

        for iTrial = 1:nTrials

            data_tmp.trial(iTrial, :, :) = P_inv_sqrt * squeeze(data_tmp.trial(iTrial, :, :));

        end

        reshaped_data = [];

    end

    %% cocktail blank removal

    if settings.cocktail == 1

        mean_pattern = mean(data_tmp.trial, 1);

        data_tmp.trial = bsxfun(@minus, data_tmp.trial, mean_pattern);

    end


    if ~isempty(settings.bs_period)

        % training data
        bl_idx                  = nearest(data_tmp.time,settings.bs_period(1)):nearest(data_tmp.time,settings.bs_period(2));
        bldat                   = mean(data_tmp.trial(:,:,bl_idx),3);
        blmat                   = repmat(bldat,[1 1 size(data_tmp.trial,3)]);
        data_tmp.trial          = data_tmp.trial - blmat;

    end


    %% Optional Zscore data
    if settings.z_score == 1

        data_tmp.trial = zscore(data_tmp.trial)

    end

    % only correct trials
    trlinfo_all = cell2mat(data_tmp.trialinfo);
    
    idx_accuracy = logical([trlinfo_all.accuracy]);

    % only incorrect
%     idx_accuracy = idx_accuracy==0;

    cfg         = [];
    cfg.trials  = idx_accuracy;
    data_tmp    = ft_selectdata(cfg, data_tmp);


    fsample = 1/(data_tmp.time(2)-data_tmp.time(1));

    tfr_cfg             = [];
    tfr_cfg.output      = 'pow';
    tfr_cfg.method      = 'wavelet';
    tfr_cfg.taper       = 'hanning';
    tfr_cfg.foi         = settings.FOI;
    tfr_cfg.pad         = 'nextpow2';
    tfr_cfg.width       = settings.cycles;
    tfr_cfg.keeptrials  = 'yes';
    tfr_cfg.polyremoval = 1;
    tfr_cfg.toi         = [-1:(1/fsample)*3:4];
    data                = ft_freqanalysis(tfr_cfg,data_tmp);

    cfg                 = [];
    cfg.baseline        = [-.5 -.1];
    cfg.baselinetype    = 'relchange';
    data                = ft_freqbaseline(cfg,data);


    squared_power   = data.powspctrm.^2;
    log_power       = log(squared_power);

    theta_idx       = find(data.freq >= settings.theta(1) & data.freq <= settings.theta(end));
    alphabeta_idx   = find(data.freq >= settings.alphabeta(1) & data.freq <= settings.alphabeta(end));
    gamma_idx       = find(data.freq >= settings.gamma(1) & data.freq <= settings.gamma(end));

    TOI_idx = nearest(data.time,-1):nearest(data.time,4);

    % Average across frequency bands and z-score
    z_theta     = squeeze(nanmean(zscore(log_power(:,:,theta_idx,TOI_idx), [],4),3));
    z_alphabeta = squeeze(nanmean(zscore(log_power(:,:,alphabeta_idx,TOI_idx), [],4),3));
    z_gamma     = squeeze(nanmean(zscore(log_power(:,:,gamma_idx,TOI_idx), [],4),3));

    z_theta     = reshape(z_theta,[1, size(z_theta)]);
    z_alphabeta = reshape(z_alphabeta,[1, size(z_alphabeta)]);
    z_gamma     = reshape(z_gamma,[1, size(z_gamma)]);

    data.trial = squeeze(mean(cat(1, z_theta,z_alphabeta, z_gamma)));
    %         data_tmp.trial = squeeze(z_alphabeta);
    data.time  = data.time(TOI_idx);

    z_theta         = [];
    z_alphabeta     = [];
    z_gamma         = [];
    log_power       = [];
    squared_power   = [];


    data = rmfield(data,'powspctrm');

    data_tmp = data;

    %%
    %% --------- GET TRIAL INFO ---------

   

    trlinfo_all = cell2mat(data_tmp.trialinfo);

res_geom = run_parallelism_rsa(data_tmp, ...
    'TimeWindow',        [0 2], ...          % late/second-stim window
    'WhichTrials',       '2D', ...
    'EarlyTrialsMax',    [], ...
    'LateTrialsMin',     1, ...
    'LateTrialsMax',     8, ...
    'UseAllLevels',      false, ...             % <-- include all 5 levels (1..5)
    'AttendedSource',    'digits', ...         % use trialinfo.digits to find attended axes
    'StrictAttention',   true, ...             % only use truly attended axes
    'KFolds',            4, ...
    'RunIDField',        'context_id', ...
    'MinTrialsPerLoc',   2, ...
    'Permutations',      1000, ...
    'Verbose',           false);


[geom_sum, Trow] = summarize_geom(res_geom.att_1_vs_att_2, settings.subjects{isubject}, 'att_1_vs_att_2');


res_geom_late = run_parallelism_rsa(data_tmp, ...
    'TimeWindow',        [2.5 4], ...          % late/second-stim window
    'WhichTrials',       '2D', ...
    'EarlyTrialsMax',    [], ...
    'LateTrialsMin',     1, ...
    'LateTrialsMax',     8, ...
    'UseAllLevels',      false, ...             % <-- include all 5 levels (1..5)
    'AttendedSource',    'digits', ...         % use trialinfo.digits to find attended axes
    'StrictAttention',   true, ...             % only use truly attended axes
    'KFolds',            4, ...
    'RunIDField',        'context_id', ...
    'MinTrialsPerLoc',   2, ...
    'Permutations',      1000, ...
    'Verbose',           false);


[geom_sum_late, Trow_late] = summarize_geom(res_geom_late.att_1_vs_att_2, settings.subjects{isubject}, 'att_1_vs_att_2');



% Save everything + summary into perf
perf{isubject}.res_geom_early      = res_geom;     % full per-contrast fields inside
perf{isubject}.geom_summary_early  = geom_sum;     % compact struct for quick access
perf{isubject}.geom_table_early    = Trow;         % 1-row table for group aggregation
perf{isubject}.res_geom_late       = res_geom_late;     % full per-contrast fields inside
perf{isubject}.geom_summary_late   = geom_sum_late;     % compact struct for quick access
perf{isubject}.geom_table_late     = Trow_late;         % 1-row table for group aggregation



end

delete(gcp);

return
%%
% ---- collect subjects that exist ----
keep = ~cellfun(@isempty, perf);
P    = perf(keep);

% ---- helper: average two 1-row tables with matching vars ----
avg_tables = @(Ta,Tb) ...
    varfun(@(x,y) mean([x y],2,'omitnan'), ...
           table2array(Ta), table2array(Tb));  % internal; we’ll wrap properly below

% columns you want to average (must exist in both tables)
metric_vars = {'PS_mean','AxisSep','Ortho','ParTL','ParTR','ParBest'};

Trows = cell(numel(P),1);
for i = 1:numel(P)
    Te = P{i}.geom_table_early;   % 1-row table
    Tl = P{i}.geom_table_late;    % 1-row table

    % start from early (or late) row as a template for meta columns
    if ~isempty(Te)
        T0 = Te(1,:); 
    else
        T0 = Tl(1,:);
    end

    % average only the metric columns (NaN-safe)
    for v = 1:numel(metric_vars)
        vn = metric_vars{v};
        ve = []; vl = [];
        if ismember(vn, Te.Properties.VariableNames), ve = Te.(vn); end
        if ismember(vn, Tl.Properties.VariableNames), vl = Tl.(vn); end
        T0.(vn) = mean([ve, vl], 2, 'omitnan');
    end

    % mark the contrast (assumed same for early/late)
    T0.contrast = string('att_1_vs_att_2');
    Trows{i} = T0;
end

% stack: per-subject, averaged across windows
T_group = vertcat(Trows{:});


G = groupsummary(T_group, 'contrast', 'mean', metric_vars);

barvals = [G.mean_AxisSep, G.mean_Ortho, G.mean_ParBest];

figure('Color','w');
bar(barvals, 'FaceColor', [0.4 0.8 0.8]); hold on;
n = height(T_group);
se = [std(T_group.AxisSep,'omitnan')/sqrt(n), ...
      std(T_group.Ortho,  'omitnan')/sqrt(n), ...
      std(T_group.ParBest,'omitnan')/sqrt(n)];
errorbar(1:3, barvals, se, 'k','LineStyle','none','LineWidth',1);
set(gca,'XTick',1:3,'XTickLabel',{'axis separation','orthogonal','parallel'});
ylabel('Regression coefficient');
title('Group-level geometry (early+late averaged)');
box off;


[~,p_axis,~,d_AxisSep] = ttest(T_group.AxisSep, 0);
[~,p_ortho,~,d_Ortho] = ttest(T_group.Ortho, 0);
[~,p_par,~,d_ParBest]   = ttest(T_group.ParBest, 0);

p_axis, p_ortho, p_par


%% plot mds

contrast_name = 'att_1_vs_att_2';
keep = ~cellfun(@isempty, perf);

% stack model-aligned coords
Xcell = cellfun(@(p) p.res_geom_late.(contrast_name).MDS.coords_model, ...
                perf(keep), 'UniformOutput', false);
X3 = cat(3, Xcell{:});

Xm  = mean(X3, 3);
Xs  = std(X3,  0, 3) ./ sqrt(size(X3,3));

labels   = perf{find(keep,1)}.res_geom_late.(contrast_name).MDS.labels;
whichset = perf{find(keep,1)}.res_geom_late.(contrast_name).MDS.whichset;

A = Xm(whichset==1,:); Sa = Xs(whichset==1,:);
B = Xm(whichset==2,:); Sb = Xs(whichset==2,:);


figure('Color','w'); hold on
% --- Main lines ---
plot(A(:,1),A(:,2), '-o', 'Color',[0 0.45 0.74], 'LineWidth',2, 'MarkerFaceColor',[0 0.45 0.74]);
plot(B(:,1),B(:,2), '-s', 'Color',[0.85 0.33 0.10], 'LineWidth',2, 'MarkerFaceColor',[0.85 0.33 0.10]);
% --- Error bars (SEM crosses) ---
for k = 1:size(A,1)
line([A(k,1)-Sa(k,1), A(k,1)+Sa(k,1)], [A(k,2), A(k,2)], 'Color',[0 0 0 0.25]);
line([A(k,1), A(k,1)], [A(k,2)-Sa(k,2), A(k,2)+Sa(k,2)], 'Color',[0 0 0 0.25]);
end
for k = 1:size(B,1)
line([B(k,1)-Sb(k,1), B(k,1)+Sb(k,1)], [B(k,2), B(k,2)], 'Color',[0 0 0 0.25]);
line([B(k,1), B(k,1)], [B(k,2)-Sb(k,2), B(k,2)+Sb(k,2)], 'Color',[0 0 0 0.25]);
end
% --- Labels ---
text(A(:,1)-.005,A(:,2)-.01, string(labels(whichset==1)), "FontSize", 18);
text(B(:,1)+.005,B(:,2), string(labels(whichset==2)), "FontSize", 18);

axis equal; grid on; box on
xlabel('MDS dim 1'); ylabel('MDS dim 2');
title('Group MDS — att1 vs att2');
legend({'att1','att2'}, 'Location','best');
set(gca,'LineWidth',1.2,'FontSize',12);



%% MDS on raw (aligned on first subject)

% A) Group plot using RAW coords (no orthogonal template bias)
contrast = 'att_1_vs_att_2';
keep = ~cellfun(@isempty, perf);

X_all = cellfun(@(p) p.res_geom_late.(contrast).MDS.coords_raw, perf(keep), 'uni', 0);
L_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.labels;
G_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.whichset;

% Align everyone to the FIRST subject only (keeps non-orthogonality visible)
Xref = X_all{1};
X_aligned = zeros(size(Xref,1),2,sum(keep));
k = 0;
% for s = find(keep)
%     k = k+1;
%     [~,Z] = procrustes(Xref, X_all{k}, 'Scaling', true, 'Reflection', true);
%     X_aligned(:,:,k) = Z;
% end

for s = find(keep)
    k = k+1;
    X_aligned(:,:,k) = X_all{k};
end

Xm = mean(X_aligned, 3);
Sa = std(X_aligned,0,3)./sqrt(size(X_aligned,3));

A = Xm(G_all==1,:); SaA = Sa(G_all==1,:);
B = Xm(G_all==2,:); SaB = Sa(G_all==2,:);
LA = L_all(G_all==1); LB = L_all(G_all==2);

figure('Color','w'); hold on
plot(A(:,1),A(:,2),'-o','LineWidth',2); text(A(:,1),A(:,2),string(LA));
plot(B(:,1),B(:,2),'-s','LineWidth',2); text(B(:,1),B(:,2),string(LB));
% SEM crosses
for i=1:size(A,1)
    line([A(i,1)-SaA(i,1),A(i,1)+SaA(i,1)],[A(i,2),A(i,2)],'Color',[0 0 0 0.25]);
    line([A(i,1),A(i,1)],[A(i,2)-SaA(i,2),A(i,2)+SaA(i,2)],'Color',[0 0 0 0.25]);
end
for i=1:size(B,1)
    line([B(i,1)-SaB(i,1),B(i,1)+SaB(i,1)],[B(i,2),B(i,2)],'Color',[0 0 0 0.25]);
    line([B(i,1),B(i,1)],[B(i,2)-SaB(i,2),B(i,2)+SaB(i,2)],'Color',[0 0 0 0.25]);
end
axis equal; grid on; box off; xlabel('MDS dim 1'); ylabel('MDS dim 2');
title('Group MDS (aligned to subject 1, RAW coords)');
legend({'att1','att2'}); hold off



%% MDS - Procrustes is to the data-driven group mean, not an orthogonal template

% Inputs you already have:
% X_all : 1×Nsubj cell, each [Npts × 2] raw MDS coords (subject-level, unaligned)
% L_all : Npts×1 cellstr of labels (shared across subjects)
% G_all : Npts×1 vector indicating axis/group membership (e.g., 1 for att1, 2 for att2)

contrast = 'att_1_vs_att_2';
keep = ~cellfun(@isempty, perf);
X_all = cellfun(@(p) p.res_geom_late.(contrast).MDS.coords_raw, perf(keep), 'uni', 0);
L_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.labels;
G_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.whichset;

% ----------------- Pack & basic checks -----------------
S = numel(X_all);
assert(S>1, 'Need at least 2 subjects');
N = size(X_all{1},1);
D = size(X_all{1},2);
assert(D==2, 'This script expects a 2D MDS');

for s = 1:S
    assert( all(size(X_all{s})==[N D]), 'All subjects must share point count and be 2D');
end

X = zeros(N,D,S);
for s = 1:S
    X(:,:,s) = X_all{s};
end

% Center + scale (unit Frobenius norm) each subject to remove trivial differences
for s = 1:S
    X(:,:,s) = X(:,:,s) - mean(X(:,:,s),1);                 % center
    X(:,:,s) = X(:,:,s) ./ sqrt(sum(X(:,:,s).^2,'all'));    % scale
end

% ----------------- Generalized Procrustes Analysis (data-driven) -----------------
% Iteratively align each subject to the current template mean, update mean, repeat.
template = mean(X(:,:,:),3);                                        % initialize with subj 1
template = template - mean(template,1);
template = template ./ sqrt(sum(template.^2,'all'));

Z = zeros(N,D,S);                                           % aligned coords per subject
tol = 1e-7; maxIter = 1000; prev_change = Inf;

for iter = 1:maxIter
    % Align all subjects to current template
    for s = 1:S
        [~, Z(:,:,s)] = procrustes(template, X(:,:,s), 'Scaling', true, 'Reflection', true);
    end
    % New mean (data-driven)
    new_mean = mean(Z,3);
    new_mean = new_mean - mean(new_mean,1);
    new_mean = new_mean ./ sqrt(sum(new_mean.^2,'all'));

    change = norm(new_mean - template, 'fro');
    template = new_mean;

    if abs(prev_change - change) < tol, break; end
    prev_change = change;
end

GPA_mean = template;   % final data-driven group mean (N×2)
Z_aligned = Z;         % N×2×S, subjects aligned to GPA mean

% ----------------- 95% CI ellipses for the MEAN (per point) -----------------
% Covariance of the mean = Cov(across-subject coords) / S
% Confidence ellipse scaling uses chi2(2) at 95%.
chi2val = 5.991;  % 95% quantile for df=2

ellipses = cell(N,1);
for i = 1:N
    Xi = squeeze(Z_aligned(i,:,:))';      % S×2 (subjects × [x y])
    C  = cov(Xi);                          % 2×2 covariance across subjects
    Cmean = C / S;                         % covariance of the sample mean
    [V,Dlam] = eig(Cmean);
    t = linspace(0, 2*pi, 200);
    circ = [cos(t); sin(t)];
    E = (V * sqrtm(chi2val * Dlam)) * circ;     % 2×200
    ellipses{i} = (E' + GPA_mean(i,:));         % 200×2, centered at mean
end

% ----------------- Optional: subject “spaghetti” overlays (very light) -----------------
show_spaghetti = true;  % set false to disable
alpha_spag = 0.05;

% Determine the order within each axis for polylines. If your labels encode level order,
% you can sort within group by that numeric level instead. Here we keep existing order.
grp = unique(G_all(:))';
grp = grp(~isnan(grp));
grp(grp==0) = [];  % if 0 exists as "unassigned", drop

% ----------------- Plot -----------------
figure('Color','w'); hold on;

% Colors for groups (avoid specifying exact colors if you plan to re-style later)
% Here: two groups -> use MATLAB defaults
cmap = [0.1 0.45 0.8; 0.9 0.35 0.2]; % blue/red

msize = 50;

% Spaghetti polylines per subject
if show_spaghetti
    for s = 1:S
        for g = grp
            idx = find(G_all==g);
            
            plot(Z_aligned(idx,1,s), Z_aligned(idx,2,s), '-', 'Color', [cmap(g, :) alpha_spag], 'LineWidth', 0.75);
        end
    end
end

% 95% CI ellipses (mean)
for i = 1:N
    e = ellipses{i};
    fill(e(:,1), e(:,2), [0.85 0.85 0.85], 'EdgeColor','none','FaceAlpha',0.3);
    plot(e(:,1), e(:,2), 'Color', [0 0 0 0.35], 'LineWidth', 1);

end

% Group-mean points and polylines
for g = grp
    idx = find(G_all==g);
    plot(GPA_mean(idx,1), GPA_mean(idx,2), '-', 'Color', cmap(g,:), 'LineWidth', 2.25);   % connect along axis g
    scatter(GPA_mean(idx,1), GPA_mean(idx,2), msize, 'MarkerFaceColor', cmap(g,:), 'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
end

% Label points
for i = 1:N
    text(GPA_mean(i,1), GPA_mean(i,2), ['  ' char(L_all(i))], 'FontSize', 9, 'Color', [0 0 0], 'Interpreter','none');
end

axis equal; axis tight; box off;
set(gca, 'XColor','k','YColor','k'); xlabel('Dim 1'); ylabel('Dim 2');
title('GPA-aligned group MDS (data-driven mean)');

% Minimal scale bar (optional)
% line(get(gca,'XLim'), [0 0], 'Color', [0 0 0 0.05]);
% line([0 0], get(gca,'YLim'), 'Color', [0 0 0 0.05]);

%% ----------------- Reporting suggestions (caption) -----------------
% - “Shown are 2D MDS embeddings computed per participant and aligned via
%   generalized Procrustes analysis to a data-driven group mean (no model alignment).
%   Ellipses indicate 95% CIs of the group mean (across-subject covariance / S).
%   Statistical tests of orthogonality/parallelism were conducted on RSA/PS, not on the MDS.”


%% MDS from group average RDM instead

contrast = 'att_1_vs_att_2';
L_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.labels;
G_all = perf{find(keep,1)}.res_geom_late.(contrast).MDS.whichset;

% gather RDMs of identical size
Rs   = {};
labs = [];
grp  = [];
for i = 1:numel(perf)
    if isempty(perf{i}), continue; end
    try
        R = perf{i}.res_geom_early.(contrast).RDM.neural_01_norm;
%         R = R+abs(min(R(:)));
% 
%          n = size(R,1);
%     mask = eye(n);                        % logical mask for off-diagonal entries
% 
%     R(eye(n) == 1) = 0;                   % ensure diagonal is exactly zero


        n = size(R,1);
        Rs{end+1} = R; %#ok<AGROW>
        if isempty(labs)
            labs = L_all;
            grp  = G_all;
        end
    catch
        % skip subjects missing this contrast/RDM
    end
end

% ensure all RDMs same size
nList = cellfun(@(x) size(x,1), Rs);
modeN = mode(nList);
keep  = nList==modeN;
Rs    = Rs(keep);

grp = perf{find(keep,1)}.res_geom_late.(contrast).MDS.whichset;

% group-average (already 0–1 per subject)
Rgroup = mean(cat(3, Rs{:}), 3, 'omitnan');

% classical MDS (2D or 3D as you like)
[Y, evals] = cmdscale(Rgroup, 3);

% quick plot
A = Y(grp==1,:); 
B = Y(grp==2,:);
LA = labs(grp==1); 
LB = labs(grp==2);

figure('Color','w'); hold on
plot3(A(:,1),A(:,2), A(:,3),'-o','LineWidth',2);
plot3(B(:,1),B(:,2), B(:,3),'-s','LineWidth',2);



text(A(:,1),A(:,2),string(LA), 'VerticalAlignment','bottom','HorizontalAlignment','left');
text(B(:,1),B(:,2),string(LB), 'VerticalAlignment','top',   'HorizontalAlignment','right');
axis equal; grid on; box off
xlabel('MDS dim 1'); ylabel('MDS dim 2');
title('Group MDS from group-average RDM (min–max per subject)');
legend({'att1','att2'}); hold off


%% MDS on average RDM

%% ----------- Settings -----------
contrast = 'att_1_vs_att_2';
use_linear_norm = false;   % <<< safer than min–max; set false to keep your 0–1 inputs
view_angle = [-35 18];    % camera angle

% ----------- Gather same-size RDMs -----------
keep_subj = ~cellfun(@isempty, perf);
L_all = perf{find(keep_subj,1)}.res_geom_late.(contrast).MDS.labels;
G_all = perf{find(keep_subj,1)}.res_geom_late.(contrast).MDS.whichset;

Rs = {};
for i = 1:numel(perf)
    if isempty(perf{i}), continue; end
    if ~isfield(perf{i}.res_geom_late.(contrast),'RDM'), continue; end
    if ~isfield(perf{i}.res_geom_late.(contrast).RDM,'neural_01_norm'), continue; end

    R = (perf{i}.res_geom_early.(contrast).RDM.neural_01+perf{i}.res_geom_late.(contrast).RDM.neural_01)/2;   % square (N×N)
    if isempty(R), continue; end

%     R = R+abs(min(R(:)));
% 
%          n = size(R,1);
%     mask = eye(n);                        % logical mask for off-diagonal entries
% 
%     R(eye(n) == 1) = 0;                   % ensure diagonal is exactly zero

    % ensure symmetric with zero diagonal
    n = size(R,1);
    R = (R + R.')/2;
    R(eye(n)==1) = 0;

    if use_linear_norm
        % linear scale by mean off-diagonal (no nonlinear distortion)
        mask = ~eye(n);
        mu = mean(R(mask),'omitnan');
        if mu>0, R = R / mu; end
        R(eye(n)==1) = 0;
    end

    Rs{end+1} = R; %#ok<AGROW>
end

% enforce identical size across subjects
nList = cellfun(@(x) size(x,1), Rs);
modeN = mode(nList);
Rs = Rs(nList==modeN);
if isempty(Rs), error('No RDMs with matching size.'); end
N = modeN;

% group-average RDM
Rgroup = mean(cat(3, Rs{:}), 3, 'omitnan');
Rgroup = (Rgroup + Rgroup.')/2;      % symmetry guard
Rgroup(eye(N)==1) = 0;

% ----------- Classical MDS to 3D -----------
[Y, evals] = cmdscale(Rgroup);       % columns sorted by descending eigenvalue
pos = find(evals>eps*max(evals));
if numel(pos) < 3
    warning('Only %d positive dimensions; plotting available ones.', numel(pos));
end
k = min(3, numel(pos));
Y3 = Y(:,1:k);

% center & scale for display (optional, visualization only)
Y3 = Y3 - mean(Y3,1);
Y3 = Y3 ./ sqrt(sum(Y3.^2,'all'));

% variance explained (nice to report)
var_expl = evals(1:k) ./ sum(max(evals,0));   % fraction of positive-eig variance

% ----------- Prepare groups and ordering -----------
grp = perf{find(keep_subj,1)}.res_geom_late.(contrast).MDS.whichset;   % ensure matches N
labs = perf{find(keep_subj,1)}.res_geom_late.(contrast).MDS.labels;

% try to sort levels within each axis using numeric labels; fallback to as-is
try
    lev_num = cellfun(@str2double, labs); % adapt parser if labels differ
catch
    lev_num = (1:N)';                      % fallback
end

idxA = find(grp==1);
idxB = find(grp==2);
[~,oA] = sort(lev_num(idxA));
[~,oB] = sort(lev_num(idxB));
idxA = idxA(oA);
idxB = idxB(oB);

A = Y3(idxA,:);  LA = labs(idxA);
B = Y3(idxB,:);  LB = labs(idxB);

% ----------- Plot (mean only, 3D) -----------
figure('Color','w'); ax = axes; hold(ax,'on');
cA = [0.10 0.45 0.80];   % blue
cB = [0.90 0.35 0.20];   % red

% lines + markers
plot3(A(:,1),A(:,2),A(:,3), '-','Color',cA,'LineWidth',2.25);
plot3(B(:,1),B(:,2),B(:,3), '-','Color',cB,'LineWidth',2.25);

scatter3(A(:,1),A(:,2),A(:,3), 65, 'MarkerFaceColor',cA,'MarkerEdgeColor','k','LineWidth',0.5);
scatter3(B(:,1),B(:,2),B(:,3), 65, 'MarkerFaceColor',cB,'MarkerEdgeColor','k','LineWidth',0.5);

% labels
for i = 1:numel(idxA)
    text(A(i,1)-.05,A(i,2),A(i,3), string(LA(i)), 'FontSize',10, 'Color','k');
end
for i = 1:numel(idxB)
    text(B(i,1)-.05,B(i,2),B(i,3), string(LA(i)), 'FontSize',10, 'Color','k');
end

axis(ax,'equal'); grid(ax,'on'); box(ax,'on');
xlabel('MDS dim 1'); ylabel('MDS dim 2'); zlabel('MDS dim 3');
view(ax, view_angle);
title(sprintf('Group MDS from group-average RDM (3D) — VarExpl: %.0f%% / %.0f%% / %.0f%%', ...
      100*var_expl(1), 100*var_expl(2), 100*var_expl(3)));
legend({'att1','att2'}, 'Location','northeastoutside','Box','off');
set(ax,'FontSize',11);

% nice export
set(gcf,'PaperPositionMode','auto');
% print(gcf,'-dpdf','-painters','group_mds_3D.pdf');






%%

%% --- Settings
useAllLevels = false;           % true -> levels 1..5 ; false -> {1,2,4,5}
contrast_name = 'att_1_vs_att_2';

% --- Collect valid subjects
keep = ~cellfun(@isempty, perf);
perf_k = perf(keep);

Rlist = {};
lab_list = {};
set_list = {};
Lref = [];            % will hold common level set across subjects

for i = 1:numel(perf_k)
    S = perf_k{i}.res_geom_early;
    S1 = perf_k{i}.res_geom_late;
    if ~isfield(S.(contrast_name).RDM,'neural_01_norm') || isempty(S.(contrast_name).RDM.neural_01_norm), continue; end
    R   = (S.(contrast_name).RDM.neural_01+S1.(contrast_name).RDM.neural_01)/2;            % square (2*nL x 2*nL), already 0..1
%         R = R+abs(min(R(:)));
% 
%          n = size(R,1);
%     mask = eye(n);                        % logical mask for off-diagonal entries
% 
%     R(eye(n) == 1) = 0;                   % ensure diagonal is exactly zero
  
    if useAllLevels
    lab = [1,2,3,4,5,1,2,3,4,5];           % [2*nL x 1], levels; first half att1, second half att2
    wset= [1,1,1,1,1,2,2,2,2,2];         % [2*nL x 1], 1=att1, 2=att2
    else
    lab = [1,2,3,4,1,2,3,4];           % [2*nL x 1], levels; first half att1, second half att2
    wset= [1,1,1,1,2,2,2,2];         % [2*nL x 1], 1=att1, 2=att2
    end

    if isempty(R) || isempty(lab) || isempty(wset), continue; end
    if size(R,1) ~= numel(lab) || size(R,1) ~= numel(wset), continue; end

    n = numel(lab);  nL = n/2;
    la1 = lab(1:nL); la2 = lab(nL+1:end);
    Lsub = intersect(la1, la2, 'stable');  % keep levels present on both axes for this subject

    if isempty(Lref)
        Lref = Lsub;
    else
        Lref = intersect(Lref, Lsub, 'stable');
    end

    Rlist{end+1}   = R;    
    lab_list{end+1}= lab;  
    set_list{end+1}= wset; 
end

if isempty(Rlist), error('No usable subject RDMs found.'); end
if numel(Lref) < 3, error('Fewer than 3 common levels across subjects.'); end
fprintf('Including %d subjects; common levels = [%s]\n', numel(Rlist), num2str(Lref(:)'));

% --- Reorder each subject to the common level order [att1(Lref); att2(Lref)]
Re = [];   % rows = subjects, columns = vectorized upper triangle
for i = 1:numel(Rlist)
    R  = Rlist{i};
    lb = lab_list{i};
    n  = numel(lb); nL = n/2;
    la1 = lb(1:nL); la2 = lb(nL+1:end);

    [~, ia1] = ismember(Lref, la1);
    [~, ia2] = ismember(Lref, la2);

    keep_rows = [ia1; nL + ia2];            % att1 first, then att2
    Rr = R(keep_rows, keep_rows);           % reorder rows/cols

    Re = [Re; squareform(Rr, 'tovector')]; 
end

% --- Group-average RDM
r_mean = mean(Re, 1, 'omitnan');
Rgroup = squareform(r_mean, 'tomatrix');    % size = 2*nC x 2*nC, nC = numel(Lref)
nC = numel(Lref);

% --- MDS (classical)
[Y, evals] = cmdscale(Rgroup, 2); 

% --- Build orthogonal template in the same item order
if useAllLevels
    % 1..5 -> [-2 -1 0 1 2]
    mapL = containers.Map(num2cell(1:5), num2cell([-2 -1 0 1 2]));
else
    % {1,2,4,5} -> [-2 -1 1 2]
    mapL = containers.Map({1,2,4,5}, {-2,-1,1,2});
end
pc = arrayfun(@(lv) mapL(lv), Lref(:));     % column positions for levels

Tcoords = [ [pc, zeros(nC,1)]; [zeros(nC,1), pc] ];   % [att1; att2] orthogonal grid

%--- Procrustes-align group MDS to template (normalize pose/scale/handedness)
[~, Y_aligned] = procrustes(Tcoords, Y, 'Scaling', true, 'Reflection', true);

% --- Split and plot
A = Y_aligned(1:nC, :);       % att1 path
B = Y_aligned(nC+1:end, :);   % att2 path

figure('Color','w','Name',['Group MDS (aligned) — ' strrep(contrast_name,'_','\_')]); hold on
plot(A(:,1), A(:,2), '-o', 'LineWidth', 2);
plot(B(:,1), B(:,2), '-s', 'LineWidth', 2);
text(A(:,1), A(:,2), string(Lref), 'VerticalAlignment','bottom', 'HorizontalAlignment','right');
text(B(:,1), B(:,2), string(Lref), 'VerticalAlignment','top',    'HorizontalAlignment','left');
axis equal; grid on; box off
xlabel('MDS dim 1'); ylabel('MDS dim 2');
title(['Group MDS (aligned) — ' strrep(contrast_name,'_','\_')]);
legend({'att1','att2'}, 'Location','best');
hold off




%% test conguency


%% --- Settings
useAllLevels = true;           % true -> levels 1..5 ; false -> {1,2,4,5}
contrast_name = 'att_1_vs_att_2';

% --- Collect valid subjects
keep = ~cellfun(@isempty, perf);
perf_k = perf(keep);

Rlist = {};
lab_list = {};
set_list = {};
Lref = [];            % will hold common level set across subjects

for i = 1:numel(perf_k)
   S = perf_k{i}.res_geom_early;
    S1 = perf_k{i}.res_geom_late;
    if ~isfield(S.(contrast_name).RDM,'neural_01_norm') || isempty(S.(contrast_name).RDM.neural_01_norm), continue; end
    R   = (S.(contrast_name).RDM.neural_01+S1.(contrast_name).RDM.neural_01)/2;            % square (2*nL x 2*nL), already 0..1
%         R = R+abs(min(R(:)));
% 
%          n = size(R,1);
%     mask = eye(n);                        % logical mask for off-diagonal entries
% 
%     R(eye(n) == 1) = 0;                   % ensure diagonal is exactly zero
  
    if useAllLevels
    lab = [1,2,3,4,5,1,2,3,4,5];           % [2*nL x 1], levels; first half att1, second half att2
    wset= [1,1,1,1,1,2,2,2,2,2];         % [2*nL x 1], 1=att1, 2=att2
    else
    lab = [1,2,3,4,1,2,3,4];           % [2*nL x 1], levels; first half att1, second half att2
    wset= [1,1,1,1,2,2,2,2];         % [2*nL x 1], 1=att1, 2=att2
    end

    if isempty(R) || isempty(lab) || isempty(wset), continue; end
    if size(R,1) ~= numel(lab) || size(R,1) ~= numel(wset), continue; end

    n = numel(lab);  nL = n/2;
    la1 = lab(1:nL); la2 = lab(nL+1:end);
    Lsub = intersect(la1, la2, 'stable');  % keep levels present on both axes for this subject

    if isempty(Lref)
        Lref = Lsub;
    else
        Lref = intersect(Lref, Lsub, 'stable');
    end

    Rlist{end+1}   = R;    
    lab_list{end+1}= lab;  
    set_list{end+1}= wset; 
end

if isempty(Rlist), error('No usable subject RDMs found.'); end
if numel(Lref) < 3, error('Fewer than 3 common levels across subjects.'); end
fprintf('Including %d subjects; common levels = [%s]\n', numel(Rlist), num2str(Lref(:)'));

% --- Reorder each subject to the common level order [att1(Lref); att2(Lref)]
Re = [];   % rows = subjects, columns = vectorized upper triangle
for i = 1:numel(Rlist)
    R  = Rlist{i};
    lb = lab_list{i};
    n  = numel(lb); nL = n/2;
    la1 = lb(1:nL); la2 = lb(nL+1:end);

    [~, ia1] = ismember(Lref, la1);
    [~, ia2] = ismember(Lref, la2);

    keep_rows = [ia1; nL + ia2];            % att1 first, then att2
    Rr = R(keep_rows, keep_rows);           % reorder rows/cols

    Re = [Re; squareform(Rr, 'tovector')]; 
end


congruence_data_model = [];
congruence_data_data = [];
for i = 1:numel(Rlist)
    for j = 1:numel(Rlist)
% --- Group-average RDM
r_mean = Re(i,:);
r_mean_1 = Re(j,:);
Rgroup = squareform(r_mean, 'tomatrix');    % size = 2*nC x 2*nC, nC = numel(Lref)
Rgroup_1 = squareform(r_mean_1, 'tomatrix');    % size = 2*nC x 2*nC, nC = numel(Lref)
nC = numel(Lref);

% --- MDS (classical)
[Y, evals] = cmdscale(Rgroup, 3); 
[Y_1, evals_1] = cmdscale(Rgroup_1, 3); 

% --- Build orthogonal template in the same item order
if useAllLevels
    % 1..5 -> [-2 -1 0 1 2]
    mapL = containers.Map(num2cell(1:5), num2cell([-2 -1 0 1 2]));
else
    % {1,2,4,5} -> [-2 -1 1 2]
    mapL = containers.Map({1,2,4,5}, {-2,-1,1,2});
end
pc = arrayfun(@(lv) mapL(lv), Lref(:));     % column positions for levels

T_att1 = [pc,           zeros(numel(pc),1), zeros(numel(pc),1)];
T_att2 = [zeros(numel(pc),1), pc,           zeros(numel(pc),1)];
Tcoords3 = [T_att1; T_att2];                % (2*nC)×3

% --- Procrustes-align group MDS to template (rotation/reflection/scale only)

[d_model, Y_aligned, tform] = procrustes(Tcoords3, Y, 'Scaling', true, 'Reflection', true);
[d_model_1, Y_aligned, tform] = procrustes(Y, Y_1, 'Scaling', true, 'Reflection', true);

congruence_data_model(i,:) = d_model;
congruence_data_data(i,j) = d_model_1;
    end

end


mean(congruence_data_model)


n = size(congruence_data_data,1);
mask = eye(n);                        % logical mask for off-diagonal entries

congruence_data_data(eye(n) == 1) = 0;                   % ensure diagonal is exactly zero
