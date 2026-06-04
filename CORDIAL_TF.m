
clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';
settings.path_functions     = '//Users/kerrenadmin/Desktop/Other_projects/Dimensionality_ripples_Casper_and_Bernhard/';

settings.subjects           = {'08', '09', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'};

settings.data_dir           = [settings.base_path,'Analyses_matlab/preprocessed/'];
settings.save_dir           = [settings.base_path,'ERP_output/'];

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/MVPA-Light-master'))
addpath(genpath([settings.path_functions,'ripple_project_publication_for_replication/main_analyses/Slythm']))
addpath([settings.path_functions,'ripple_project_publication_for_replication/subfunctions'])
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/help_functions'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/plotting'))

settings.colour_map = brewermap(30,'RdBu');


%% TFR settings

settings.bs_correct             = 1; % 0 = none | 1 = % baseline change | 2 = zscore across time
settings.bs_period              = [-.5 -.1]; % for option 1 above

settings.TOI                    = [-1 4]; % time around onset
settings.fsample                = 250;
settings.timesteps              = (1/settings.fsample)*5; % for TFR
settings.FOI                    = [2:1:10];

settings.cycles                         = ceil(settings.FOI * 0.5); % ~ 500 ms for each frequency
settings.cycles(settings.cycles < 3)    = 3;
settings.theta     = 3:7;

settings.TFR_padding = ceil(max((1./settings.FOI).*settings.cycles)/2); % to ensure sufficient time for spectral resolution is available


% Channel sel
settings.pick_channels  = 1;
settings.combine_planar = 1;

% settings.channel = {'MEG2012+2013', 'MEG2022+2023', 'MEG2032+2033', 'MEG2042+2043', 'MEG2112+2113', 'MEG2122+2123', 'MEG2312+2313', 'MEG2332+2333', 'MEG2342+2343'};

settings.frontal_channel = {'MEG0522+0523','MEG0812+0813', 'MEG0912+0913','MEG0512+0513','MEG0922+0923'...
    , 'MEG0532+0533','MEG0822+0823', 'MEG0942+0943'...
    ,'MEG0312+0313', 'MEG0542+0543', 'MEG0612+0613', 'MEG1012+1013', 'MEG1022+1023', 'MEG0932+0933','MEG1212+1213'...
    ,'MEG0122+0123','MEG0342+0343', 'MEG0322+0323','MEG0332+0333','MEG0642+0643','MEG0622+0623','MEG1032+1033','MEG1242+1243','MEG1232+1233','MEG1222+1223','MEG1412+1413'...
    'MEG0112+0113','MEG0132+0133','MEG0212+0213','MEG0222+0223','MEG0412+0413','MEG0422+0423','MEG0632+0633','MEG1042+1043','MEG1112+1113','MEG1122+1123','MEG1312+1313','MEG1322+1323','MEG1442+1443'...
    'MEG0142+0143','MEG1512+1513','MEG0242+0243','MEG0232+0233','MEG0442+0443','MEG0432+0433','MEG0712+0713','MEG0722+0723','MEG1142+1143','MEG1132+1133','MEG1342+1343','MEG1332+1333','MEG2612+2613','MEG1432+1433'};

perf    = cell(1,numel(settings.subjects));

numWorkers = 4; %

parpool('local', numWorkers);

