
clear
restoredefaultpath
addpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/fieldtrip-20230422')
ft_defaults

settings                    = [];
settings.base_path          = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/';
settings.path_functions     = '//Users/kerrenadmin/Desktop/Other_projects/Dimensionality_ripples_Casper_and_Bernhard/';

addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/MVPA-Light-master'))
addpath(genpath([settings.path_functions,'ripple_project_publication_for_replication/main_analyses/Slythm']))
addpath([settings.path_functions,'ripple_project_publication_for_replication/subfunctions'])
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/help_functions'))
addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/general_scripts_matlab/plotting'))

settings.colour_scheme_1 = brewermap(30,'RdBu');

settings.colour_map = brewermap(30,'RdBu');


settings.to_load_serial_rev = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/MEG_experiment/output';

settings.colour_scheme_1 = brewermap(30,'RdBu');
settings.colour_scheme_2 = brewermap(10,'Oranges');

settings.subjects = [8:57]; % all

settings.phases_beh         = {'serial reversal learning'};
settings.phases_beh_alt     = {'ser_rev_learning'};
settings.time_to_incl       = [1500, 3000, 4000, 4000, 1500];




settings.file_type = 3; % 1 = .csv, 2 = .json, 3 = .xlsx
settings.relevant_columns = {'number_trial','sub','phase', 'dim_trained', 'reaction_time', 'response', 'correct_response',...
    'accuracy','trial_onset','reward_1','reward_2','reward_structure', 'prc_correct', 'stimulus_1_onset', 'stimulus_2_onset',...
    'which_first_stimulus', 'which_second_stimulus', 'show_switch'};


addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/eye_tracking/edf-converter-master'))




reward_matrix_1D    = [];
reward_matrix_2D_1  = [];
reward_matrix_2D_2  = [];

settings.context_action = 2; % 1 == context model fitting or 2 == action model fitting with beta 15 or 3 == with beta action 10

% Parameters

gamma                   = .9;
softmax_beta_action     = 10;


load perf_HSI_model_fitting_action_all

load eye_tracking_data_all_dims_all_trials

main_result = eye_tracking_data_all_dims_all_trials;




numWorkers = 10; %

parpool('local', numWorkers);

perf    = cell(1,numel(settings.subjects));



