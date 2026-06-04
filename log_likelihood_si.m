function logL = log_likelihood_si(params, data, num_states)
  c = params(1);               % Compatibility parameter
gamma = params(2);           % Probability of staying in the same state
beta = params(3);            % Softmax steepness


    prior_belief = ones(num_states, 1) / num_states; % Initial belief
    logL = 0; % Initialize log-likelihood

    for t = 1:length(data.context)
        % Current true context and action
        current_context = data.context(t);
        acc_trial = data.rewards(t); % Accuracy/reward for the trial
        trial_counter = data.switch(t);

        % Observation likelihood p(o_t | s_t)
        p_ot_given_st = zeros(num_states, 1);
        for state = 1:num_states
            if state == current_context
                if acc_trial > 0 % Correct response and reward received
                    p_ot_given_st(state) = 0.5 + 0.5 * c;
                else % Correct response but no reward
                    p_ot_given_st(state) = 0.5 - 0.5 * c;
                end
            else
                if acc_trial > 0 % Incorrect context but reward received
                    p_ot_given_st(state) = 0.5 - 0.5 * c;
                else % Incorrect context and no reward
                    p_ot_given_st(state) = 0.5 + 0.5 * c;
                end
            end
        end


        trans_prob = transition_matrix_si(gamma, num_states,trial_counter);
        
        posterior = zeros(num_states, 1);
        denominator = sum(p_ot_given_st .* prior_belief);
        for s_next = 1:num_states
            % Compute numerator
            numerator = trans_prob(s_next, :) .* p_ot_given_st' .* prior_belief';
            % Update posterior
            posterior(s_next) = sum(numerator) / denominator;
        end

         noise_level = 1e-4;
        posterior = posterior + noise_level * randn(num_states,1);

        % Posterior belief
%         posterior = (p_ot_given_st .* prior_belief') / sum(p_ot_given_st .* prior_belief');

        % Softmax probability for the true context
        exp_values = exp(beta * posterior);
        softmax_probs = exp_values / sum(exp_values);

        % Log-probability of true context
        logL = logL + log(max(softmax_probs(current_context), 1e-10));

        % Transition to next belief
        
        prior_belief = trans_prob * posterior;
    end
end