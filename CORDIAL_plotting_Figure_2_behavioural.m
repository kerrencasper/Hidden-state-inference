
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


%% Figure 1 - behaviour
%% Figure 2 - ERP and TF
%% Figure 3 - Dimensionality transformation

load behavioural_results

main_result = behavioural_results;

results         = [];
results_plot    = [];
for iphases = 1:5 % all phases done separately, plotted in a 3 by 3 matrix

    for isubject = 1:length(settings.subjects)

        if iphases == 1 || iphases == 5

            if sum(strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}))) > 0

                idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) &  strcmp(main_result{1, isubject}.correct_response, "1") &  strcmp(main_result{1, isubject}.response, "blue"));
                main_result{1, isubject}.accuracy(idx) = 1;
            else

                idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) &  strcmp(main_result{1, isubject}.correct_response, "1") &  strcmp(main_result{1, isubject}.response, "blue"));
                main_result{1, isubject}.accuracy(idx) = 1;
            end

        elseif iphases == 2


            if sum(strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}))) > 0
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) &  main_result{1, isubject}.accuracy == 1);
                else
                    idx = strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}));
                end
            else
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) &  main_result{1, isubject}.accuracy == 1);
                else
                    idx = strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases}));
                end
            end

        else

            if sum(strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases}))) > 0
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) &  main_result{1, isubject}.accuracy == 1 & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                else
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh_alt{iphases})) & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                end
            else
                if settings.accuracy == 1
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) &  main_result{1, isubject}.accuracy == 1 & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                else
                    idx = (strcmp(main_result{1, isubject}.phase, sprintf('%s',settings.phases_beh{iphases})) & ~strcmp(main_result{1, isubject}.reward_1,main_result{1, isubject}.reward_2));
                end
            end

        end

        data_tmp = main_result{1, isubject}(idx,:);

        % Modify the field name to make it valid
        field_name = regexprep(settings.phases_beh{iphases}, '[^a-zA-Z0-9_]', '_');

        % Create the necessary fields if they don't exist
        if ~isfield(results_plot, field_name)
            results_plot.(field_name) = struct();
        end

        if ~isfield(results_plot.(field_name), 'RT')
            results_plot.(field_name).RT = struct();
        end

        if ~isfield(results_plot.(field_name).RT, 'avg')
            results_plot.(field_name).RT.avg = struct();
        end


        if iphases == 2

            for idim = 1:length(settings.dim_dimensions)
                field_name_dim = regexprep(settings.dim_dimensions{idim}, '[^a-zA-Z0-9_]', '_');
                if ~isfield(results_plot.(field_name), (field_name_dim))
                    results_plot.(field_name).(field_name_dim) = struct();
                    if ~isfield(results_plot.(field_name).(field_name_dim),'RT')
                        results_plot.(field_name).(field_name_dim).RT = [];
                        results_plot.(field_name).(field_name_dim).acc = [];
                    end
                end
                idx = strcmp(data_tmp.dim_trained, settings.dim_dimensions{idim});
                if sum(idx) == 0
                    results_plot.dim_learning.(field_name_dim).acc(isubject,:) = NaN;
                    results_plot.dim_learning.(field_name_dim).RT(isubject,:)  = NaN;
                else
                    results_plot.dim_learning.(field_name_dim).acc(isubject,:) = mean(data_tmp.accuracy(idx));
                    results_plot.dim_learning.(field_name_dim).RT(isubject,:)  = mean(str2double(data_tmp.reaction_time(idx)));
                end
            end

        end


        % Assign the value
        results_plot.(field_name).RT.avg.mean(1, isubject) = nanmean(str2double(data_tmp.reaction_time));
        results_plot.(field_name).RT.avg.se(1,isubject)    = nanstd(str2double(data_tmp.reaction_time))/sqrt(length(data_tmp.reaction_time));
        results_plot.(field_name).acc.avg.mean(1,isubject) = nanmean(data_tmp.accuracy);
        results_plot.(field_name).acc.avg.se(1,isubject)   = nanstd(data_tmp.accuracy)/sqrt(length(data_tmp.accuracy));



        if iphases == 4
            % find all positions
            reward_structure    = data_tmp.reward_structure;


            to_add      = [];
            to_add_rt   = [];
            counter     = 0;
            for ipos = 1:8
                idx = data_tmp.trial_nu_within_char == ipos;

                if ipos == 1
                    idx_where = find(idx);
                    for inum = 1:length(idx_where)

                        if idx_where(inum) ~= 1
                            rew_str = data_tmp.reward_structure(idx_where(inum));
                            if ~strcmp(rew_str,data_tmp.reward_structure(idx_where(inum)-1))
                                counter             = counter +1;
                                to_add(counter)     = data_tmp.accuracy(idx_where(inum));
                                to_add_rt(counter)  = str2double(data_tmp.reaction_time(idx_where(inum)));
                            end
                            %                         else
                            %                             counter             = counter +1;
                            %                             to_add(counter)     = data_tmp.accuracy(idx_where(1));
                            %                             to_add_rt(counter)  = str2double(data_tmp.reaction_time(idx_where(1)));
                        end
                    end
                    results.(sprintf('%s%i', 'accuracy_',ipos))(isubject,:) = nanmean(to_add);
                    results.(sprintf('%s%i', 'rt_',ipos))(isubject,:)       = nanmean(to_add_rt);

                else
                    results.(sprintf('%s%i', 'accuracy_',ipos))(isubject,:) = nanmean(data_tmp.accuracy(idx));
                    results.(sprintf('%s%i', 'rt_',ipos))(isubject,:)       = nanmean(str2double(data_tmp.reaction_time(idx)));

                end
            end
        end

    end
