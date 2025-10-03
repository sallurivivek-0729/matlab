
clear; clc;


% Define parameters for the N(0, 16) distribution
n = 1000;  % Total samples
mu = 0; % Mean
variance = 16;
sigma_true = sqrt(variance); % Standard deviation is 4

% Generate n=1000 samples
all_data = mu + sigma_true * randn(n, 1);

% Create a random permutation of indices for a random split
shuffled_indices = randperm(n);

% Assign the first 750 to the training set T
T = all_data(shuffled_indices(1:750));

% Assign the remaining 250 to the validation set V
V = all_data(shuffled_indices(751:1000));

