clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';

% 34, 40, 56 doesn't work (participant 27, 33, 49)
settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};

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

settings.colour_map = brewermap(30,'RdBu');
load perf_dec_context
perf = perf_dec_context;


nSub = numel(settings.subjects);

% Get time vector
time = perf{1}.time(:)';
nTime = numel(time);

% Preallocate subject-level arrays
dec_acc_all              = nan(nSub, nTime);

beta_belief_all          = nan(nSub, nTime);
beta_entropy_all         = nan(nSub, nTime);
beta_pe_all              = nan(nSub, nTime);

beta_pe_all_tminus1      = nan(nSub, nTime);

beta_joint_belief_all    = nan(nSub, nTime);
beta_joint_entropy_all   = nan(nSub, nTime);
beta_joint_pe_all        = nan(nSub, nTime);

beta_joint_correct_belief_all   = nan(nSub, nTime);
beta_joint_correct_entropy_all  = nan(nSub, nTime);
beta_joint_correct_pe_all       = nan(nSub, nTime);
beta_joint_incorrect_belief_all = nan(nSub, nTime);
beta_joint_incorrect_entropy_all= nan(nSub, nTime);
beta_joint_incorrect_pe_all     = nan(nSub, nTime);

beta_joint_lag_correct_belief_all   = nan(nSub, nTime);
beta_joint_lag_correct_entropy_all  = nan(nSub, nTime);
beta_joint_lag_correct_pe_all       = nan(nSub, nTime);
beta_joint_lag_incorrect_belief_all = nan(nSub, nTime);
beta_joint_lag_incorrect_entropy_all= nan(nSub, nTime);
beta_joint_lag_incorrect_pe_all     = nan(nSub, nTime);

beta_joint_unsigned_pe_all = nan(nSub, nTime);

beta_joint_lagPE_belief_all    = nan(nSub, nTime);
beta_joint_lagPE_entropy_all   = nan(nSub, nTime);
beta_joint_lagPE_pe_all        = nan(nSub, nTime);

evidence_all             = nan(nSub, nTime);
evidence_correct_all     = nan(nSub, nTime);
evidence_incorrect_all   = nan(nSub, nTime);

evidence_high_belief_all = nan(nSub, nTime);
evidence_low_belief_all  = nan(nSub, nTime);

evidence_high_ent_all    = nan(nSub, nTime);
evidence_low_ent_all     = nan(nSub, nTime);

evidence_pos_pe_all      = nan(nSub, nTime);
evidence_neg_pe_all      = nan(nSub, nTime);

evidence_pos_unsigned_pe_all      = nan(nSub, nTime);
evidence_neg_unsigned_pe_all      = nan(nSub, nTime);

evidence_infer_recovered_all = nan(nSub, nTime);
evidence_infer_failed_all    = nan(nSub, nTime);

belief_infer_recovered_all   = nan(nSub,1);
belief_infer_failed_all      = nan(nSub,1);

entropy_infer_recovered_all  = nan(nSub,1);
entropy_infer_failed_all     = nan(nSub,1);

n_infer_recovered            = nan(nSub,1);
n_infer_failed               = nan(nSub,1);

mean_belief_all          = nan(nSub,1);
mean_entropy_all         = nan(nSub,1);
mean_pe_all              = nan(nSub,1);

evidence_by_pos_all = nan(nSub,8);
belief_by_pos_all   = nan(nSub,8);
entropy_by_pos_all  = nan(nSub,8);
pe_by_pos_all       = nan(nSub,8);

evidence_correct_by_pos_all   = nan(nSub,8);
evidence_incorrect_by_pos_all = nan(nSub,8);

evidence_t1_recovered_all = nan(nSub, nTime);
evidence_t1_failed_all    = nan(nSub, nTime);

belief_t1_recovered_all   = nan(nSub,1);
belief_t1_failed_all      = nan(nSub,1);

entropy_t1_recovered_all  = nan(nSub,1);
entropy_t1_failed_all     = nan(nSub,1);