parfor isubject = 1:numel(settings.subjects)

    isubject
    tmp = load([settings.data_dir, 'epoched_data_', settings.subjects{isubject}]); % data at 250Hz
    data = tmp.data_tmp;

    trlinfo = cell2mat(data.trialinfo);

    if settings.pick_channels == 1
        cfg                 = [];
        cfg.channel         = {'MEGGRAD'};
        data                = ft_preprocessing(cfg, data);

        if settings.combine_planar == 1
            cfg         = [];
            cfg.method  = 'sum';
            data        = ft_combineplanar(cfg,data);
        end

        cfg             = [];
        cfg.channel     = settings.frontal_channel;
        cfg.keeptrials  = 'yes';
        cfg.removemean  = 'no';

        data    = ft_timelockanalysis(cfg, data);

    elseif settings.pick_channels == 2
        cfg                 = [];
        cfg.channel         = {'MEGMAG'};
        data                = ft_preprocessing(cfg, data);

        cfg             = [];
        cfg.keeptrials  = 'yes';
        cfg.removemean  = 'no';
        data            = ft_timelockanalysis(cfg, data);

    end

    fsample = 1/(data.time(2)-data.time(1));
    cfg             = [];
    cfg.keeptrials  = 'yes';                            % tell fieldtrip to keep individual trial details, rather than averaging across all trials
    cfg.method      = 'wavelet';                        % specify the wavelet method
    cfg.taper       = 'hanning';
    cfg.pad         = 'nextpow2';
    cfg.width       = settings.cycles;                                % specify the number of wavelet cycles
    cfg.output      = 'pow';                            % specify the output (power spectrum here)
    cfg.foi         = settings.FOI;
    cfg.toi         = settings.TOI(1) : settings.timesteps : settings.TOI(2);
    tfr_data        = ft_freqanalysis(cfg, data);

    cfg                 = [];
    cfg.baselinetype    = 'relchange';
    cfg.baseline        = settings.bs_period;
    tfr_data           = ft_freqbaseline(cfg, tfr_data);

    
    squared_power   = tfr_data.powspctrm.^2;
    log_power       = log(squared_power);

    
   
    theta_idx       = find(tfr_data.freq >= settings.theta(1) & tfr_data.freq <= settings.theta(end));

    % Average across frequency bands and z-score
    z_theta     = squeeze(nanmean(zscore(log_power(:,:,theta_idx,:), [],4),3));

%     figure;
%     pow = tfr_data.powspctrm;
%     imagesc(tfr_data.time,tfr_data.freq,squeeze(mean(pow(:,1,:,:))))
%     axis xy

    perf{isubject}.TF      = z_theta;
    perf{isubject}.trl_info = trlinfo;

%     clearvars -except perf settings isubject

end

delete(gcp);

return


%% PLOTTING


 timeaxis  = linspace(-1,4,size(perf{1, 1}.TF,3));


 TOI = nearest(timeaxis,0):nearest(timeaxis,4);

 early_time             = [];
 late_time              = [];
 early_trials_correct   = [];
 late_trials_correct    = [];
 early_trials_incorrect = [];
 late_trials_incorrect  = [];
 correct_trials         = [];
 incorrect_trials       = [];
 first_trial            = [];
 rest_of_trials         = [];
 inference_trial        = [];
 no_inference_trial     = [];
   
for isubject = 1:numel(settings.subjects)

    trlinfo = perf{1, isubject}.trl_info;

    % early vs late time points
    sz_time = size(TOI,2);

    half_time = floor(sz_time/2);

    early_time(isubject,:,:)  = squeeze(mean(perf{1, isubject}.TF(:,:,TOI(1:half_time))));
    late_time(isubject,:,:)   = squeeze(mean(perf{1, isubject}.TF(:,:,TOI(half_time+1:end-1))));

    % early vs late trials, correct only
    idx = [trlinfo.trial_nu_within_char] < 5    & [trlinfo.accuracy] == 1;
    idx_2 = [trlinfo.trial_nu_within_char] > 4  & [trlinfo.accuracy] == 1;

    early_trials_correct(isubject,:,:)    = squeeze(mean(perf{1, isubject}.TF(idx,:,:)));
    late_trials_correct(isubject,:,:)     = squeeze(mean(perf{1, isubject}.TF(idx_2,:,:)));

    % early vs late trials, incorrect only
    idx = [trlinfo.trial_nu_within_char] < 5    & [trlinfo.accuracy] == 0;
    idx_2 = [trlinfo.trial_nu_within_char] > 4  & [trlinfo.accuracy] == 0;

    early_trials_incorrect(isubject,:,:)    = squeeze(mean(perf{1, isubject}.TF(idx,:,:)));
    late_trials_incorrect(isubject,:,:)     = squeeze(mean(perf{1, isubject}.TF(idx_2,:,:)));

    % correct vs incorrect
    idx     = [trlinfo.accuracy] == 1;
    idx_2   = [trlinfo.accuracy] == 0;

    correct_trials(isubject,:,:)      = squeeze(mean(perf{1, isubject}.TF(idx,:,:)));
    incorrect_trials(isubject,:,:)    = squeeze(mean(perf{1, isubject}.TF(idx_2,:,:)));

    % early vs late trials, correct only
    idx = [trlinfo.trial_nu_within_char] < 2;
    idx_2 = [trlinfo.trial_nu_within_char] > 1;

    first_trial(isubject,:,:)    = squeeze(mean(perf{1, isubject}.TF(idx,:,:)));
    rest_of_trials(isubject,:,:)     = squeeze(mean(perf{1, isubject}.TF(idx_2,:,:)));

       % early vs late trials, correct only
    idx = find([trlinfo.trial_nu_within_char] < 2  & [trlinfo.accuracy] == 0);

    acc_vector = [trlinfo.accuracy];

    idx_inference = find(acc_vector(idx+1) == 1);

    idx_inference = idx(idx_inference)+1;

    idx_no_inference = find(acc_vector(idx+1) == 0);

    idx_no_inference = idx(idx_no_inference)+1;

    inference_trial(isubject,:,:)    = squeeze(mean(perf{1, isubject}.TF(idx_inference,:,:)));
    no_inference_trial(isubject,:,:)     = squeeze(mean(perf{1, isubject}.TF(idx_no_inference,:,:)));