end

mean(results_plot.dim_learning.acc.avg.mean)
std(results_plot.dim_learning.acc.avg.mean)/sqrt(length(results_plot.dim_learning.acc.avg.mean))


mean(results_plot.reward_learning.acc.avg.mean)
std(results_plot.reward_learning.acc.avg.mean)/sqrt(length(results_plot.reward_learning.acc.avg.mean))


data                = {};
data_loc_rt         = {};
data_loc_acc        = {};
data_rt_pos         = {};
data_dim_acc        = {};
data_dim_RT         = {};
data_acc_hypothesis = {};
data_acc            = {};

data_loc_rt{1, 1}   = results_plot.localiser_1.RT.avg.mean';
data_loc_rt{1, 2}   = results_plot.localiser_2.RT.avg.mean';
data_loc_acc{1, 1}  = results_plot.localiser_1.acc.avg.mean';
data_loc_acc{1, 2}  = results_plot.localiser_2.acc.avg.mean';
data_acc{1, 1}      = results_plot.serial_reversal_learning.acc.avg.mean';

data{1,1}          = results_plot.serial_reversal_learning.RT.avg.mean';

data_rt_pos{1, 1} = results.rt_1;
data_rt_pos{2, 1} = results.rt_2;
data_rt_pos{3, 1} = results.rt_3;
data_rt_pos{4, 1} = results.rt_4;
data_rt_pos{5, 1} = results.rt_5;
data_rt_pos{6, 1} = results.rt_6;
data_rt_pos{7, 1} = results.rt_7;
data_rt_pos{8, 1} = results.rt_8;

data_acc_pos{1, 1} = results.accuracy_1;
data_acc_pos{2, 1} = results.accuracy_2;
data_acc_pos{3, 1} = results.accuracy_3;
data_acc_pos{4, 1} = results.accuracy_4;
data_acc_pos{5, 1} = results.accuracy_5;
data_acc_pos{6, 1} = results.accuracy_6;
data_acc_pos{7, 1} = results.accuracy_7;
data_acc_pos{8, 1} = results.accuracy_8;


data_dim_acc{1, 1} = results_plot.dim_learning.wheels.acc;
data_dim_acc{1, 2} = results_plot.dim_learning.rear_wing.acc;
data_dim_acc{1, 3} = results_plot.dim_learning.window.acc;

data_dim_RT{1, 1} = results_plot.dim_learning.wheels.RT;
data_dim_RT{1, 2} = results_plot.dim_learning.rear_wing.RT;
data_dim_RT{1, 3} = results_plot.dim_learning.window.RT;


