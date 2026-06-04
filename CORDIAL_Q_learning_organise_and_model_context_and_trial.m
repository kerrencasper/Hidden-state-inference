
clear


settings.to_load_serial_rev = '/Users/kerrenadmin/Desktop/Postdoc/Project_1/MEG_experiment/output';

settings.colour_scheme_1 = brewermap(30,'RdBu');
settings.colour_scheme_2 = brewermap(10,'Oranges');

settings.subjects = [8:57]; % all

settings.phases_beh         = {'serial reversal learning'};
settings.phases_beh_alt     = {'ser_rev_learning'};
settings.time_to_incl       = [1500, 3000, 4000, 4000, 1500];

settings.q_learning = 4;

settings.context_action = 1; % 1 == optimised for context, 2 == optimised for action with beta 15, 3 == action, beta 10

settings.file_type = 3; % 1 = .csv, 2 = .json, 3 = .xlsx
settings.relevant_columns = {'number_trial','sub','phase', 'dim_trained', 'reaction_time', 'response', 'correct_response',...
    'accuracy','trial_onset','reward_1','reward_2','reward_structure', 'prc_correct', 'stimulus_1_onset', 'stimulus_2_onset',...
    'which_first_stimulus', 'which_second_stimulus', 'show_switch'};


addpath(genpath('/Users/kerrenadmin/Desktop/Postdoc/Project_1/Analyses_matlab/eye_tracking/edf-converter-master'))


perf    = cell(1,numel(settings.subjects));

reward_matrix_1D    = [];
reward_matrix_2D_1  = [];
reward_matrix_2D_2  = [];


numWorkers = 8;

parpool('local', numWorkers);

parfor isubject = 1:length(settings.subjects)
    % isubject = 18;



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
    button_press    = data_to_model.button_press; % Actions (1 or 2)
    accuracy        = data_to_model.accuracy;         % accruracy (0 or 1)
    actions         = data_to_model.button_press;
    context         = data_to_model.context;           % Hidden states (1, 2, or 3)
    trl_within_char = data_to_model.trl_within_char; % Trial within context
    show_switch     = data_to_model.show_switch;   % Indicates when context switches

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

    switched_context(1) = 1;

    mean_switch = mean(switched_context);

    num_trials = length(ser_rev_learning.response);


    if settings.q_learning == 1 % normal q-learning

        num_contexts = 3;      % Three possible contexts (1, 2, or 3)

        % Parameters

        if settings.context_action == 1

            tmp = load('perf_Q_normal_modelfitting_action_context')
            alpha       =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,1);
            beta        =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,2);
            beta_action =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,3);
            tmp = [];
        elseif settings.context_action == 2

            tmp = load('perf_Q_normal_modelfitting_action_all_switch')
            alpha       =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,1);
            beta        =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,2);
            beta_action =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,3);
            tmp = [];
        else

            tmp = load('perf_Q_normal_modelfitting_action_beta_10')
            alpha       =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,1);
            beta        =  tmp.perf_Q_normal_modelfitting{isubject}.best_params(1,2);             % Inverse temperature for softmax
            beta_action = 10;
            tmp = [];

        end

        % Initialize Q-values for each context
        Q_values = 1/3*ones(num_trials, num_contexts);

        % Storage for predictions
        predicted_contexts = zeros(num_trials, 1);
        context_probs = zeros(num_trials, num_contexts);
        log_likelihood = 0;

        % Loop through trials
        for t = 1:num_trials


