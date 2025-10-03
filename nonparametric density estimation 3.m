% Clear previous stuff and close figures
clear; clc; close all;

% --- Part (a) Data Generation ---
% Define parameters for the N(0, 16) distribution
n = 1000;       % Total samples
mu = 0;         % Mean
variance = 16;
sigma_true = sqrt(variance); % True standard deviation is 4

% Generate n=1000 samples
all_data = mu + sigma_true * randn(n, 1);

% Create a random permutation for the split
shuffled_indices = randperm(n);

% Assign 750 to the training set T and 250 to the validation set V
T = all_data(shuffled_indices(1:750));
V = all_data(shuffled_indices(751:1000));

% --- Part (c) Cross-Validation using Log-Likelihood (LL) ---
% Define the set of sigma values to test
sigma_values = [0.001, 0.1, 0.2, 0.9, 1, 2, 3, 5, 10, 20, 100];
log_likelihoods = zeros(size(sigma_values)); % To store results

% Get sizes of the sets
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

[max_ll, best_idx_LL] = max(log_likelihoods);
best_sigma_LL = sigma_values(best_idx_LL);

% --- Part (d) Comparison with Ground Truth using Sum of Squared Errors (D) ---
D_values = zeros(size(sigma_values)); % To store sum of squared errors

% Calculate true PDF values just once for the validation set V
p_true_V = (1 / (sigma_true * sqrt(2*pi))) * exp(-V.^2 / (2 * variance));

% Loop through each sigma again to calculate D
for k = 1:length(sigma_values)
    sigma_current = sigma_values(k);
    p_hat_V = zeros(n_V, 1);
    for j = 1:n_V
        kernel_sum = sum(exp(-(V(j) - T).^2 / (2 * sigma_current^2)));
        p_hat_V(j) = (1 / (n_T * sigma_current * sqrt(2*pi))) * kernel_sum;
    end
    D_values(k) = sum((p_true_V - p_hat_V).^2);
end

% Find the sigma that gives the best (minimum) D value
[min_D, best_idx_D] = min(D_values);
best_sigma_D = sigma_values(best_idx_D);

% Find the D value for the sigma that was best for LL (from part c)
D_for_best_LL_sigma = D_values(best_idx_LL); % best_idx_LL is from part c

% --- Plotting ---
% Plotting for Part (c) is omitted here for brevity but is in the previous file.

% 1. Plot D vs. log(sigma) for Part (d)
figure;
plot(log(sigma_values), D_values, '-s', 'LineWidth', 2);
title('Sum of Squared Errors (D) vs. log(\sigma)');
xlabel('log(\sigma)');
ylabel('D');
grid on;

% 2. Plot the estimated PDF vs. true PDF for the new best sigma (from D)
x_vals = -15:0.1:15;
p_hat_best_D = zeros(size(x_vals));
for i = 1:length(x_vals)
    kernel_sum = sum(exp(-(x_vals(i) - T).^2 / (2 * best_sigma_D^2)));
    p_hat_best_D(i) = (1 / (n_T * best_sigma_D * sqrt(2*pi))) * kernel_sum;
end
p_true = (1 / (sigma_true * sqrt(2*pi))) * exp(-x_vals.^2 / (2 * variance));

figure;
hold on;
plot(x_vals, p_hat_best_D, 'b-', 'LineWidth', 2, 'DisplayName', 'Estimated PDF (KDE)');
plot(x_vals, p_true, 'r--', 'LineWidth', 2, 'DisplayName', 'True PDF N(0,16)');
title(['KDE vs. True PDF for Best \sigma (from D) = ', num2str(best_sigma_D)]);
xlabel('x');
ylabel('Probability Density');
legend;
grid on;
hold off;

% --- Printing Results ---
fprintf('--- Part (c) Result ---\n');
fprintf('The value of sigma that yielded the best LL value is: %.3f\n\n', best_sigma_LL);
fprintf('--- Part (d) Results ---\n');
fprintf('The value of sigma that yielded the best D value is: %.3f\n', best_sigma_D);
fprintf('The D value for the sigma that yielded the best LL (sigma=%.3f) is: %e\n', best_sigma_LL, D_for_best_LL_sigma);

