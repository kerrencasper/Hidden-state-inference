%% MAIN SCRIPT: SIMULATE AND FIT STATE INFERENCE (SI) MODEL
clear

% Settings
settings.num_trials = 350;      % Number of trials
settings.num_states = 3;        % Number of hidden states
settings.num_iterations = 100;   % Optimization restarts for parameter recovery
settings.subjects = 8:57;       % Participant IDs
num_subjects = length(settings.subjects);


settings.to_load_serial_rev = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/MEG_experiment/output';

settings.phases_beh         = {'serial reversal learning'};
settings.phases_beh_alt     = {'ser_rev_learning'};
settings.time_to_incl       = [1500, 3000, 4000, 4000, 1500];

settings.file_type = 3; % 1 = .csv, 2 = .json, 3 = .xlsx
settings.relevant_columns = {'number_trial','sub','phase', 'dim_trained', 'reaction_time', 'response', 'correct_response',...
    'accuracy','trial_onset','reward_1','reward_2','reward_structure', 'prc_correct', 'stimulus_1_onset', 'stimulus_2_onset',...
    'which_first_stimulus', 'which_second_stimulus', 'show_switch'};



reward_matrix_1D    = [];
reward_matrix_2D_1  = [];
reward_matrix_2D_2  = [];

% True parameters for simulation
true_params = struct('c', 0.9, 'd', .9, 'gamma', 0.6, 'beta', 7, 'beta_action', 10);


results = struct();


numWorkers = 8; 
parpool('local', numWorkers);

load perf_HSI_model_fitting_action_all
load perf_random_choice_model_fitting_action_all
load perf_Q_normal_modelfitting_action_all
load perf_Q_forgetting_modelfitting_action_all
load perf_Q_counterfactual_modelfitting_action_all

perf = cell(1, length(settings.subjects));


