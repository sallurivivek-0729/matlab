
clear; clc;

% The file has N rows, each with X, Y, Z coordinates.
data = dlmread('XYZ.txt');
X = data(:, 1);
Y = data(:, 2);
Z = data(:, 3);
N = size(data, 1); % Get the number of points

% Now, we set up the linear system Ax = v, from part (a).
% The matrix A is:
% [ sum(x^2)  sum(xy)  sum(x) ]
% [ sum(xy)   sum(y^2)  sum(y) ]
% [ sum(x)    sum(y)   N      ]
A = [sum(X.^2), sum(X.*Y), sum(X);
     sum(X.*Y), sum(Y.^2), sum(Y);
     sum(X),    sum(Y),    N];

% The vector v is:
% [ sum(zx) ]
% [ sum(zy) ]
% [ sum(z)  ]
v = [sum(Z.*X);
     sum(Z.*Y);
     sum(Z)];

% Solve for the parameters [a; b; c] using MATLAB's backslash operator
params = A \ v;
a = params(1);
b = params(2);
c = params(3);

% Now, calculate the predicted noise variance
% First, find the predicted z values from our plane
z_predicted = a*X + b*Y + c;

% Then, find the errors (residuals)
errors = Z - z_predicted;

% The noise variance is the average of the squared errors
noise_variance = sum(errors.^2) / N;


fprintf('The predicted equation of the plane is: z = %.4fx + %.4fy + %.4f\n', a, b, c);
fprintf('The predicted noise variance is: %.4f\n', noise_variance);
