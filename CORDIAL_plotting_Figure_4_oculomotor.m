%%

clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';

% 34, 40, 56 doesn't work
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};

settings.phases_beh         = {'localiser 1','dim learning','reward learning', 'serial reversal learning', 'localiser 2'};
settings.phases_beh_alt     = {'localiser1','dim_learning','reward_learning', 'ser_rev_learning', 'localiser2'};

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

settings.accuracy  = 0; % 0 = all trials, 1 =  only correct trials
settings.phases_eye         = {'loc1','dim','rew', 'rev', 'loc2'};
settings.phases_beh         = {'localiser 1','dim learning','reward learning', 'serial reversal learning', 'localiser 2'};
settings.phases_beh_alt     = {'localiser1','dim_learning','reward_learning', 'ser_rev_learning', 'localiser2'};
settings.dim_dimensions     = {'wheels', 'rear wing', 'window'};
settings.time_to_incl       = [1500, 3000, 4000, 4000, 1500];


settings.TOI                    = [-1 4]; % time around onset
settings.fsample                = 250;
settings.timesteps              = (1/settings.fsample)*5; % for TFR
settings.FOI                    = [2:1:20];


settings.frontal_channel = {'MEG0522+0523','MEG0812+0813', 'MEG0912+0913','MEG0512+0513','MEG0922+0923'...
    , 'MEG0532+0533','MEG0822+0823', 'MEG0942+0943'...
    ,'MEG0312+0313', 'MEG0542+0543', 'MEG0612+0613', 'MEG1012+1013', 'MEG1022+1023', 'MEG0932+0933','MEG1212+1213'...
    ,'MEG0122+0123','MEG0342+0343', 'MEG0322+0323','MEG0332+0333','MEG0642+0643','MEG0622+0623','MEG1032+1033','MEG1242+1243','MEG1232+1233','MEG1222+1223','MEG1412+1413'...
    'MEG0112+0113','MEG0132+0133','MEG0212+0213','MEG0222+0223','MEG0412+0413','MEG0422+0423','MEG0632+0633','MEG1042+1043','MEG1112+1113','MEG1122+1123','MEG1312+1313','MEG1322+1323','MEG1442+1443'...
    'MEG0142+0143','MEG1512+1513','MEG0242+0243','MEG0232+0233','MEG0442+0443','MEG0432+0433','MEG0712+0713','MEG0722+0723','MEG1142+1143','MEG1132+1133','MEG1342+1343','MEG1332+1333','MEG2612+2613','MEG1432+1433'};




load eye_tracking_data_all_dims_all_trials

main_result = eye_tracking_data_all_dims_all_trials;


load perf_HSI_action_all

HSI = [];

for isubject = 1:length(perf_HSI)

     HSI.prediction_accuracy(isubject,:) = mean(perf_HSI{isubject}.predicted_button_presses == perf_HSI{isubject}.data.button_press);
     HSI.bic(isubject,:)         = perf_HSI{isubject}.bic;

end

%% absolute number fixated per trial within a context

figure('units','normalized','outerposition',[0 0 1 1]);

h2 = subplot('Position', [.13, .78, .18, .14]);


TOI = linspace(-1,4,size(main_result{1, 1}.posX,2));

timeaxis = TOI;


TOI = [nearest(timeaxis, 2.5):nearest(timeaxis, 4)];

n_dims_fixated_all_1D = [];
n_dims_fixated_all_2D = [];

for isubject = 1:length(settings.subjects)

    % -------- 1D trials -------- %
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    n_dims_fixated_1D = nan(8,1);

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI)), 2);
        unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI)), 2);
        unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI)), 2);

        n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
        n_dims_fixated_1D(ichar) = mean(n_fixated);
    end

    % -------- 2D trials -------- %
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    n_dims_fixated_2D = nan(8,1);

for ichar = 1:8

    % ----- First reward structure -----
    idx_1 = [trl_info_2_1.trial_nu_within_char] == ichar;

    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI)), 2);       % attended dim 1
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI)), 2);     % irrelevant dim 1
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI)), 2);     % irrelevant dim 2

    n_fixated_1 = a1 + u1 + u2;

    % ----- Second reward structure -----
    idx_2 = [trl_info_2_2.trial_nu_within_char] == ichar;

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI)), 2);       % attended dim 2
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI)), 2);     % irrelevant dim 1
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI)), 2);     % irrelevant dim 2

    n_fixated_2 = a2 + u3 + u4;

    % Combine all trial-wise fixations across the two conditions
    n_fixated_all = [n_fixated_1; n_fixated_2];

    % Average number of dimensions fixated at this trial position
    n_dims_fixated_2D(ichar) = mean(n_fixated_all);
end


    % Store results
    n_dims_fixated_all_1D(isubject,:) = n_dims_fixated_1D;
    n_dims_fixated_all_2D(isubject,:) = n_dims_fixated_2D;
end

late_all  = (n_dims_fixated_all_1D  + n_dims_fixated_all_2D) ./ 2;

% 
% 
% mean_1D = nanmean(n_dims_fixated_all_1D, 1);
% sem_1D = nanstd(n_dims_fixated_all_1D, 0, 1) / sqrt(size(n_dims_fixated_all_1D, 1));
% 
% % 2D
% mean_2D = nanmean(n_dims_fixated_all_2D, 1);
% sem_2D = nanstd(n_dims_fixated_all_2D, 0, 1) / sqrt(size(n_dims_fixated_all_2D, 1));
% 
% figure; hold on;
% shadedErrorBar(1:8, mean_1D, sem_1D, 'k');
% shadedErrorBar(1:8, mean_2D, sem_2D, 'k');
% xlabel('Trial within Context');
% ylabel('Avg. Number of Dimensions Fixated');
% title('Selective Attention Across Trials');
% ylim([1 3]);

timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));

TOI = [nearest(timeaxis, 0):nearest(timeaxis, 2), nearest(timeaxis, 2.5):nearest(timeaxis, 4)];

TOI = [nearest(timeaxis, 0):nearest(timeaxis, 2)];




n_dims_fixated_all_1D = [];
n_dims_fixated_all_2D = [];

for isubject = 1:length(settings.subjects)

    % -------- 1D trials -------- %
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    n_dims_fixated_1D = nan(8,1);

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI)), 2);
        unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI)), 2);
        unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI)), 2);

        n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
        n_dims_fixated_1D(ichar) = mean(n_fixated);
    end

    % -------- 2D trials -------- %
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    n_dims_fixated_2D = nan(8,1);