end


%% first trial vs rest of trials

filename    = 'neuromag306cmb.lay';
cfg         = [];
cfg.layout  = filename;
layout      = ft_prepare_layout(cfg);

chann_idx = ismember(layout.label,settings.frontal_channel);


% Filter the layout
filtered_layout = layout;
filtered_layout.pos = layout.pos(chann_idx, :);
filtered_layout.width = layout.width(chann_idx);
filtered_layout.height = layout.height(chann_idx);
filtered_layout.label = layout.label(chann_idx);

% Prepare the neighbours using the filtered layout
cfg = [];
cfg.method = 'triangulation';
cfg.layout = filtered_layout;
cfg.channel = filtered_layout.label; % Ensure channel selection
neighbours_1 = ft_prepare_neighbours(cfg);

cfg        = [];
cfg.method = 'triangulation';
cfg.layout = layout;
neighbours = ft_prepare_neighbours(cfg);

chann_idx = ismember(layout.label(1:end-2),settings.frontal_channel);



timeaxis  = linspace(-1,4,size(perf{1, 1}.TF,3));


TOI = nearest(timeaxis,-.5):nearest(timeaxis,1);

timeaxis = timeaxis(TOI);

correct_pow     = {};
incorrect_pow   = {};


cstat = {};

cstat{1}.label               = filtered_layout.label;
cstat{1}.time                = timeaxis;
cstat{1}.individual          = first_trial(:,:,TOI);
cstat{1}.dimord              = 'subj_chan_time';
cstat{1}.avg                 = squeeze(mean(cstat{1}.individual));
cstat{2}                     = cstat{1};
cstat{2}.individual          = rest_of_trials(:,:,TOI);
% cstat{2}.individual = zeros(size(beta_all));

cstat{2}.avg                 = squeeze(mean(cstat{2}.individual));

%
cfg                     = [];
cfg.latency             = [cstat{1}.time(1) cstat{1}.time(end)];
cfg.channel             = filtered_layout.label;
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 0;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = neighbours_1;
cfg.minnbchan           = 2;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(first_trial,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, cstat{:});
length(find(Fieldtripstats.mask))

Fieldtripstats.posclusters(1).prob


%%
cfg             = [];
cfg.alpha       = .05;
cfg.layout      = filtered_layout;
cfg.interactive = 'no';
ft_clusterplot(cfg, Fieldtripstats);

%% positive cluster
latency_time = [cstat{1}.time(1) cstat{1}.time(end)];

cfg                 = [];
cfg.foilim          = 'all';
cfg.toilim          = [-.5 1];
cfg.channel         = 'all';
cfg.keepindividual  = 'yes';
cfg.parameter       = 'individual';                          % which parameter to average (note that in fact this contains PLI not power

GA_one         = ft_timelockgrandaverage(cfg,cstat{1});
GA_two          = ft_timelockgrandaverage(cfg,cstat{2});
% T-test
diff_GA             = GA_one;
[h,p,ci,stats]      = ttest(GA_two.individual, GA_one.individual);
diff_GA.powspctrm   = stats.tstat;


[~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == 1));
[~,TOI1]     = find(squeeze(Fieldtripstats.posclusterslabelmat == 2));
[~,TOI2]     = find(squeeze(Fieldtripstats.posclusterslabelmat == 3));
TOI         = unique(TOI);
TOI1         = unique(TOI1);
TOI2         = unique(TOI2);