for isubject = 1:nSub

    fprintf('Collecting subject %d/%d\n', isubject, nSub);

    P = perf{isubject};

    trlinfo  = P.trl_info;

    %     labels = P.labels(:);
    score_all = P.score_all;  % trials x classes x time

    evidence = P.true_context_score_time;   % trials x time
    evidence = zscore(evidence, 0, 1);

    beliefs  = P.beliefs(:);
    entropy  = P.entropy(:);
    pe       = P.unsigned_pe_all(:); % signed or unsigned

    % Behavioural correctness
    correct_idx   = [trlinfo.accuracy]' == 1;
    incorrect_idx = [trlinfo.accuracy]' == 0;

    % Safety check
    nTrials = size(evidence,1);
    if numel(correct_idx) ~= nTrials
        error('Subject %d: trlinfo and evidence trial counts do not match.', isubject);
    end

    % ------------------------------------------------------------
    % Store decoding accuracy and regression betas
    % ------------------------------------------------------------
    dec_acc_all(isubject,:) = P.dec_acc(:)';

    beta_belief_all(isubject,:)  = P.unsigned_betas_pe_all(:)';
    beta_entropy_all(isubject,:) = P.betas_entropy(:)';
    beta_pe_all(isubject,:)      = P.betas_pe_all(:)';

    beta_pe_all_tminus1         = P.pe_tminus1(:)';

    beta_joint_belief_all(isubject,:)  = P.betas_joint(:,1)';
    beta_joint_entropy_all(isubject,:) = P.betas_joint(:,2)';
    beta_joint_pe_all(isubject,:)      = P.betas_joint(:,3)';

    beta_joint_correct_belief_all(isubject,:)  = P.betas_joint_correct(:,1)';
    beta_joint_correct_entropy_all(isubject,:) = P.betas_joint_correct(:,2)';
    beta_joint_correct_pe_all(isubject,:)      = P.betas_joint_correct(:,3)';

    beta_joint_incorrect_belief_all(isubject,:)  = P.betas_joint_incorrect(:,1)';
    beta_joint_incorrect_entropy_all(isubject,:) = P.betas_joint_incorrect(:,2)';
    beta_joint_incorrect_pe_all(isubject,:)      = P.betas_joint_incorrect(:,3)';

    beta_joint_lag_correct_belief_all(isubject,:)   = P.betas_joint_lagPE_correct(:,1)';
    beta_joint_lag_correct_entropy_all(isubject,:)  = P.betas_joint_lagPE_correct(:,2)';
    beta_joint_lag_correct_pe_all(isubject,:)       = P.betas_joint_lagPE_correct(:,3)';
    beta_joint_lag_incorrect_belief_all(isubject,:) = P.betas_joint_lagPE_incorrect(:,1)';
    beta_joint_lag_incorrect_entropy_all(isubject,:)= P.betas_joint_lagPE_incorrect(:,2)';
    beta_joint_lag_incorrect_pe_all(isubject,:)     = P.betas_joint_lagPE_incorrect(:,3)';

    beta_joint_unsigned_pe_all(isubject,:)      = P.unsigned_betas_pe_all(:)';

    beta_joint_lagPE_belief_all(isubject,:)  = P.betas_joint_lagPE(:,1)';
    beta_joint_lagPE_entropy_all(isubject,:) = P.betas_joint_lagPE(:,2)';
    beta_joint_lagPE_pe_all(isubject,:)      = P.betas_joint_lagPE(:,3)';

    % ------------------------------------------------------------
    % Overall true-context neural evidence
    % ------------------------------------------------------------
    evidence_all(isubject,:) = mean(evidence, 1, 'omitnan');

    % ------------------------------------------------------------
    % Correct vs incorrect trials
    % ------------------------------------------------------------
    evidence_correct_all(isubject,:) = mean(evidence(correct_idx,:), 1, 'omitnan');

    if any(incorrect_idx)
        evidence_incorrect_all(isubject,:) = mean(evidence(incorrect_idx,:), 1, 'omitnan');
    end

    % ------------------------------------------------------------
    % High vs low belief split within subject
    % ------------------------------------------------------------
    belief_med = median(beliefs, 'omitnan');

    high_belief_idx = beliefs >= belief_med;
    low_belief_idx  = beliefs <  belief_med;

    evidence_high_belief_all(isubject,:) = mean(evidence(high_belief_idx,:), 1, 'omitnan');
    evidence_low_belief_all(isubject,:)  = mean(evidence(low_belief_idx,:), 1, 'omitnan');

    % ------------------------------------------------------------
    % High vs low entropy split within subject
    % ------------------------------------------------------------
    entropy_med = median(entropy, 'omitnan');

    high_ent_idx = entropy >= entropy_med;
    low_ent_idx  = entropy <  entropy_med;

    evidence_high_ent_all(isubject,:) = mean(evidence(high_ent_idx,:), 1, 'omitnan');
    evidence_low_ent_all(isubject,:)  = mean(evidence(low_ent_idx,:), 1, 'omitnan');

    % ------------------------------------------------------------
    % Positive vs negative PE split
    % ------------------------------------------------------------

    % unsigned PE
    pe_med = median(pe,'omitnan');
    high_abs_pe_idx = pe >= pe_med;
    low_abs_pe_idx  = pe <  pe_med;

    evidence_pos_pe_all(isubject,:) = mean(evidence(high_abs_pe_idx,:),1,'omitnan');
    evidence_neg_pe_all(isubject,:)  = mean(evidence(low_abs_pe_idx,:),1,'omitnan');

    % ------------------------------------------------------------
    % Abolute PE scross time
    % ------------------------------------------------------------

    % unsigned PE
    pe_med = median(pe,'omitnan');
    high_abs_pe_idx = pe >= pe_med;
    low_abs_pe_idx  = pe <  pe_med;

    evidence_pos_unsigned_pe_all(isubject,:) = mean(evidence(high_abs_pe_idx,:),1,'omitnan');
    evidence_neg_unsigned_pe_all(isubject,:)  = mean(evidence(low_abs_pe_idx,:),1,'omitnan');


    % Store subject summaries
    mean_belief_all(isubject)  = mean(beliefs, 'omitnan');
    mean_entropy_all(isubject) = mean(entropy, 'omitnan');
    mean_pe_all(isubject)      = mean(pe, 'omitnan');

    toi_avg = time >= 1.8 & time <= 3.7;

    trial_pos = [trlinfo.trial_nu_within_char]';

    evidence_100_500 = mean(evidence(:,toi_avg), 2, 'omitnan');

    for ipos = 1:8
        pos_idx = trial_pos == ipos;

        evidence_by_pos_all(isubject, ipos) = mean(evidence_100_500(pos_idx), 'omitnan');
        belief_by_pos_all(isubject, ipos)   = mean(beliefs(pos_idx), 'omitnan');
        entropy_by_pos_all(isubject, ipos)  = mean(entropy(pos_idx), 'omitnan');
        pe_by_pos_all(isubject, ipos)       = mean(pe(pos_idx), 'omitnan');

        evidence_correct_by_pos_all(isubject, ipos) = ...
            mean(evidence_100_500(pos_idx & correct_idx), 'omitnan');

        evidence_incorrect_by_pos_all(isubject, ipos) = ...
            mean(evidence_100_500(pos_idx & incorrect_idx), 'omitnan');
    end

    % ------------------------------------------------------------
    % Inference recovery analysis
    % First trial after context switch was incorrect.
    % Then compare trial 2 when participants recovered vs stayed incorrect.
    % ------------------------------------------------------------


    % First trials in new context
    t1_idx = find(trial_pos == 1);

    % Only keep cases where the next trial exists and is trial position 2
    valid_t1 = t1_idx < nTrials & trial_pos(t1_idx + 1) == 2;
    t1_idx = t1_idx(valid_t1);

    % Corresponding second trials
    t2_idx = t1_idx + 1;

    % We focus on cases where trial 1 was incorrect
    t1_initial_error = incorrect_idx(t1_idx);

    t1_idx = t1_idx(t1_initial_error);
    t2_idx = t2_idx(t1_initial_error);

    % Recovery: incorrect on trial 1, correct on trial 2
    recovered_t1_idx = t1_idx(correct_idx(t2_idx));
    recovered_t2_idx = t2_idx(correct_idx(t2_idx));

    % Failed inference: incorrect on trial 1, incorrect again on trial 2
    failed_t1_idx = t1_idx(incorrect_idx(t2_idx));
    failed_t2_idx = t2_idx(incorrect_idx(t2_idx));

    % Store counts
    n_infer_recovered(isubject) = numel(recovered_t2_idx);
    n_infer_failed(isubject)    = numel(failed_t2_idx);

    % ------------------------------------------------------------
    % Neural evidence on second trial: recovered vs failed
    % ------------------------------------------------------------

    if ~isempty(recovered_t2_idx)
        evidence_infer_recovered_all(isubject,:) = ...
            mean(evidence(recovered_t2_idx,:), 1, 'omitnan');

        belief_infer_recovered_all(isubject) = ...
            mean(beliefs(recovered_t2_idx), 'omitnan');

        entropy_infer_recovered_all(isubject) = ...
            mean(entropy(recovered_t2_idx), 'omitnan');
    end

    if ~isempty(failed_t2_idx)
        evidence_infer_failed_all(isubject,:) = ...
            mean(evidence(failed_t2_idx,:), 1, 'omitnan');

        belief_infer_failed_all(isubject) = ...
            mean(beliefs(failed_t2_idx), 'omitnan');

        entropy_infer_failed_all(isubject) = ...
            mean(entropy(failed_t2_idx), 'omitnan');
    end