for ichar = 1:8

    % ----- First reward structure -----
    idx_1 = [trl_info_2_1.trial_nu_within_char] == ichar;

    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI)), 2);       % attended dim 1
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI)), 2);     % irrelevant dim 1
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI)), 2);     % irrelevant dim 2

    n_fixated_1 = a1 + u1 + u2;

    % ----- Second reward structure -----
    idx_2 = [trl_info_2_2.trial_nu_within_char] == ichar;

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI)), 2);       % attended dim 2
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI)), 2);     % irrelevant dim 1
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI)), 2);     % irrelevant dim 2

    n_fixated_2 = a2 + u3 + u4;

    % Combine all trial-wise fixations across the two conditions
    n_fixated_all = [n_fixated_1; n_fixated_2];

    % Average number of dimensions fixated at this trial position
    n_dims_fixated_2D(ichar) = mean(n_fixated_all);
end


    % Store results
    n_dims_fixated_all_1D(isubject,:) = n_dims_fixated_1D;
    n_dims_fixated_all_2D(isubject,:) = n_dims_fixated_2D;
end

early_all = (n_dims_fixated_all_1D + n_dims_fixated_all_2D) ./ 2;

color1 = settings.colour_scheme_1(7, :);   % 1D trials color
color2 = settings.colour_scheme_1(23, :);  % 2D trials color

% 
mean_early = nanmean(early_all, 1);
sem_early = nanstd(early_all, 0, 1) / sqrt(size(early_all, 1));

% 2D
mean_late = nanmean(late_all, 1);
sem_late = nanstd(late_all, 0, 1) / sqrt(size(late_all, 1));

hold on;
boundedline(1:8,mean_early,sem_early,'cmap',settings.colour_scheme_1(7,:),'alpha');
plot(1:8,mean_early,'k','linewidth',2);
hold on
hold on;
boundedline(1:8,mean_late,sem_late,'cmap',settings.colour_scheme_1(23,:),'alpha');
plot(1:8,mean_late,'k','linewidth',2);
hold on

xlabel('Trial within Context');
ylabel('Avg. Number of Dimensions Fixated');
title('Selective Attention Across Trials');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
xlim([1 8]);
ylim([1 2.2]);



% ------------------------------
% Statistics
% ------------------------------
[a,b,c,d] = ttest(early_all, late_all);
disp('Paired t-test Early vs Late:');
disp(['p = ' num2str(b)]);

disp('Means:');
disp(['Early: ' num2str(mean(early_all))]);
disp(['Late: ' num2str(mean(late_all))]);








%% average across trials:

h2 = subplot('Position', [.35, .78, .115, .14]);

% ===============================================
% First, Early Phase: 0–2 seconds
% ===============================================
timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));
TOI_early = nearest(timeaxis,0) : nearest(timeaxis,2);

n_dims_fix_early_1D = [];
n_dims_fix_early_2D = [];

for isubject = 1:length(settings.subjects)

    % --- 1D trials
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    idx = true(size(trl_info_1)); % use all 1D trials
    attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI_early)), 2);
    unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI_early)), 2);
    unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI_early)), 2);
    n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
    n_dims_fix_early_1D(isubject,1) = nanmean(n_fixated);

    % --- 2D trials
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);
    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    idx_1 = true(size(trl_info_2_1));
    idx_2 = true(size(trl_info_2_2));
    
    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI_early)),2);
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI_early)),2);
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI_early)),2);

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI_early)),2);
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI_early)),2);
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI_early)),2);

    n_fixated = [a1+u1+u2; a2+u3+u4];
    n_dims_fix_early_2D(isubject,1) = nanmean(n_fixated);
end

% ===============================================
% Now, Late Phase: 2.5–4 seconds
% ===============================================
TOI_late = nearest(timeaxis,2.5) : nearest(timeaxis,4);

n_dims_fix_late_1D = [];
n_dims_fix_late_2D = [];

for isubject = 1:length(settings.subjects)

    % --- 1D trials
    dim_1 = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1 = [main_result{isubject}.trlinfo];
    trl_info_1 = trl_info_1(dim_1,:);

    idx = true(size(trl_info_1));
    attend_fix = any(double(main_result{isubject}.gaze_1D.attend{1,1}(idx,TOI_late)), 2);
    unattend_1_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx,TOI_late)), 2);
    unattend_2_fix = any(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx,TOI_late)), 2);
    n_fixated = attend_fix + unattend_1_fix + unattend_2_fix;
    n_dims_fix_late_1D(isubject,1) = nanmean(n_fixated);

    % --- 2D trials
    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);
    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);

    idx_1 = true(size(trl_info_2_1));
    idx_2 = true(size(trl_info_2_2));

    a1 = any(double(main_result{isubject}.gaze.attend{1,1}(idx_1,TOI_late)),2);
    u1 = any(double(main_result{isubject}.gaze.unattend{1,1}(idx_1,TOI_late)),2);
    u2 = any(double(main_result{isubject}.gaze.unattend{2,1}(idx_1,TOI_late)),2);

    a2 = any(double(main_result{isubject}.gaze.attend{1,2}(idx_2,TOI_late)),2);
    u3 = any(double(main_result{isubject}.gaze.unattend{1,2}(idx_2,TOI_late)),2);
    u4 = any(double(main_result{isubject}.gaze.unattend{2,2}(idx_2,TOI_late)),2);

    n_fixated = [a1+u1+u2; a2+u3+u4];
    n_dims_fix_late_2D(isubject,1) = nanmean(n_fixated);
end

% ===============================================
% Now, combine and boxplot
% ===============================================

% ------------------------------------------------
% Combine 1D and 2D for Early and Late separately
% ------------------------------------------------
early = mean([n_dims_fix_early_1D, n_dims_fix_early_2D], 2); % average across 1D + 2D for Early
late  = mean([n_dims_fix_late_1D,  n_dims_fix_late_2D], 2);  % average across 1D + 2D for Late

m = [early, late]; % subjects × 2

color_early = settings.colour_scheme_1(7,:);    % Color for Early (same as 1D color)
color_late  = settings.colour_scheme_1(23,:);   % Color for Late (same as 2D color)

% ---------------------
% Make plot
% ---------------------
hold on;
marker_size = 75;
density_scale = 0.8;

% Plot Early
scatter(0.6, m(:,1), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_early, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,1));
fill(0.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_early);

% Plot Late
scatter(1.6, m(:,2), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_late, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,2));
fill(1.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_late);

% ---------------------
% Formatting
% ---------------------
set(gca, 'XTick', [0.6, 1.6]);
set(gca, 'XTickLabel', {'Early','Late'});
ylabel('Avg. Number of Dimensions Attended To');
ylim([0 4]);
xlim([-0.5 2]);
title('Selective Attention: Early vs Late (1D + 2D Combined)');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
box off;

% ---------------------
% Stats
% ---------------------
[h,p,~,stats] = ttest(m(:,1), m(:,2));
disp(['t(',num2str(stats.df),') = ',num2str(stats.tstat),', p = ',num2str(p)]);

disp('Means:');
disp(mean(m,1));

disp('SEM:');
disp(std(m)/sqrt(size(m,1)));


[rho_nu_dim_attended,p_val_nu_dim_attended] = corr(HSI.prediction_accuracy,m(:,2)-m(:,1))
[rho_nu_dim_attended_BIC,p_val_nu_dim_attended_BIC] = corr(HSI.bic,m(:,2)-m(:,1))