TOI = unique([TOI;TOI1;TOI2]);
chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
COI         = find(sum(chan_idx,2)>0);

msk1        = Fieldtripstats.posclusterslabelmat == 1;
msk12        = Fieldtripstats.posclusterslabelmat == 2;
msk13        = Fieldtripstats.posclusterslabelmat == 3;

msk1 = (msk1+msk12+msk13)/3;
msk1 = msk1>0;

statplot                = Fieldtripstats;
statplot.stat           = statplot.stat  .* msk1;
statplot.stat           = squeeze(mean(statplot.stat(:,TOI),3));
statplot                = rmfield(statplot, {'prob', 'posclusters', 'posclusterslabelmat', 'posdistribution', 'cirange', 'mask','ref', 'time'});
statplot.dimord         = 'chan';
cfg                     = [];
cfg.colormap            = flipud(settings.colour_map);
cfg.parameter           = 'stat';
cfg.layout              = filtered_layout;
% cfg.ylim = [4 20];
% cfg.zlim                = [-2 2];
cfg.gridscale           = 360;
cfg.style               = 'both';
cfg.interpolation       = 'v4';
cfg.comment             = 'no';
cfg.marker              = 'on';
cfg.highlight           = 'on';
cfg.highlightsymbol     = '*';
cfg.highlightsize       = 12;
cfg.highlightchannel    = find(statplot.stat);
figure; ft_topoplotER(cfg, statplot);

cfg.latency = [cstat{1}.time(1) cstat{1}.time(end)];


d = squeeze(mean(cstat{1}.individual(:,COI,:),2));

m = squeeze(nanmean(d));
s = nanstd(d)./sqrt(size(d,1));

figure;
boundedline(cstat{1}.time,m,s,'b','alpha');
plot(cstat{1}.time,m,'b','linewidth',2);
hold on

d = squeeze(mean(cstat{2}.individual(:,COI,:),2));

m = squeeze(nanmean(d));
s = nanstd(d)./sqrt(size(d,1));


boundedline(cstat{1}.time,m,s,'r','alpha');
plot(cstat{1}.time,m,'r','linewidth',2);
hold on

stats_time = nearest(cstat{1, 1}.time,cfg.latency(1)):nearest(cstat{1, 1}.time,cfg.latency(2));

sigline   = nan(1,numel(cstat{1, 1}.time));
%         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
sigline(TOI) = 0;

plot(cstat{1, 1}.time,sigline,'r','linewidth',4);

set(gca,'FontSize',16,'FontName','Arial')
xlabel('Time in trial (s)')
ylabel('Amplitude')
set(gca,'TickDir','out')
title('Theta power difference - Beta modulated')

axis tight


xlim([cfg.latency(1), cfg.latency(end)])




%% late vs early time within trials

    timeaxis  = linspace(-1,4,size(perf{1, 1}.TF,3));
     TOI = nearest(timeaxis,0):nearest(timeaxis,4);
     timeaxis = timeaxis(TOI(1:half_time));


   cstat = {};

cstat{1}.label               = filtered_layout.label;
cstat{1}.time                = timeaxis;
cstat{1}.individual          = early_time;
cstat{1}.dimord              = 'subj_chan_time';
cstat{1}.avg                 = squeeze(mean(cstat{1}.individual));
cstat{2}                     = cstat{1};
cstat{2}.individual          = late_time;
% cstat{2}.individual = zeros(size(beta_all));

cstat{2}.avg                 = squeeze(mean(cstat{2}.individual));

%
cfg                     = [];
cfg.latency             = [cstat{1}.time(1) cstat{1}.time(end)];
cfg.channel             = filtered_layout.label;
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 1;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = neighbours_1;
cfg.minnbchan           = 2;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(first_trial,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, cstat{:});
length(find(Fieldtripstats.mask))

Fieldtripstats.posclusters(1).prob


%%
cfg             = [];
cfg.alpha       = .05;
cfg.layout      = filtered_layout;
cfg.interactive = 'no';
ft_clusterplot(cfg, Fieldtripstats);

%% positive cluster
latency_time = [cstat{1}.time(1) cstat{1}.time(end)];