parfor isubject = 1:length(settings.subjects)
    % isubject = 18;

    % Parameters
    c                       = perf_HSI_model_fitting{isubject}.best_param(1,1);
    d                       = perf_HSI_model_fitting{isubject}.best_param(1,2);
    gamma                   = perf_HSI_model_fitting{isubject}.best_param(1,3);
    softmax_beta_context    = perf_HSI_model_fitting{isubject}.best_param(1,4);
    softmax_beta_action     = perf_HSI_model_fitting{isubject}.best_param(1,5);

    % eye-tracking

    [~,idx_trials]  = sort([main_result{isubject}.trlinfo.number_trial]);
    attend_gaze     = [main_result{isubject}.gaze_1D.attend{1,1};main_result{isubject}.gaze.attend{1,1};main_result{isubject}.gaze.attend{1, 2}];
    unattend_gaze_1 = [main_result{isubject}.gaze_1D.unattend{1, 1};main_result{isubject}.gaze.unattend{1, 1};main_result{isubject}.gaze.unattend{1, 2}];
    unattend_gaze_2 = [main_result{isubject}.gaze_1D.unattend{1, 2};main_result{isubject}.gaze.unattend{2, 1};main_result{isubject}.gaze.unattend{2, 2}];

    attend_gaze         = attend_gaze(idx_trials,:);
    unattend_gaze_1     = unattend_gaze_1(idx_trials,:);
    unattend_gaze_2     = unattend_gaze_2(idx_trials,:);

    % reward structures

    reward_matrix_1D    = linspace(0,100,5);
    reward_matrix_2D_1  = fliplr([linspace(0,-100,5);linspace(25,-75,5);linspace(50,-50,5);linspace(75,-25,5);linspace(100,0,5)]);
    reward_matrix_2D_2  = reward_matrix_2D_1;


    reward_matrix_1D  (reward_matrix_1D   == 100) = 9;
    reward_matrix_1D  (reward_matrix_1D   == 75) = 7;
    reward_matrix_1D  (reward_matrix_1D   == 50) = 5;
    reward_matrix_1D  (reward_matrix_1D   == 25) = 3;
    reward_matrix_1D  (reward_matrix_1D   == 0) = 1;



    reward_matrix_2D_1  (reward_matrix_2D_1   == 100) = 9;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 75) = 8;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 50) = 7;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 25) = 6;
    reward_matrix_2D_1  (reward_matrix_2D_1   == 0) = 5;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -25) = 4;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -50) = 3;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -75) = 2;
    reward_matrix_2D_1  (reward_matrix_2D_1   == -100) = 1;


    reward_matrix_2D_2  (reward_matrix_2D_2   == 100) = 9;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 75) = 8;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 50) = 7;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 25) = 6;
    reward_matrix_2D_2  (reward_matrix_2D_2   == 0) = 5;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -25) = 4;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -50) = 3;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -75) = 2;
    reward_matrix_2D_2  (reward_matrix_2D_2   == -100) = 1;


    results_plot = [];

    isubject


    fname = [settings.to_load_serial_rev,sprintf('/%02d/co_rev_%02d',settings.subjects(isubject),settings.subjects(isubject)),'.xlsx'];
    data_serial_rev  = readtable(fname);



    %     data_serial_rev  = data_serial_rev(1:end-1,:);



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

    %     binomial test against chance - In general if participants should be
    %     excluded.
    if sum(strcmp([data_all{1,1}.phase], 'ser_rev_learning')) > 0
        idx_3                   = strcmp([data_all{1,1}.phase],'ser_rev_learning');
    else
        idx_3                   = strcmp([data_all{1,1}.phase],'serial reversal learning');
    end


    ser_rev_learning.show_switch(1) = "1";

    % Find the indices where 'show_switch' is 1
    indices_of_ones = find(ser_rev_learning.show_switch ==1);

    % Initialize the 'numbers_within_character' column with zeros
    ser_rev_learning.trial_nu_within_char = zeros(size(ser_rev_learning.show_switch));

    % Loop through each set of consecutive zeros and assign numbers
    for i = 1:length(indices_of_ones)-1
        start_index = indices_of_ones(i);
        end_index   = indices_of_ones(i+1) - 1;
        ser_rev_learning.trial_nu_within_char(start_index:end_index) = 1:end_index-start_index+1;
    end

    % Assign numbers for the last set of zeros until the end of the column
    ser_rev_learning.trial_nu_within_char(indices_of_ones(end):end) = 1:length(indices_of_ones(end):length(ser_rev_learning.show_switch));

    correct_resp = [];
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


    results_plot.button_press = tmp';
    results_plot.accuracy = ser_rev_learning.accuracy;
    results_plot.reward_1 = [ser_rev_learning.reward_1];
    results_plot.reward_2 = [ser_rev_learning.reward_2];
    results_plot.trl_within_char = ser_rev_learning.trial_nu_within_char;
    results_plot.show_switch = [ser_rev_learning.show_switch];
    results_plot.correct_resp = correct_resp';
    results_plot.context = tmp_context';
    results_plot.context_str = ser_rev_learning.reward_structure;
    results_plot.first_stim = test.which_first_stimulus;
    results_plot.sec_stim = test.which_second_stimulus;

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


    % find which stimulu-reward structure is used in this trial


    % change reward to be between 1 and 9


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


    % Extract data fields
    button_press = data_to_model.button_press; % Actions (1 or 2)
    accuracy = data_to_model.accuracy;         % Rewards (0 or 1)
    context = data_to_model.context;           % Hidden states (1, 2, or 3)

    trl_within_char = data_to_model.trl_within_char; % Trial within context
    show_switch = data_to_model.show_switch;   % Indicates when context switches

    % Prepare observations (a_t, r_t) for each trial
    observations = [button_press, accuracy];

    % Define states (hidden context for each trial)
    states = unique(context); % [1, 2, 3]


    % calculate the probability of another context when they are shown a switch
    show_switch = data_to_model.show_switch;   % Indicates when context switches

    switch_trials = find(show_switch == 1); % Indices where context switches

    switched_context = zeros(1,size(switch_trials,1));
    for itrial = 2:size(switch_trials,1)
        tmp = switch_trials(itrial);
        current_trial = data_to_model.context(tmp);
        previous_trial = data_to_model.context(tmp-1);
        if current_trial==previous_trial
            switched_context(itrial) = 0;
        else
            switched_context(itrial) = 1;
        end
    end

    %     switched_context(1) = 1;

    mean_switch = mean(switched_context)

    % Initialize belief state (uniform prior for three states)
    num_states = 3;
    prior_belief = ones(num_states, 1) / num_states; % Initial prior belief state

    % Data from the struct
    num_trials  = length(data_to_model.button_press);
    actions     = data_to_model.button_press;
    rewards     = (data_to_model.reward_1 + data_to_model.reward_2); % Total reward
    reward_1    = (data_to_model.reward_1); % Total reward
    reward_2    = (data_to_model.reward_2); % Total reward

    accuracy = data_to_model.accuracy;         % Rewards (0 or 1)

    % Storage for beliefs and action probabilities
    beliefs                     = zeros(num_trials, num_states);
    action_probs                = zeros(num_trials, 1);
    predicted_button_presses    = zeros(num_trials, 1);
    correct_incorrect_button   = zeros(num_trials, 1);
    inferred_context            = zeros(num_trials, 1);
    entropy_all                 = zeros(num_trials, 1);
    atten_all                   = zeros(num_trials, 1);
    unatten_all                 = zeros(num_trials, 1);
    prediction_error            = zeros(num_trials, 1);


    predicted_contexts  = [];
    posterior_all       = [];
    log_likelihood      = 0;
    prob_correct_choice = [];

    stay_prob = .5 +.5*gamma;

    switch_prob = (1 - stay_prob) / 2;   % Probability of switching to another state

    %         if t == 1
    %             p_st_plus_1_given_st = ones(3,3) / 3; % Equal probability for all transitions
    %         else
    % Use the normal transition matrix for trials 2 and beyond
    p_st_plus_1_given_st = [
        stay_prob, switch_prob, switch_prob;
        switch_prob, stay_prob, switch_prob;
        switch_prob, switch_prob, stay_prob
        ];

    %              p_st_plus_1_given_st = [
    %             1/3 + gamma, 1/3 - gamma/2, 1/3 - gamma/2;
    %             1/3 - gamma/2, 1/3 + gamma, 1/3 - gamma/2;
    %             1/3 - gamma/2, 1/3 - gamma/2, 1/3 + gamma
    %         ];

    timeline = linspace(-1,4,size(attend_gaze,2));
    TOI = nearest(timeline,2.5): nearest(timeline,4);


    for t = 1:num_trials

        % Observation likelihood p(o_t|s_t)
        action          = actions(t);
        current_context = context(t); % Current context
        acc_trial       = accuracy(t);

        attend_per_trial        = mean(double(attend_gaze(t,TOI)),2);
        unattend_1_per_trial    = mean(double(unattend_gaze_1(t,TOI)),2);
        unattend_2_per_trial    = mean(double(unattend_gaze_2(t,TOI)),2);

        atten_all(t,:)          = attend_per_trial;
        unatten_all(t,:)        = mean([unattend_1_per_trial;unattend_2_per_trial]);


        gaze_freq                   = zeros(1,3);
        gaze_freq(current_context)  = attend_per_trial;
        all_contexts                = 1:3;
        other_contexts              = all_contexts(all_contexts ~= current_context);
        gaze_freq(other_contexts)   = [unattend_1_per_trial, unattend_2_per_trial];
        gaze_freq                   = gaze_freq + rand(size(gaze_freq)) * 1e-3;
        gaze_freq                   = gaze_freq/sum(gaze_freq);



        entropy_t = -sum(gaze_freq .* log(gaze_freq + eps));  % Shannon entropy
        normalized_entropy = entropy_t / log(3);  % Now in [0, 1]

        entropy_all(t,:) = normalized_entropy;


        stay_prob = .5 +.5*gamma;

        switch_prob = (1 - stay_prob) / 2;   % Probability of switching to another state

        %         if t == 1
        %             p_st_plus_1_given_st = ones(3,3) / 3; % Equal probability for all transitions
        %         else
        % Use the normal transition matrix for trials 2 and beyond


        p_st_plus_1_given_st = [
            stay_prob, switch_prob, switch_prob;
            switch_prob, stay_prob, switch_prob;
            switch_prob, switch_prob, stay_prob
            ];