%% proportion of gaze

h2 = subplot('Position', [.13, .58, .18, .14]);


timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));


TOI = [nearest(timeaxis, 2.5):nearest(timeaxis, 4)];


prop_fix_time_1D = nan(length(settings.subjects), 8, 3); % subjects × trials × [attend, unattend1, unattend2]
eucl_1D = nan(length(settings.subjects), 8, 3); % subjects × trials × [attend, unattend1, unattend2]


for isubject = 1:length(settings.subjects)

    dim_1       = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1  = [main_result{isubject}.trlinfo];
    trl_info_1  = trl_info_1(dim_1,:);

    eu_distance         = [trl_info_1.eucl_distance];
    reward_structure    = [trl_info_1.reward_structure];
    [unique_rew, ~]     = unique(reward_structure);
    rew_str_tmp         = str2double(unique_rew{1}(1));
    stim_1              = [trl_info_1.first_stim_identity];
    stim_2              = [trl_info_1.sec_stim_identity];

    for itrial = 1:length(stim_1)
        eu_dist_all(itrial,:) = abs(stim_1{itrial}(rew_str_tmp)-stim_2{itrial}(rew_str_tmp));
    end

    for ichar = 1:8
        idx = [trl_info_1.trial_nu_within_char] == ichar;

        attend = sum(double(main_result{isubject}.gaze_1D.attend{1,1}(idx, TOI)), 2);
        unattend1 = sum(double(main_result{isubject}.gaze_1D.unattend{1,1}(idx, TOI)), 2);
        unattend2 = sum(double(main_result{isubject}.gaze_1D.unattend{1,2}(idx, TOI)), 2);

        eu_dist_char(isubject,ichar,:) = mean(eu_dist_all(idx));

        total = attend + unattend1 + unattend2;

        % Avoid division by zero
        valid = total > 0;
        attend_prop = nanmean(attend(valid) ./ total(valid));
        unattend1_prop = nanmean(unattend1(valid) ./ total(valid));
        unattend2_prop = nanmean(unattend2(valid) ./ total(valid));

        prop_fix_time_1D(isubject, ichar, :) = [attend_prop, unattend1_prop, unattend2_prop];
    end
end


prop_fix_time_2D = nan(length(settings.subjects), 8, 3); % subjects × trials × [attend, unattend1, unattend2]

for isubject = 1:length(settings.subjects)

    dim_2 = [main_result{isubject}.trlinfo.dimensions] == 2;
    trl_info_2 = [main_result{isubject}.trlinfo];
    trl_info_2 = trl_info_2(dim_2,:);

    reward_structure = [trl_info_2.reward_structure];
%     reward_structure = strsplit(reward_structure); reward_structure(1) = [];
    [unique_rew, ~] = unique(reward_structure);

    rew_str_tmp = strcmp(reward_structure, unique_rew{1});
    trl_info_2_1 = trl_info_2(rew_str_tmp,:);
    trl_info_2_2 = trl_info_2(~rew_str_tmp,:);


    eu_distance_1         = [trl_info_2_1.eucl_distance];
    eu_distance_2         = [trl_info_2_2.eucl_distance];
    

    for ichar = 1:8
        idx1 = [trl_info_2_1.trial_nu_within_char] == ichar;
        idx2 = [trl_info_2_2.trial_nu_within_char] == ichar;

        % Containers for fixation times
        attend = [];
        unattend1 = [];
        unattend2 = [];

        % --- First structure (dim1 + 1,2 as irrelevant) ---
        if any(idx1)
            a1 = sum(double(main_result{isubject}.gaze.attend{1,1}(idx1, TOI)), 2);
            u1a = sum(double(main_result{isubject}.gaze.unattend{1,1}(idx1, TOI)), 2);
            u2a = sum(double(main_result{isubject}.gaze.unattend{2,1}(idx1, TOI)), 2);

            eu_dist_char_1(isubject,ichar,:) = mean(str2double(eu_distance_1(idx1)));


            attend = [attend; a1];
            unattend1 = [unattend1; u1a];
            unattend2 = [unattend2; u2a];
        end

        % --- Second structure (dim2 + 1,2 as irrelevant) ---
        if any(idx2)
            a2 = sum(double(main_result{isubject}.gaze.attend{1,2}(idx2, TOI)), 2);
            u1b = sum(double(main_result{isubject}.gaze.unattend{1,2}(idx2, TOI)), 2);
            u2b = sum(double(main_result{isubject}.gaze.unattend{2,2}(idx2, TOI)), 2);

            eu_dist_char_2(isubject,ichar,:) = mean(str2double(eu_distance_2(idx2)));

            attend = [attend; a2];
            unattend1 = [unattend1; u1b];
            unattend2 = [unattend2; u2b];
        end

        % Now all vectors are same length and safe to use
        total = attend + unattend1 + unattend2;
        valid = total > 0;

        attend_prop = nanmean(attend(valid) ./ total(valid));
        unattend1_prop = nanmean(unattend1(valid) ./ total(valid));
        unattend2_prop = nanmean(unattend2(valid) ./ total(valid));

        prop_fix_time_2D(isubject, ichar, :) = [attend_prop, unattend1_prop, unattend2_prop];
    end
end

eucl_dist_combined = (eu_dist_char+eu_dist_char_1+eu_dist_char_2)/3;

% Extract attended and unattended proportions
attend_prop_1D = squeeze(prop_fix_time_1D(:,:,1));
unattend_prop_1D = squeeze(mean(prop_fix_time_1D(:,:,2:3), 3));

attend_prop_2D = squeeze(prop_fix_time_2D(:,:,1));
unattend_prop_2D = squeeze(mean(prop_fix_time_2D(:,:,2:3), 3));

% Combine across 1D and 2D
attend_prop_all = (attend_prop_1D+attend_prop_2D)/2;      % (subjects*2) × trials
unattend_prop_all = (unattend_prop_1D+unattend_prop_2D)/2;

% Compute mean and SEM across all subjects
mean_attend_all = nanmean(attend_prop_all,1);
sem_attend_all = nanstd(attend_prop_all,0,1) ./ sqrt(sum(~isnan(attend_prop_all),1));

mean_unattend_all = nanmean(unattend_prop_all,1);
sem_unattend_all = nanstd(unattend_prop_all,0,1) ./ sqrt(sum(~isnan(unattend_prop_all),1));

% Plot

color1 = settings.colour_scheme_1(7, :);   % 1D trials color
color2 = settings.colour_scheme_1(23, :);  % 2D trials color

hold on;
boundedline(1:8,mean_attend_all,sem_attend_all,'cmap',settings.colour_scheme_1(23,:),'alpha');
plot(1:8,mean_attend_all,'k','linewidth',2);
hold on
hold on;
boundedline(1:8,mean_unattend_all,sem_unattend_all,'cmap',settings.colour_scheme_1(7,:),'alpha');
plot(1:8,mean_unattend_all,'k','linewidth',2);
hold on