data_acc_hypothesis{1, 1} = results.accuracy_8;
data_acc_hypothesis{2, 1} = results.accuracy_1;
data_acc_hypothesis{3, 1} = results.accuracy_2;
data_acc_hypothesis{4, 1} = results.accuracy_3;
data_acc_hypothesis{5, 1} = results.accuracy_4;
data_acc_hypothesis{6, 1} = results.accuracy_5;



%%
%----------------------------------------------------------------------
%----------------------------------------------------------------------
%------------------------------FIGURE 2--------------------------------
%----------------------------------------------------------------------
%----------------------------------------------------------------------

settings.colour_scheme_1 = flipud(brewermap(30,'RdBu'));
figure('units','normalized','outerposition',[0 0 1 1]);
clear hlegend
clear h

gcf = subplot(3,2,1);

h   = rm_raincloud(data, [settings.colour_scheme_1(23,:)],1);
xlabel('RT (sec)')
% hlegend(1) = h.p{1,1};
% ax = legend(hlegend, {'serial reversal learning'},'Location','NorthEast');
set(gca,'TickDir','out')
set(gca,'FontSize',24)
yticklabels({' '})
ylabel('Ksdensity')
% ax = text(1.2,1,sprintf('p = < .001'));
ax.FontSize = 18;
axis tight

mean_rt = mean(data{1, 1}  )
sem_rt = std(data{1, 1})/sqrt(size(data{1, 1},1))

gcf = subplot(3,2,2);

h   = rm_raincloud(data_acc, [settings.colour_scheme_1(23,:)],1);
xlabel('Accuracy')
% hlegend(1) = h.p{1,1};
% ax = legend(hlegend, {'serial reversal learning'},'Location','NorthWest');
set(gca,'TickDir','out')
set(gca,'FontSize',24)
yticklabels({' '})
ylabel('Ksdensity')
% ax = text(1.2,1,sprintf('p = < .001'));
ax.FontSize = 18;
axis tight

mean_acc = mean(data_acc{1, 1}  )
sem_acc = std(data{1, 1})/sqrt(size(data_acc{1, 1},1))


%----------------------------------------------------------------------
%----------------------------------------------------------------------
%---------------------------each position------------------------------
%----------------------------------------------------------------------
%----------------------------------------------------------------------
%----------------------------------------------------------------------


gcf = subplot(3,2,3);

settings.colour_scheme_1 = brewermap(50,'Reds');

glm_fit = [];
yfit = [];

for isubject = 1:length(settings.subjects)
    x = [data_rt_pos{1, 1}(isubject,1),1;data_rt_pos{2, 1}(isubject,1),2;data_rt_pos{3, 1}(isubject,1),3;data_rt_pos{4, 1}(isubject,1),4;data_rt_pos{5, 1}(isubject,1),5;data_rt_pos{6, 1}(isubject,1),6;data_rt_pos{7, 1}(isubject,1),7;data_rt_pos{8, 1}(isubject,1),8];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5,6,7,8]);
end

[stats.glm.pval.all_positions.RT,~,stat] = signrank(glm_fit,0);
% results_plot.ser.all_positions.CohensD(1,:) = stat.zval/sqrt(length(settings.subjects));

h   = rm_raincloud(data_rt_pos, [settings.colour_scheme_1(7,:)],0,'ks',[],settings.colour_scheme_1,yfit);
h.p{1, 1}.FaceColor = settings.colour_scheme_1(11,:);
h.p{2, 1}.FaceColor = settings.colour_scheme_1(13,:);
h.p{3, 1}.FaceColor = settings.colour_scheme_1(15,:);
h.p{4, 1}.FaceColor = settings.colour_scheme_1(17,:);
h.p{5, 1}.FaceColor = settings.colour_scheme_1(19,:);
h.p{6, 1}.FaceColor = settings.colour_scheme_1(20,:);
h.p{7, 1}.FaceColor = settings.colour_scheme_1(26,:);
h.p{8, 1}.FaceColor = settings.colour_scheme_1(30,:);

hold on
set(gca,'TickDir','out')
xlabel('RT (sec)')
set(gca,'FontSize',24)
% yticks([.3 10 30 50 70 90 110 130])
yticklabels({'8th', '7th', '6th', '5th', '4th', '3rd', '2nd', '1st'})
axis tight
range=axis;

