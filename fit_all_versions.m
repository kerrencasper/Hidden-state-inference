function [BIC, iBEST, BEST] = fit_all_versions(params_HSI, paramss_HSI_counter, params_normal,  params_forgetting, params_counterfactual, data,num_contexts...
    ,reward_action, rewards_L, rewards_R)



model_names = {'HSI', 'QNormal', 'QForgetting', 'QCounterfactual'};
model_wrappers = {@compute_loglik_HSI, @compute_loglik_q_normal, @compute_loglik_q_forgetting, @compute_loglik_q_counterfactual};

% Parameter settings for each model
param_guesses = {
    [0.5, 0.5, 0.5, 5, 10],       % HSI
%     [0.5, 0.5, 0.5],              % random
    [0.2, 5, 10],                 % QNormal
    [0.2, 5, 0.3, 10],            % QForgetting
    [0.2, 0.2, 5, 10]             % QCounterfactual
    };

lb_bounds = {
    [0, 0, 0, 1, 1],              % HSI
%     [0, 0, 0],                    % random
    [0, 1, 1],                   % QNormal
    [0, 1, 0, 1],                % QForgetting
    [0, 0, 1, 1]                 % QCounterfactual
    };

ub_bounds = {
    [1, 1, 1, 10, 30],           % HSI
%     [1, 1, 1],                   % random
    [1, 10, 30],                % QNormal
    [1, 10, 1, 30],             % QForgetting
    [1, 1, 10, 30]              % QCounterfactual
    };

n_restarts = 25;
BIC = zeros(1, length(model_names));

for i = 1:length(model_names)
    wrapper_fn = model_wrappers{i};
    lb = lb_bounds{i};
    ub = ub_bounds{i};
    k = length(lb);

    best_nlogL = Inf;

    for r = 1:n_restarts
        init_guess = lb + rand(1, k) .* (ub - lb); % random initialization in bounds

        negloglik = @(p) -wrapper_fn(p, data, reward_action, rewards_L, rewards_R);

        options = optimoptions('fmincon', 'Display', 'off');

%         if i == 2
%             A = [0, 1, 1];  % Only b1 and b2 are constrained
%             b = 1;
% 
%             % Update fmincon call
%             [params_r, nlogL_r] = fmincon(negloglik, ...
%                 init_guess, ...
%                 A, b, ...              % Inequality constraint: A * x <= b
%                 [], [], ...            % No equality constraints
%                 lb, ...      % Lower bounds
%                 ub, ...      % Upper bounds
%                 [], options);
% 
%         else

            try
                [params_r, nlogL_r] = fmincon(negloglik, init_guess, [], [], [], [], lb, ub, [], options);
                if nlogL_r < best_nlogL
                    best_nlogL = nlogL_r;
                end
            catch
                warning('fmincon failed for model %s restart %d', model_names{i}, r);
                continue
            end
%         end
    end

    BIC(i) = 2 * best_nlogL + k * log(length(data.button_press));
end

[~, iBEST] = min(BIC);
BEST = BIC == min(BIC);
BEST = BEST / sum(BEST);
end




function logL = compute_loglik_HSI(params, data, reward_action, rewards_L, rewards_R)


%% HSI
% Extract trial data
button_press = data.button_press;
accuracy     = data.accuracy;
context      = data.context;
show_switch  = data.show_switch;
num_trials   = length(button_press);
data_to_model = data;


c = params(1);
d = params(2);
gamma = params(3);
beta_context = params(4);
beta_action = params(5);



num_states = 3;
num_trials = length(button_press);

prior_belief = ones(num_states, 1) / num_states;
logL = 0;