xlabel('Trial within Context');
ylabel('Proportion Gaze');
ylim([.1 .8]);
xlim([1 8]);
title('Gaze Proportion: Attended vs Unattended (Combined 1D + 2D)');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
box off;



%% plot average in scatter and kdensity

h2 = subplot('Position', [.35, .58, .115, .14]);

eucl_averaged = mean(eucl_dist_combined,2);

attend = mean(attend_prop_all, 2); 
unattend  = mean(unattend_prop_all, 2); 

m = [attend, unattend]; % subjects × 2

color_attend = settings.colour_scheme_1(23,:);    % Color for Early (same as 1D color)
color_unatted  = settings.colour_scheme_1(7,:);   % Color for Late (same as 2D color)

% ---------------------
% Make plot
% ---------------------
hold on;
marker_size = 75;
density_scale = 0.8;

% Plot Early
scatter(0.6, m(:,1), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_attend, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,1));
fill(0.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_attend);

% Plot Late
scatter(1.6, m(:,2), marker_size, 'MarkerEdgeColor', 'black', 'MarkerFaceColor', color_unatted, ...
    'MarkerFaceAlpha', .3, 'MarkerEdgeAlpha', .8);
[f, xi] = ksdensity(m(:,2));
fill(1.5 - (f / max(f) * density_scale), xi, 'k', 'FaceAlpha', .3, ...
    'EdgeColor', 'none', 'FaceColor', color_unatted);

% ---------------------
% Formatting
% ---------------------
set(gca, 'XTick', [0.6, 1.6]);
set(gca, 'XTickLabel', {'Attend','Unattend'});
ylabel('Proportion Gaze');
ylim([-1 2]);
xlim([-0.5 2]);
title('Gaze Proportion: Attended vs Unattended (Combined 1D + 2D)');
set(gca,'FontSize',14,'FontName','Arial','TickDir','out');
box off;

% ---------------------
% Stats
% ---------------------
[h,p,~,stats] = ttest(m(:,1), m(:,2));
disp(['t(',num2str(stats.df),') = ',num2str(stats.tstat),', p = ',num2str(p)]);

disp('Means:');
disp(mean(m,1));

disp('SEM:');
disp(std(m)/sqrt(size(m,1)));

[rho_prop_gaze,p_val_prop_gaze] = corr(HSI.prediction_accuracy,m(:,2)-m(:,1))
[rho_prop_gaze_BIC,p_val_prop_gaze_BIC] = corr(HSI.bic,m(:,2))


%% Gaze in ROI averaged across time for each trial within character

clear main_result
clear eye_tracking_data_all_dims

load eye_tracking_data_all_trials

main_result = eye_tracking_data_all_trials;


gcf     = subplot(2,2,2);



timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));

TOI = nearest(timeaxis,0):nearest(timeaxis,4);

TOI_baseline = nearest(timeaxis,-.2):nearest(timeaxis,0);

timeaxis = timeaxis(TOI);

to_plot_1       = [];
to_plot_2       = [];
numel_correct   = [];
numel_incorrect = [];
for isubject = 1:length(settings.subjects)

    to_plot_1_char = [];
    to_plot_2_char = [];

    dim_1       = [main_result{isubject}.trlinfo.dimensions] == 1;
    trl_info_1  = [main_result{isubject}.trlinfo];
    trl_info_1  = trl_info_1(dim_1,:);
    
    eu_distance         = [trl_info_1.eucl_distance];
    reward_structure    = [trl_info_1.reward_structure];
    [unique_rew, ~]     = unique(reward_structure);
    rew_str_tmp         = str2double(unique_rew{1}(1));
    stim_1              = [trl_info_1.first_stim_identity];
    stim_2              = [trl_info_1.sec_stim_identity];

    for itrial = 1:length(stim_1)
        eu_dist_all(itrial,:) = abs(stim_1{itrial}(rew_str_tmp)-stim_2{itrial}(rew_str_tmp));
    end


    for ichar = 1:8

        idx_correct     = [main_result{isubject}.trlinfo.accuracy] == 1 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;
        idx_incorrect   = [main_result{isubject}.trlinfo.accuracy] == 0 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;

        numel_correct(isubject,ichar,:)   = sum(idx_correct);
        numel_incorrect(isubject,ichar,:) = sum(idx_incorrect);

        data_baseline = mean(mean([double(main_result{isubject}.gaze(idx_correct,TOI_baseline));double(main_result{isubject}.gaze(idx_incorrect,TOI_baseline))]));

        blmat                   = repmat(data_baseline,[1 size(TOI,2)]);

        tmp = double(main_result{isubject}.gaze(idx_correct,:));
%         tmp(tmp==0)=NaN;
%         tmp = tmp-blmat;
        %     tmp(tmp<0)=0;

        to_plot_1_char(ichar,:) = nanmean(tmp);

        tmp = double(main_result{isubject}.gaze(idx_incorrect,:));
%         tmp(tmp==0)=NaN;
%         tmp = tmp-blmat;
        %     tmp(tmp<0)=0;
        to_plot_2_char(ichar,:) = nanmean(tmp);
    end

    to_plot_1_char(isnan(to_plot_1_char))=0;
    to_plot_2_char(isnan(to_plot_2_char))=0;

    to_plot_1(isubject,:,:) = to_plot_1_char;
    to_plot_2(isubject,:,:) = to_plot_2_char;

end

to_plot_1(isnan(to_plot_1))=0;
to_plot_2(isnan(to_plot_2))=0;

% % smooth data
to_plot_1 = smoothdata(to_plot_1,3,'movmean',.2*250);
to_plot_2 = smoothdata(to_plot_2,3,'movmean',.2*250);




m = [];
for ichar = 1:8

 m(:,ichar) = squeeze(nanmean(squeeze(to_plot_1(:,ichar,:)),2)-nanmean(squeeze(to_plot_2(:,ichar,:)),2));


end


settings.colour_scheme_1 = brewermap(30,'RdBu');
settings.colour_scheme_1 = settings.colour_scheme_1;


N = 50;
color1 = settings.colour_scheme_1(7, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(23, :); % Should also be a 1x3 vector


% 1st trial

scatterincorrect = scatter(.3, m(:,1), 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


% 2nd trial

scattercorrect = scatter(1.2, m(:,2), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;


% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,2));
fill(1.1 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



% 3rd trial

scattercorrect = scatter(2.1, m(:,3), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;



% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,3));
fill(2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


% 4th trial

scattercorrect = scatter(3, m(:,4), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,4));
fill(2.9 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



% 5th trial

scattercorrect = scatter(3.9, m(:,5), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,5));
fill(3.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


% 6th trial

scattercorrect = scatter(4.8, m(:,6), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,6));
fill(4.7 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)



% 7th trial

scattercorrect = scatter(5.7, m(:,7), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,7));
fill(5.6 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)