%         if t > 1 && show_switch(t) == 1
% 
%             p_st_plus_1_given_st = [
%             switch_prob, stay_prob/2, stay_prob/2;
%             stay_prob/2, switch_prob, stay_prob/2;
%             stay_prob/2, stay_prob/2, switch_prob
%             ];
% 
%         end


        if t > 1
            prior_belief = p_st_plus_1_given_st * posterior;
        end

        which_str = find(strcmp(sorted_data,data_to_model.context_str{t}));

        reward_structure = data_to_model.context_str{t};

        current_stim_rew    = cell(1,3);
        current_rew_1       = [];
        current_rew_2   = [];
        for i_char = 1:3


            digits = str2double(regexp(sorted_data{i_char}, '\d', 'match')); % Correct usage



            which_first_stimulus        = data_to_model.first_stim{t};
            which_second_stimulus       = data_to_model.sec_stim{t};
            stimulus_numbers_first      = str2double(regexp(which_first_stimulus, '\d+', 'match'));
            stimulus_numbers_second     = str2double(regexp(which_second_stimulus, '\d+', 'match'));

            stimulus_numbers_first  = stimulus_numbers_first(digits);
            stimulus_numbers_second = stimulus_numbers_second(digits);

            if i_char == 1

                current_stim_rew{1,i_char} = reward_matrix_1D;

                current_rew_1(i_char,:) = current_stim_rew{1,i_char}(stimulus_numbers_first(1));
                current_rew_2(i_char,:) = current_stim_rew{1,i_char}(stimulus_numbers_second(1));

            elseif i_char == 2
                current_stim_rew{1,i_char} = reward_matrix_2D_1;

                current_rew_1(i_char,:) = current_stim_rew{1,i_char}(stimulus_numbers_first(1),stimulus_numbers_first(2));
                current_rew_2(i_char,:) = current_stim_rew{1,i_char}(stimulus_numbers_second(1),stimulus_numbers_second(2));

            else
                current_stim_rew{1,i_char}= reward_matrix_2D_2;


                current_rew_1(i_char,:) = current_stim_rew{1,i_char}(stimulus_numbers_first(1),stimulus_numbers_first(2));
                current_rew_2(i_char,:) = current_stim_rew{1,i_char}(stimulus_numbers_second(1),stimulus_numbers_second(2));
            end

        end


        rewards_correct = [current_rew_1,current_rew_2];
        rewards_correct = rewards_correct/9;

       
        [~, reward_action] = max(rewards_correct, [], 2);  % Best action per context (1=Left, 2=Right)

        p_ot_given_st = zeros(num_states, 1);
        for state = 1:num_states
            if action == reward_action(state)
                if acc_trial > 0
                    % Correct response in correct context and reward
                    p_ot_given_st(state) = 0.5 + 0.5 * c;
                else
                    % Incorrect
                    p_ot_given_st(state) = 0.5 - 0.5 * c;
                end
            else
                if acc_trial > 0
                    % Correct response
                    p_ot_given_st(state) = 0.5 - 0.5 * d;
                else
                    % Incorrect context and no reward
                    p_ot_given_st(state) = 0.5 + 0.5 * d;
                end
            end
        end


        posterior = prior_belief .* p_ot_given_st;
        posterior = posterior / sum(posterior);

        posterior = posterior + rand(size(posterior)) * 1e-6;

        % Save belief
        beliefs(t, :) = posterior;

        current_cont = context(t);

        [~, inferred_context(t)] = max(beliefs(t, :)); % Most likely context

        if inferred_context(t) == current_cont
            correct_incorrect_button(t) = 1;
        else
            correct_incorrect_button(t) = 0;
        end

        % Compute context probabilities using softmax
        exp_values  = exp(softmax_beta_context * posterior);
        p_t_a       = exp_values / sum(exp_values);

        % Get reward values associated with Left and Right choices across contexts
        rewards_L = rewards_correct(:, 1); % Column 1 contains Left action rewards
        rewards_R = rewards_correct(:, 2); % Column 2 contains Right action rewards

        % Compute expected Q-values for each action, weighted by context probability
        Q_L = sum((beliefs(t, :) .* rewards_L'));
        Q_R = sum((beliefs(t, :) .* rewards_R'));

        % Compute action probabilities using softmax
        P_L = exp(softmax_beta_action * Q_L) / (exp(softmax_beta_action * Q_L) + exp(softmax_beta_action * Q_R));
        P_R = 1-P_L;

        % Choose action based on probabilities
        if rand < P_L
            predicted_button_presses(t) = 1; % Choose Left
        else
            predicted_button_presses(t) = 2; % Choose Right
        end

        % Store probability of correct choice
        if action == 1
            prob_correct_choice(t) = P_L;
        else
            prob_correct_choice(t) = P_R;
        end

        % Get the posterior probability of the true context
        p_true_context = beliefs(t, current_cont);


        % Update log-likelihood
%             log_likelihood = log_likelihood + log(max(p_t_a(current_cont), 1e-10)); % Avoid log(0)

            log_likelihood = log_likelihood + log(prob_correct_choice(t));
       
        posterior_all(t) = p_true_context;

        prediction_error(t) = acc_trial - prob_correct_choice(t);


    end

    mean(inferred_context == context)
    mean(predicted_button_presses == button_press)



    num_parameters = 5;


    num_trials = length(data_to_model.button_press);

    % Calculate AIC
    aic = 2 * num_parameters + 2 * -log_likelihood;

    % Calculate BIC
    bic = num_parameters * log(num_trials) + 2 * -log_likelihood;

    perf{isubject}.action_probs = action_probs;
    perf{isubject}.pred_error = prediction_error;
    perf{isubject}.entropy = entropy_all;
    perf{isubject}.attend_all = atten_all;
    perf{isubject}.unattend_all = unatten_all;
    perf{isubject}.predicted_button_presses = predicted_button_presses;
    perf{isubject}.correct_incorrect_context = correct_incorrect_button;
    perf{isubject}.beliefs = posterior_all;
    perf{isubject}.Q_values = beliefs;
    perf{isubject}.predicted_context = inferred_context';
    perf{isubject}.data = data_to_model;
    perf{isubject}.log_likelihood = -log_likelihood;
    perf{isubject}.prob_correct_choice = prob_correct_choice;
    perf{isubject}.aic = aic;
    perf{isubject}.bic = bic;
    perf{isubject}.mean_switch = mean_switch;


    %     clearvars -except settings isubject perf reward_matrix_1D reward_matrix_2D_1 reward_matrix_2D_2 c gamma softmax_beta

end

delete(gcp);

return


%%
prediction_context  = [];
prediction_accuracy = [];
mean_switch_all     = [];
for isubject = 1:length(settings.subjects)

    max_belief_all(isubject,:) = perf{isubject}.beliefs;
    prediction_context(isubject,:) = mean(perf{isubject}.predicted_context == perf{isubject}.data.context');
    prediction_accuracy(isubject,:) = mean(perf{isubject}.predicted_button_presses == perf{isubject}.data.button_press);


    log_like(isubject,:) = perf{isubject}.log_likelihood;
    akaike(isubject,:) = perf{isubject}.aic;
    bic(isubject,:) = perf{isubject}.bic;
end

mean(prediction_accuracy)
mean(prediction_context)
mean(bic)
mean(akaike)


for isubject = 1:length(settings.subjects)

    belief_tmp = max_belief_all(isubject,:);

    predicted_correct           = perf{isubject}.predicted_button_presses(perf{isubject}.correct_incorrect_context==1);
    predicted_belief_correct    = belief_tmp(perf{isubject}.correct_incorrect_context==1);
    button_press_correct        = perf{isubject}.data.button_press(perf{isubject}.correct_incorrect_context==1);
    trl_within_char_correct     = perf{isubject}.data.trl_within_char(perf{isubject}.correct_incorrect_context==1);
    predicted_incorrect         = perf{isubject}.predicted_button_presses(perf{isubject}.correct_incorrect_context==0);
    predicted_belief_incorrect  = belief_tmp(perf{isubject}.correct_incorrect_context==0);
    button_press_incorrect      = perf{isubject}.data.button_press(perf{isubject}.correct_incorrect_context==0);
    trl_within_char_incorrect   = perf{isubject}.data.trl_within_char(perf{isubject}.correct_incorrect_context==0);

    mean_action_correct     = [];
    mean_action_incorrect   = [];
    mean_belief_correct     = [];
    mean_belief_incorrect   = [];
    for i = 1:8

        idx = trl_within_char_correct == i;
        mean_belief_correct(i,:) = mean(predicted_belief_correct(idx));
        mean_action_correct(i,:) = mean(predicted_correct(idx)==button_press_correct(idx));

        idx = trl_within_char_incorrect == i;
        mean_action_incorrect(i,:) = mean(predicted_incorrect(idx)==button_press_incorrect(idx));
        mean_belief_incorrect(i,:) = mean(predicted_belief_incorrect(idx));


    end


    correct_all(isubject,:) = mean_action_correct;
    incorrect_all(isubject,:) = mean_action_incorrect;

    correct_belief_all(isubject,:) = mean_belief_correct;
    incorrect_belief_all(isubject,:) = mean_belief_incorrect;



end

mean(correct_all)

action_per_trial        = [];
max_belief_per_trial    = [];
prob_action             = [];
pred_cont               = [];
for isubject = 1:length(settings.subjects)

    for itrl_within = 1:8
        idx = perf{isubject}.data.trl_within_char == itrl_within;

        action_per_trial(isubject,itrl_within,:) = mean(perf{isubject}.predicted_button_presses(idx)== perf{isubject}.data.button_press(idx));
        max_belief_per_trial(isubject,itrl_within,:) = mean(max_belief_all(idx));
        prob_action(isubject,itrl_within,:) = mean(perf{isubject}.prob_correct_choice(idx));
        pred_cont(isubject, itrl_within,:) = mean(perf{isubject}.predicted_context(idx) == perf{isubject}.data.context(idx)');

    end
end




figure;
subplot(3,1,1)


hold on
m = mean(pred_cont);
s = std(pred_cont);

shadedErrorBar(1:size(pred_cont,2),m,s,[],.7)
hold on
plot(mean(pred_cont),'LineWidth',3,'Color','k')

mean(pred_cont)



subplot(3,1,2)
m = mean(action_per_trial);
s = std(action_per_trial);

hold on
shadedErrorBar(1:size(action_per_trial,2),m,s,[],.7)
hold on
plot(mean(action_per_trial),'LineWidth',3,'Color','k')

mean(action_per_trial)

mean(prob_action)


for isubject = 1:length(settings.subjects)
    
    idx = perf{isubject}.predicted_button_presses == perf{isubject}.data.button_press;
        
    entropy_all = perf{isubject}.entropy;
    entropy_all_conc(isubject,:) = perf{isubject}.entropy;
    pred_error_all_conc(isubject,:) = abs(perf{isubject}.pred_error);

    attend_all                      = perf{isubject}.attend_all;
    attend_all_conc(isubject,:)     = perf{isubject}.attend_all;
    unattend_all                    = perf{isubject}.unattend_all;


    idx_correct     = idx==1;
    ent_correct(isubject,:) = mean(entropy_all(idx_correct));
    att_correct(isubject,:) = mean(attend_all(idx_correct));
    unatt_correct(isubject,:) = mean(unattend_all(idx_correct));


    idx_incorrect   = idx==0;
    ent_incorrect(isubject,:) = mean(entropy_all(idx_incorrect));
    att_incorrect(isubject,:) = mean(attend_all(idx_incorrect));
    unatt_incorrect(isubject,:) = mean(unattend_all(idx_incorrect));


end


[a,b,c,d] = ttest(ent_incorrect,ent_correct)

mean(ent_correct)
std(ent_correct)/sqrt(length(ent_correct))
mean(ent_incorrect)
std(ent_incorrect)/sqrt(length(ent_incorrect))



%% relationship entropy and prediction error per trial

for isubject = 1:length(settings.subjects)

    entropy_all = perf{isubject}.entropy;
    pred_error_all = abs(perf{isubject}.pred_error);
    attend_all                      = perf{isubject}.attend_all;

    for itrl_within = 1:8
        idx = perf{isubject}.data.trl_within_char == itrl_within;

        entropy_char(isubject,itrl_within,:) = mean(entropy_all(idx));
        PE_char(isubject,itrl_within,:) = mean(pred_error_all(idx));
        attend_char(isubject,itrl_within,:) = mean(attend_all(idx));

    end
end


% Create lagged PE matrix
PE_char_lag = NaN(size(PE_char));
PE_char_lag(:,2:end) = PE_char(:,1:end-1);  % Lag by 1

% Reshape into long format
Entropy = reshape(entropy_char, [], 1);            % trial t
PE_lag = reshape(PE_char_lag, [], 1);               % trial t-1
Trial = repmat((1:8)', size(attend_char,1), 1);
Subject = repelem((1:size(attend_char,1))', size(attend_char,2));

% Drop first trial (t=1) entries with no lag
valid_idx = ~isnan(PE_lag);
tbl = table(Subject(valid_idx), Trial(valid_idx), Entropy(valid_idx), PE_lag(valid_idx), ...
            'VariableNames', {'Subject','Trial','Entropy','PE_lag'});

% Fit linear mixed-effects model
lme_pe_to_attention = fitlme(tbl, 'Entropy ~ PE_lag + Trial + (1|Subject)');
disp(lme_pe_to_attention)



% Create lagged PE matrix
PE_char_lag = NaN(size(PE_char));
PE_char_lag(:,2:end) = PE_char(:,1:end-1);  % Lag by 1

% Reshape into long vectors
PE_lag = reshape(PE_char_lag, [], 1);
Entropy = reshape(entropy_char, [], 1);

% Remove NaNs from trial 1
valid_idx = ~isnan(PE_lag);
PE_lag_valid = PE_lag(valid_idx);
Entropy_valid = Entropy(valid_idx);

% Plot scatter
figure;
scatter(PE_lag_valid, Entropy_valid, 30, 'filled', 'MarkerFaceAlpha', 0.5);
xlabel('Prediction Error on Trial t-1');
ylabel('Entropy on Trial t');
title('Effect of PE_{t-1} on Entropy_{t}');
grid on;
hold on;

% Fit and plot regression line
coeffs = polyfit(PE_lag_valid, Entropy_valid, 1);
xfit = linspace(min(PE_lag_valid), max(PE_lag_valid), 100);
yfit = polyval(coeffs, xfit);
plot(xfit, yfit, 'r-', 'LineWidth', 2);
legend('Trial data', sprintf('Fit: y = %.2fx + %.2f', coeffs(1), coeffs(2)), 'Location', 'best');


%% compare inference trials (SIGNED PE for incorrect than correct or incorrect and incorrect again)

clear group_persist
clear group_recover
nSubjects = length(settings.subjects);
group_persist(nSubjects) = struct('PE', [], 'entropy', []);
group_recover(nSubjects) = struct('PE', [], 'entropy', []);

for isub = 1:nSubjects
    is_t1 = perf{isub}.data.trl_within_char == 1;
    is_t2 = perf{isub}.data.trl_within_char == 2;

    correct_incorrect_button = perf{isub}.predicted_button_presses == perf{isub}.data.button_press;

    wrong_t1 = find(correct_incorrect_button(is_t1) == 0);
    t1_idxs = find(is_t1);
    t2_idxs = find(is_t2);

    for i = 1:length(wrong_t1)
        t1_ix = t1_idxs(wrong_t1(i));
        t2_ix = t2_idxs(i);  

        if correct_incorrect_button(t2_ix) == 0
            % Trial 1 incorrect, trial 2 still incorrect
            group_persist(isub).PE(end+1) = perf{isub}.pred_error(t2_ix);
            group_persist(isub).entropy(end+1) = perf{isub}.entropy(t2_ix);
        else
            % Trial 1 incorrect, trial 2 corrected
            group_recover(isub).PE(end+1) = perf{isub}.pred_error(t2_ix);
            group_recover(isub).entropy(end+1) = perf{isub}.entropy(t2_ix);
        end
    end
end


mean_PE_persist = cellfun(@(x) mean(x.PE), num2cell(group_persist));
mean_PE_recover = cellfun(@(x) mean(x.PE), num2cell(group_recover));

mean_entropy_persist = cellfun(@(x) mean(x.entropy), num2cell(group_persist));
mean_entropy_recover = cellfun(@(x) mean(x.entropy), num2cell(group_recover));

mean(mean_PE_persist)
mean(mean_PE_recover)

std(mean_PE_persist)/sqrt(length(mean_PE_persist))
std(mean_PE_recover)/sqrt(length(mean_PE_recover))
mean(mean_entropy_persist)
mean(mean_entropy_recover)


[~, p_PE,~,stats_PE] = ttest(mean_PE_persist, mean_PE_recover)
[~, p_entropy,~,stats_entropy] = ttest(mean_entropy_persist, mean_entropy_recover)


[~, p_PE,~,stats_PE] = ttest(mean_PE_recover,0)
[~, p_PE,~,stats_PE] = ttest(mean_PE_persist,0)

%% UNSIGNED PE

clear group_persist
clear group_recover
% Preallocate with empty arrays per subject
nSubjects = length(settings.subjects);
group_persist(nSubjects) = struct('PE', [], 'entropy', []);
group_recover(nSubjects) = struct('PE', [], 'entropy', []);

for isub = 1:nSubjects
    is_t1 = perf{isub}.data.trl_within_char == 1;
    is_t2 = perf{isub}.data.trl_within_char == 2;

    correct_incorrect_button = perf{isub}.predicted_button_presses == perf{isub}.data.button_press;

    wrong_t1 = find(correct_incorrect_button(is_t1) == 0);
    t1_idxs = find(is_t1);
    t2_idxs = find(is_t2);

    for i = 1:length(wrong_t1)
        t1_ix = t1_idxs(wrong_t1(i));
        t2_ix = t2_idxs(i);  

        if correct_incorrect_button(t2_ix) == 0
            % Trial 1 incorrect, trial 2 still incorrect
            group_persist(isub).PE(end+1) = abs(perf{isub}.pred_error(t2_ix));
            group_persist(isub).entropy(end+1) = perf{isub}.entropy(t2_ix);
        else
            % Trial 1 incorrect, trial 2 corrected
            group_recover(isub).PE(end+1) = abs(perf{isub}.pred_error(t2_ix));
            group_recover(isub).entropy(end+1) = perf{isub}.entropy(t2_ix);
        end
    end
end


mean_PE_persist = cellfun(@(x) mean(x.PE), num2cell(group_persist));
mean_PE_recover = cellfun(@(x) mean(x.PE), num2cell(group_recover));

mean_entropy_persist = cellfun(@(x) mean(x.entropy), num2cell(group_persist));
mean_entropy_recover = cellfun(@(x) mean(x.entropy), num2cell(group_recover));

mean(mean_PE_persist)
mean(mean_PE_recover)

std(mean_PE_persist)/sqrt(length(mean_PE_persist))
std(mean_PE_recover)/sqrt(length(mean_PE_recover))
mean(mean_entropy_persist)
mean(mean_entropy_recover)


[~, p_PE,~,stats_PE] = ttest(mean_PE_persist, mean_PE_recover)
[~, p_entropy,~,stats_entropy] = ttest(mean_entropy_persist, mean_entropy_recover)


%%

clear group_persist
clear group_recover
% Preallocate with empty arrays per subject
nSubjects = length(settings.subjects);
group_persist(nSubjects) = struct('PE', [], 'entropy', []);
group_recover(nSubjects) = struct('PE', [], 'entropy', []);

for isub = 1:nSubjects
    trl_within = perf{isub}.data.trl_within_char;
    correct_incorrect_button = perf{isub}.predicted_button_presses == perf{isub}.data.button_press;

    % Find all first trials where model was wrong
    is_t1 = trl_within == 1;
    is_wrong_t1 = correct_incorrect_button(is_t1) == 0;

    t1_idxs = find(is_t1);
    t2_idxs = find(trl_within == 2);
    t3_idxs = find(trl_within == 3);
    t4_idxs = find(trl_within == 4);
    t5_idxs = find(trl_within == 5);
    

    for i = 1:sum(is_wrong_t1)
        t1_ix = t1_idxs(is_wrong_t1(i));
        % Assume matching context block ordering
        t2_ix = t2_idxs(i);
        t3_ix = t3_idxs(i);
        t4_ix = t4_idxs(i);
        t5_ix = t5_idxs(i);
     

        trial_indices = [t2_ix, t3_ix,t4_ix, t5_ix];
        correct_2_4 = correct_incorrect_button(trial_indices);

        if all(correct_2_4 == 0)
            % Persistently incorrect on trials 2–4
            group_persist(isub).PE(end+1) = mean(abs(perf{isub}.pred_error(trial_indices)));
            group_persist(isub).entropy(end+1) = mean(perf{isub}.entropy(trial_indices));
        elseif all(correct_2_4 == 1)
            % Recovered: correct on all 2–4
            group_recover(isub).PE(end+1) = mean(abs(perf{isub}.pred_error(trial_indices)));
            group_recover(isub).entropy(end+1) = mean(perf{isub}.entropy(trial_indices));
        end
        % You could also include partial recovery (e.g. 2 out of 3 correct) if desired
    end
end

mean_PE_persist = cellfun(@(x) mean(x.PE), num2cell(group_persist));
mean_PE_recover = cellfun(@(x) mean(x.PE), num2cell(group_recover));

mean_entropy_persist = cellfun(@(x) mean(x.entropy), num2cell(group_persist));
mean_entropy_recover = cellfun(@(x) mean(x.entropy), num2cell(group_recover));

% Paired t-tests
[~, p_PE, ~, stats_PE] = ttest(mean_PE_persist, mean_PE_recover);
[~, p_entropy, ~, stats_entropy] = ttest(mean_entropy_persist, mean_entropy_recover);


%%

load /Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/Analyse_results/behavioural_results

for isubject = 1:length(settings.subjects)
    [rho(isubject,:),p_val(isubject,:)] = corr(prob_action(isubject,:)',...
        [behavioural_results.accuracy_1(isubject,1),...
        behavioural_results.accuracy_2(isubject,1),...
        behavioural_results.accuracy_3(isubject,1),...
        behavioural_results.accuracy_4(isubject,1),...
        behavioural_results.accuracy_5(isubject,1),...
        behavioural_results.accuracy_6(isubject,1),...
        behavioural_results.accuracy_7(isubject,1),...
        behavioural_results.accuracy_8(isubject,1)]');


end

