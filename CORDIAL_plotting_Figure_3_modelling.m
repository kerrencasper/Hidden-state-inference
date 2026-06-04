%% FIGURE 5 - modelling

clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

[~,ftpath]=ft_version;

%% path settings
settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';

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


%% model outputs

clear

settings.colour_scheme_1 = brewermap(30,'RdBu');

load perf_HSI_action_all
load perf_Q_counterfactual_action_all
load perf_Q_forgetting_action_all
load perf_Q_normal_action_all


HSI = [];
Q_N = [];
Q_C = [];
Q_F = [];

for isubject = 1:length(perf_HSI)


    HSI.max_belief_all(isubject,:)      = perf_HSI{isubject}.beliefs;
    HSI.prediction_context(isubject,:)  = mean(perf_HSI{isubject}.predicted_context == perf_HSI{isubject}.data.context');
    HSI.prediction_accuracy(isubject,:) = mean(perf_HSI{isubject}.predicted_button_presses == perf_HSI{isubject}.data.button_press);


    HSI.log_like(isubject,:)    = perf_HSI{isubject}.log_likelihood;
    HSI.akaike(isubject,:)      = perf_HSI{isubject}.aic;
    HSI.bic(isubject,:)         = perf_HSI{isubject}.bic;


    Q_N.max_belief_all(isubject,:)      = perf_Q_normal{isubject}.beliefs;
    Q_N.prediction_context(isubject,:)  = mean(perf_Q_normal{isubject}.predicted_context == perf_Q_normal{isubject}.data.context);
    Q_N.prediction_accuracy(isubject,:) = mean(perf_Q_normal{isubject}.predicted_button_presses == perf_Q_normal{isubject}.data.button_press');


    Q_N.log_like(isubject,:)    = perf_Q_normal{isubject}.log_likelihood;
    Q_N.akaike(isubject,:)      = perf_Q_normal{isubject}.aic;
    Q_N.bic(isubject,:)         = perf_Q_normal{isubject}.bic;



    Q_C.max_belief_all(isubject,:)      = perf_Q_counterfactual{isubject}.beliefs;
    Q_C.prediction_context(isubject,:)  = mean(perf_Q_counterfactual{isubject}.predicted_context == perf_Q_counterfactual{isubject}.data.context);
    Q_C.prediction_accuracy(isubject,:) = mean(perf_Q_counterfactual{isubject}.predicted_button_presses == perf_Q_counterfactual{isubject}.data.button_press);


    Q_C.log_like(isubject,:)    = perf_Q_counterfactual{isubject}.log_likelihood;
    Q_C.akaike(isubject,:)      = perf_Q_counterfactual{isubject}.aic;
    Q_C.bic(isubject,:)         = perf_Q_counterfactual{isubject}.bic;



    Q_F.max_belief_all(isubject,:)      = perf_Q_forgetting{isubject}.beliefs;
    Q_F.prediction_context(isubject,:)  = mean(perf_Q_forgetting{isubject}.predicted_context == perf_Q_forgetting{isubject}.data.context);
    Q_F.prediction_accuracy(isubject,:) = mean(perf_Q_forgetting{isubject}.predicted_button_presses == perf_Q_forgetting{isubject}.data.button_press');


    Q_F.log_like(isubject,:)    = perf_Q_forgetting{isubject}.log_likelihood;
    Q_F.akaike(isubject,:)      = perf_Q_forgetting{isubject}.aic;
    Q_F.bic(isubject,:)         = perf_Q_forgetting{isubject}.bic;

end

colors = lines(4);

to_plot = {};

to_plot{1,1} = Q_N.bic;
to_plot{2,1} = Q_F.bic;
to_plot{3,1} = Q_C.bic;
to_plot{4,1} = HSI.bic;

Counter_beats_HSI_BIC = mean(Q_C.bic>HSI.bic)


mean(Q_N.bic);
std(Q_N.bic)./sqrt(length(Q_N.bic));


mean(Q_F.bic);
std(Q_F.bic)./sqrt(length(Q_F.bic));


mean(Q_C.bic);
std(Q_C.bic)./sqrt(length(Q_C.bic));


mean(HSI.bic);
std(HSI.bic)./sqrt(length(HSI.bic));

[~, pvalue_BIC,~,stats_BIC] = ttest(HSI.bic,Q_C.bic);

min_lim = min([min(Q_N.bic),min(Q_F.bic),min(Q_C.bic),min(HSI.bic)]);
max_lim = max([max(Q_N.bic),max(Q_F.bic),max(Q_C.bic),max(HSI.bic)]);

N = 50;
color1 = settings.colour_scheme_1(2, :); % Should be a 1x3 vector
color2 = settings.colour_scheme_1(7, :); % Should also be a 1x3 vector
color3 = settings.colour_scheme_1(21, :); % Should be a 1x3 vector
color4 = settings.colour_scheme_1(28, :); % Should also be a 1x3 vector


figure('units','normalized','outerposition',[0 0 1 1]);


subplot('Position',[.10 .7 .38 .2]);


scattercorrect = scatter(.9, to_plot{1,1}, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(4,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);

set(gca, 'TickDir', 'out');
ylabel('BIC'); 
set(gca, 'FontSize', 20);
hold on;


scattercorrect = scatter(1.5, to_plot{2,1}, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(3,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);


set(gca, 'TickDir', 'out');
ylabel('BIC'); 
set(gca, 'FontSize', 20);

hold on;

scattercorrect = scatter(2.1, to_plot{3,1}, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(2,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);

set(gca, 'TickDir', 'out');
ylabel('BIC'); 
set(gca, 'FontSize', 20);

hold on;

scattercorrect = scatter(2.7, to_plot{4,1}, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(1,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

set(gca, 'TickDir', 'out');
ylabel('BIC'); 
set(gca, 'FontSize', 20);
ylim([min_lim-20 max_lim+20])

xticks([.9 1.5 2.1 2.7])
xticklabels({'QN', 'QF', 'QC', 'HSI'})


% context accuracy
hold on
subplot('Position',[.55 .7 .15 .2]);


to_plot = {};

to_plot{1,1} = Q_N.prediction_context;
to_plot{2,1} = Q_F.prediction_context;
to_plot{3,1} = Q_C.prediction_context;
to_plot{4,1} = HSI.prediction_context;

mean(Q_N.prediction_context)
std(Q_N.prediction_context)./sqrt(length(Q_N.prediction_context))


mean(Q_F.prediction_context)
std(Q_F.prediction_context)./sqrt(length(Q_F.prediction_context))


mean(Q_C.prediction_context)
std(Q_C.prediction_context)./sqrt(length(Q_C.prediction_context))


mean(HSI.prediction_context)
std(HSI.prediction_context)./sqrt(length(HSI.prediction_context))

[~, pvalue_context,~,stats_context] = ttest(HSI.prediction_context,Q_C.prediction_context);


Counter_beats_HSI_context = mean(Q_C.prediction_context<HSI.prediction_context)



scattercorrect = scatter(.9, to_plot{1,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(4,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


scattercorrect = scatter(1.8, to_plot{2,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(3,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


scattercorrect = scatter(2.7, to_plot{3,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(2,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


scattercorrect = scatter(3.6, to_plot{4,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(1,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

set(gca, 'TickDir', 'out');
ylabel('Accuracy'); 
xticks([.9 1.8 2.7 3.6])
xticklabels({'QN', 'QF', 'QC', 'HSI'}); 
xlabel('Model');
title('Fraction correct context')
set(gca, 'FontSize', 20);
ylim([.2 1])
xlim([.8 3.7])


% action accuracy
hold on
subplot('Position',[.78 .7 .15 .2]);


num_participants = length(perf_HSI); % Number of participants
max_trial_pos = 8; % Maximum trial position in a context

% Initialize storage for accuracy across participants
accuracy_HSI = zeros(num_participants, max_trial_pos);
accuracy_QC = zeros(num_participants, max_trial_pos);
accuracy_QF = zeros(num_participants, max_trial_pos);
accuracy_QN = zeros(num_participants, max_trial_pos);

% Loop through each participant
for isubject = 1:num_participants
    for itrl_within = 1:max_trial_pos
        % Get trials at this specific position in a context
        idx = perf_HSI{isubject}.data.trl_within_char == itrl_within;

        % Compute accuracy for each model
        accuracy_HSI(isubject, itrl_within) = mean(perf_HSI{isubject}.predicted_context(idx) == perf_HSI{isubject}.data.context(idx)');
        accuracy_QN(isubject, itrl_within) = mean(perf_Q_normal{isubject}.predicted_context(idx) == perf_Q_normal{isubject}.data.context(idx));
        accuracy_QC(isubject, itrl_within) = mean(perf_Q_counterfactual{isubject}.predicted_context(idx) == perf_Q_counterfactual{isubject}.data.context(idx));
        accuracy_QF(isubject, itrl_within) = mean(perf_Q_forgetting{isubject}.predicted_context(idx) == perf_Q_forgetting{isubject}.data.context(idx));
    end
end

% Compute mean and standard deviation across participants
mean_HSI = mean(accuracy_HSI, 1)
std_HSI = std(accuracy_HSI, [], 1)./sqrt(length(perf_HSI))
mean_QC = mean(accuracy_QC, 1)
std_QC = std(accuracy_QC, [], 1)./sqrt(length(perf_HSI))
mean_QF = mean(accuracy_QF, 1)
std_QF = std(accuracy_QF, [], 1)./sqrt(length(perf_HSI))
mean_QN = mean(accuracy_QN, 1)
std_QN = std(accuracy_QN, [], 1)./sqrt(length(perf_HSI))

% Initialize figure

hold on;
x_range = 1:max_trial_pos; % Trial positions 1-8

% Colors for the different models
colors = lines(4);

% Plot HSI with shaded error bars
shadedErrorBar(x_range, mean_HSI, std_HSI, {'--s','Color',colors(1, :)},.7);
hold on
plot(x_range, mean_HSI, 'LineWidth', 3, 'Color', colors(1, :));

hold on
% Plot QC with shaded error bars
shadedErrorBar(x_range, mean_QC, std_QC, {'--s', 'Color', colors(2, :)},.7);
plot(x_range, mean_QC, 'LineWidth', 3, 'Color', colors(2, :));

hold on
% Plot Q-forgetting with shaded error bars
shadedErrorBar(x_range, mean_QF, std_QF, {'-s', 'Color', colors(3, :)},.7);
plot(x_range, mean_QF, 'LineWidth', 3, 'Color', colors(3, :));

% Plot Q-normal with shaded error bars
shadedErrorBar(x_range, mean_QN, std_QN, {'--s', 'Color', colors(4, :)},.7);
plot(x_range, mean_QN, 'LineWidth', 3, 'Color', colors(4, :));

% Set x-axis labels
xticks(1:max_trial_pos);
xticklabels(arrayfun(@(x) sprintf('Trial %d', x), 1:max_trial_pos, 'UniformOutput', false));

% Labels and legend
xlabel('Trial Position Within Context');
ylabel('Accuracy');
title('Fraction correct context');
ylim([.3 1]);
hline(.33)
set(gca, 'TickDir', 'out');
set(gca, 'FontSize', 20);
grid on;
axis tight

hold off;





% accuracy action
hold on;


subplot('Position',[.10 .33 .15 .2]);

to_plot = {};

to_plot{1,1} = Q_N.prediction_accuracy;
to_plot{2,1} = Q_F.prediction_accuracy;
to_plot{3,1} = Q_C.prediction_accuracy;
to_plot{4,1} = HSI.prediction_accuracy;

mean(Q_N.prediction_accuracy)
std(Q_N.prediction_accuracy)./sqrt(length(Q_N.prediction_accuracy))


mean(Q_F.prediction_accuracy)
std(Q_F.prediction_accuracy)./sqrt(length(Q_F.prediction_accuracy))


mean(Q_C.prediction_accuracy)
std(Q_C.prediction_accuracy)./sqrt(length(Q_C.prediction_accuracy))


mean(HSI.prediction_accuracy)
std(HSI.prediction_accuracy)./sqrt(length(HSI.prediction_accuracy))

[~, pvalue_action,~,stats_action] = ttest(HSI.prediction_accuracy,Q_C.prediction_accuracy);



Counter_beats_HSI_context = mean(Q_C.prediction_accuracy<HSI.prediction_accuracy)



scattercorrect = scatter(.9, to_plot{1,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(4,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


scattercorrect = scatter(1.8, to_plot{2,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(3,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


scattercorrect = scatter(2.7, to_plot{3,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(2,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;


scattercorrect = scatter(3.6, to_plot{4,1}, 125, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(1,:), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

set(gca, 'TickDir', 'out');
ylabel('Accuracy'); 
xticks([.9 1.8 2.7 3.6])
xticklabels({'QN', 'QF', 'QC', 'HSI'}); 
xlabel('Model');
title('Fraction correct action')
set(gca, 'FontSize', 20);
ylim([.2 1])

xlim([.8 3.7])


hold on;


subplot('Position',[.33 .33 .15 .2]);

% plot accuracy for button press

num_participants = length(perf_HSI); % Number of participants
max_trial_pos = 8; % Maximum trial position in a context

% Initialize storage for button press accuracy across participants
accuracy_HSI_BP = zeros(num_participants, max_trial_pos);
accuracy_QC_BP = zeros(num_participants, max_trial_pos);
accuracy_QF_BP = zeros(num_participants, max_trial_pos);
accuracy_QN_BP = zeros(num_participants, max_trial_pos);

% Loop through each participant
for isubject = 1:num_participants
    for itrl_within = 1:max_trial_pos
        % Get trials at this specific position in a context
        idx = perf_HSI{isubject}.data.trl_within_char == itrl_within;

        % Compute accuracy for button press prediction in each model
        accuracy_HSI_BP(isubject, itrl_within) = mean(perf_HSI{isubject}.predicted_button_presses(idx) == perf_HSI{isubject}.data.button_press(idx));
        accuracy_QN_BP(isubject, itrl_within) = mean(perf_Q_normal{isubject}.predicted_button_presses(idx) == perf_Q_normal{isubject}.data.button_press(idx)');
        accuracy_QC_BP(isubject, itrl_within) = mean(perf_Q_counterfactual{isubject}.predicted_button_presses(idx) == perf_Q_counterfactual{isubject}.data.button_press(idx));
        accuracy_QF_BP(isubject, itrl_within) = mean(perf_Q_forgetting{isubject}.predicted_button_presses(idx) == perf_Q_forgetting{isubject}.data.button_press(idx)');
    end
end

% Compute mean and standard deviation across participants
mean_HSI_BP = mean(accuracy_HSI_BP, 1);
std_HSI_BP = std(accuracy_HSI_BP, [], 1)./sqrt(length(perf_HSI));
mean_QC_BP = mean(accuracy_QC_BP, 1);
std_QC_BP = std(accuracy_QC_BP, [], 1)./sqrt(length(perf_HSI));
mean_QF_BP = mean(accuracy_QF_BP, 1);
std_QF_BP = std(accuracy_QF_BP, [], 1)./sqrt(length(perf_HSI));
mean_QN_BP = mean(accuracy_QN_BP, 1);
std_QN_BP = std(accuracy_QN_BP, [], 1)./sqrt(length(perf_HSI));

% Initialize figure

hold on;
x_range = 1:max_trial_pos; % Trial positions 1-8

% Colors for the different models
colors = lines(4);

% Plot HSI with shaded error bars
shadedErrorBar(x_range, mean_HSI_BP, std_HSI_BP, {'--s','Color',colors(1, :)}, .7);
hold on
plot(x_range, mean_HSI_BP, 'LineWidth', 3, 'Color', colors(1, :));

hold on
% Plot QC with shaded error bars
shadedErrorBar(x_range, mean_QC_BP, std_QC_BP, {'--s', 'Color', colors(2, :)}, .7);
plot(x_range, mean_QC_BP, 'LineWidth', 3, 'Color', colors(2, :));

hold on
% Plot Q-forgetting with shaded error bars
shadedErrorBar(x_range, mean_QF_BP, std_QF_BP, {'-s', 'Color', colors(3, :)}, .7);
plot(x_range, mean_QF_BP, 'LineWidth', 3, 'Color', colors(3, :));

% Plot Q-normal with shaded error bars
shadedErrorBar(x_range, mean_QN_BP, std_QN_BP, {'--s', 'Color', colors(4, :)}, .7);
plot(x_range, mean_QN_BP, 'LineWidth', 3, 'Color', colors(4, :));

% Set x-axis labels
xticks(1:max_trial_pos);
xticklabels(arrayfun(@(x) sprintf('Trial %d', x), 1:max_trial_pos, 'UniformOutput', false));

% Labels and legend
xlabel('Trial Position Within Context');
ylabel('Accuracy');
title('Faction correct action');
axis tight
ylim([.45 .85]);
hline(.5)
set(gca, 'TickDir', 'out');
set(gca, 'FontSize', 20);
grid on;

hold off;




% calculate the difference between actual result and prediction from models




for isubject = 1:length(perf_HSI)

    for itrl_within = 1:8
        idx = perf_HSI{isubject}.data.trl_within_char == itrl_within;

        HSI.pred_cont_per_trial(isubject, itrl_within,:) = mean(perf_HSI{isubject}.predicted_context(idx) == perf_HSI{isubject}.data.context(idx)');
        Q_N.pred_cont_per_trial(isubject, itrl_within,:) = mean(perf_Q_normal{isubject}.predicted_context(idx) == perf_Q_normal{isubject}.data.context(idx));
        Q_C.pred_cont_per_trial(isubject, itrl_within,:) = mean(perf_Q_counterfactual{isubject}.predicted_context(idx) == perf_Q_counterfactual{isubject}.data.context(idx));
        Q_F.pred_cont_per_trial(isubject, itrl_within,:) = mean(perf_Q_forgetting{isubject}.predicted_context(idx) == perf_Q_forgetting{isubject}.data.context(idx));

        HSI.pred_act_per_trial(isubject, itrl_within,:) = mean(perf_HSI{isubject}.predicted_button_presses(idx) == perf_HSI{isubject}.data.button_press(idx));
        Q_N.pred_act_per_trial(isubject, itrl_within,:) = mean(perf_Q_normal{isubject}.predicted_button_presses(idx) == perf_Q_normal{isubject}.data.button_press(idx)');
        Q_C.pred_act_per_trial(isubject, itrl_within,:) = mean(perf_Q_counterfactual{isubject}.predicted_button_presses(idx) == perf_Q_counterfactual{isubject}.data.button_press(idx));
        Q_F.pred_act_per_trial(isubject, itrl_within,:) = mean(perf_Q_forgetting{isubject}.predicted_button_presses(idx) == perf_Q_forgetting{isubject}.data.button_press(idx)');

    end
end

to_plot = [];
to_plot.pred_cont_per_trial_HSI = HSI.pred_cont_per_trial;
to_plot.pred_cont_per_trial_Q_C = Q_C.pred_cont_per_trial;
to_plot.pred_cont_per_trial_Q_F = Q_F.pred_cont_per_trial;
to_plot.pred_cont_per_trial_Q_N = Q_N.pred_cont_per_trial;

to_plot.pred_act_per_trial_HSI = HSI.pred_act_per_trial;
to_plot.pred_act_per_trial_Q_C = Q_C.pred_act_per_trial;
to_plot.pred_act_per_trial_Q_F = Q_F.pred_act_per_trial;
to_plot.pred_act_per_trial_Q_N = Q_N.pred_act_per_trial;




load /Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/Analyse_results/behavioural_results


HSI.diff_real_model(:,1) = behavioural_results.accuracy_1-HSI.pred_act_per_trial(:,1);
HSI.diff_real_model(:,2) = behavioural_results.accuracy_2-HSI.pred_act_per_trial(:,2);
HSI.diff_real_model(:,3) = behavioural_results.accuracy_3-HSI.pred_act_per_trial(:,3);
HSI.diff_real_model(:,4) = behavioural_results.accuracy_4-HSI.pred_act_per_trial(:,4);
HSI.diff_real_model(:,5) = behavioural_results.accuracy_5-HSI.pred_act_per_trial(:,5);
HSI.diff_real_model(:,6) = behavioural_results.accuracy_6-HSI.pred_act_per_trial(:,6);
HSI.diff_real_model(:,7) = behavioural_results.accuracy_7-HSI.pred_act_per_trial(:,7);
HSI.diff_real_model(:,8) = behavioural_results.accuracy_8-HSI.pred_act_per_trial(:,8);

Q_N.diff_real_model(:,1) = behavioural_results.accuracy_1-Q_N.pred_act_per_trial(:,1);
Q_N.diff_real_model(:,2) = behavioural_results.accuracy_2-Q_N.pred_act_per_trial(:,2);
Q_N.diff_real_model(:,3) = behavioural_results.accuracy_3-Q_N.pred_act_per_trial(:,3);
Q_N.diff_real_model(:,4) = behavioural_results.accuracy_4-Q_N.pred_act_per_trial(:,4);
Q_N.diff_real_model(:,5) = behavioural_results.accuracy_5-Q_N.pred_act_per_trial(:,5);
Q_N.diff_real_model(:,6) = behavioural_results.accuracy_6-Q_N.pred_act_per_trial(:,6);
Q_N.diff_real_model(:,7) = behavioural_results.accuracy_7-Q_N.pred_act_per_trial(:,7);
Q_N.diff_real_model(:,8) = behavioural_results.accuracy_8-Q_N.pred_act_per_trial(:,8);

Q_F.diff_real_model(:,1) = behavioural_results.accuracy_1-Q_F.pred_act_per_trial(:,1);
Q_F.diff_real_model(:,2) = behavioural_results.accuracy_2-Q_F.pred_act_per_trial(:,2);
Q_F.diff_real_model(:,3) = behavioural_results.accuracy_3-Q_F.pred_act_per_trial(:,3);
Q_F.diff_real_model(:,4) = behavioural_results.accuracy_4-Q_F.pred_act_per_trial(:,4);
Q_F.diff_real_model(:,5) = behavioural_results.accuracy_5-Q_F.pred_act_per_trial(:,5);
Q_F.diff_real_model(:,6) = behavioural_results.accuracy_6-Q_F.pred_act_per_trial(:,6);
Q_F.diff_real_model(:,7) = behavioural_results.accuracy_7-Q_F.pred_act_per_trial(:,7);
Q_F.diff_real_model(:,8) = behavioural_results.accuracy_8-Q_F.pred_act_per_trial(:,8);


Q_C.diff_real_model(:,1) = behavioural_results.accuracy_1-Q_C.pred_act_per_trial(:,1);
Q_C.diff_real_model(:,2) = behavioural_results.accuracy_2-Q_C.pred_act_per_trial(:,2);
Q_C.diff_real_model(:,3) = behavioural_results.accuracy_3-Q_C.pred_act_per_trial(:,3);
Q_C.diff_real_model(:,4) = behavioural_results.accuracy_4-Q_C.pred_act_per_trial(:,4);
Q_C.diff_real_model(:,5) = behavioural_results.accuracy_5-Q_C.pred_act_per_trial(:,5);
Q_C.diff_real_model(:,6) = behavioural_results.accuracy_6-Q_C.pred_act_per_trial(:,6);
Q_C.diff_real_model(:,7) = behavioural_results.accuracy_7-Q_C.pred_act_per_trial(:,7);
Q_C.diff_real_model(:,8) = behavioural_results.accuracy_8-Q_C.pred_act_per_trial(:,8);


mean_HSI    = mean(mean(HSI.diff_real_model, 1));
std_HSI     = mean(std(HSI.diff_real_model, [], 1)./sqrt(length(perf_HSI)));
mean_QC     = mean(mean(Q_C.diff_real_model, 1));
std_QC      = mean(std(Q_C.diff_real_model, [], 1)./sqrt(length(perf_HSI)));
mean_QF     = mean(mean(Q_F.diff_real_model, 1));
std_QF      = mean(std(Q_F.diff_real_model, [], 1)./sqrt(length(perf_HSI)));
mean_QN     = mean(mean(Q_N.diff_real_model, 1));
std_QN      = mean(std(Q_N.diff_real_model, [], 1)./sqrt(length(perf_HSI)));


hold on;

% 
% subplot('Position',[.56 .43 .15 .15]);
% % Colors for the different models
% colors = lines(4);
% 
% % Plot HSI with shaded error bars
% shadedErrorBar(1:8, mean_HSI, std_HSI, {'--s','Color',colors(1, :)}, .7);
% hold on
% plot(1:8, mean_HSI, 'LineWidth', 3, 'Color', colors(1, :));
% 
% hold on
% % Plot QC with shaded error bars
% shadedErrorBar(1:8, mean_QC, std_QF, {'--s', 'Color', colors(2, :)}, .7);
% plot(1:8, mean_QC, 'LineWidth', 3, 'Color', colors(2, :));
% 
% hold on
% % Plot Q-forgetting with shaded error bars
% shadedErrorBar(1:8, mean_QF, std_QF_BP, {'-s', 'Color', colors(3, :)}, .7);
% plot(1:8, mean_QF, 'LineWidth', 3, 'Color', colors(3, :));
% 
% % Plot Q-normal with shaded error bars
% shadedErrorBar(1:8, mean_QN, std_QN, {'--s', 'Color', colors(4, :)}, .7);
% plot(1:8, mean_QN, 'LineWidth', 3, 'Color', colors(4, :));
% 
% 
% % Set x-axis labels
% xticks(1:max_trial_pos);
% xticklabels(arrayfun(@(x) sprintf('Trial %d', x), 1:max_trial_pos, 'UniformOutput', false));
% 
% 
% xlabel('Trial Position Within Context');
% ylabel('Difference model and data');
% title('Consistency model and data');
% set(gca, 'TickDir', 'out');
% set(gca, 'FontSize', 20);
% axis tight
% ylim([-.2 .4]);
% hline(0)
% grid on;


hold on

subplot('Position',[.56 .33 .15 .2]);

mean_HSI    = mean(HSI.diff_real_model, 2);
std_HSI     = std(HSI.diff_real_model, [], 2)./sqrt(size(HSI.diff_real_model,2));
mean_QC     = mean(Q_C.diff_real_model, 2);
std_QC      = std(Q_C.diff_real_model, [], 2)./sqrt(size(HSI.diff_real_model,2));
mean_QF     = mean(Q_F.diff_real_model, 2);
std_QF      = std(Q_F.diff_real_model, [], 2)./sqrt(size(HSI.diff_real_model,2));
mean_QN     = mean(Q_N.diff_real_model, 2);
std_QN      = std(Q_N.diff_real_model, [], 2)./sqrt(size(HSI.diff_real_model,2));

[~,p_val,~,stat] = ttest(mean_HSI,0);


scattercorrect = scatter(.9, mean_QN, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(4, :), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

[f, xi] = ksdensity(mean_QN,'Bandwidth',.1); 
fill(.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', colors(4, :))
hold on;

scattercorrect = scatter(1.8, mean_QF, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(3, :), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

[f, xi] = ksdensity(mean_QF,'Bandwidth',.1); 
fill(1.7 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', colors(3, :))

hold on;

scattercorrect = scatter(2.7, mean_QC, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(2, :), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

[f, xi] = ksdensity(mean_QC,'Bandwidth',.1); 
fill(2.6 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', colors(2, :))

hold on;


scattercorrect = scatter(3.6, mean_HSI, 75, 'MarkerEdgeColor', 'black',...
    'MarkerFaceColor', colors(1, :), 'MarkerFaceAlpha',.3,...
    'MarkerEdgeAlpha',.8);
hold on;

[f, xi] = ksdensity(mean_HSI,'Bandwidth',.1); 
fill(3.5 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', .3,...
    'EdgeColor', 'none', 'FaceColor', colors(1, :))

hold on;

set(gca, 'TickDir', 'out');
ylabel('Difference model and data'); 
xticks([.9 1.8 2.7 3.6])
xticklabels({'QN', 'QF', 'QC', 'HSI'}); 
xlabel('Model');
hline(0)
title('Consistency model and data')
set(gca, 'FontSize', 20);

% xlim([.8 3.7])




% %% per 1-5, 1-6, 1-7, 1-8
% 
% 
% models = {'HSI', 'QC', 'QF', 'QN'};
% model_data_all = {perf_HSI, perf_Q_counterfactual, perf_Q_forgetting, perf_Q_normal};
% 
% block_lengths_to_plot = 5:8;
% num_models = length(models);
% num_subjects = length(perf_HSI);
% num_lengths = length(block_lengths_to_plot);
% 
% % Initialize master container
% acc_all = cell(num_models, 1);
% 
% for m = 1:num_models
%     model_data = model_data_all{m};
%     
%     % Each model will get a {len}{subj}{block} structure
%     acc_per_length = cell(num_lengths, 1);
%     for len_idx = 1:num_lengths
%         acc_per_length{len_idx} = cell(num_subjects, 1);
%         for isub = 1:num_subjects
%             acc_per_length{len_idx}{isub} = {};  % block containers
%         end
%     end
%     
%     for isub = 1:num_subjects
%         true_context = model_data{isub}.data.context;
%         pred_context = model_data{isub}.predicted_context;
%         
%         if ~isequal(size(pred_context), size(true_context))
%             pred_context = pred_context';
%         end
% 
%         show_switch = model_data{isub}.data.show_switch;
%         switch_idx = find(show_switch == 1);
%         switch_idx = [switch_idx; length(show_switch) + 1];  % Add end marker
% 
%         for b = 1:length(switch_idx) - 1
%             block_start = switch_idx(b);
%             block_end = switch_idx(b + 1) - 1;
%             block_len = block_end - block_start + 1;
% 
%             if ismember(block_len, block_lengths_to_plot)
%                 len_idx = block_len - 4;  % maps 5:8 → 1:4
%                 
%                 % Extract true and predicted context for this block
%                 true_c = true_context(block_start:block_end);
%                 pred_c = pred_context(block_start:block_end);
%                 acc_vec = double(true_c == pred_c);  % [1 x block_len]
% 
%                 % Store in the next available slot
%                 acc_per_length{len_idx}{isub}{end+1} = acc_vec;
%             end
%         end
%     end
%     
%     acc_all{m} = acc_per_length;
% end
% 
% 
% 
% % Parameters
% block_lengths_to_plot = 5:8;
% num_lengths = length(block_lengths_to_plot);
% gap_size = 1;  % gap between blocks in plot
% colors = flipud(lines(num_models));  % one color per model
% 
% % Determine x-axis positions
% x_positions = cell(num_lengths, 1);
% current_x = 1;
% for i = 1:num_lengths
%     x_positions{i} = current_x : current_x + block_lengths_to_plot(i) - 1;
%     current_x = current_x + block_lengths_to_plot(i) + gap_size;
% end
% xticks_combined = [x_positions{:}];
% 
% % Initialize figure
% figure; hold on;
% set(gcf, 'Color', 'w');
% 
% % Loop over models
% for m = 1:num_models
%     model_color = colors(m, :);
%     model_name = models{m};
%     acc_model = acc_all{m};
% 
%     for len_idx = 1:num_lengths
%         len = block_lengths_to_plot(len_idx);
%         all_acc = [];
% 
%         % Concatenate all blocks across subjects
%         for isub = 1:num_subjects
%             blocks = acc_model{len_idx}{isub};
%             for b = 1:length(blocks)
%                 acc_vec = blocks{b};
%                 if length(acc_vec) == len
%                     all_acc(end+1, :) = acc_vec; 
%                 end
%             end
%         end
% 
%         if isempty(all_acc)
%             continue
%         end
% 
%         % Mean and SEM
%         mu = mean(all_acc, 1);
%         sem = std(all_acc, [], 1) / sqrt(size(all_acc, 1));
% 
%         % X positions for this block
%         x = x_positions{len_idx};
% 
%         % Plot with shaded error
%         shadedErrorBar(x, mu, sem,{'--s','Color',model_color},.7)
%         
%         % Optional: plot mean line over shaded area
%         plot(x, mu, '-', 'Color', model_color, 'LineWidth', 2);
%     end
% end
% 
% % Labels and formatting
% xticks(xticks_combined)
% xticklabels(arrayfun(@(x) sprintf('%d', x), xticks_combined, 'UniformOutput', false));
% xlabel('Trial within Context Block')
% ylabel('Accuracy (Predicted Context)')
% title('Trial-wise Context Prediction Accuracy by Block Length')
% legend(models, 'Location', 'SouthEast')
% ylim([0.3 1])
% hline(1/3, 'k--');
% set(gca, 'FontSize', 16, 'TickDir', 'out')
% grid on
% 
% 


% %% some clustering
% figure;
% 
% load /Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/Analyse_results/behavioural_results
% 
% 
% % ΔBIC matrix
% deltaBIC = [ ...
%     Q_N.bic - HSI.bic, ...
%     Q_F.bic - HSI.bic, ...
%     Q_C.bic - HSI.bic ...
% ];  % nSubjects x 3
% 
% 
% nClusters = 2;
% % Fit Gaussian Mixture Model
% gmm = fitgmdist(deltaBIC, nClusters, 'RegularizationValue', 1e-5, 'Replicates', 10);
% 
% % Get cluster assignments
% idx = cluster(gmm, deltaBIC);
% 
% % PCA for visualization
% [coeff, score, ~] = pca(deltaBIC);
% 
% % --- PCA cluster plot ---
% subplot(3,2,1)
% gscatter(score(:,1), score(:,2), idx)
% xlabel('PC 1'); ylabel('PC 2')
% title('Clusters based on ΔBIC (other - HSI)')
% 
% % --- Mean ΔBIC bar plots for each cluster (combined) ---
% subplot(3,2,2)
% % Compute mean ΔBIC per model *within* each cluster
% mean_deltas_by_model = zeros(nClusters, 3); % cluster x model
% sem_deltas_by_model  = zeros(nClusters, 3);
% 
% for c = 1:nClusters
%     for m = 1:3
%         values = deltaBIC(idx == c, m);
%         mean_deltas_by_model(c, m) = mean(values);
%         sem_deltas_by_model(c, m)  = std(values) / sqrt(sum(idx == c));
%     end
% end
% 
% % Transpose so x-axis = clusters
% b = bar(1:nClusters, mean_deltas_by_model, 'grouped');
% hold on
% 
% % Add error bars
% for m = 1:3
%     x = b(m).XEndPoints;
%     y = mean_deltas_by_model(:, m)';
%     err = sem_deltas_by_model(:, m)';
%     errorbar(x, y, err, 'k.', 'LineWidth', 1.5);
% end
% 
% ylabel('ΔBIC (other - HSI)')
% title('Mean ΔBIC per Cluster')
% xticks(1:nClusters)
% xticklabels(arrayfun(@(x) ['Cluster ' num2str(x)], 1:nClusters, 'UniformOutput', false))
% legend({'Q-Norm', 'Q-Forg', 'Q-CF'}, 'Location', 'northeast')
% ylim([min(deltaBIC(:)), max(deltaBIC(:))])
% set(gca, 'fontsize', 12)
% 
% 
% % --- Load behavioral accuracy ---
% nSubjects = 50;
% nContexts = 8;
% accuracy_matrix = zeros(nSubjects, nContexts);
% for isubject = 1:nSubjects
%     for icontext = 1:nContexts
%         accuracy_matrix(isubject, icontext) = behavioural_results.(['accuracy_' num2str(icontext)])(isubject);
%     end
% end
% 
% % --- Accuracy per context by cluster ---
% subplot(3,2,3); hold on;
% colors = lines(nClusters);
% for c = 1:nClusters
%     cluster_idx = idx == c;
%     mean_acc = mean(accuracy_matrix(cluster_idx, :), 1);
%     sem_acc = std(accuracy_matrix(cluster_idx, :), [], 1) / sqrt(sum(cluster_idx));
%     
%     errorbar(1:nContexts, mean_acc, sem_acc, '-o', ...
%         'Color', colors(c,:), 'LineWidth', 2, 'DisplayName', ['Cluster ' num2str(c)]);
% end
% xlabel('Trial within context')
% ylabel('Mean Accuracy')
% title('Accuracy per Context by Cluster')
% legend('show')
% set(gca, 'fontsize', 14)
% 
% % --- RT per context by cluster ---
% rt_matrix = zeros(nSubjects, nContexts);
% for isubject = 1:nSubjects
%     for icontext = 1:nContexts
%         rt_matrix(isubject, icontext) = behavioural_results.(['rt_' num2str(icontext)])(isubject);
%     end
% end
% 
% subplot(3,2,4); hold on;
% for c = 1:nClusters
%     idx_c = idx == c;
%     mean_rt = mean(rt_matrix(idx_c, :), 1);
%     sem_rt = std(rt_matrix(idx_c, :), [], 1) / sqrt(sum(idx_c));
%     
%     errorbar(1:nContexts, mean_rt, sem_rt, '-o', ...
%         'Color', colors(c,:), 'LineWidth', 2, 'DisplayName', ['Cluster ' num2str(c)]);
% end
% xlabel('Trial within context')
% ylabel('Mean RT (s)')
% title('Reaction Time per Context by Cluster')
% legend('show')
% set(gca, 'fontsize', 14)
% 
% % Precompute overall accuracy and RT per subject
% mean_accuracy = mean(accuracy_matrix, 2);
% mean_rt = mean(rt_matrix, 2);
% 
% % Prepare containers
% mean_acc_cluster = zeros(1, nClusters);
% sem_acc_cluster = zeros(1, nClusters);
% mean_rt_cluster = zeros(1, nClusters);
% sem_rt_cluster = zeros(1, nClusters);
% 
% for c = 1:nClusters
%     idx_c = idx == c;
%     mean_acc_cluster(c) = mean(mean_accuracy(idx_c));
%     sem_acc_cluster(c) = std(mean_accuracy(idx_c)) / sqrt(sum(idx_c));
% 
%     mean_rt_cluster(c) = mean(mean_rt(idx_c));
%     sem_rt_cluster(c) = std(mean_rt(idx_c)) / sqrt(sum(idx_c));
% end
% 
% % --- Subplot for Overall Accuracy ---
% subplot(3,2,5)
% bar(mean_acc_cluster, 'FaceColor', [0.2 0.6 1])
% hold on
% errorbar(mean_acc_cluster, sem_acc_cluster, 'k.', 'LineWidth', 1.5)
% xlabel('Cluster')
% ylabel('Mean Accuracy')
% title('Overall Accuracy by Cluster')
% xticks(1:nClusters)
% xticklabels(arrayfun(@(x) ['Cluster ' num2str(x)], 1:nClusters, 'UniformOutput', false))
% ylim([0 1])
% set(gca, 'fontsize', 13)
% 
% % --- Subplot for Overall RT ---
% subplot(3,2,6)
% bar(mean_rt_cluster, 'FaceColor', [1 0.4 0.2])
% hold on
% errorbar(mean_rt_cluster, sem_rt_cluster, 'k.', 'LineWidth', 1.5)
% xlabel('Cluster')
% ylabel('Mean RT (s)')
% title('Overall RT by Cluster')
% xticks(1:nClusters)
% xticklabels(arrayfun(@(x) ['Cluster ' num2str(x)], 1:nClusters, 'UniformOutput', false))
% ylim([0 max(mean_rt_cluster + sem_rt_cluster)*1.1])
% set(gca, 'fontsize', 13)

% model_sim_and_fit

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/computational_modelling/TenSimpleRulesModeling-master'))

settings.colour_scheme_1 = brewermap(30,'Oranges');

load model_sim_and_fit_all


model_labels = {'HSI', 'QN', 'QF', 'QC'};

% First subplot: Confusion Matrix


subplot('Position',[.81 .45 .08 .08]);

FM = round(100 * CM ./ sum(CM, 2)) / 100;  % Normalize per row
imagesc(FM)

t = imageTextMatrix(FM);
colormap(gca, settings.colour_scheme_1)

set(t(FM' > 0.5), 'color', 'w')

hold on;
[l1, l2] = addFacetLines(CM);
colorbar;
set(t, 'fontsize', 14)
set(gca, 'xtick', 1:4, 'ytick', 1:4, 'fontsize', 14, ...
    'xaxislocation', 'top', 'tickdir', 'out', ...
    'xticklabel', model_labels, 'yticklabel', model_labels)

xlabel('Fit model')
ylabel('Simulated model')

% Second subplot: Inversion Matrix
subplot('Position',[.81 .33 .08 .08]);

confusion_matrix = CM ./ sum(CM, 2);

% Now compute inversion matrix: p(sim | fit)
% Normalize each column of the confusion matrix
inversion_matrix = confusion_matrix ./ sum(confusion_matrix, 1);


imagesc(inversion_matrix)

t = imageTextMatrix(round(inversion_matrix*100)/100);
set(t(round(inversion_matrix*100)/100' > 0.5), 'color', 'w')

hold on;
[l1, l2] = addFacetLines(round(inversion_matrix*100)/100);
colormap(gca, settings.colour_scheme_1)

set(t, 'fontsize', 14)
colorbar;

xlabel('Fit model')
ylabel('Simulated model')
set(gca, 'xtick', 1:4, 'ytick', 1:4, 'fontsize', 14, ...
    'xaxislocation', 'bottom', 'tickdir', 'out', ...
    'xticklabel', model_labels, 'yticklabel', model_labels)




%% number of switches per context


subplot('Position',[.56 .08 .15 .15]);
models = {'HSI', 'QC', 'QF', 'QN'};
model_data_all = {perf_HSI, perf_Q_counterfactual, perf_Q_forgetting, perf_Q_normal};

num_subjects = length(perf_HSI);
num_models = length(models);
switch_counts_all = cell(num_models, 1);

for m = 1:num_models
    model_data = model_data_all{m};
    switch_counts = zeros(num_subjects, 1);  % Store average switches per subject

    for isub = 1:num_subjects
        inferred_context = model_data{isub}.predicted_context;
        show_switch = model_data{isub}.data.show_switch;

        % Find the start of each context block
        switch_idx = find(show_switch == 1);
        switch_idx = [switch_idx; length(inferred_context)+1]; % Add final marker

        switches_per_block = [];

        for b = 1:length(switch_idx)-1
            block_start = switch_idx(b);
            block_end   = switch_idx(b+1) - 1;

            this_block = inferred_context(block_start:block_end);

            % Count number of context switches in this block
            num_switches = sum(diff(this_block) ~= 0);
            switches_per_block(end+1) = num_switches;
        end

        % Average switches per block for the subject
        switch_counts(isub) = mean(switches_per_block);
    end

    switch_counts_all{m} = switch_counts;
end



mean_QN = switch_counts_all{4};
mean_QF = switch_counts_all{3};
mean_QC = switch_counts_all{2};
mean_HSI = switch_counts_all{1};


colors = lines(4);

% QN
scatter(.9, mean_QN, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(4,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
hold on;
[f, xi] = ksdensity(mean_QN, 'Bandwidth', 0.1);
fill(.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(4,:));

% QF
scatter(1.8, mean_QF, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(3,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_QF, 'Bandwidth', 0.1);
fill(1.7 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(3,:));

% QC
scatter(2.7, mean_QC, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(2,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_QC, 'Bandwidth', 0.1);
fill(2.6 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(2,:));

% HSI
scatter(3.6, mean_HSI, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(1,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_HSI, 'Bandwidth', 0.1);
fill(3.5 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(1,:));

% Formatting
set(gca, 'TickDir', 'out');
ylabel('Context Switch per Block');
xticks([.9 1.8 2.7 3.6]);
xticklabels({'QN', 'QF', 'QC', 'HSI'});
xlabel('Model');
% title('Inferred Context Switch Behavior');
set(gca, 'FontSize', 20);


% simulate random model to get chance

num_blocks = 1000;
rand_switches = [];

for i = 1:num_blocks
    L = randi([5 8]);  % Random block length
    contexts = randi(3, [1, L]);  % Random context each trial
    switches = sum(diff(contexts) ~= 0);
    rand_switches(end+1) = switches;
end

mean_rand_switches = mean(rand_switches)

yline(mean_rand_switches, '--k', 'Chance', 'FontSize', 12, ...
    'LabelHorizontalAlignment','left', 'LabelVerticalAlignment','bottom');




%% inference trial

subplot('Position',[.79 .08 .15 .15]);
models = {'HSI', 'QC', 'QF', 'QN'};
model_data_all = {perf_HSI, perf_Q_counterfactual, perf_Q_forgetting, perf_Q_normal};
num_models = length(models);
num_subjects = length(perf_HSI);

inference_proportions = zeros(num_subjects, num_models);

for m = 1:num_models
    model_data = model_data_all{m};
    
    for isub = 1:num_subjects
        pred = model_data{isub}.predicted_button_presses;
        true = model_data{isub}.data.button_press;
        
        % Ensure same shape
        if ~isequal(size(pred), size(true))
            pred = pred';
        end

        % Correctness per trial
        is_correct = pred == true;

        % Inference trials: incorrect on t, correct on t+1
        inference_trials = ~is_correct(1:end-1) & is_correct(2:end);

        % Total opportunities: incorrect at t
        total_opportunities = sum(~is_correct(1:end-1));

        if total_opportunities > 0
            inference_proportions(isub, m) = sum(inference_trials) / total_opportunities;
        else
            inference_proportions(isub, m) = NaN;
        end
    end
end


mean_QN = inference_proportions(:,4);
mean_QF = inference_proportions(:,3);
mean_QC = inference_proportions(:,2);
mean_HSI = inference_proportions(:,1);




colors = lines(4);

% QN
scatter(.9, mean_QN, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(4,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
hold on;
[f, xi] = ksdensity(mean_QN, 'Bandwidth', 0.1);
fill(.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(4,:));

% QF
scatter(1.8, mean_QF, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(3,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_QF, 'Bandwidth', 0.1);
fill(1.7 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(3,:));

% QC
scatter(2.7, mean_QC, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(2,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_QC, 'Bandwidth', 0.1);
fill(2.6 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(2,:));

% HSI
scatter(3.6, mean_HSI, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(1,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_HSI, 'Bandwidth', 0.1);
fill(3.5 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(1,:));

% Formatting
set(gca, 'TickDir', 'out');
ylabel('Accuracy');
xticks([.9 1.8 2.7 3.6]);
xticklabels({'QN', 'QF', 'QC', 'HSI'});
xlabel('Model');
title('Accuracy button press inference trials');
set(gca, 'FontSize', 20);



%% lag between true and model switch

subplot('Position',[.79 .08 .15 .15]);
models = {'HSI', 'QC', 'QF', 'QN'};
model_data_all = {perf_HSI, perf_Q_counterfactual, perf_Q_forgetting, perf_Q_normal};

num_models = length(models);
num_subjects = length(perf_HSI);

lag_all = NaN(num_subjects, num_models);

for m = 1:num_models
    model_data = model_data_all{m};

    for isub = 1:num_subjects
        true_context = model_data{isub}.data.context;
        pred_context = model_data{isub}.predicted_context;

        if ~isequal(size(pred_context), size(true_context))
            pred_context = pred_context';
        end

        true_switch_idx = find([0; diff(true_context)] ~= 0); % switch points
        lags = [];

        for s = 1:length(true_switch_idx)
            switch_t = true_switch_idx(s);
            for offset = 0:10
                t_check = switch_t + offset;
                if t_check > length(pred_context)
                    break;
                end
                if pred_context(t_check) == true_context(t_check)
                    lags(end+1) = offset;
                    break;
                end
            end
        end

        lag_all(isub, m) = mean(lags);
    end
end




mean_QN = lag_all(:,4);
mean_QF = lag_all(:,3);
mean_QC = lag_all(:,2);
mean_HSI = lag_all(:,1);




colors = lines(4);

% QN
scatter(.9, mean_QN, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(4,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
hold on;
[f, xi] = ksdensity(mean_QN, 'Bandwidth', 0.1);
fill(.8 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(4,:));

% QF
scatter(1.8, mean_QF, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(3,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_QF, 'Bandwidth', 0.1);
fill(1.7 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(3,:));

% QC
scatter(2.7, mean_QC, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(2,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_QC, 'Bandwidth', 0.1);
fill(2.6 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(2,:));

% HSI
scatter(3.6, mean_HSI, 75, 'MarkerEdgeColor', 'black', ...
    'MarkerFaceColor', colors(1,:), 'MarkerFaceAlpha', 0.3, ...
    'MarkerEdgeAlpha', 0.8);
[f, xi] = ksdensity(mean_HSI, 'Bandwidth', 0.1);
fill(3.5 - (f / max(f) * 0.8), xi, 'k', 'FaceAlpha', 0.3, ...
    'EdgeColor', 'none', 'FaceColor', colors(1,:));

% Formatting
set(gca, 'TickDir', 'out');
ylabel('Lag (trials)');
xticks([.9 1.8 2.7 3.6]);
xticklabels({'QN', 'QF', 'QC', 'HSI'});
xlabel('Model');
title('Lag between context data and model');
set(gca, 'FontSize', 20);



%% p(stay)

models = {'HSI', 'QC', 'QF', 'QN'};
model_data_all = {perf_HSI, perf_Q_counterfactual, perf_Q_forgetting, perf_Q_normal};

num_models = length(models);
num_subjects = length(perf_HSI);

p_stay_all = NaN(num_subjects, num_models);
p_stay_rewarded = NaN(num_subjects, num_models);
p_stay_unrewarded = NaN(num_subjects, num_models);

for m = 1:num_models
    model_data = model_data_all{m};

    for isub = 1:num_subjects
        inferred_context = model_data{isub}.predicted_context;
        reward = model_data{isub}.data.accuracy;

        if ~isequal(size(inferred_context), size(reward))
            inferred_context = inferred_context';
        end

        stay = inferred_context(2:end) == inferred_context(1:end-1);
        reward_prev = reward(1:end-1);

        % All transitions
        p_stay_all(isub, m) = mean(stay);

        % Rewarded trials
        p_stay_rewarded(isub, m) = mean(stay(reward_prev == 1));

        % Unrewarded trials
        p_stay_unrewarded(isub, m) = mean(stay(reward_prev == 0));
    end
end

mean(p_stay_all)
mean(p_stay_rewarded)
mean(p_stay_unrewarded)

[a,b,c,d] = ttest(p_stay_unrewarded(:,1), p_stay_unrewarded(:,2))


% Example for p_stay_all
figure;subplot(2,3,1);hold on;
for m = 1:num_models
    data = p_stay_all(:, m);
    scatter(m, data, 75, 'MarkerEdgeColor', 'black', ...
        'MarkerFaceColor', colors(m,:), 'MarkerFaceAlpha', .3);
    
    [f, xi] = ksdensity(data, 'Bandwidth', .03);
    fill(m - (f / max(f) * 0.4), xi, colors(m,:), ...
        'FaceAlpha', .3, 'EdgeColor', 'none');
end
xticks(1:num_models)
xticklabels(models)
ylabel('p(stay)')
xlabel('Model')
title('P(Stay) with Inferred Context')
set(gca, 'FontSize', 18)



% Example for p_stay_all given reward in previous
subplot(2,3,2);hold on;
for m = 1:num_models
    data = p_stay_rewarded(:, m);
    scatter(m, data, 75, 'MarkerEdgeColor', 'black', ...
        'MarkerFaceColor', colors(m,:), 'MarkerFaceAlpha', .3);
    
    [f, xi] = ksdensity(data, 'Bandwidth', .03);
    fill(m - (f / max(f) * 0.4), xi, colors(m,:), ...
        'FaceAlpha', .3, 'EdgeColor', 'none');
end
xticks(1:num_models)
xticklabels(models)
ylabel('p(stay)')
xlabel('Model')
title('P(Stay|reward) with Inferred Context')
set(gca, 'FontSize', 18)



% Example for p_stay_all no reward in previous
subplot(2,3,3);hold on;
for m = 1:num_models
    data = p_stay_unrewarded(:, m);
    scatter(m, data, 75, 'MarkerEdgeColor', 'black', ...
        'MarkerFaceColor', colors(m,:), 'MarkerFaceAlpha', .3);
    
    [f, xi] = ksdensity(data, 'Bandwidth', .03);
    fill(m - (f / max(f) * 0.4), xi, colors(m,:), ...
        'FaceAlpha', .3, 'EdgeColor', 'none');
end
xticks(1:num_models)
xticklabels(models)
ylabel('p(stay)')
xlabel('Model')
title('P(Stay|no reward) with Inferred Context')
set(gca, 'FontSize', 18)