% 8th trial

scattercorrect = scatter(6.6, m(:,8), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.3);
hold on;

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity( m(:,8));
fill(6.5 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)


hold on;



glm_fit = [];
yfit = [];

for isubject = 1:size(m,1)
    x = [m(isubject,1),1;m(isubject,2),2;m(isubject,3),3;m(isubject,3),4;m(isubject,1),4;m(isubject,5),5;m(isubject,6),6;m(isubject,7),7;m(isubject,8),8];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5,6,7,8]);
end

[rho_gaze_in_roi,p_val_gaze_in_roi] = corr(HSI.prediction_accuracy,glm_fit)
[rho_gaze_in_roi_BIC,p_val_gaze_in_roi_BIC] = corr(HSI.bic,glm_fit)


[stats.glm.pval.gaze_in_roi,~,stat] = signrank(glm_fit,0);

hold on
ax = line([0.3 6.6],[nanmean(yfit(:,1)) nanmean(yfit(:,8))],'LineWidth',5);
ax.Color = color1;



[a,b,c,d] = ttest(m,0)




hold on
set(gca,'TickDir','out')
xlabel('Trial within character')
xticks([.2 1.1 2 2.9 3.8, 4.7, 5.6, 6.5])
xticklabels({'1st','2nd', '3rd', '4th', '5th', '6th', '7th', '8th'})
set(gca,'FontSize',24)

ylabel('Gaze Frequency diff in ROI')
axis tight
range=axis;




%% plot second trial, conditioned on the first being correct or incorrect (inference trial, see Courellis et al., 2024 Nature)


gcf = subplot(2,2,3);

load perf_HSI_action_all

HSI = [];

for isubject = 1:length(perf_HSI)

     HSI.prediction_accuracy(isubject,:) = mean(perf_HSI{isubject}.predicted_button_presses == perf_HSI{isubject}.data.button_press);
     HSI.bic(isubject,:)         = perf_HSI{isubject}.bic;

end



timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));

TOI = nearest(timeaxis,-.5):nearest(timeaxis,4);

TOI_baseline = nearest(timeaxis,-1):nearest(timeaxis,0);

timeaxis = timeaxis(TOI);


to_plot_1                   = [];
to_plot_2                   = [];
reaction_times_correct      = [];
reaction_times_incorrect    = [];
numel_correct               = [];
numel_incorrect             = [];
for isubject = 1:length(settings.subjects)

    trial_idx = [main_result{isubject}.trlinfo.number_trial];

    filtered_pred_acc = perf_HSI{isubject}.predicted_button_presses(trial_idx)== perf_HSI{isubject}.data.button_press(trial_idx);


    to_plot_1_char = [];
    to_plot_2_char = [];
    ichar = 2;

    idx_incorrect_first_sec             = find([main_result{isubject}.trlinfo.accuracy] == 0 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar-1);
    
    idx_incorrect_first_sec_HSI = find(filtered_pred_acc' == 0 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar-1);
    

    % now find the next trial and see whether that was correct. If previous
    % was incorrect, this is an inference trial, showing that participants
    % knew they needed to switch dimensions.

    acc_vector = [main_result{isubject}.trlinfo.accuracy];

    idx_inference = find(acc_vector(idx_incorrect_first_sec+1) == 1);

    HSI_inference = find(filtered_pred_acc(idx_incorrect_first_sec_HSI+1) == 1);

    idx_inference = idx_incorrect_first_sec(idx_inference)+1; % these are the trials where they did an error on the first and correct on second.

    HSI_inference = idx_incorrect_first_sec_HSI(HSI_inference)+1;


    idx_no_inference = find(acc_vector(idx_incorrect_first_sec+1) == 0);
    HSI_no_inference = find(filtered_pred_acc(idx_incorrect_first_sec_HSI+1) == 0);

    idx_no_inference = idx_incorrect_first_sec(idx_no_inference)+1; % these are the trials where they did an error on the first and on the second.

    HSI_no_inference = idx_incorrect_first_sec_HSI(HSI_no_inference)+1;

    pred_acc_HSI(isubject,:) = mean(ismember(HSI_inference,idx_inference));

    % find RT for inference trials
    RT_tmp                                  = [main_result{1,isubject}.trlinfo.reaction_time];
    reaction_times_correct(isubject,:)      = mean(RT_tmp(idx_inference));
    reaction_times_incorrect(isubject,:)    = mean(RT_tmp(idx_no_inference));

    % count number of trials
    numel_correct(isubject,:)   = numel(idx_inference);
    numel_incorrect(isubject,:) = numel(idx_no_inference);

    data_baseline = mean(mean([double(main_result{isubject}.gaze(idx_inference,TOI_baseline));double(main_result{isubject}.gaze(idx_no_inference,TOI_baseline))]));

    blmat                   = repmat(data_baseline,[1 size(TOI,2)]);

    tmp =  smoothdata(double(main_result{isubject}.gaze(idx_inference,TOI)),2,'movmean',.1*250);
%     tmp = zscore(tmp,[],2);
%     tmp(tmp==0)=NaN;
%     tmp = tmp-blmat;
    %     tmp(tmp<0)=0;

%     tmp(tmp==0)=NaN;
%     tmp = tmp-blmat;
%     tmp(isnan(tmp))=0;


    to_plot_1_char = nanmean(tmp);

    tmp = smoothdata(double(main_result{isubject}.gaze(idx_no_inference,TOI)),2,'movmean',.1*250);
%     tmp = zscore(tmp,[],2);
%         tmp(tmp==0)=NaN;
%     tmp = tmp-blmat;
%        tmp(tmp<0)=0;

%     tmp(tmp==0)=NaN;
%     tmp = tmp-blmat;
%     tmp(isnan(tmp))=0;

    to_plot_2_char = nanmean(tmp);


    to_plot_1_char(isnan(to_plot_1_char))=0;
    to_plot_2_char(isnan(to_plot_2_char))=0;

%         mean_z_score    = mean([to_plot_1_char;to_plot_2_char]);
%         std_z_score     = std([to_plot_1_char;to_plot_2_char]);
%     
%         to_plot_1_char = (to_plot_1_char-mean_z_score)./std_z_score;
%         to_plot_2_char = (to_plot_2_char-mean_z_score)./std_z_score;

    to_plot_1(isubject,1,:) = to_plot_1_char;
    to_plot_2(isubject,1,:) = to_plot_2_char;

end


% % smooth data
% to_plot_1 = smoothdata(to_plot_1,3,'movmean',.2*250);
% to_plot_2 = smoothdata(to_plot_2,3,'movmean',.2*250);


% stats


correct_incorrect = {};

for isubject = 1:numel(settings.subjects)

    correct_incorrect{1}.label                      = {'Channels'};
    correct_incorrect{1}.time                       = timeaxis;

    correct_incorrect{1}.individual(isubject,1,:)   = squeeze(to_plot_1(isubject,:,:));
    correct_incorrect{1}.dimord                     = 'subj_chan_time';

end
correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};