parfor isubject = 1:length(settings.subjects)
    fprintf('Running subject %d\n', settings.subjects(isubject));

    reward_matrix_1D    = linspace(0,100,5);
    reward_matrix_2D_1  = fliplr([linspace(0,-100,5);linspace(25,-75,5);linspace(50,-50,5);linspace(75,-25,5);linspace(100,0,5)]);
    reward_matrix_2D_2  = reward_matrix_2D_1;


    reward_matrix_1D  (reward_matrix_1D   == 100)   = 9;
    reward_matrix_1D  (reward_matrix_1D   == 75)    = 7;
    reward_matrix_1D  (reward_matrix_1D   == 50)    = 5;
    reward_matrix_1D  (reward_matrix_1D   == 25)    = 3;
    reward_matrix_1D  (reward_matrix_1D   == 0)     = 1;



    reward_matrix_2D_1  (reward_matrix_2D_1   == 100)   = 9;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 75)    = 8;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 50)    = 7;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 25)    = 6;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 0)     = 5;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -25)   = 4;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -50)   = 3;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -75)   = 2;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -100)  = 1;


    reward_matrix_2D_2  (reward_matrix_2D_2   == 100)   = 9;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 75)    = 8;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 50)    = 7;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 25)    = 6;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 0)     = 5;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -25)   = 4;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -50)   = 3;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -75)   = 2;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -100)  = 1;

    results_plot = [];


    fname = [settings.to_load_serial_rev,sprintf('/%02d/co_rev_%02d',settings.subjects(isubject),settings.subjects(isubject)),'.xlsx'];
    data_serial_rev  = readtable(fname);

    data_all = cell(1,1);

    data_tmp = data_serial_rev;

    test                        = struct;
    test.number_trial           = [];
    test.sub                    = [];
    test.dim_trained            = [];
    test.phase                  = [];
    test.reaction_time          = [];
    test.response               = [];
    test.correct_response       = [];
    test.reward_structure       = [];
    test.reward_1               = [];
    test.reward_2               = [];
    test.accuracy               = [];
    test.prc_correct            = [];
    test.trial_onset            = [];
    test.stimulus_1_onset       = [];
    test.stimulus_2_onset       = [];
    test.which_first_stimulus   = [];
    test.which_second_stimulus  = [];
    test.show_switch            = [];
    for i = 1:size(data_tmp,1)

        for icol = 1:size(settings.relevant_columns,2)
            if sum(strcmp(data_tmp.Properties.VariableNames, (sprintf('%s',settings.relevant_columns{1,icol}))))>0
                test.(sprintf('%s',settings.relevant_columns{1,icol}))  = [test.(sprintf('%s',settings.relevant_columns{1,icol}));data_tmp.(sprintf('%s',settings.relevant_columns{1,icol}))(i,:)];
            else
                test.(sprintf('%s',settings.relevant_columns{1,icol}))  = [test.(sprintf('%s',settings.relevant_columns{1,icol}));"NaN"];
            end

        end

    end

    data_all{1,1} = struct2table(test);


    ser_rev_learning = [data_all{1,1}];


    if sum(strcmp([data_all{1,1}.phase], 'ser_rev_learning')) > 0
        idx_3                   = strcmp([data_all{1,1}.phase],'ser_rev_learning');
    else
        idx_3                   = strcmp([data_all{1,1}.phase],'serial reversal learning');
    end


    ser_rev_learning.show_switch(1) = "1";

   
    indices_of_ones = find(ser_rev_learning.show_switch ==1);

   
    ser_rev_learning.trial_nu_within_char = zeros(size(ser_rev_learning.show_switch));

   
    for i = 1:length(indices_of_ones)-1
        start_index = indices_of_ones(i);
        end_index   = indices_of_ones(i+1) - 1;
        ser_rev_learning.trial_nu_within_char(start_index:end_index) = 1:end_index-start_index+1;
    end

    % Assign numbers for the last set of zeros until the end of the column
    ser_rev_learning.trial_nu_within_char(indices_of_ones(end):end) = 1:length(indices_of_ones(end):length(ser_rev_learning.show_switch));


    correct_resp = [];
    tmp = [];

    for itrial = 1:size(ser_rev_learning.response,1)
        if strcmp(ser_rev_learning.response(itrial),'blue')
            tmp(itrial) = 2;
        else
            tmp(itrial) = 1;
        end
        if strcmp(ser_rev_learning.response(itrial),'blue') && ser_rev_learning.accuracy(itrial) == 1
            correct_resp(itrial) = 2;
        else
            correct_resp(itrial) = 1;
        end

    end


    unique_context = unique([ser_rev_learning.reward_structure]);
    [~, order] = sort(cellfun(@numel, unique_context));
    unique_context = unique_context(order);

    tmp_context = [];
    for itrial = 1:size(ser_rev_learning.reward_structure,1)
        if strcmp(ser_rev_learning.reward_structure(itrial),unique_context(1,:))
            tmp_context(itrial) = 1;
        elseif strcmp(ser_rev_learning.reward_structure(itrial),unique_context(2,:))
            tmp_context(itrial) = 2;
        elseif strcmp(ser_rev_learning.reward_structure(itrial),unique_context(3,:))
            tmp_context(itrial) = 3;
        end
    end


    results_plot.button_press   = tmp';
    results_plot.accuracy       = ser_rev_learning.accuracy;
    results_plot.reward_1       = [ser_rev_learning.reward_1];
    results_plot.reward_2       = [ser_rev_learning.reward_2];
    results_plot.trl_within_char = ser_rev_learning.trial_nu_within_char;
    results_plot.show_switch    = [ser_rev_learning.show_switch];
    results_plot.correct_resp   = correct_resp';
    results_plot.context        = tmp_context';
    results_plot.context_str    = ser_rev_learning.reward_structure;
    results_plot.first_stim     = test.which_first_stimulus;
    results_plot.sec_stim       = test.which_second_stimulus;

    %     clearvars -except all_eye_data settings isubject iphase main_result coordinates bt_dim bt_rew bt_ser

    % end

    %% model the data
    data_to_model = results_plot;

    dim_pairing = unique(data_to_model.context_str);
    [~, order] = sort(cellfun(@numel, dim_pairing));
    sorted_data = dim_pairing(order);

    dim_1D     = sorted_data{1};
    dim_2D_1   = sorted_data{2};
    dim_2D_2   = sorted_data{3};

    if dim_1D(2) == 'b'
        reward_matrix_1D = fliplr(reward_matrix_1D);
    end

    if dim_2D_1(2) == 'b'
        reward_matrix_2D_1 = flipud(reward_matrix_2D_1);
    end

    if dim_2D_1(4) == 'b'
        reward_matrix_2D_1 = fliplr(reward_matrix_2D_1);
    end

    if dim_2D_2(2) == 'b'
        reward_matrix_2D_2 = flipud(reward_matrix_2D_2);
    end

    if dim_2D_2(4) == 'b'
        reward_matrix_2D_2 = fliplr(reward_matrix_2D_2);
    end



    data_to_model.reward_1  (data_to_model.reward_1   == 100) = 9;
    data_to_model.reward_1  (data_to_model.reward_1   == 75) = 8;
    data_to_model.reward_1  (data_to_model.reward_1   == 50) = 7;
    data_to_model.reward_1  (data_to_model.reward_1   == 25) = 6;
    data_to_model.reward_1  (data_to_model.reward_1   == 0) = 5;
    data_to_model.reward_1  (data_to_model.reward_1   == -25) = 4;
    data_to_model.reward_1  (data_to_model.reward_1   == -50) = 3;
    data_to_model.reward_1  (data_to_model.reward_1   == -75) = 2;
    data_to_model.reward_1  (data_to_model.reward_1   == -100) = 1;


    data_to_model.reward_2  (data_to_model.reward_2   == 100) = 9;
    data_to_model.reward_2  (data_to_model.reward_2   == 75) = 8;
    data_to_model.reward_2  (data_to_model.reward_2   == 50) = 7;
    data_to_model.reward_2  (data_to_model.reward_2   == 25) = 6;
    data_to_model.reward_2  (data_to_model.reward_2   == 0) = 5;
    data_to_model.reward_2  (data_to_model.reward_2   == -25) = 4;
    data_to_model.reward_2  (data_to_model.reward_2   == -50) = 3;
    data_to_model.reward_2  (data_to_model.reward_2   == -75) = 2;
    data_to_model.reward_2  (data_to_model.reward_2   == -100) = 1;

    best_params_random = [];
    best_params_random.b_action      = perf_random_choice_model_fitting{isubject}.best_params(1);
    best_params_random.b1            = perf_random_choice_model_fitting{isubject}.best_params(2);
    best_params_random.b2            = perf_random_choice_model_fitting{isubject}.best_params(3);
 
    best_params_HSI = [];
    best_params_HSI.c                       = perf_HSI_model_fitting{isubject}.best_param(1,1);
    best_params_HSI.d                       = perf_HSI_model_fitting{isubject}.best_param(1,2);
    best_params_HSI.gamma                   = perf_HSI_model_fitting{isubject}.best_param(1,3);
    best_params_HSI.beta                    = perf_HSI_model_fitting{isubject}.best_param(1,4);
    best_params_HSI.beta_action             = perf_HSI_model_fitting{isubject}.best_param(1,5);

    best_params_normal = [];
    best_params_normal.alpha       =  perf_Q_normal_modelfitting{isubject}.best_params(1,1);
    best_params_normal.beta        =  perf_Q_normal_modelfitting{isubject}.best_params(1,2); 
    best_params_normal.beta_action =  perf_Q_normal_modelfitting{isubject}.best_params(1,3); 

    best_params_forgetting = [];
    best_params_forgetting.alpha       =  perf_Q_forgetting_modelfitting{isubject}.best_params(1,1);
    best_params_forgetting.beta        =  perf_Q_forgetting_modelfitting{isubject}.best_params(1,2); 
    best_params_forgetting.delta       =  perf_Q_forgetting_modelfitting{isubject}.best_params(1,3); 
    best_params_forgetting.beta_action =  perf_Q_forgetting_modelfitting{isubject}.best_params(1,4); 


    best_params_counterfactual = [];
    best_params_counterfactual.alpha_r     =  perf_Q_counterfactual_modelfitting{isubject}.best_params(1,1);
    best_params_counterfactual.alpha_nr    =  perf_Q_counterfactual_modelfitting{isubject}.best_params(1,2); 
    best_params_counterfactual.beta        =  perf_Q_counterfactual_modelfitting{isubject}.best_params(1,3); 
    best_params_counterfactual.beta_action =  perf_Q_counterfactual_modelfitting{isubject}.best_params(1,4); 


    [reward_action_HSI, rewards_L_HSI, rewards_R_HSI, sim_data_HSI]  = simulate_HSI(best_params_HSI, settings.num_trials, settings.num_states);
    [reward_action_random, rewards_L_random, rewards_R_random, sim_data_random]  = simulate_random(best_params_random, settings.num_trials, settings.num_states);
    [reward_action_normal, rewards_L_normal, rewards_R_normal, sim_data_q_normal] = simulate_Q_normal(best_params_normal, settings.num_trials, settings.num_states); 
    [reward_action_forgetting, rewards_L_forgetting, rewards_R_forgetting, sim_data_q_forgetting] = simulate_q_forgetting(best_params_forgetting, settings.num_trials, settings.num_states);
    [reward_action_counterfactual, rewards_L_counterfactual, rewards_R_counterfactual, sim_data_q_counterfactual]    = simulate_q_counterfactual(best_params_counterfactual, settings.num_trials, settings.num_states);