cfg                 = [];
cfg.foilim          = 'all';
cfg.toilim          = [0 2];
cfg.channel         = 'all';
cfg.keepindividual  = 'yes';
cfg.parameter       = 'individual';                          % which parameter to average (note that in fact this contains PLI not power

GA_one         = ft_timelockgrandaverage(cfg,cstat{1});
GA_two          = ft_timelockgrandaverage(cfg,cstat{2});
% T-test
diff_GA             = GA_one;
[h,p,ci,stats]      = ttest(GA_two.individual, GA_one.individual);
diff_GA.powspctrm   = stats.tstat;


% check number of clusters below .05
prob_values = [Fieldtripstats.posclusters.prob]; % assuming prob is a scalar structure array
nu_clusters = numel(find(prob_values < 0.05));

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    statplot                = Fieldtripstats;
    statplot.stat           = statplot.stat  .* msk1;
    statplot.stat           = squeeze(mean(statplot.stat(:,TOI),3));
    statplot                = rmfield(statplot, {'prob', 'posclusters', 'posclusterslabelmat', 'posdistribution', 'cirange', 'mask','ref', 'time'});
    statplot.dimord         = 'chan';
    cfg                     = [];
    cfg.colormap            = flipud(settings.colour_scheme_1);
    cfg.parameter           = 'stat';
    cfg.layout              = filtered_layout;
    % cfg.ylim = [4 20];
    cfg.zlim                = [-2 2];
    cfg.gridscale           = 360;
    cfg.style               = 'fill';
    cfg.interpolation       = 'v4';
    cfg.comment             = 'no';
    cfg.marker              = 'on';
    cfg.highlight           = 'on';
    cfg.highlightsymbol     = '*';
    cfg.highlightsize       = 12;
    cfg.highlightchannel    = find(statplot.stat);
    figure; ft_topoplotER(cfg, statplot);

    cfg.latency = [cstat{1}.time(1) cstat{1}.time(end)];

end

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    d = squeeze(mean(cstat{1}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));

    figure;
    boundedline(cstat{1}.time,m,s,'b','alpha');
    plot(cstat{1}.time,m,'b','linewidth',2);
    hold on

    d = squeeze(mean(cstat{2}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));


    boundedline(cstat{1}.time,m,s,'r','alpha');
    plot(cstat{1}.time,m,'r','linewidth',2);
    hold on

    stats_time = nearest(cstat{1, 1}.time,cfg.latency(1)):nearest(cstat{1, 1}.time,cfg.latency(2));

    sigline   = nan(1,numel(cstat{1, 1}.time));
    %         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
    sigline(TOI) = 0;

    plot(cstat{1, 1}.time,sigline,'r','linewidth',4);

    set(gca,'FontSize',16,'FontName','Arial')
    xlabel('Time in trial (s)')
    ylabel('Amplitude')
    set(gca,'TickDir','out')
    title('Theta power difference - Beta modulated')

    axis tight


    xlim([cfg.latency(1), cfg.latency(end)])

end


    %% early vs late trials

     timeaxis  = linspace(-1,4,size(perf{1, 1}.TF,3));
   

   cstat = {};

cstat{1}.label               = filtered_layout.label;
cstat{1}.time                = timeaxis;
cstat{1}.individual          = early_trials_correct;
cstat{1}.dimord              = 'subj_chan_time';
cstat{1}.avg                 = squeeze(mean(cstat{1}.individual));
cstat{2}                     = cstat{1};
cstat{2}.individual          = late_trials_correct;
% cstat{2}.individual = zeros(size(beta_all));

cstat{2}.avg                 = squeeze(mean(cstat{2}.individual));

%
cfg                     = [];
cfg.latency             = [cstat{1}.time(1) cstat{1}.time(end)];
cfg.channel             = filtered_layout.label;
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = 1;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = neighbours_1;
cfg.minnbchan           = 2;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(first_trial,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, cstat{:});
length(find(Fieldtripstats.mask))

Fieldtripstats.posclusters(1).prob


%%
cfg             = [];
cfg.alpha       = .05;
cfg.layout      = filtered_layout;
cfg.interactive = 'no';
ft_clusterplot(cfg, Fieldtripstats);

%% positive cluster
latency_time = [cstat{1}.time(1) cstat{1}.time(end)];

cfg                 = [];
cfg.foilim          = 'all';
cfg.toilim          = [-1 4];
cfg.channel         = 'all';
cfg.keepindividual  = 'yes';
cfg.parameter       = 'individual';                          % which parameter to average (note that in fact this contains PLI not power

GA_one         = ft_timelockgrandaverage(cfg,cstat{1});
GA_two          = ft_timelockgrandaverage(cfg,cstat{2});
% T-test
diff_GA             = GA_one;
[h,p,ci,stats]      = ttest(GA_two.individual, GA_one.individual);
diff_GA.powspctrm   = stats.tstat;


% check number of clusters below .05
prob_values = [Fieldtripstats.posclusters.prob]; % assuming prob is a scalar structure array
nu_clusters = numel(find(prob_values < 0.05));

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    statplot                = Fieldtripstats;
    statplot.stat           = statplot.stat  .* msk1;
    statplot.stat           = squeeze(mean(statplot.stat(:,TOI),3));
    statplot                = rmfield(statplot, {'prob', 'posclusters', 'posclusterslabelmat', 'posdistribution', 'cirange', 'mask','ref', 'time'});
    statplot.dimord         = 'chan';
    cfg                     = [];
    cfg.colormap            = flipud(settings.colour_scheme_1);
    cfg.parameter           = 'stat';
    cfg.layout              = filtered_layout;
    % cfg.ylim = [4 20];
    cfg.zlim                = [-2 2];
    cfg.gridscale           = 360;
    cfg.style               = 'fill';
    cfg.interpolation       = 'v4';
    cfg.comment             = 'no';
    cfg.marker              = 'on';
    cfg.highlight           = 'on';
    cfg.highlightsymbol     = '*';
    cfg.highlightsize       = 12;
    cfg.highlightchannel    = find(statplot.stat);
    figure; ft_topoplotER(cfg, statplot);

    cfg.latency = [cstat{1}.time(1) cstat{1}.time(end)];

end

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    d = squeeze(mean(cstat{1}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));

    figure;
    boundedline(cstat{1}.time,m,s,'b','alpha');
    plot(cstat{1}.time,m,'b','linewidth',2);
    hold on

    d = squeeze(mean(cstat{2}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));


    boundedline(cstat{1}.time,m,s,'r','alpha');
    plot(cstat{1}.time,m,'r','linewidth',2);
    hold on

    stats_time = nearest(cstat{1, 1}.time,cfg.latency(1)):nearest(cstat{1, 1}.time,cfg.latency(2));

    sigline   = nan(1,numel(cstat{1, 1}.time));
    %         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
    sigline(TOI) = 0;

    plot(cstat{1, 1}.time,sigline,'r','linewidth',4);

    set(gca,'FontSize',16,'FontName','Arial')
    xlabel('Time in trial (s)')
    ylabel('Amplitude')
    set(gca,'TickDir','out')
    title('Theta power difference - Beta modulated')

    axis tight


    xlim([cfg.latency(1), cfg.latency(end)])

end



    %% correct vs incorrect trials


      timeaxis  = linspace(-1,4,size(perf{1, 1}.TF,3));
   

   cstat = {};

cstat{1}.label               = filtered_layout.label;
cstat{1}.time                = timeaxis;
cstat{1}.individual          = correct_trials;
cstat{1}.dimord              = 'subj_chan_time';
cstat{1}.avg                 = squeeze(mean(cstat{1}.individual));
cstat{2}                     = cstat{1};
cstat{2}.individual          = incorrect_trials;
% cstat{2}.individual = zeros(size(beta_all));

cstat{2}.avg                 = squeeze(mean(cstat{2}.individual));

%
cfg                     = [];
cfg.latency             = [cstat{1}.time(1) cstat{1}.time(end)];
cfg.channel             = filtered_layout.label;
cfg.statistic           = 'depsamplesT';
cfg.method              = 'montecarlo'; % 'montecarlo' 'analytic';
cfg.correctm            = 'cluster'; % 'no', cluster;
cfg.alpha               = .05;
cfg.clusteralpha        = .05;
cfg.tail                = -1;
cfg.correcttail         = 'alpha'; % alpha prob no
cfg.neighbours          = neighbours_1;
cfg.minnbchan           = 2;
cfg.avgovertime         = 'no';    % 'no' 'yes'
cfg.avgoverchan         = 'no';
cfg.computecritval      = 'yes';

cfg.numrandomization    = 500;%'all';

cfg.clusterstatistic    = 'maxsum'; % 'maxsum', 'maxsize', 'wcm'
cfg.clustertail         = cfg.tail;
cfg.parameter           = 'individual';

nSub = size(first_trial,1);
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
[Fieldtripstats] = ft_timelockstatistics(cfg, cstat{:});
length(find(Fieldtripstats.mask))

Fieldtripstats.posclusters(1).prob


%%
cfg             = [];
cfg.alpha       = .05;
cfg.layout      = filtered_layout;
cfg.interactive = 'no';
ft_clusterplot(cfg, Fieldtripstats);

%% positive cluster
latency_time = [cstat{1}.time(1) cstat{1}.time(end)];

cfg                 = [];
cfg.foilim          = 'all';
cfg.toilim          = [-1 4];
cfg.channel         = 'all';
cfg.keepindividual  = 'yes';
cfg.parameter       = 'individual';                          % which parameter to average (note that in fact this contains PLI not power

GA_one         = ft_timelockgrandaverage(cfg,cstat{1});
GA_two          = ft_timelockgrandaverage(cfg,cstat{2});
% T-test
diff_GA             = GA_one;
[h,p,ci,stats]      = ttest(GA_two.individual, GA_one.individual);
diff_GA.powspctrm   = stats.tstat;


% check number of clusters below .05
prob_values = [Fieldtripstats.posclusters.prob]; % assuming prob is a scalar structure array
nu_clusters = numel(find(prob_values < 0.05));

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    statplot                = Fieldtripstats;
    statplot.stat           = statplot.stat  .* msk1;
    statplot.stat           = squeeze(mean(statplot.stat(:,TOI),3));
    statplot                = rmfield(statplot, {'prob', 'posclusters', 'posclusterslabelmat', 'posdistribution', 'cirange', 'mask','ref', 'time'});
    statplot.dimord         = 'chan';
    cfg                     = [];
    cfg.colormap            = flipud(settings.colour_scheme_1);
    cfg.parameter           = 'stat';
    cfg.layout              = filtered_layout;
    % cfg.ylim = [4 20];
    cfg.zlim                = [-2 2];
    cfg.gridscale           = 360;
    cfg.style               = 'fill';
    cfg.interpolation       = 'v4';
    cfg.comment             = 'no';
    cfg.marker              = 'on';
    cfg.highlight           = 'on';
    cfg.highlightsymbol     = '*';
    cfg.highlightsize       = 12;
    cfg.highlightchannel    = find(statplot.stat);
    figure; ft_topoplotER(cfg, statplot);

    cfg.latency = [cstat{1}.time(1) cstat{1}.time(end)];

end

for icluster = 1:nu_clusters

    [~,TOI]     = find(squeeze(Fieldtripstats.posclusterslabelmat == icluster));
    TOI         = unique(TOI);
    chan_idx    = squeeze(Fieldtripstats.posclusterslabelmat(:,TOI));
    COI         = find(sum(chan_idx,2)>0);

    msk1        = Fieldtripstats.posclusterslabelmat == icluster;

    d = squeeze(mean(cstat{1}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));

    figure;
    boundedline(cstat{1}.time,m,s,'b','alpha');
    plot(cstat{1}.time,m,'b','linewidth',2);
    hold on

    d = squeeze(mean(cstat{2}.individual(:,COI,:),2));

    m = squeeze(nanmean(d));
    s = nanstd(d)./sqrt(size(d,1));


    boundedline(cstat{1}.time,m,s,'r','alpha');
    plot(cstat{1}.time,m,'r','linewidth',2);
    hold on

    stats_time = nearest(cstat{1, 1}.time,cfg.latency(1)):nearest(cstat{1, 1}.time,cfg.latency(2));

    sigline   = nan(1,numel(cstat{1, 1}.time));
    %         sigline(stats_time(Fieldtripstats.mask==1)) = m(stats_time(Fieldtripstats.mask==1));
    sigline(TOI) = 0;

    plot(cstat{1, 1}.time,sigline,'r','linewidth',4);

    set(gca,'FontSize',16,'FontName','Arial')
    xlabel('Time in trial (s)')
    ylabel('Amplitude')
    set(gca,'TickDir','out')
    title('Theta power difference - Beta modulated')

    axis tight


    xlim([cfg.latency(1), cfg.latency(end)])

end