for isubject = 1:numel(settings.subjects)

    correct_incorrect{2}.individual(isubject,1,:)           = squeeze(to_plot_2(isubject,:,:));

end


cfg                     = [];
cfg.latency             = [timeaxis(1) timeaxis(end)];

cfg.channel             = 'all';
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = [];
cfg.minnbchan           = 0;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(correct_incorrect{1, 1}.individual  ,1);
% set up design matrix
design = zeros(2,2*nSub);
for i = 1:nSub
    design(1,i) = i;
end
for i = 1:nSub
    design(1,nSub+i) = i;
end
design(2,1:nSub)        = 1;
design(2,nSub+1:2*nSub) = 2;

cfg.design  = design;
cfg.uvar    = 1;
cfg.ivar    = 2;

% run stats
[Fieldtripstats] = ft_timelockstatistics(cfg, correct_incorrect{:});
length(find(Fieldtripstats.mask))


% plot significant vals

d = squeeze(correct_incorrect{1}.individual-correct_incorrect{2}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));

boundedline(timeaxis,m,s,'k');
plot(timeaxis,m,'k','linewidth',2);
hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = 0;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',20,'FontName','Arial')
xlabel('Time after cue onset (sec)')
title('Gaze within ROI, inference trials')

ylabel('Gaze Frequency (corr-incorr)')
set(gca,'TickDir','out')

axis tight
vline(0)
vline(2.5)
hline(0)

xlim([cfg.latency(1), cfg.latency(end)])

% 
% % correlate with RT
% 
% 
% icluster = 1;
% 
% [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
% TOI         = unique(TOI);
% msk1        = Fieldtripstats.posclusterslabelmat == icluster;
% 
% stats_time = nearest(timeaxis,cfg.latency(1)):nearest(timeaxis,cfg.latency(2));
% 
% d = squeeze(correct_incorrect{1}.individual);
% 
% sigline   = nan(1,numel(timeaxis));
% %             sigline(stats_time(Fieldtripstats.mask(COI,:)==1)) = 0;
% sigline(TOI) = 0;
% 
% RT = reaction_times_correct;
% 
% gaze_change = mean(d(:,sigline==0),2);
% 
% 
% h2 = subplot('Position',[.58,.33,.1,.1])
% pos2    = get(h2, 'Position');
% pos2(1) = .24;
% set(h2, 'Position', pos2);
% 
% 
% scatter(RT, gaze_change, 'filled', 'MarkerFaceColor', '#0072BD');
% xlabel('RT', 'FontSize', 16);
% ylabel('Gaze in ROI', 'FontSize', 16);
% title('Correlation', 'FontSize', 16);
% grid on;
% box on;
% hold on;
% 
% % Fit a linear regression line
% p = polyfit(RT, gaze_change, 1);
% f = polyval(p, RT);
% plot(RT, f, 'r-', 'LineWidth', 1.5);
% 
% % Customize the plot appearance
% set(gca, 'FontSize', 16);  % Set font size for axis labels
% set(gcf, 'Color', 'w');    % Set background color of the figure to white
% 
% 
% yfit = polyval(p, RT);
% yresid = gaze_change - yfit;
% SSresid = sum(yresid.^2);
% SStotal = (length(gaze_change)-1) * var(gaze_change);
% rsq = 1 - SSresid/SStotal;
% disp(['R-squared: ', num2str(rsq)]);
% 
% % Since we don't see R-Squares that are close to 1, there is probably not a
% % linear relationship, so I will go for a non-linear method such as
% % Spearman.
% 
% [rho_rt_dim, p_rt_dim] = corr(RT,gaze_change, 'type', 'Spearman');
% 
% rho = rho_rt_dim;
% p_value = p_rt_dim






%% Entropy

gcf     = subplot(2,2,4);

settings.colour_scheme_1 = brewermap(30,'RdBu');



timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));

TOI = nearest(timeaxis,0):nearest(timeaxis,4);

TOI_baseline = nearest(timeaxis,-.2):nearest(timeaxis,0);

timeaxis = timeaxis(TOI);

to_plot_1       = [];
to_plot_2       = [];
numel_correct   = [];
numel_incorrect = [];

N = 50;
for isubject = 1:N

    trial_idx = [main_result{isubject}.trlinfo.number_trial];
    filtered_posterior = perf_HSI{isubject}.Q_values(trial_idx,:); % now size = n_trials x 3

    % Compute entropy per trial
    posterior_entropy = nan(size(filtered_posterior, 1), 1);
    for t = 1:size(filtered_posterior,1)
        probs = filtered_posterior(t,:);
        probs(probs==0) = []; % avoid log2(0)
        posterior_entropy(t) = -sum(probs .* log2(probs));
    end

    to_plot_1_char = [];
    to_plot_2_char = [];
    for ichar = 1:8

        idx_correct     = [main_result{isubject}.trlinfo.accuracy] == 1 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;
        idx_incorrect   = [main_result{isubject}.trlinfo.accuracy] == 0 & [main_result{isubject}.trlinfo.trial_nu_within_char] == ichar;

        numel_correct(isubject,ichar,:)   = sum(idx_correct);
        numel_incorrect(isubject,ichar,:) = sum(idx_incorrect);

        data_baseline = mean(mean([double(main_result{isubject}.gaze(idx_correct,TOI_baseline));double(main_result{isubject}.gaze(idx_incorrect,TOI_baseline))]));

        blmat                   = repmat(data_baseline,[1 size(TOI,2)]);

        tmp = double(main_result{isubject}.gaze(idx_correct,TOI));


        p_ones = sum(tmp == 1) / length(tmp);
        p_zeros = sum(tmp == 0) / length(tmp);

        prob_dist = [p_zeros, p_ones];

        entropy_value = (-sum(prob_dist(prob_dist>0) .* log2(prob_dist(prob_dist>0))))/size(tmp,1);

        to_plot_1_char(ichar,:) = entropy_value;

        tmp = double(main_result{isubject}.gaze(idx_incorrect,TOI));


        p_ones = sum(tmp == 1) / length(tmp);
        p_zeros = sum(tmp == 0) / length(tmp);

        prob_dist = [p_zeros, p_ones];

        entropy_value = (-sum(prob_dist(prob_dist>0) .* log2(prob_dist(prob_dist>0))))/size(tmp,1);

        to_plot_2_char(ichar,:) = entropy_value;
    end

    to_plot_1_char(isnan(to_plot_1_char))=0;
    to_plot_2_char(isnan(to_plot_2_char))=0;

%     to_plot_1_char = zscore(to_plot_1_char);
%     to_plot_2_char = zscore(to_plot_2_char);

    to_plot_1(isubject,:,:) = to_plot_1_char;
    to_plot_2(isubject,:,:) = to_plot_2_char;

end

to_plot_1(isnan(to_plot_1))=0;
to_plot_2(isnan(to_plot_2))=0;