end

figure('units','normalized','outerposition',[0 0 1 1]);
subplot(2,3,1)

correct_incorrect = {};

for isubject = 1:nSub

    correct_incorrect{1}.label               = {'Channels'};
    correct_incorrect{1}.time                = time;

    correct_incorrect{1}.individual(isubject,1,:)   = dec_acc_all(isubject,:);
    %     correct_incorrect{1}.individual(isubject,1,:)   = explained_var_corr(isubject,:);
    correct_incorrect{1}.dimord              = 'subj_chan_time';

end

correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};


for isubject = 1:nSub
    correct_incorrect{2}.individual(isubject,1,:)           = .33*ones(size(dec_acc_all(isubject,:)));
    %     correct_incorrect{2}.individual(isubject,1,:)           = explained_var_incorr(isubject,:);

end

correct_incorrect{2}.avg            = squeeze(correct_incorrect{2}.individual);






cfg                     = [];
cfg.latency             = [time(1) time(end)];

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


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));


boundedline(time,m,s,'cmap', settings.colour_scheme_1(23,:),'alpha');
plot(time,m,'k','linewidth',2);
hold on

hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = .333;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',20,'FontName','Arial')
xlabel('time (s)')
ylabel('Decoding accuracy')
set(gca,'TickDir','out')

