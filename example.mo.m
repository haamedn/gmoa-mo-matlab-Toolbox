% GMOA-MO Example Script
% Developed by: Dr. Hamed Nozari (2025)

clear; clc;

% Multi-objective test (ZDT1-like) on [0,1]^n with extra constraints
nvars = 10;
lb = 0; ub = 1;

% Objective function: returns [f1, f2]
fun = @(x) zdt1_like(x);

% Options
opts = struct('MaxIter', 200, 'PopSize', 120, 'Seed', 42, 'Display','iter');

% Run GMOA-MO with constraints
[F, Pop, info] = gmoa_mo(fun, nvars, lb, ub, @nonlcon_example, opts); %#ok<ASGLU>

fprintf('Done. Time = %.3f s | F1 size = %d\n', info.time, size(F.objs,1));

% Plot Pareto front (f1 vs f2)
figure;
scatter(F.objs(:,1), F.objs(:,2), 18, 'filled');
xlabel('f_1'); ylabel('f_2'); title('GMOA-MO Pareto Front (Feasible F1)');
grid on;

% --- objective helper ---
function f = zdt1_like(x)
    % ZDT1-like bi-objective (minimization)
    f1 = x(1);
    g  = 1 + 9*mean(x(2:end));
    f2 = g * (1 - sqrt(f1/g));
    f  = [f1, f2];
end
