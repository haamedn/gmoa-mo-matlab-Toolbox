% Constrained example for [0,1]^n
% Developed by: Dr. Hamed Nozari (2025)

function [c, ceq] = nonlcon_example(x)
    % Inequalities c(x) <= 0
    % Equality    ceq(x) = 0

    % Example constraints (tight and multiple):
    % 1) Sum(x) <= 4
    % 2) Mean(x) - 0.35 <= 0  -> Mean(x) <= 0.35
    % 3) A curved constraint relating first two variables
    s = sum(x);
    m = mean(x);
    g = (x(1)+0.1)^2 + (x(2)-0.7)^2 - 0.6^2; % inside circle allowed -> g<=0

    c = [ s - 4; m - 0.35; g ];
    ceq = [];
end