axis tight
vline(0)
hline(.33)


xlim([cfg.latency(1), cfg.latency(end)])




%% cluster - beta belief | PE and entropy

subplot(2,3,2)

correct_incorrect = {};

for isubject = 1:nSub

    correct_incorrect{1}.label               = {'Channels'};
    correct_incorrect{1}.time                = time;

    correct_incorrect{1}.individual(isubject,1,:)   = evidence_correct_all(isubject,:);
    %     correct_incorrect{1}.individual(isubject,1,:)   = explained_var_corr(isubject,:);
    correct_incorrect{1}.dimord              = 'subj_chan_time';

end

correct_incorrect{1}.avg            = squeeze(correct_incorrect{1}.individual);


correct_incorrect{2}                = correct_incorrect{1};


for isubject = 1:nSub
    %     correct_incorrect{2}.individual(isubject,1,:)           = zeros(size(beta_joint_pe_all(isubject,:)));
    correct_incorrect{2}.individual(isubject,1,:)           = evidence_incorrect_all(isubject,:);

end

correct_incorrect{2}.avg            = squeeze(correct_incorrect{2}.individual);






cfg                     = [];
cfg.latency             = [time(1) time(end)];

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

cfg.numrandomization    = 1000;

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


%% plot significant vals

d = squeeze(correct_incorrect{1}.individual)-squeeze(correct_incorrect{2}.individual);