%             if t > 1
%                 % Detect a switch trial and adjust Q-values
%                 if show_switch(t) == 1
%                     switch_scaling = 0.6; % Scaling factor for non-previous contexts
%                     previous_context = context(t-1); % Context from the previous trial
% 
%                     % Adjust Q-values for the other two contexts
%                     for ctex = 1:num_contexts
%                         if ctex ~= previous_context
%                             Q_values(t, ctex) = Q_values(t, ctex) * (1 + switch_scaling); % Boost non-previous contexts
%                         else
%                             Q_values(t, ctex) = Q_values(t, ctex) * (1 - switch_scaling); % Slightly decrease previous context
%                         end
%                     end
%                 end
%             end

            which_str = find(strcmp(sorted_data,data_to_model.context_str{t}));

            reward_structure = data_to_model.context_str{t};

            current_stim_rew = cell(1,3);
            current_rew_1 = [];
            current_rew_2 = [];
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


            % Get reward and context for the current trial
            reward = accuracy(t);         % Reward (0 or 1)
            true_context = context(t);    % True context (1, 2, or 3)

            Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));

            % Compute softmax probabilities for contexts
            exp_values = exp(beta * Q_values(t,:));
            softmax_probs = exp_values / sum(exp_values);

            % Store context probabilities
            context_probs(t, :) = softmax_probs;

            % Predict the most likely context
            [~, predicted_contexts(t)] = max(softmax_probs);

            if predicted_contexts(t) == true_context
                correct_incorrect_context(t) = 1;
            else
                correct_incorrect_context(t) = 0;
            end

            p_true_context(t) = context_probs(t, true_context);

            % Get reward values associated with Left and Right choices across contexts
            rewards_L = rewards_correct(:, 1); % Column 1 contains Left action rewards
            rewards_R = rewards_correct(:, 2); % Column 2 contains Right action rewards

            % Compute expected Q-values for each action, weighted by context probability
            Q_L = sum((Q_values(t, :) .* rewards_L'));
            Q_R = sum((Q_values(t, :) .* rewards_R'));

            % Compute action probabilities using softmax
            P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
            P_R = 1 - P_L;

            % Choose action based on probabilities
            if rand < P_L
                predicted_button_presses(t) = 1; % Left
            else
                predicted_button_presses(t) = 2; % Right
            end

            % Store probability of correct choice
            if actions(t) == 1
                prob_correct_choice(t) = P_L;
            else
                prob_correct_choice(t) = P_R;
            end

            % Update Q-values using reward prediction error
            RPE                         = reward - Q_values(t, true_context); % Reward Prediction Error
            Q_values(t+1, :)            = Q_values(t, :);        % Copy previous Q-values
            Q_values(t+1, true_context) = Q_values(t, true_context) + alpha * RPE; % Update for true context

            % Update log-likelihood
%             if settings.context_action == 1
%                 log_likelihood = log_likelihood + log(max(softmax_probs(true_context), 1e-10)); % Avoid log(0)
%             else
                log_likelihood = log_likelihood + log(prob_correct_choice(t));
%             end
        end

        % Final Q-values and model performance metrics
        num_parameters = 2; % Alpha and beta and beta action
        aic = 2 * num_parameters + 2 * -log_likelihood;
        bic = num_parameters * log(num_trials) + 2 * -log_likelihood;

        mean(predicted_contexts == context)

    elseif settings.q_learning == 2 % Context Prediction with Forgetting

        num_contexts    = 3;

        % Parameters
        if settings.context_action == 1

            tmp = load('perf_Q_forgetting_modelfitting_action_context')
            alpha           = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,1);
            beta            = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,2);
            delta           = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,3);
            beta_action     = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,4);
            tmp = [];

        elseif settings.context_action == 2

            tmp = load('perf_Q_forgetting_modelfitting_action_all_switch')
            alpha           = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,1);
            beta            = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,2);
            delta           = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,3);
            beta_action     = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,4);
            tmp = [];
        else

            tmp = load('perf_Q_forgetting_modelfitting_action_beta_10')
            alpha           = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,1);
            beta            = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,2);
            delta           = tmp.perf_Q_forgetting_modelfitting{isubject}.best_params(1,3);
            beta_action = 10;%10;   % Inverse temperature for softmax action

            tmp = [];
        end

        % Initialize Q-values for each context
        Q_values = 1/3*ones(num_trials, num_contexts);

        % Storage for predictions
        predicted_contexts  = zeros(num_trials, 1);
        context_probs       = zeros(num_trials, num_contexts);
        log_likelihood      = 0;

        % Loop through trials
        for t = 1:num_trials

            %             if t > 1
            %                 % Detect a switch trial and adjust Q-values
            %                 if show_switch(t) == 1
            %                     switch_scaling = 0.6; % Scaling factor for non-previous contexts
            %                     previous_context = context(t-1); % Context from the previous trial
            %
            %                     % Adjust Q-values for the other two contexts
            %                     for c = 1:num_contexts
            %                         if c ~= previous_context
            %                             Q_values(t, c) = Q_values(t, c) * (1 + switch_scaling); % Boost non-previous contexts
            %                         else
            %                             Q_values(t, c) = Q_values(t, c) * (1 - switch_scaling); % Slightly decrease previous context
            %                         end
            %                     end
            %                 end
            %             end


            which_str = find(strcmp(sorted_data,data_to_model.context_str{t}));

            reward_structure = data_to_model.context_str{t};

            current_stim_rew = cell(1,3);
            current_rew_1 = [];
            current_rew_2 = [];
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
            % True context and reward for the current trial
            true_context    = context(t);  % Actual context (1, 2, or 3)
            reward          = accuracy(t);  % accuracy (0 or 1)

            rewards_correct = [current_rew_1,current_rew_2];
            rewards_correct = rewards_correct/9;

            Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));

            Q_values(t, :) = Q_values(t, :) + rand(size(Q_values(t, :))) * 1e-6;

            % Compute softmax probabilities for contexts
            exp_values = exp(beta * Q_values(t, :));
            softmax_probs = exp_values / sum(exp_values);


            % Store context probabilities
            context_probs(t, :) = softmax_probs;

            % Predict the most likely context
            [~, predicted_contexts(t)] = max(softmax_probs);

            if predicted_contexts(t) == true_context
                correct_incorrect_context(t) = 1;
            else
                correct_incorrect_context(t) = 0;
            end

            p_true_context(t) = context_probs(t, true_context);

            % Get reward values associated with Left and Right choices across contexts
            rewards_L = rewards_correct(:, 1); % Column 1 contains Left action rewards
            rewards_R = rewards_correct(:, 2); % Column 2 contains Right action rewards

            % Compute expected Q-values for each action, weighted by context probability
            Q_L = sum((Q_values(t, :) .* rewards_L'));
            Q_R = sum((Q_values(t, :) .* rewards_R'));

            % Compute action probabilities using softmax
            P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
            P_R = 1 - P_L;

            % Choose action based on probabilities
            if rand < P_L
                predicted_button_presses(t) = 1; % Left
            else
                predicted_button_presses(t) = 2; % Right
            end

            % Store probability of correct choice
            if actions(t) == 1
                prob_correct_choice(t) = P_L;
            else
                prob_correct_choice(t) = P_R;
            end

            % Compute average Q-value
            Q_avg = mean(Q_values(t, :));

            % Update Q-value for the true context (standard Q-learning)
            RPE = reward - Q_values(t, true_context); % Reward Prediction Error
            Q_values(t+1, :) = Q_values(t, :);        % Copy previous Q-values
            Q_values(t+1, true_context) = Q_values(t, true_context) + alpha * RPE;

            % Update Q-values for the non-chosen contexts with forgetting
            for ctex = 1:num_contexts
                if ctex ~= true_context
                    if Q_values(t, ctex) > Q_avg
                        % Gradual forgetting for values above the average
                        Q_new = (1 - delta) * Q_values(t, ctex);
                        if Q_new < Q_avg
                            Q_values(t+1, ctex) = Q_avg; % Reset to average if below threshold
                        else
                            Q_values(t+1, ctex) = Q_new;
                        end
                    elseif Q_values(t, ctex) < Q_avg
                        % Gradual forgetting for values below the average
                        Q_new = (1 + delta) * Q_values(t, ctex);
                        if Q_new > Q_avg
                            Q_values(t+1, ctex) = Q_avg; % Reset to average if above threshold
                        else
                            Q_values(t+1, ctex) = Q_new;
                        end
                    else
                        % Direct reset to average if exactly at the threshold
                        Q_values(t+1, ctex) = Q_avg;
                    end
                end
            end

            % Update log-likelihood
%             if settings.context_action == 1
%                 log_likelihood = log_likelihood + log(max(softmax_probs(true_context), 1e-10)); % Avoid log(0)
%             else
                log_likelihood = log_likelihood + log(prob_correct_choice(t));
%             end
        end

        % Model performance metrics
        num_parameters = 4; % Alpha, beta, and delta beta action
        aic = 2 * num_parameters + 2 * -log_likelihood;
        bic = num_parameters * log(num_trials) + 2 * -log_likelihood;
        disp(['AIC: ', num2str(aic)]);
        disp(['BIC: ', num2str(bic)]);

        mean(predicted_contexts == context)

    elseif settings.q_learning == 3 % Counterfactual Updating

        num_contexts = 3;     % Number of possible contexts
        %% Parameters
        if settings.context_action == 1

            tmp = load('perf_Q_counterfactual_modelfitting_action_context')
            alpha_r     = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,1);
            alpha_nr    = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,2);
            beta        = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,3);
            beta_action = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,4);
            tmp = [];

        elseif settings.context_action == 2

            tmp = load('perf_Q_counterfactual_modelfitting_action_all_switch')
            alpha_r     = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,1);
            alpha_nr    = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,2);
            beta        = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,3);
            beta_action = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,4);
            tmp = [];

        else

            tmp = load('perf_Q_counterfactual_modelfitting_action_beta_10')
            alpha_r     = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,1);
            alpha_nr    = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,2);
            beta        = tmp.perf_Q_counterfactual_modelfitting{isubject}.best_params(1,3);
            beta_action = 10;%10;   % Inverse temperature for softmax action
            tmp = [];

        end

        %% Initialise Q-values for each context
        Q_values = 1/3*ones(num_trials, num_contexts);

        %% Storage for predictions
        predicted_contexts          = zeros(num_trials, 1);
        context_probs               = zeros(num_trials, num_contexts);
        predicted_button_presses    = zeros(num_trials, 1);
        prob_correct_choice         = zeros(num_trials, 1);
        correct_incorrect_context   = [];
        p_true_context              = [];
        log_likelihood              = 0;

        %% Loop through trials
        for t = 1:num_trials

            %             if t > 1 && show_switch(t) == 1
            %                 switch_scaling = 0.6; % Adjusts Q-values for non-previous contexts
            %                 previous_context = context(t-1);
            %
            %                 for c = 1:num_contexts
            %                     if c ~= previous_context
            %                         Q_values(t, c) = Q_values(t, c) * (1 + switch_scaling);
            %                     else
            %                         Q_values(t, c) = Q_values(t, c) * (1 - switch_scaling);
            %                     end
            %                 end
            %             end

            which_str = find(strcmp(sorted_data,data_to_model.context_str{t}));
            %
            reward_structure = data_to_model.context_str{t};

            current_stim_rew = cell(1,3);
            current_rew_1 = [];
            current_rew_2 = [];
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

            Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));

            % Compute softmax probabilities for contexts
            exp_values = exp(beta * Q_values(t, :));
            context_probs(t, :) = exp_values / sum(exp_values);

            % Get reward values associated with Left and Right choices across contexts
            rewards_L = rewards_correct(:, 1); % Column 1 contains Left action rewards
            rewards_R = rewards_correct(:, 2); % Column 2 contains Right action rewards

            % Compute expected Q-values for each action, weighted by context probability
            Q_L = sum((Q_values(t, :) .* rewards_L'));
            Q_R = sum((Q_values(t, :) .* rewards_R'));

            % Compute action probabilities using softmax
            P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
            P_R = 1 - P_L;

            % Choose action based on probabilities
            if rand < P_L
                predicted_button_presses(t) = 1; % Left
            else
                predicted_button_presses(t) = 2; % Right
            end

            % Store probability of correct choice
            if actions(t) == 1
                prob_correct_choice(t) = P_L;
            else
                prob_correct_choice(t) = P_R;
            end

            % Predict most likely context
            [~, predicted_contexts(t)] = max(context_probs(t, :));

            % Update Q-value for chosen context based on reward
            true_context = context(t);
            reward = accuracy(t);

            p_true_context(t) = Q_values(t, true_context);

            if predicted_contexts(t) == true_context
                correct_incorrect_context(t) = 1;
            else
                correct_incorrect_context(t) = 0;
            end


            if reward == 1
                Q_values(t+1, true_context) = Q_values(t, true_context) + alpha_r * (reward - Q_values(t, true_context));
            else
                Q_values(t+1, true_context) = Q_values(t, true_context) + alpha_nr * (reward - Q_values(t, true_context));
            end


            for ctex = 1:num_contexts
                if ctex ~= true_context
                    if reward == 1
                        % Counterfactual update when rewarded: decrease unchosen action value
                        Q_values(t+1, ctex) = Q_values(t, ctex) + alpha_r * (0 - Q_values(t, ctex));
                    else
                        % Counterfactual update when not rewarded: increase unchosen action value
                        Q_values(t+1, ctex) = Q_values(t, ctex) + alpha_nr * (1 - Q_values(t, ctex));
                    end
                end
            end


            % Update log-likelihood
%             if settings.context_action == 1
%                 log_likelihood = log_likelihood + log(max(context_probs(t,true_context), 1e-10)); % Avoid log(0)
%             else
                log_likelihood = log_likelihood + log(prob_correct_choice(t));
%             end
        end

        %% Model performance metrics
        num_parameters = 4; % Alpha_r, alpha_nr, beta
        aic = 2 * num_parameters + 2 * -log_likelihood;
        bic = num_parameters * log(num_trials) + 2 * -log_likelihood;

        disp(['AIC: ', num2str(aic)]);
        disp(['BIC: ', num2str(bic)]);

        disp(['Mean context prediction accuracy: ', num2str(mean(predicted_contexts == context))]);
        disp(['Mean button press prediction accuracy: ', num2str(mean(predicted_button_presses == button_press))]);

    elseif settings.q_learning == 4 % Hybrid HSI + Counterfactual Q-Learning

        num_contexts = 3;     % Number of possible contexts


        tmp = load('perf_HSI_counterfactual_model_fitting_action_context');
        alpha_r     = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,1);
        alpha_nr    = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,2);
        omega       = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,3);
        c           = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,4);
        d           = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,5);
        gamma       = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,6);
        beta        = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,7);
        beta_action = tmp.perf_HSI_counterfactual_model_fitting{isubject}.best_params(1,8);
        tmp         = [];

        num_states = 3;
        num_trials = length(data_to_model.button_press);

        p_true_context              = [];
        correct_incorrect_context   = [];

        % Initialize
        prior_belief = ones(num_states, 1) / num_states;
        Q_values = 1/3*ones(num_trials, num_contexts);


        log_likelihood           = 0;
        beliefs                  = zeros(num_trials, num_states);
        predicted_context        = zeros(num_trials, 1);
        predicted_button_presses = zeros(num_trials, 1);
        prob_correct_choice      = zeros(num_trials, 1);

        for t = 1:num_trials


            which_str = find(strcmp(sorted_data,data_to_model.context_str{t}));
            %
            reward_structure = data_to_model.context_str{t};

            current_stim_rew = cell(1,3);
            current_rew_1 = [];
            current_rew_2 = [];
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


            action = actions(t);
            acc_trial = accuracy(t);
            current_context = context(t);

            % Transition matrix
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

            rewards_correct = [current_rew_1,current_rew_2];
            rewards_correct = rewards_correct/9;


            % Get reward values associated with Left and Right choices across contexts
            rewards_L = rewards_correct(:, 1); % Column 1 contains Left action rewards
            rewards_R = rewards_correct(:, 2); % Column 2 contains Right action rewards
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


            % Posterior update
            posterior_HSI = prior_belief .* p_ot_given_st;
            posterior_HSI = posterior_HSI / sum(posterior_HSI + 1e-10);

            % Posterior from Q-learning softmax
            Q_probs = exp(beta * Q_values(t,:) );
            posterior_Q = Q_probs / sum(Q_probs);

            % Mixture posterior
            posterior = omega * posterior_HSI + (1 - omega) * posterior_Q';
            posterior = posterior / sum(posterior + 1e-10);
            beliefs(t,:) = posterior';


            Q_L = sum(posterior' .* rewards_L);
            Q_R = sum(posterior' .* rewards_R);
    

            P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
            P_R = 1 - P_L;

            % Choose action based on probabilities
            if rand < P_L
                predicted_button_presses(t) = 1; % Left
            else
                predicted_button_presses(t) = 2; % Right
            end

            % Store probability of correct choice
            if actions(t) == 1
                prob_correct_choice(t) = P_L;
            else
                prob_correct_choice(t) = P_R;
            end

            log_likelihood = log_likelihood + log(max(prob_correct_choice(t), 1e-10));
%             log_likelihood = log_likelihood + log(max(posterior(current_context), 1e-10));


            % Save predictions
            [~, predicted_contexts(t)] = max(posterior);


            if predicted_contexts(t) == current_context
                correct_incorrect_context(t) = 1;
            else
                correct_incorrect_context(t) = 0;
            end

             p_true_context(t) = Q_values(t, current_context);

            % Carry forward previous Q-values
            Q_values(t+1, :) = Q_values(t, :);

            % Counterfactual-style Q-value update with inferred context weighting
            for s = 1:num_states
                alpha = acc_trial * alpha_r + (1 - acc_trial) * alpha_nr;

                if acc_trial == 1
                    delta = (s == current_context) * acc_trial + (s ~= current_context) * 0;
                else
                    delta = (s == current_context) * acc_trial + (s ~= current_context) * 1;
                end

                Q_values(t+1, s) = Q_values(t, s) + posterior(s) * alpha * (delta - Q_values(t, s));
            end
        end

        % Compute AIC and BIC
        num_params = 8; % alpha_r, alpha_nr, beta_context, beta_action, gamma
        bic = num_params * log(num_trials) + 2 * -log_likelihood;
        aic = 2 * num_params + 2 * -log_likelihood;

        disp(['AIC: ', num2str(aic)]);
        disp(['BIC: ', num2str(bic)]);

        disp(['Mean context prediction accuracy: ', num2str(mean(predicted_contexts' == context))]);
        disp(['Mean button press prediction accuracy: ', num2str(mean(predicted_button_presses == button_press))]);

    end



    % Store results
    perf{isubject}.correct_incorrect_context = correct_incorrect_context;
    perf{isubject}.beliefs = p_true_context;
    perf{isubject}.predicted_button_presses = predicted_button_presses;
    perf{isubject}.predicted_context = predicted_contexts;
    perf{isubject}.Q_values = Q_values(1:end-1, :); % Exclude last row
    perf{isubject}.log_likelihood = -log_likelihood;
    perf{isubject}.prob_correct_choice = prob_correct_choice;
    perf{isubject}.aic = aic;
    perf{isubject}.bic = bic;
    perf{isubject}.data = data_to_model;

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
mean(log_like)
mean(prediction_accuracy)
mean(prediction_context)
mean(bic)
mean(akaike)


max_belief_per_trial = [];
prob_correct_choice  = [];
action_per_trial = [];
pred_cont = [];
for isubject = 1:length(settings.subjects)
    for itrl_within = 1:8
        idx = perf{isubject}.data.trl_within_char == itrl_within;
        max_belief_per_trial(isubject,itrl_within,:) = mean(max_belief_all(idx));
        action_per_trial(isubject,itrl_within,:) = mean(perf{isubject}.predicted_button_presses(idx)== perf{isubject}.data.button_press(idx));
        prob_correct_choice(isubject,itrl_within,:) = mean(perf{isubject}.prob_correct_choice(idx));
        pred_cont(isubject, itrl_within,:) = mean(perf{isubject}.predicted_context(idx) == perf{isubject}.data.context(idx)');
    end
end


figure;
subplot(3,1,1)
m = mean(pred_cont);
s = std(pred_cont);
shadedErrorBar(1:size(pred_cont,2),m,s)
mean(pred_cont)


m = mean(action_per_trial);
s = std(action_per_trial);
subplot(3,1,2)
shadedErrorBar(1:size(action_per_trial,2),m,s)
mean(action_per_trial)




mean(prob_correct_choice)


mean(max_belief_per_trial)