%     figure(1); clf;
%     FM = round(100*CM/sum(CM(1,:)))/100;
%     t = imageTextMatrix(FM);
%     set(t(FM'<0.3), 'color', 'w')
%     hold on;
%     [l1, l2] = addFacetLines(CM);
%     set(t, 'fontsize', 22)
%     title(['count = ' num2str(isubject)]);
%     set(gca, 'xtick', [1:5], 'ytick', [1:5], 'fontsize', 28, ...
%         'xaxislocation', 'top', 'tickdir', 'out')
%     xlabel('fit model')
%     ylabel('simulated model')
% 
%     drawnow

    perf{isubject}.CM = zeros(4);
   

    data = sim_data_HSI;
    reward_action = reward_action_HSI;
    rewards_L = rewards_L_HSI;
    rewards_R = rewards_R_HSI;

    % Fit each model
    [BIC, iBEST, BEST] = fit_all_versions(best_params_HSI, best_params_random, best_params_normal,  best_params_forgetting, best_params_counterfactual, data, settings.num_states...
        ,reward_action,rewards_L,rewards_R);
    

    perf{isubject}.CM(1,:) = perf{isubject}.CM(1,:) + BEST;



%     data = sim_data_random;
%     reward_action = reward_action_random;
%     rewards_L = rewards_L_random;
%     rewards_R = rewards_R_random;
% 
%     % Fit each model
%     [BIC, iBEST, BEST] = fit_all_versions(best_params_HSI, best_params_random,best_params_normal,  best_params_forgetting, best_params_counterfactual, data, settings.num_states...
%         ,reward_action,rewards_L,rewards_R);
%     
% 
%     perf{isubject}.CM(2,:) = perf{isubject}.CM(2,:) + BEST;


    data = sim_data_q_normal;
    reward_action = reward_action_normal;
    rewards_L = rewards_L_normal;
    rewards_R = rewards_R_normal;
    
     % Fit each model
    [BIC, iBEST, BEST] = fit_all_versions(best_params_HSI, best_params_random, best_params_normal,  best_params_forgetting, best_params_counterfactual, data, settings.num_states...
        ,reward_action,rewards_L,rewards_R);

    perf{isubject}.CM(2,:) = perf{isubject}.CM(2,:) + BEST;

     data = sim_data_q_forgetting;
     reward_action = reward_action_forgetting;
    rewards_L = rewards_L_forgetting;
    rewards_R = rewards_R_forgetting;

     % Fit each model
    [BIC, iBEST, BEST] = fit_all_versions(best_params_HSI, best_params_random, best_params_normal,  best_params_forgetting, best_params_counterfactual, data, settings.num_states...
        ,reward_action,rewards_L,rewards_R);

    perf{isubject}.CM(3,:) = perf{isubject}.CM(3,:) + BEST;

    data = sim_data_q_counterfactual;
    reward_action = reward_action_counterfactual;
    rewards_L = rewards_L_counterfactual;
    rewards_R = rewards_R_counterfactual;

     % Fit each model
    [BIC, iBEST, BEST] = fit_all_versions(best_params_HSI, best_params_random, best_params_normal,  best_params_forgetting, best_params_counterfactual, data, settings.num_states...
       ,reward_action,rewards_L,rewards_R);

    perf{isubject}.CM(4,:) = perf{isubject}.CM(4,:) + BEST;


  
end

delete(gcp);

%%

CM = zeros(4);

for isubject = 1:length(settings.subjects)

    CM = CM+perf{isubject}.CM;
end


figure; clf;

subplot(2,1,1)

FM = round(100 * CM ./ sum(CM, 2)) / 100;  % Normalize per row
imagesc(FM)

t = imageTextMatrix(FM);
set(t(FM' < 0.3), 'color', 'w')

hold on;
[l1, l2] = addFacetLines(CM);  

set(t, 'fontsize', 22)
set(gca, 'xtick', 1:5, 'ytick', 1:5, 'fontsize', 28, ...
    'xaxislocation', 'top', 'tickdir', 'out')

xlabel('Fit model')
ylabel('Simulated model')
title('Model Recovery Confusion Matrix')



confusion_matrix = CM ./ sum(CM, 2);

% Now compute inversion matrix: p(sim | fit)
% Normalize each column of the confusion matrix
inversion_matrix = confusion_matrix ./ sum(confusion_matrix, 1);

subplot(2,1,2)
t = imageTextMatrix(round(inversion_matrix*100)/100);
% Optional: visualize inversion matrix
set(t(round(inversion_matrix*100)/100'<0.3), 'color', 'w')
set(t, 'fontsize', 22)
colorbar;
title('Inversion Matrix (p(sim | fit))');
xlabel('fit model');
ylabel('simulated model');
set(gca, 'xtick', [1:5], 'ytick', [1:5], 'fontsize', 28, ...
        'xaxislocation', 'top', 'tickdir', 'out')
[x, y] = meshgrid(1:size(inversion_matrix,2), 1:size(inversion_matrix,1));
xlabel('fit model')
    ylabel('simulated model')
set(gca, 'fontsize', 28);

% delete(gcp);


CM_prob = CM ./ sum(CM,2);  % Normalize rows
eps_val = 1e-10;
row_entropy = -sum(CM_prob .* log2(CM_prob + eps_val), 2);


col_entropy = zeros(1, size(inversion_matrix, 2));
for j = 1:size(inversion_matrix, 2)
    p = inversion_matrix(:, j);
    p(p == 0) = 1e-10;  % Avoid log(0)
    col_entropy(j) = -sum(p .* log2(p));
end


% Plot both
figure('Position', [300 300 1000 400]);

subplot(1,2,1)
bar(row_entropy, 'FaceColor', [0.2 0.4 0.8])
xlabel('Simulated model')
ylabel('Entropy (bits)')
title('Model Identifiability (lower = better)')
ylim([0 2])
set(gca, 'FontSize', 14)

subplot(1,2,2)
bar(col_entropy, 'FaceColor', [0.8 0.4 0.2])
xlabel('Fit model')
ylabel('Entropy (bits)')
title('Model Interpretability (lower = better)')
ylim([0 2])
set(gca, 'FontSize', 14)

sgtitle('Entropy-based Analysis of Model Confusions', 'FontSize', 16, 'FontWeight', 'bold')


%%

function [reward_action, rewards_L, rewards_R, sim_data] = simulate_HSI(params, num_trials, num_states)
% Simulates behavior from the HSI model given parameters and number of trials

% Parameters
c               = params.c;
d               = params.d;
gamma           = params.gamma;
beta_context    = params.beta;
beta_action     = params.beta_action;

reward_action = randi([1 2], num_trials, num_states);  % Randomly vary correct action per trial/context
rewards_L = 0.9 * (reward_action == 1) + 0.1 * (reward_action == 2);
rewards_R = 0.9 * (reward_action == 2) + 0.1 * (reward_action == 1);


% Initialization
context     = zeros(num_trials, 1);
button_press = zeros(num_trials, 1);
accuracy    = zeros(num_trials, 1);
show_switch = zeros(num_trials, 1);

prior_belief = ones(num_states, 1) / num_states;
beliefs      = zeros(num_trials, num_states);

% Random initial context and switching logic
current_context = randi(num_states);
trial_counter = 0;

for t = 1:num_trials
    % Context switching every 5-8 trials
    if trial_counter == 0
        prev_context = current_context;
        current_context = randi(num_states);
        while current_context == prev_context
            current_context = randi(num_states); % ensure switch
        end
        trial_counter = randi([5, 8]);
        show_switch(t) = 1;
    end
    trial_counter = trial_counter - 1;
    context(t) = current_context;

    % Transition model
    stay_prob = 0.5 + 0.5 * gamma;
    switch_prob = (1 - stay_prob) / 2;
    p_trans = [
        stay_prob, switch_prob, switch_prob;
        switch_prob, stay_prob, switch_prob;
        switch_prob, switch_prob, stay_prob
        ];

    if t > 1
        prior_belief = p_trans * posterior;
    end

    % Generate synthetic rewards: pick a context-consistent best action
    true_best_action = reward_action(t,current_context);

    % Simulate action
    exp_values = exp(beta_context * prior_belief);
    context_probs = exp_values / sum(exp_values);

    Q_L = sum(context_probs .* rewards_L(t,:));
    Q_R = sum(context_probs .* rewards_R(t,:));

    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
    P_R = 1 - P_L;

    if rand < P_L
        action = 1;
    else
        action = 2;
    end
    button_press(t) = action;

    % Determine accuracy based on true context
    if action == true_best_action
        acc_trial = 1;
    else
        acc_trial = 0;
    end
    accuracy(t) = acc_trial;

    % Compute likelihood p(o_t | s_t)
    p_ot_given_st = zeros(num_states, 1);
    for s = 1:num_states
        if action == reward_action(s)
            if acc_trial > 0
                p_ot_given_st(s) = 0.5 + 0.5 * c;
            else
                p_ot_given_st(s) = 0.5 - 0.5 * c;
            end
        else
            if acc_trial > 0
                p_ot_given_st(s) = 0.5 - 0.5 * d;
            else
                p_ot_given_st(s) = 0.5 + 0.5 * d;
            end
        end
    end

    % Posterior update
    posterior = prior_belief .* p_ot_given_st;
    posterior = posterior / sum(posterior);
    posterior = posterior + rand(size(posterior)) * 1e-6;
    beliefs(t, :) = posterior;
end

% Store simulated data
sim_data.button_press = button_press;
sim_data.accuracy = accuracy;
sim_data.context = context;
sim_data.show_switch = show_switch;
sim_data.reward_1 = NaN(num_trials,1);
sim_data.reward_2 = NaN(num_trials,1);
sim_data.context_str = repmat({''}, num_trials, 1);
sim_data.first_stim = repmat({''}, num_trials, 1);
sim_data.sec_stim = repmat({''}, num_trials, 1);

end




function [reward_action, rewards_L, rewards_R, sim_data] = simulate_random(params, num_trials, num_states)
% Simulates behavior from the random choice model


b_action = params.b_action;
b1 = params.b1;
b2 = params.b2;
b3 = 1 - b1 - b2;
p_context = [b1, b2, b3];


context = zeros(num_trials, 1);
button_press = zeros(num_trials, 1);
accuracy = zeros(num_trials, 1);
show_switch = zeros(num_trials, 1);

% Generate random reward mappings (held constant)
reward_action = randi([1 2], num_trials, num_states);  % Best action for each trial/context
rewards_L = 0.9 * (reward_action == 1) + 0.1 * (reward_action == 2);
rewards_R = 0.9 * (reward_action == 2) + 0.1 * (reward_action == 1);

% Context switching logic
current_context = randi(num_states);
trial_counter = 0;

for t = 1:num_trials
    if trial_counter == 0
        prev_context = current_context;
        current_context = randi(num_states);
        while current_context == prev_context
            current_context = randi(num_states);  % Force switch
        end
        trial_counter = randi([5, 8]);
        show_switch(t) = 1;
    end
    trial_counter = trial_counter - 1;
    context(t) = current_context;

    % Choose action randomly based on fixed bias
    if rand < b_action
        action = 1;  % Left
    else
        action = 2;  % Right
    end
    button_press(t) = action;

    % Get true best action for the current context
    best_action = reward_action(t, current_context);

    % Determine reward
    if action == best_action
        acc = 1;
    else
        acc = 0;
    end
    accuracy(t) = acc;
end


sim_data.button_press = button_press;
sim_data.accuracy = accuracy;
sim_data.context = context;
sim_data.show_switch = show_switch;
sim_data.reward_1 = NaN(num_trials,1);
sim_data.reward_2 = NaN(num_trials,1);
sim_data.context_str = repmat({''}, num_trials, 1);
sim_data.first_stim = repmat({''}, num_trials, 1);
sim_data.sec_stim = repmat({''}, num_trials, 1);
end



function  [reward_action, rewards_L, rewards_R, sim_data] = simulate_Q_normal(params, num_trials, num_states)
% Simulates behavior using normal Q-learning model

alpha       = params.alpha;
beta        = params.beta;
beta_action = params.beta_action;

Q_values = ones(num_trials + 1, num_states) * (1 / num_states);  % Init Q-values

% Fixed reward mappings (same as used for fitting)
reward_action = randi([1 2], num_trials, num_states);  % Randomly vary correct action per trial/context
rewards_L = 0.9 * (reward_action == 1) + 0.1 * (reward_action == 2);
rewards_R = 0.9 * (reward_action == 2) + 0.1 * (reward_action == 1);




context = zeros(num_trials, 1);
button_press = zeros(num_trials, 1);
accuracy = zeros(num_trials, 1);
show_switch = zeros(num_trials, 1);

current_context = randi(num_states);
trial_counter = 0;

for t = 1:num_trials
    if trial_counter == 0
        prev_context = current_context;
        current_context = randi(num_states);
        while current_context == prev_context
            current_context = randi(num_states);
        end
        trial_counter = randi([5, 8]);
        show_switch(t) = 1;
    end
    trial_counter = trial_counter - 1;
    context(t) = current_context;

    Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
    Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;

    % Softmax over contexts
    exp_ctx = exp(beta * Q_values(t, :));
    p_ctx = exp_ctx / sum(exp_ctx);

    % Compute expected Q-values for each action
    Q_L = sum(p_ctx .*  rewards_L(t,:));
    Q_R = sum(p_ctx .* rewards_R(t,:));

    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));

    if rand < P_L
        action = 1;
    else
        action = 2;
    end
    button_press(t) = action;

    % Accuracy based on whether action matched true best action
    if action == reward_action(t,current_context)
        acc = 1;
    else
        acc = 0;
    end
    accuracy(t) = acc;

    % Update Q-values
    RPE = acc - Q_values(t, current_context);
    Q_values(t+1, :) = Q_values(t, :);
    Q_values(t+1, current_context) = Q_values(t, current_context) + alpha * RPE;
end


sim_data.button_press = button_press;
sim_data.accuracy     = accuracy;
sim_data.context      = context;
sim_data.show_switch  = show_switch;
sim_data.reward_1     = NaN(num_trials,1);
sim_data.reward_2     = NaN(num_trials,1);
sim_data.context_str  = repmat({''}, num_trials, 1);
sim_data.first_stim   = repmat({''}, num_trials, 1);
sim_data.sec_stim     = repmat({''}, num_trials, 1);
end


function  [reward_action, rewards_L, rewards_R, sim_data] = simulate_q_forgetting(params, num_trials, num_states)
% Simulate behavior using Q-learning with forgetting


alpha        = params.alpha;
beta_context = params.beta;
delta        = params.delta;
beta_action  = params.beta_action;


reward_action = randi([1 2], num_trials, num_states);  % Randomly vary correct action per trial/context
rewards_L = 0.9 * (reward_action == 1) + 0.1 * (reward_action == 2);
rewards_R = 0.9 * (reward_action == 2) + 0.1 * (reward_action == 1);



context       = zeros(num_trials, 1);
button_press  = zeros(num_trials, 1);
accuracy      = zeros(num_trials, 1);
show_switch   = zeros(num_trials, 1);
Q_values      = ones(num_trials + 1, num_states) * (1 / num_states);

current_context = randi(num_states);
trial_counter = 0;

for t = 1:num_trials
    % Context switching
    if trial_counter == 0
        prev_context = current_context;
        current_context = randi(num_states);
        while current_context == prev_context
            current_context = randi(num_states);
        end
        trial_counter = randi([5, 8]);
        show_switch(t) = 1;
    end
    trial_counter = trial_counter - 1;
    context(t) = current_context;

    
    Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
    Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;

    % Context probabilities
    exp_ctx = exp(beta_context * Q_values(t, :));
    p_ctx = exp_ctx / sum(exp_ctx);

    % Expected values for each action
    Q_L = sum(p_ctx .* rewards_L(t,:));
    Q_R = sum(p_ctx .* rewards_R(t,:));

    % Action probabilities
    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
    P_R = 1 - P_L;

    % Simulate choice
    if rand < P_L
        action = 1;
    else
        action = 2;
    end
    button_press(t) = action;

    % Determine reward
    acc = (action == reward_action(t,current_context));
    accuracy(t) = acc;

    % --- Update Q-values ---
    RPE = acc - Q_values(t, current_context);
    Q_values(t+1, :) = Q_values(t, :);
    Q_values(t+1, current_context) = Q_values(t, current_context) + alpha * RPE;

    % Forgetting for other contexts
    Q_avg = mean(Q_values(t, :));
    for c = 1:num_states
        if c ~= current_context
            if Q_values(t, c) > Q_avg
                Q_new = (1 - delta) * Q_values(t, c);
                Q_values(t+1, c) = max(Q_new, Q_avg);
            elseif Q_values(t, c) < Q_avg
                Q_new = (1 + delta) * Q_values(t, c);
                Q_values(t+1, c) = min(Q_new, Q_avg);
            else
                Q_values(t+1, c) = Q_avg;
            end
        end
    end
end


sim_data.button_press = button_press;
sim_data.accuracy = accuracy;
sim_data.context = context;
sim_data.show_switch = show_switch;
sim_data.reward_1 = NaN(num_trials,1);
sim_data.reward_2 = NaN(num_trials,1);
sim_data.context_str = repmat({''}, num_trials, 1);
sim_data.first_stim = repmat({''}, num_trials, 1);
sim_data.sec_stim = repmat({''}, num_trials, 1);
end


function  [reward_action, rewards_L, rewards_R, sim_data] = simulate_q_counterfactual(params, num_trials, num_states)
% Simulate behavior from Q-learning with counterfactual updates


alpha_r      = params.alpha_r;
alpha_nr     = params.alpha_nr;
beta_context = params.beta;
beta_action  = params.beta_action;


reward_action = randi([1 2], num_trials, num_states);  % Randomly vary correct action per trial/context
rewards_L = 0.9 * (reward_action == 1) + 0.1 * (reward_action == 2);
rewards_R = 0.9 * (reward_action == 2) + 0.1 * (reward_action == 1);


context        = zeros(num_trials, 1);
button_press   = zeros(num_trials, 1);
accuracy       = zeros(num_trials, 1);
show_switch    = zeros(num_trials, 1);
Q_values       = ones(num_trials + 1, num_states) * (1 / num_states);

% Context switching logic
current_context = randi(num_states);
trial_counter = 0;

for t = 1:num_trials
    % Switch every 5–8 trials
    if trial_counter == 0
        prev_context = current_context;
        current_context = randi(num_states);
        while current_context == prev_context
            current_context = randi(num_states);
        end
        trial_counter = randi([5, 8]);
        show_switch(t) = 1;
    end
    trial_counter = trial_counter - 1;
    context(t) = current_context;

    
    Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
    Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;

    % Softmax over context probabilities
    exp_ctx = exp(beta_context * Q_values(t, :));
    p_ctx = exp_ctx / sum(exp_ctx);

    % Compute action Q-values
    Q_L = sum(p_ctx .* rewards_L(t,:));
    Q_R = sum(p_ctx .* rewards_R(t,:));

    % Action probabilities
    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
    P_R = 1 - P_L;

    % Sample action
    if rand < P_L
        action = 1;
    else
        action = 2;
    end
    button_press(t) = action;

    % Determine reward
    acc = (action == reward_action(t,current_context));
    accuracy(t) = acc;

  
    % Chosen (true) context update
    if acc == 1
        Q_values(t+1, current_context) = Q_values(t, current_context) + alpha_r * (1 - Q_values(t, current_context));
    else
        Q_values(t+1, current_context) = Q_values(t, current_context) + alpha_nr * (0 - Q_values(t, current_context));
    end

    % Counterfactual updates (other contexts)
    for c = 1:num_states
        if c ~= current_context
            if acc == 1
                Q_values(t+1, c) = Q_values(t, c) + alpha_r * (0 - Q_values(t, c));
            else
                Q_values(t+1, c) = Q_values(t, c) + alpha_nr * (1 - Q_values(t, c));
            end
        end
    end
end


sim_data.button_press = button_press;
sim_data.accuracy     = accuracy;
sim_data.context      = context;
sim_data.show_switch  = show_switch;
sim_data.reward_1     = NaN(num_trials, 1);
sim_data.reward_2     = NaN(num_trials, 1);
sim_data.context_str  = repmat({''}, num_trials, 1);
sim_data.first_stim   = repmat({''}, num_trials, 1);
sim_data.sec_stim     = repmat({''}, num_trials, 1);
end


% 
% 
% 
% %% FIT FUNCTIONS
% 
% function [best_params, best_logL, BIC, hessian] = fit_HSI_model(sim_data, num_states, reward_matrix_1D, reward_matrix_2D_1, reward_matrix_2D_2, sorted_data)
% % Fit HSI model to provided data (simulated or real)
% 
% % Extract trial data
% button_press = sim_data.button_press;
% accuracy     = sim_data.accuracy;
% context      = sim_data.context;
% show_switch  = sim_data.show_switch;
% num_trials   = length(button_press);
% data_to_model = sim_data;
% 
% % Initial parameter guesses and bounds: [c, d, gamma, beta_context, beta_action]
% initial_params = [0.2, 0.2, 0.8, 5, 10];
% bounds         = [0, 1; 0, 1; 0, 1; 1, 10; 1, 30];
% num_iter       = 5;
% 
% log_likelihood_fn = @(params) -compute_log_likelihood_synthetic(params, button_press, accuracy, context, show_switch);
% 
% best_logL = -Inf;
% best_params = initial_params;
% 
% for i = 1:num_iter
%     init_guess = bounds(:, 1)' + (bounds(:, 2)' - bounds(:, 1)') .* rand(1, length(initial_params));
% 
%     options = optimoptions('fmincon', 'Display', 'off');  % No Hessian needed
% 
%     try
%         [opt_params, neg_logL] = fmincon(log_likelihood_fn, init_guess, [], [], [], [], bounds(:, 1), bounds(:, 2), [], options);
%         if -neg_logL > best_logL
%             best_logL = -neg_logL;
%             best_params = opt_params;
%         end
%     catch
%         continue
%     end
% end
% % Compute BIC
% k = length(best_params);
% BIC = k * log(num_trials) - 2 * best_logL;
% end
% 
% 
% 
% 
% function [best_params, best_logL, BIC, hessian] = fit_q_normal_model(sim_data, num_states, reward_matrix_1D, reward_matrix_2D_1, reward_matrix_2D_2, sorted_data)
% % Fit HSI model to provided data (simulated or real)
% 
% % Extract trial data
% button_press = sim_data.button_press;
% accuracy     = sim_data.accuracy;
% context      = sim_data.context;
% show_switch  = sim_data.show_switch;
% num_trials   = length(button_press);
% data_to_model = sim_data;
% 
% % Initial parameter guesses and bounds: [c, d, gamma, beta_context, beta_action]
% initial_params = [0.2, 5, 10];
% bounds         = [0, 1; 1, 10; 1, 30];
% num_iter       = 5;
% 
% log_likelihood_fn = @(params) -compute_log_likelihood_synthetic_Q(params, button_press, accuracy, context, show_switch);
% 
% best_logL = -Inf;
% best_params = initial_params;
% 
% for i = 1:num_iter
%     init_guess = bounds(:, 1)' + (bounds(:, 2)' - bounds(:, 1)') .* rand(1, length(initial_params));
% 
%     options = optimoptions('fmincon', 'Display', 'off');  % No Hessian needed
% 
%     try
%         [opt_params, neg_logL] = fmincon(log_likelihood_fn, init_guess, [], [], [], [], bounds(:, 1), bounds(:, 2), [], options);
%         if -neg_logL > best_logL
%             best_logL = -neg_logL;
%             best_params = opt_params;
%         end
%     catch
%         continue
%     end
% end
% % Compute BIC
% k = length(best_params);
% BIC = k * log(num_trials) - 2 * best_logL;
% end
% 
% 
% 
% 
% function [best_params, best_logL, BIC, hessian] = fit_q_forgetting_model(sim_data, num_states, reward_matrix_1D, reward_matrix_2D_1, reward_matrix_2D_2, sorted_data)
% % Fit HSI model to provided data (simulated or real)
% 
% % Extract trial data
% button_press = sim_data.button_press;
% accuracy     = sim_data.accuracy;
% context      = sim_data.context;
% show_switch  = sim_data.show_switch;
% num_trials   = length(button_press);
% data_to_model = sim_data;
% 
% % Initial parameter guesses and bounds: [c, d, gamma, beta_context, beta_action]
% initial_params = [0.2, 5, .4, 10];
% bounds         = [0, 1; 1, 10; 0, 1; 1, 30];
% num_iter       = 5;
% 
% log_likelihood_fn = @(params) -compute_log_likelihood_synthetic_Q_forgetting(params, button_press, accuracy, context, show_switch);
% 
% best_logL = -Inf;
% best_params = initial_params;
% 
% for i = 1:num_iter
%     init_guess = bounds(:, 1)' + (bounds(:, 2)' - bounds(:, 1)') .* rand(1, length(initial_params));
% 
%     options = optimoptions('fmincon', 'Display', 'off');  % No Hessian needed
% 
%     try
%         [opt_params, neg_logL] = fmincon(log_likelihood_fn, init_guess, [], [], [], [], bounds(:, 1), bounds(:, 2), [], options);
%         if -neg_logL > best_logL
%             best_logL = -neg_logL;
%             best_params = opt_params;
%         end
%     catch
%         continue
%     end
% end
% % Compute BIC
% k = length(best_params);
% BIC = k * log(num_trials) - 2 * best_logL;
% end
% 
% 
% 
% 
% function [best_params, best_logL, BIC, hessian] = fit_q_counterfactual_model(sim_data, num_states, reward_matrix_1D, reward_matrix_2D_1, reward_matrix_2D_2, sorted_data)
% % Fit HSI model to provided data (simulated or real)
% 
% % Extract trial data
% button_press = sim_data.button_press;
% accuracy     = sim_data.accuracy;
% context      = sim_data.context;
% show_switch  = sim_data.show_switch;
% num_trials   = length(button_press);
% data_to_model = sim_data;
% 
% % Initial parameter guesses and bounds: [c, d, gamma, beta_context, beta_action]
% initial_params = [0.2, 5, .4, 10];
% bounds         = [0, 1; 0, 1; 1, 10; 1, 30];
% num_iter       = 5;
% 
% log_likelihood_fn = @(params) -compute_log_likelihood_synthetic_Q_counterfactual(params, button_press, accuracy, context, show_switch);
% 
% best_logL = -Inf;
% best_params = initial_params;
% 
% for i = 1:num_iter
%     init_guess = bounds(:, 1)' + (bounds(:, 2)' - bounds(:, 1)') .* rand(1, length(initial_params));
% 
%     options = optimoptions('fmincon', 'Display', 'off');  % No Hessian needed
% 
%     try
%         [opt_params, neg_logL] = fmincon(log_likelihood_fn, init_guess, [], [], [], [], bounds(:, 1), bounds(:, 2), [], options);
%         if -neg_logL > best_logL
%             best_logL = -neg_logL;
%             best_params = opt_params;
%         end
%     catch
%         continue
%     end
% end
% % Compute BIC
% k = length(best_params);
% BIC = k * log(num_trials) - 2 * best_logL;
% end
% 
% 
% 
% %% Likelihood functions
% 
% function log_likelihood = compute_log_likelihood_synthetic(params, button_press, accuracy, context, show_switch)
% % Lightweight version of compute_log_likelihood for synthetic data
% 
% c = params(1);
% d = params(2);
% gamma = params(3);
% beta_context = params(4);
% beta_action = params(5);
% 
% num_states = 3;
% num_trials = length(button_press);
% 
% % Assumed reward mapping for synthetic generation
% reward_action = [2; 1; 1];  % Context 1: Right, Context 2/3: Left
% reward_L = [0.9; 0.9; 0.9];
% reward_R = [0.1; 0.1; 0.1];
% 
% prior_belief = ones(num_states, 1) / num_states;
% log_likelihood = 0;
% 
% for t = 1:num_trials
%     % Transition matrix
%     stay_prob = 0.5 + 0.5 * gamma;
%     switch_prob = (1 - stay_prob) / 2;
%     p_trans = [
%         stay_prob, switch_prob, switch_prob;
%         switch_prob, stay_prob, switch_prob;
%         switch_prob, switch_prob, stay_prob
%         ];
% 
%     if t > 1
%         prior_belief = p_trans * posterior;
%     end
% 
%     action = button_press(t);
%     current_context = context(t);
%     acc_trial = accuracy(t);
% 
%     % Observation likelihood
%     p_ot_given_st = zeros(num_states, 1);
%     for state = 1:num_states
%         if action == reward_action(state)
%             if acc_trial > 0
%                 p_ot_given_st(state) = 0.5 + 0.5 * c;
%             else
%                 p_ot_given_st(state) = 0.5 - 0.5 * c;
%             end
%         else
%             if acc_trial > 0
%                 p_ot_given_st(state) = 0.5 - 0.5 * d;
%             else
%                 p_ot_given_st(state) = 0.5 + 0.5 * d;
%             end
%         end
%     end
% 
%     posterior = prior_belief .* p_ot_given_st;
%     posterior = posterior / sum(posterior);
%     posterior = posterior + rand(size(posterior)) * 1e-6;
% 
%     % Compute action probabilities using softmax
%     exp_values  = exp(beta_context * posterior);
%     p_t_a       = exp_values / sum(exp_values);
% 
%     % Compute softmax over expected Q-values for action selection
%     Q_L = sum(posterior .* reward_L);
%     Q_R = sum(posterior .* reward_R);
% 
%     P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
%     P_R = 1 - P_L;
% 
%     if action == 1
%         prob = P_L;
%     else
%         prob = P_R;
%     end
% 
%     % Accumulate log-likelihood
%     %     log_likelihood = log_likelihood + log(max(prob, 1e-10));
% 
%    
%     log_likelihood = log_likelihood + log(max(p_t_a(true_context), 1e-10));
% end
% end
% 
% 
% 
% function log_likelihood = compute_log_likelihood_synthetic_Q(params, button_press, accuracy, context, show_switch)
% % Lightweight log-likelihood function for synthetic Q-learning data
% 
% alpha        = params(1);
% beta_context = params(2);
% beta_action  = params(3);
% 
% num_states = 3;
% num_trials = length(button_press);
% 
% % Initialize Q-values
% Q_values = ones(num_trials + 1, num_states) * (1 / num_states);
% log_likelihood = 0;
% 
% for t = 1:num_trials
%     action = button_press(t);
%     reward = accuracy(t);
%     true_context = context(t);
% 
%     % Normalize
%     Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
%     Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;
% 
%     % Softmax over contexts
%     exp_ctx = exp(beta_context * Q_values(t, :));
%     p_ctx = exp_ctx / sum(exp_ctx);
% 
%     % Assume fixed reward structure as in synthetic generation
%     reward_action = [2; 1; 1];  % Context 1 prefers Right (2), others prefer Left (1)
%     rewards_L = [0.9; 0.9; 0.9];
%     rewards_R = [0.1; 0.1; 0.1];
% 
%     Q_L = sum(p_ctx .* (Q_values(t, :) .* rewards_L));
%     Q_R = sum(p_ctx .* (Q_values(t, :) .* rewards_R));
% 
%     P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
%     P_R = 1 - P_L;
% 
%     if action == 1
%         prob = P_L;
%     else
%         prob = P_R;
%     end
% 
% %     log_likelihood = log_likelihood + log(max(prob, 1e-10));
%    log_likelihood = log_likelihood + log(max(p_ctx(true_context), 1e-10));
% 
%     % Update Q-values for the true context
%     RPE = reward - Q_values(t, true_context);
%     Q_values(t+1, :) = Q_values(t, :);
%     Q_values(t+1, true_context) = Q_values(t, true_context) + alpha * RPE;
% end
% end
% 
% 
% 
% 
% 
% 
% function log_likelihood = compute_log_likelihood_synthetic_Q_forgetting(params, button_press, accuracy, context, show_switch)
% % Synthetic log-likelihood function for Q-learning with forgetting
% 
% alpha        = params(1);
% beta_context = params(2);
% delta        = params(3);
% beta_action  = params(4);
% 
% num_states = 3;
% num_trials = length(button_press);
% 
% % Initialize Q-values
% Q_values = ones(num_trials + 1, num_states) * (1 / num_states);
% log_likelihood = 0;
% 
% for t = 1:num_trials
%     action = button_press(t);
%     reward = accuracy(t);
%     true_context = context(t);
% 
%     % Normalize and stabilize
%     Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
%     Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;
% 
%     % Softmax over contexts
%     exp_ctx = exp(beta_context * Q_values(t, :));
%     p_ctx = exp_ctx / sum(exp_ctx);
% 
%     % Assumed reward structure (same as synthetic generation)
%     reward_action = [2; 1; 1];
%     rewards_L = [0.9; 0.9; 0.9];
%     rewards_R = [0.1; 0.1; 0.1];
% 
%     Q_L = sum(p_ctx .* (Q_values(t, :) .* rewards_L));
%     Q_R = sum(p_ctx .* (Q_values(t, :) .* rewards_R));
% 
%     P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
%     P_R = 1 - P_L;
% 
%     % Likelihood of chosen action
%     if action == 1
%         prob = P_L;
%     else
%         prob = P_R;
%     end
% 
% %     log_likelihood = log_likelihood + log(max(prob, 1e-10));
%     log_likelihood = log_likelihood + log(max(p_ctx(true_context), 1e-10));
% 
%     % --- Q-Update ---
%     Q_avg = mean(Q_values(t, :));
%     RPE = reward - Q_values(t, true_context);
% 
%     Q_values(t+1, :) = Q_values(t, :);
%     Q_values(t+1, true_context) = Q_values(t, true_context) + alpha * RPE;
% 
%     for c = 1:num_states
%         if c ~= true_context
%             if Q_values(t, c) > Q_avg
%                 Q_new = (1 - delta) * Q_values(t, c);
%                 Q_values(t+1, c) = max(Q_new, Q_avg);
%             elseif Q_values(t, c) < Q_avg
%                 Q_new = (1 + delta) * Q_values(t, c);
%                 Q_values(t+1, c) = min(Q_new, Q_avg);
%             else
%                 Q_values(t+1, c) = Q_avg;
%             end
%         end
%     end
% end
% end
% 
% 
% 
% 
% function log_likelihood = compute_log_likelihood_synthetic_Q_counterfactual(params, button_press, accuracy, context)
% % Synthetic log-likelihood for Q-learning with counterfactual updates
% 
% alpha_r      = params(1);
% alpha_nr     = params(2);
% beta_context = params(3);
% beta_action  = params(4);
% 
% num_states = 3;
% num_trials = length(button_press);
% 
% Q_values = ones(num_trials + 1, num_states) * (1 / num_states);
% log_likelihood = 0;
% 
% reward_action = [2; 1; 1];
% rewards_L = [0.9; 0.9; 0.9];
% rewards_R = [0.1; 0.1; 0.1];
% 
% for t = 1:num_trials
%     action = button_press(t);
%     reward = accuracy(t);
%     true_context = context(t);
% 
%     Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
%     Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;
% 
%     % Softmax over contexts
%     exp_ctx = exp(beta_context * Q_values(t, :));
%     p_ctx = exp_ctx / sum(exp_ctx);
% 
%     % Q-values for actions
%     Q_L = sum(p_ctx .* (Q_values(t, :) .* rewards_L));
%     Q_R = sum(p_ctx .* (Q_values(t, :) .* rewards_R));
% 
%     % Action selection probabilities
%     P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
%     P_R = 1 - P_L;
% 
%     if action == 1
%         prob = P_L;
%     else
%         prob = P_R;
%     end
% 
%     % Likelihood term: probability of true context
% %     log_likelihood = log_likelihood + log(p_ctx(true_context));
%     log_likelihood = log_likelihood + log(max(p_ctx(true_context), 1e-10));
% 
%     % Update Q-values (true context)
%     if reward == 1
%         Q_values(t+1, true_context) = Q_values(t, true_context) + alpha_r * (reward - Q_values(t, true_context));
%     else
%         Q_values(t+1, true_context) = Q_values(t, true_context) + alpha_nr * (reward - Q_values(t, true_context));
%     end
% 
%     % Counterfactual updates
%     for c = 1:num_states
%         if c ~= true_context
%             if reward == 1
%                 Q_values(t+1, c) = Q_values(t, c) + alpha_r * (0 - Q_values(t, c));
%             else
%                 Q_values(t+1, c) = Q_values(t, c) + alpha_nr * (1 - Q_values(t, c));
%             end
%         end
%     end
% end
% end


