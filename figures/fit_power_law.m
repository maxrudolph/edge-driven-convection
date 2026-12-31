function [coefficient, exponent, uncertainty] = fit_power_law(x, y)
%FIT_POWER_LAW Least-squares y = a*x^b with equal relative weights.
%   UNCERTAINTY is the standard error of the exponent.
x = x(:); y = y(:);
A = [ones(size(x)) log(x)];
p = A \ log(y);
residual = log(y) - A * p;
covariance = (residual' * residual) / (numel(x) - 2) * inv(A' * A); %#ok<MINV>
coefficient = exp(p(1));
exponent = p(2);
uncertainty = sqrt(covariance(2, 2));
end