all_vals = [to_plot_1(:); to_plot_2(:)];
all_vals_z = zscore(all_vals);

% Reshape back
to_plot_1 = reshape(all_vals_z(1:numel(to_plot_1)), size(to_plot_1));
to_plot_2 = reshape(all_vals_z(numel(to_plot_1)+1:end), size(to_plot_2));




color1 = settings.colour_scheme_1(7, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(23, :); % Should also be a 1x3 vector


scattercorrect = scatter(.3,  to_plot_1(:,1), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(.3, to_plot_2(:,1), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,1));
fill(.2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color1)



hold on
scattercorrect = scatter(1.2,  to_plot_1(:,2), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(1.2, to_plot_2(:,2), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,2));
fill(1.1 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,2));
fill(1.1 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color1)




hold on
scattercorrect = scatter(2.1,  to_plot_1(:,3), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(2.1, to_plot_2(:,3), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,3));
fill(2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,3));
fill(2 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color1)


hold on
scattercorrect = scatter(3,  to_plot_1(:,4), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(3, to_plot_2(:,4), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,4));
fill(2.9 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,4));
fill(2.9 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color1)



hold on
scattercorrect = scatter(3.9,  to_plot_1(:,5), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(3.9, to_plot_2(:,5), 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(to_plot_1(:,5));
fill(3.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(to_plot_2(:,5));
fill(3.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .5,...
    'EdgeColor', 'none', 'FaceColor', color1)


hold on
set(gca,'TickDir','out')
set(gca,'FontSize',20)
range=axis;



glm_fit = [];
yfit = [];

for isubject = 1:size(to_plot_1,1)
    x = [to_plot_1(isubject,1),1;to_plot_1(isubject,2),2;to_plot_1(isubject,3),3;to_plot_1(isubject,4),4;to_plot_1(isubject,5),5];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5]);
end



[stats.glm.pval.entropy_correct,~,stat] = signrank(glm_fit,0);

[~, stats.ttest.pval.entropy_first_trial,~,stat] = ttest(to_plot_1(:,1:5),to_plot_2(:,1:5),'tail','right');

[cor_p, h] = bonf_holm(stats.ttest.pval.entropy_first_trial,.05)

hold on
ax = line([0.3 3.9],[nanmean(yfit(:,1)) nanmean(yfit(:,5))],'LineWidth',5);
ax.Color = settings.colour_scheme_1(25,:);

entropy_correct = glm_fit;
save entropy_correct entropy_correct

glm_fit = [];
yfit = [];

for isubject = 1:size(to_plot_1,1)
    x = [to_plot_2(isubject,1),1;to_plot_2(isubject,2),2;to_plot_2(isubject,3),3;to_plot_2(isubject,4),4;to_plot_2(isubject,5),5];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5]);
end



[stats.glm.pval.entropy_incorrect,~,stat] = signrank(glm_fit,0);


hold on
ax = line([0.3 3.9],[nanmean(yfit(:,1)) nanmean(yfit(:,5))],'LineWidth',5);
ax.Color = settings.colour_scheme_1(7,:);



entropy_incorrect = glm_fit;
save entropy_incorrect entropy_incorrect



glm_fit = [];
yfit = [];

for isubject = 1:size(to_plot_1,1)
    x = [to_plot_1(isubject,1)-to_plot_2(isubject,1),1;to_plot_1(isubject,2)-to_plot_2(isubject,2),2;to_plot_1(isubject,3)-to_plot_2(isubject,3),3;to_plot_1(isubject,4)-to_plot_2(isubject,4),4;to_plot_1(isubject,5)-to_plot_2(isubject,5),5];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5]);
end


% hold on
% ax = line([0.3 3.9],[nanmean(yfit(:,1)) nanmean(yfit(:,5))],'LineWidth',5);
% ax.Color = [.3 .3 .3];


entropy_difference = glm_fit;
save entropy_difference entropy_difference



axis tight

[stats.glm.pval.entropy,~,stat] = signrank(glm_fit,0);



hold on
set(gca,'TickDir','out')
xlabel('Trial within character')
xticks([.2 1.1 2 2.9 3.8])
xticklabels({'1st','2nd', '3rd', '4th', '5th'})
set(gca,'FontSize',24)

ylabel('Entropy')
axis tight
range=axis;




%%
N = 50;
window = -2:3;  % trials relative to switch

timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));

TOI = nearest(timeaxis,0):nearest(timeaxis,2);

max_lag = length(window);
aligned_gaze_model = nan(N, 100, max_lag);  % model-aligned gaze
aligned_gaze_cue = nan(N, 100, max_lag);    % cue-aligned gaze
switch_lag = nan(N, 100);  % trial lag between cue and model inference

for isubject = 1:N
    trial_idx = [main_result{isubject}.trlinfo.number_trial];
    true_context = perf_HSI{isubject}.data.context(trial_idx);
    predicted_context = perf_HSI{isubject}.predicted_context(trial_idx);
    show_switch = [main_result{isubject}.trlinfo.show_switch];
    gaze = main_result{isubject}.gaze(:,TOI);

    switch_trials = find(show_switch == 1);
    count = 0;

    for s = 1:length(switch_trials)
        switch_trial = switch_trials(s);
        if switch_trial + 1 > length(true_context)
            continue;
        end
        correct_context = true_context(switch_trial);  % context after switch

        % Find when model infers the correct context
        infer_trial = NaN;
        for t = switch_trial:length(predicted_context)
            if predicted_context(t) == correct_context
                infer_trial = t;
                break;
            end
        end

        if isnan(infer_trial)
            continue;
        end

        % Check bounds for model-aligned window
        rel_trials_model = infer_trial + window;
        if any(rel_trials_model < 1) || any(rel_trials_model > size(gaze,1))
            continue;
        end

        % Check bounds for cue-aligned window
        rel_trials_cue = switch_trial + window;
        if any(rel_trials_cue < 1) || any(rel_trials_cue > size(gaze,1))
            continue;
        end

        % Record switch lag and increment counter
        count = count + 1;
        switch_lag(isubject, count) = infer_trial - switch_trial;

        % Model-aligned gaze
        for i = 1:max_lag
            trial_gaze = gaze(rel_trials_model(i), :);
            aligned_gaze_model(isubject, count, i) = mean(trial_gaze);
        end

        % Cue-aligned gaze
        for i = 1:max_lag
            trial_gaze = gaze(rel_trials_cue(i), :);
            aligned_gaze_cue(isubject, count, i) = mean(trial_gaze);
        end
    end
end


% Average over switches
aligned_model_mean = squeeze(nanmean(aligned_gaze_model, 2));  % [N x time]
aligned_cue_mean   = squeeze(nanmean(aligned_gaze_cue, 2));    % [N x time]

% % % Demean each subject's time series
% aligned_model_mean = aligned_model_mean - mean(aligned_model_mean, 2);
% aligned_cue_mean   = aligned_cue_mean   - mean(aligned_cue_mean, 2);


