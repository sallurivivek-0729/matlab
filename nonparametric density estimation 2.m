
clear; clc; close all;

% --- Part (a) Data Generation (Required for this script to run) ---
n = 1000;
mu = 0;
variance = 16;
sigma_true = sqrt(variance);
all_data = mu + sigma_true * randn(n, 1);
shuffled_indices = randperm(n);
T = all_data(shuffled_indices(1:750));
V = all_data(shuffled_indices(751:1000));

% --- Part (c) Cross-Validation using Log-Likelihood (LL) ---
% Define the set of sigma values to test
sigma_values = [0.001, 0.1, 0.2, 0.9, 1, 2, 3, 5, 10, 20, 100];
log_likelihoods = zeros(size(sigma_values));

n_T = length(T);
n_V = length(V);

% Loop through each sigma to calculate the log-likelihood
for k = 1:length(sigma_values)
    sigma_current = sigma_values(k);
    p_hat_V = zeros(n_V, 1);
    for j = 1:n_V
        kernel_sum = sum(exp(-(V(j) - T).^2 / (2 * sigma_current^2)));
        p_hat_V(j) = (1 / (n_T * sigma_current * sqrt(2*pi))) * kernel_sum;
    end
    log_likelihoods(k) = sum(log(p_hat_V));
end

% Find the sigma that gives the best (maximum) log-likelihood
[max_ll, best_idx] = max(log_likelihoods);
best_sigma = sigma_values(best_idx);

% 1. Plot LL vs. log(sigma)
figure;
plot(log(sigma_values), log_likelihoods, '-o', 'LineWidth', 2);
title('Log-Likelihood vs. log(\sigma)');
xlabel('log(\sigma)');
ylabel('Log-Likelihood (LL)');
grid on;

% 2. Plot the estimated PDF vs. the true PDF for the best sigma
x_vals = -15:0.1:15;
p_hat_best = zeros(size(x_vals));
for i = 1:length(x_vals)
    kernel_sum = sum(exp(-(x_vals(i) - T).^2 / (2 * best_sigma^2)));
    p_hat_best(i) = (1 / (n_T * best_sigma * sqrt(2*pi))) * kernel_sum;
end
p_true = (1 / (sigma_true * sqrt(2*pi))) * exp(-x_vals.^2 / (2 * variance));

figure;
hold on;
plot(x_vals, p_hat_best, 'b-', 'LineWidth', 2, 'DisplayName', 'Estimated PDF (KDE)');
plot(x_vals, p_true, 'r--', 'LineWidth', 2, 'DisplayName', 'True PDF N(0,16)');
title(['KDE vs. True PDF for Best \sigma = ', num2str(best_sigma)]);
xlabel('x');
ylabel('Probability Density');
legend;
grid on;
hold off;


fprintf('The value of sigma that yielded the best LL value is: %.3f\n', best_sigma);