hold on
ax = line([nanmean(yfit(:,8)) nanmean(yfit(:,1))],[0 range(4)-1],'LineWidth',5);
ax.Color = settings.colour_scheme_1(50,:);

gcf     = subplot(3,2,4);
glm_fit = [];
yfit    = [];

for isubject = 1:length(settings.subjects)

    x = [data_acc_pos{1, 1}(isubject,1),1;data_acc_pos{2, 1}(isubject,1),2;data_acc_pos{3, 1}(isubject,1),3;data_acc_pos{4, 1}(isubject,1),4;data_acc_pos{5, 1}(isubject,1),5;data_acc_pos{6, 1}(isubject,1),6;data_acc_pos{7, 1}(isubject,1),7;data_acc_pos{8, 1}(isubject,1),8];
    [bb,dev,~] = glmfit(x(:,2),x(:,1),'normal');
    glm_fit(isubject,:) = bb(2,1);
    yfit(isubject,:) = polyval([bb(2,1),bb(1,1)],[1,2,3,4,5,6,7,8]);
end

[stats.glm.pval.all_positions.acc,~,stat] = signrank(glm_fit,0);

[~, p_val_first_pos, ~, stat] = ttest(data_acc_pos{1, 1},.5)




h   = rm_raincloud(data_acc_pos, [settings.colour_scheme_1(7,:)],0,'ks',[],settings.colour_scheme_1,yfit);
h.p{1, 1}.FaceColor = settings.colour_scheme_1(11,:);
h.p{2, 1}.FaceColor = settings.colour_scheme_1(13,:);
h.p{3, 1}.FaceColor = settings.colour_scheme_1(15,:);
h.p{4, 1}.FaceColor = settings.colour_scheme_1(17,:);
h.p{5, 1}.FaceColor = settings.colour_scheme_1(19,:);
h.p{6, 1}.FaceColor = settings.colour_scheme_1(20,:);
h.p{7, 1}.FaceColor = settings.colour_scheme_1(26,:);
h.p{8, 1}.FaceColor = settings.colour_scheme_1(30,:);

hold on
set(gca,'TickDir','out')
xlabel('Accuracy')
set(gca,'FontSize',24)
% yticks([.3 10 30 50 70 90 110 130])
yticklabels({'8th', '7th', '6th', '5th', '4th', '3rd', '2nd', '1st'})
hold on
axis tight
range=axis;

hold on
ax = line([nanmean(yfit(:,8)) nanmean(yfit(:,1))],[0 range(4)-3],'LineWidth',5);
ax.Color = settings.colour_scheme_1(50,:);

range=axis;
ax = line([.5 .5],[range(3) range(4)],'LineWidth',3,'LineStyle','--');
ax.Color = [0.4 0.4 0.4];




% plot last trial 1st-2nd-3rd-4th

gcf     = subplot(3,2,5);

h   = rm_raincloud(data_acc_hypothesis, [settings.colour_scheme_1(7,:)],0,'ks',[],settings.colour_scheme_1,yfit);
h.p{1, 1}.FaceColor = settings.colour_scheme_1(21,:);
h.p{2, 1}.FaceColor = settings.colour_scheme_1(1,:);
h.p{3, 1}.FaceColor = settings.colour_scheme_1(6,:);
h.p{4, 1}.FaceColor = settings.colour_scheme_1(11,:);
h.p{5, 1}.FaceColor = settings.colour_scheme_1(16,:);
h.p{6, 1}.FaceColor = settings.colour_scheme_1(20,:);


hold on
set(gca,'TickDir','out')
xlabel('Accuracy')
set(gca,'FontSize',24)
% yticks([.3 10 30 50 70 90 110 130])
yticklabels({'5th','4th', '3rd', '2nd', '1st', 'last'})
ylabel('Trial within character')
axis tight
range=axis;

range=axis;
ax = line([.5 .5],[range(3) range(4)],'LineWidth',3,'LineStyle','--');
ax.Color = [0.4 0.4 0.4];

ax = line([range(1) range(2)],[27 27],'LineWidth',3,'LineStyle','--');
ax.Color = [0.4 0.4 0.4];