for t = 1:num_trials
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

    action = button_press(t);
    current_context = context(t);
    acc_trial = accuracy(t);

    % Observation likelihood
    p_ot_given_st = zeros(num_states, 1);
    for state = 1:num_states
        if action == reward_action(t,state)
            if acc_trial > 0
                p_ot_given_st(state) = 0.5 + 0.5 * c;
            else
                p_ot_given_st(state) = 0.5 - 0.5 * c;
            end
        else
            if acc_trial > 0
                p_ot_given_st(state) = 0.5 - 0.5 * d;
            else
                p_ot_given_st(state) = 0.5 + 0.5 * d;
            end
        end
    end

    posterior = prior_belief .* p_ot_given_st;
    posterior = posterior / sum(posterior);
    posterior = posterior + rand(size(posterior)) * 1e-6;

    % Compute action probabilities using softmax
    exp_values  = exp(beta_context * posterior);
    p_t_a       = exp_values / sum(exp_values);

    % Compute softmax over expected Q-values for action selection
    Q_L = sum(posterior .* rewards_L(t,:));
    Q_R = sum(posterior .* rewards_R(t,:));

    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
    P_R = 1 - P_L;

    if action == 1
        prob = P_L;
    else
        prob = P_R;
    end

    % Accumulate log-likelihood
    logL = logL + log(max(prob, 1e-10));
    %         logL = logL + log(max(p_t_a(current_context), 1e-10));
    belief(t,:) = p_t_a;
end

end



function logL = compute_loglik_random(params, data, reward_action, rewards_L, rewards_R)


% Extract trial data
button_press = data.button_press;
accuracy     = data.accuracy;
context      = data.context;
show_switch  = data.show_switch;
num_trials   = length(button_press);
data_to_model = data;


b_action = params(1);
b1 = params(2);
b2 = params(3);
b3 = 1 - b1 - b2;

% Context prior
p_context = [b1, b2, b3];

logL = 0;

for t = 1:num_trials


    current_context = context(t);
    action = button_press(t); % 1 = Left, 2 = Right

    % --- Likelihood of true context ---
    p_true_context = p_context(current_context);
    %     logL = logL + log(max(p_true_context, 1e-6)); % avoid log(0)

    % --- Likelihood of action ---
    if action == 1
        p_action = b_action;
    else
        p_action = 1 - b_action;
    end
    logL = logL + log(max(p_action, 1e-6));
end

end

% best_logL = -log_likelihood;
%
% k = 5;
% BIC(1,:) = -2 * best_logL + k * log(length(button_press));

function logL = compute_loglik_q_normal(params, data, ~, rewards_L, rewards_R)

%% normal q-learning

% Extract trial data
button_press = data.button_press;
accuracy     = data.accuracy;
context      = data.context;
show_switch  = data.show_switch;
num_trials   = length(button_press);
data_to_model = data;


alpha = params(1);
beta_context = params(2);
beta_action = params(3);

num_states = 3;
num_trials = length(button_press);

% Initialize Q-values
Q_values = ones(num_trials + 1, num_states) * (1 / num_states);
logL = 0;


for t = 1:num_trials
    action = button_press(t);
    reward = accuracy(t);
    true_context = context(t);

    % Normalize
    Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
    Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;

    % Softmax over contexts
    exp_ctx = exp(beta_context * Q_values(t, :));
    p_ctx = exp_ctx / sum(exp_ctx);


    Q_L = sum(p_ctx .* rewards_L(t,:));
    Q_R = sum(p_ctx .* rewards_R(t,:));

    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
    P_R = 1 - P_L;

    if action == 1
        prob = P_L;
    else
        prob = P_R;
    end

    logL = logL + log(max(prob, 1e-10));
    %         logL = logL + log(max(p_ctx(true_context), 1e-10));

    % Update Q-values for the true context
    RPE = reward - Q_values(t, true_context);
    Q_values(t+1, :) = Q_values(t, :);
    Q_values(t+1, true_context) = Q_values(t, true_context) + alpha * RPE;
end

end

% best_logL = -log_likelihood;
% k = 3;
% BIC(2,:) = -2 * best_logL + k * log(length(button_press));

function logL = compute_loglik_q_forgetting(params, data, ~, rewards_L, rewards_R)

%% q-learning forgetting
% Extract trial data
button_press = data.button_press;
accuracy     = data.accuracy;
context      = data.context;
show_switch  = data.show_switch;
num_trials   = length(button_press);
data_to_model = data;