m = nanmean(d);
s = nanstd(d)./sqrt(size(d,1));


boundedline(time,m,s,'cmap', settings.colour_scheme_1(23,:),'alpha');
plot(time,m,'k','linewidth',2);
hold on

stats_time = nearest(correct_incorrect{1}.time,cfg.latency(1)):nearest(correct_incorrect{1}.time,cfg.latency(2));

sigline   = nan(1,numel(correct_incorrect{1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(stats_time(Fieldtripstats.mask==1)) = .013;

plot(correct_incorrect{1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',20,'FontName','Arial')
xlabel('time (s)')
ylabel('Probability of correct context (corr-incorr)')
set(gca,'TickDir','out')

axis tight
vline(0)
hline(0)

xlim([cfg.latency(1), cfg.latency(end)])



%% plot PE(t-1) for correct and incorrect



% m = mean(beta_joint_lag_correct_pe_all);
% s = std(beta_joint_lag_correct_pe_all)./sqrt(length(beta_joint_lag_correct_pe_all));
% boundedline(time, m,s, 'cmap', settings.colour_scheme_1(23,:),'alpha');
% plot(correct_incorrect{1, 1}.time  ,m,'Color',settings.colour_scheme_1(23,:),'linewidth',2);
% hold on
% m = mean(beta_joint_lag_incorrect_pe_all);
% s = std(beta_joint_lag_incorrect_pe_all)./sqrt(length(beta_joint_lag_incorrect_pe_all));
% boundedline(time, m,s, 'cmap', settings.colour_scheme_1(7,:),'alpha');
% plot(correct_incorrect{1, 1}.time  ,m,'Color',settings.colour_scheme_1(7,:),'linewidth',2);
% 
% 
% yline(0, '--');
% xline(0, ':');
% xline(2.5, ':');
% xlabel('Time (s)');
% ylabel('Partial regression beta');
% box off;
% set(gca,'FontSize',22)



%% now calculate time of cluster and look at betas here

sig_idx     = Fieldtripstats.posclusterslabelmat<3 & Fieldtripstats.posclusterslabelmat>0;
% sig_idx     = Fieldtripstats.posclusterslabelmat==1;
toi_cluster = find(sig_idx);

% for current trial PE
beta_joint_correct_belief_avg = mean(beta_joint_correct_belief_all(:,toi_cluster),2);
beta_joint_correct_entropy_avg = mean(beta_joint_correct_entropy_all(:,toi_cluster),2);
beta_joint_correct_pe_avg = mean(beta_joint_correct_pe_all(:,toi_cluster),2);

beta_joint_incorrect_belief_avg = mean(beta_joint_incorrect_belief_all(:,toi_cluster),2);
beta_joint_incorrect_entropy_avg = mean(beta_joint_incorrect_entropy_all(:,toi_cluster),2);
beta_joint_incorrect_pe_avg = mean(beta_joint_incorrect_pe_all(:,toi_cluster),2);


[~,p_pe,~,stats_pe]             = ttest(beta_joint_correct_pe_avg,0);
[~,p_pe_incor,~,stats_pe_incor] = ttest(beta_joint_incorrect_pe_avg,0);

[~,p_belief,~,stats_belief]             = ttest(beta_joint_correct_belief_avg,0);
[~,p_belief_incor,~,stats_belief_incor] = ttest(beta_joint_incorrect_belief_avg,0);

[~,p_diff_pe,~,stats_diff_pe]             = ttest(beta_joint_correct_pe_avg,beta_joint_incorrect_pe_avg);
[~,p_diff_entropy,~,stats_diff_entropy]   = ttest(beta_joint_correct_entropy_avg,beta_joint_incorrect_entropy_avg);
[~,p_diff_belief,~,stats_diff_belief]     = ttest(beta_joint_correct_belief_avg,beta_joint_incorrect_belief_avg);




% for last trials PE
beta_joint_lag_correct_belief_avg = mean(beta_joint_lag_correct_belief_all(:,toi_cluster),2);
beta_joint_lag_correct_entropy_avg = mean(beta_joint_lag_correct_entropy_all(:,toi_cluster),2);
beta_joint_lag_correct_pe_avg = mean(beta_joint_lag_correct_pe_all(:,toi_cluster),2);

beta_joint_lag_incorrect_belief_avg = mean(beta_joint_lag_incorrect_belief_all(:,toi_cluster),2);
beta_joint_lag_incorrect_entropy_avg = mean(beta_joint_lag_incorrect_entropy_all(:,toi_cluster),2);
beta_joint_lag_incorrect_pe_avg = mean(beta_joint_lag_incorrect_pe_all(:,toi_cluster),2);


[~,p_pe,~,stats_pe]             = ttest(beta_joint_lag_correct_pe_avg,0);
[~,p_pe_incor,~,stats_pe_incor] = ttest(beta_joint_lag_incorrect_pe_avg,0);

[~,p_belief,~,stats_belief]             = ttest(beta_joint_lag_correct_belief_avg,0);
[~,p_belief_incor,~,stats_belief_incor] = ttest(beta_joint_lag_incorrect_belief_avg,0);

[~,p_diff_pe,~,stats_diff_pe]             = ttest(beta_joint_lag_correct_pe_avg,beta_joint_lag_incorrect_pe_avg);
[~,p_diff_entropy,~,stats_diff_entropy]   = ttest(beta_joint_lag_correct_entropy_avg,beta_joint_lag_incorrect_entropy_avg);
[~,p_diff_belief,~,stats_diff_belief]     = ttest(beta_joint_lag_correct_belief_avg,beta_joint_lag_incorrect_belief_avg);

mean(beta_joint_lag_correct_belief_avg)
mean(beta_joint_lag_incorrect_belief_avg)

mean(beta_joint_lag_correct_entropy_avg)
mean(beta_joint_lag_incorrect_entropy_avg)

mean(beta_joint_lag_correct_pe_avg)
mean(beta_joint_lag_incorrect_pe_avg)







%
% subplot(3,2,3)
% hold on
% plot_mean_sem(time, beta_joint_lag_correct_pe_all, 'k', 'PE | belief, entropy, correct trials');
% plot_mean_sem(time, beta_joint_lag_incorrect_pe_all, 'r', 'PE | belief, entropy, incorrect trials');
% yline(0, '--');
% xline(0, ':');
% xlabel('Time (s)');
% ylabel('Partial regression beta');
% title('Joint regression: neural evidence ~ belief + entropy + PE (t-1)');
% legend('Location','best');
% box off;
%
% subplot(3,2,4)
% hold on
% plot_mean_sem(time, beta_joint_lag_correct_belief_all, 'k', 'Belief | entropy, correct trials, PE');
% plot_mean_sem(time, beta_joint_lag_incorrect_belief_all, 'r', 'Belief | entropy, PE, incorrect trials');
% yline(0, '--');
% xline(0, ':');
% xlabel('Time (s)');
% ylabel('Partial regression beta');
% title('Joint regression: neural evidence ~ belief + entropy + PE (t-1)');
% legend('Location','best');
% box off;

subplot(2,3,3)

N = 50;
color1 = settings.colour_scheme_1(7, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(23, :); % Should also be a 1x3 vector


scattercorrect = scatter(.9, beta_joint_lag_correct_pe_avg, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color2, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;
scatterincorrect = scatter(1.1, beta_joint_lag_incorrect_pe_avg, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', color1, 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


[f, xi] = ksdensity(beta_joint_lag_correct_pe_avg);
fill(0.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color2)

% Second kernel density estimation and fill, mirrored
[f, xi] = ksdensity(beta_joint_lag_incorrect_pe_avg);
fill(1.2 + (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', color1)

for i = 1:N
    hold on;



    line([.9 1.1], [beta_joint_lag_correct_pe_avg(i, :), beta_joint_lag_incorrect_pe_avg(i, :)], 'Color', [0.5 0.5 0.5]);
end



hold on
set(gca,'TickDir','out')
ylabel('Partial beta regressors')
xticks([.7 1.3])
xticklabels({'Correct', 'Incorrect'})
hline(0)
xlabel('Trial type')
set(gca,'FontSize',22)
box off