% Group average + SEM
group_model_mean = nanmean(aligned_model_mean, 1);
group_model_sem  = nanstd(aligned_model_mean, [], 1) / sqrt(N);

group_cue_mean = nanmean(aligned_cue_mean, 1);
group_cue_sem  = nanstd(aligned_cue_mean, [], 1) / sqrt(N);

% Plot both curves
figure;
hold on;
boundedline(window, group_cue_mean, group_cue_sem,'cmap',settings.colour_scheme_1(7,:),'alpha');
boundedline(window, group_model_mean, group_model_sem,'cmap',settings.colour_scheme_1(23,:),'alpha');
xline(0, '--k', 'Switch');
xlabel('Trial relative to switch');
ylabel('Proportion of gaze in relevant ROI');
legend('Cue-aligned', 'Model-aligned', 'Location', 'best');
title('Gaze aligned to cue vs. model-inferred context switch');

% Add significance line between cue(+1) and model(0)
y1 = group_cue_mean(window == 1);     % cue-aligned, trial +1
y2 = group_model_mean(window == 0);   % model-aligned, trial 0
ymax = max([y1, y2]) + 0.02;

% Plot horizontal line
plot([0, 1], [ymax, ymax], 'k', 'LineWidth', 1.5);

% Plot vertical caps
plot([0 0], [ymax-0.005, ymax+0.005], 'k', 'LineWidth', 1.5);
plot([1 1], [ymax-0.005, ymax+0.005], 'k', 'LineWidth', 1.5);

% Add significance star
text(0.5, ymax + 0.01, '*', 'FontSize', 16, 'HorizontalAlignment', 'center');


% Collapse switch lags and plot histogram
all_lags = switch_lag(~isnan(switch_lag));
fprintf('Mean lag between task cue and model-inferred switch: %.2f trials\n', mean(all_lags));
fprintf('Median lag: %.3f trials\n', median(all_lags));
fprintf('Standard deviation: %.2f trials\n', std(all_lags));

figure;
histogram(all_lags, 'BinMethod', 'integers');
xlabel('Model lag (trials after cue)');
ylabel('Frequency');
title('Lag between cue and model-inferred context switch');

[~,p_val,~,stats] = ttest(aligned_model_mean(:,3),aligned_cue_mean(:,3))


[~, p_matched, ~, stats_matched] = ttest(aligned_model_mean(:,3), aligned_cue_mean(:,4));

fprintf('Matched timepoint t-test (model t0 vs. cue t+1): p = %.4f, t = %.2f\n', ...
        p_matched, stats_matched.tstat);

[~, p_pre, ~, stats_pre] = ttest(aligned_model_mean(:,2), aligned_cue_mean(:,2));
fprintf('Pre-switch (model -1 vs. cue -2): p = %.4f, t = %.2f\n', ...
        p_pre, stats_pre.tstat);

%%

% Extract gaze from switch until next switch, stopping at 8 trials
N = 50;
max_pos = 8;  % only analyze first 8 trials after switch
timeaxis = linspace(-1,4,size(main_result{1, 1}.posX,2));
TOI = nearest(timeaxis, 2.5):nearest(timeaxis, 4);

gaze_by_pos_cue   = nan(N, max_pos);
gaze_by_pos_model = nan(N, max_pos);

for isubject = 1:N
    trial_idx         = ([main_result{isubject}.trlinfo.number_trial]& [main_result{isubject}.trlinfo.accuracy] ==1);
    true_context      = perf_HSI{isubject}.data.context(trial_idx);
    predicted_context = perf_HSI{isubject}.predicted_context(trial_idx);
    show_switch       = [main_result{isubject}.trlinfo.show_switch];
    gaze              = main_result{isubject}.gaze(:, TOI);

    % Cue-aligned blocks
    cue_switches = find(show_switch == 1);
    cue_blocks = {};
    for s = 1:length(cue_switches)
        start = cue_switches(s) + 1;
        if s < length(cue_switches)
            stop = cue_switches(s+1) - 1;
        else
            stop = length(trial_idx);
        end
        stop = min(stop, start + max_pos - 1);  % cut at 8 trials
        if start <= stop
            block = mean(gaze(start:stop, :), 2);
            cue_blocks{end+1} = block;
        end
    end

    % Model-aligned blocks
    model_blocks = {};
    last_pred = predicted_context(1);
    model_switches = [];
    for t = 2:length(predicted_context)
        if predicted_context(t) ~= last_pred
            model_switches(end+1) = t;
            last_pred = predicted_context(t);
        end
    end
    for s = 1:length(model_switches)
        start = model_switches(s);
        if s < length(model_switches)
            stop = model_switches(s+1) - 1;
        else
            stop = length(predicted_context);
        end
        stop = min(stop, start + max_pos - 1);  % cut at 8 trials
        if start <= stop
            block = mean(gaze(start:stop, :), 2);
            model_blocks{end+1} = block;
        end
    end

    for pos = 1:max_pos
        cue_vals = cellfun(@(x) x(pos), cue_blocks(cellfun(@(x) length(x) >= pos, cue_blocks)), 'UniformOutput', true);
        model_vals = cellfun(@(x) x(pos), model_blocks(cellfun(@(x) length(x) >= pos, model_blocks)), 'UniformOutput', true);
        gaze_by_pos_cue(isubject, pos) = mean(cue_vals);
        gaze_by_pos_model(isubject, pos) = mean(model_vals);
    end
end

% Assume gaze_by_pos_cue and gaze_by_pos_model already exist and are [N x 8]
N = size(gaze_by_pos_cue, 1);
max_pos = size(gaze_by_pos_cue, 2);
x = 1:max_pos;

% Mean and SEM
mean_cue   = nanmean(gaze_by_pos_cue, 1);
sem_cue    = nanstd(gaze_by_pos_cue, [], 1) / sqrt(N);
mean_model = nanmean(gaze_by_pos_model, 1);
sem_model  = nanstd(gaze_by_pos_model, [], 1) / sqrt(N);

% Plot
figure;
hold on;


boundedline(x, mean_cue, sem_cue,'cmap',settings.colour_scheme_1(7,:),'alpha');
boundedline(x, mean_model, sem_model,'cmap',settings.colour_scheme_1(23,:),'alpha');


% Formatting
xlabel('Trial position within block');
ylabel('Mean gaze to relevant ROI');
legend({'Cue-aligned','Model-aligned'}, 'Location','southeast');
title('Gaze following cue vs. model-inferred switches');
set(gca, 'FontSize', 12, 'TickDir', 'out');
box off;

% Optional: significance stars
for t = 1:max_pos
    [~, p] = ttest(gaze_by_pos_cue(:,t), gaze_by_pos_model(:,t));
    if p < 0.05
        y = max([mean_cue(t)+sem_cue(t), mean_model(t)+sem_model(t)]) + 0.01;
        plot(x(t), y, '*k', 'MarkerSize', 8);
    end
end