alpha        = params(1);
beta_context = params(2);
delta        = params(3);
beta_action  = params(4);


num_states = 3;
num_trials = length(button_press);


% Initialize Q-values
Q_values = ones(num_trials + 1, num_states) * (1 / num_states);
logL = 0;

for t = 1:num_trials
    action = button_press(t);
    reward = accuracy(t);
    true_context = context(t);

    % Normalize and stabilize
    Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
    Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;

    % Softmax over contexts
    exp_ctx = exp(beta_context * Q_values(t, :));
    p_ctx = exp_ctx / sum(exp_ctx);

    % Assumed reward structure (same as synthetic generation)

    Q_L = sum(p_ctx .* rewards_L(t,:));
    Q_R = sum(p_ctx .* rewards_R(t,:));

    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
    P_R = 1 - P_L;

    % Likelihood of chosen action
    if action == 1
        prob = P_L;
    else
        prob = P_R;
    end

    logL = logL + log(max(prob, 1e-10));
    %         logL = logL + log(max(p_ctx(true_context), 1e-10));

    % --- Q-Update ---
    Q_avg = mean(Q_values(t, :));
    RPE = reward - Q_values(t, true_context);

    Q_values(t+1, :) = Q_values(t, :);
    Q_values(t+1, true_context) = Q_values(t, true_context) + alpha * RPE;

    for c = 1:num_states
        if c ~= true_context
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

end

% best_logL = -log_likelihood;
% k = 4;
% BIC(3,:) = -2 * best_logL + k * log(length(button_press));
%


%% q-learning counterfactual

function logL = compute_loglik_q_counterfactual(params, data, ~, rewards_L, rewards_R)

% Extract trial data
button_press = data.button_press;
accuracy     = data.accuracy;
context      = data.context;
show_switch  = data.show_switch;
num_trials   = length(button_press);
data_to_model = data;

alpha_r      = params(1);
alpha_nr     = params(2);
beta_context = params(3);
beta_action  = params(4);

num_states = 3;
num_trials = length(button_press);

Q_values = ones(num_trials + 1, num_states) * (1 / num_states);
logL = 0;


for t = 1:num_trials
    action = button_press(t);
    reward = accuracy(t);
    true_context = context(t);

    Q_values(t, :) = Q_values(t, :) / sum(Q_values(t, :));
    Q_values(t, :) = Q_values(t, :) + rand(1, num_states) * 1e-6;

    % Softmax over contexts
    exp_ctx = exp(beta_context * Q_values(t, :));
    p_ctx = exp_ctx / sum(exp_ctx);

    % Q-values for actions
    Q_L = sum(p_ctx .* rewards_L(t,:));
    Q_R = sum(p_ctx .* rewards_R(t,:));

    % Action selection probabilities
    P_L = exp(beta_action * Q_L) / (exp(beta_action * Q_L) + exp(beta_action * Q_R));
    P_R = 1 - P_L;

    if action == 1
        prob = P_L;
    else
        prob = P_R;
    end

    % Likelihood term: probability of true context
    logL = logL + log(max(prob, 1e-10));
    %         logL = logL + log(max(p_ctx(true_context), 1e-10));

    % Update Q-values (true context)
    if reward == 1
        Q_values(t+1, true_context) = Q_values(t, true_context) + alpha_r * (reward - Q_values(t, true_context));
    else
        Q_values(t+1, true_context) = Q_values(t, true_context) + alpha_nr * (reward - Q_values(t, true_context));
    end

    % Counterfactual updates
    for c = 1:num_states
        if c ~= true_context
            if reward == 1
                Q_values(t+1, c) = Q_values(t, c) + alpha_r * (0 - Q_values(t, c));
            else
                Q_values(t+1, c) = Q_values(t, c) + alpha_nr * (1 - Q_values(t, c));
            end
        end
    end
end

end

% best_logL = -log_likelihood;
% k = 4;
% BIC(4,:) = -2 * best_logL + k * log(length(button_press));
%
%
% [M, iBEST] = min(BIC);
% BEST = BIC == M;
% BEST = BEST / sum(BEST);





