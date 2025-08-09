% GMOA-MO Update Rule
% Developed by: Dr. Hamed Nozari (2025)

function Pop_new = gmoa_update(Pop, Objs, CV, lb, ub, it, MaxIter)
    % Leaders: take from the current non-dominated front (F1)
    [fronts, ~] = gmoa_sort(Objs, CV);
    F1_idx = fronts{1};

    N = size(Pop,1);
    D = size(Pop,2);

    % Annealing-like schedule:
    % alpha: disturbance amplitude (decreases)
    % beta : greedy attraction strength (increases)
    alpha = 0.7*(1 - it/MaxIter) + 0.05;
    beta  = 0.3*(it/MaxIter)   + 0.05;

    % Random leaders from F1 (with replacement)
    lead_idx = F1_idx(randi(numel(F1_idx), N, 1));
    Leaders  = Pop(lead_idx,:);

    % Greedy move toward leaders
    Pop_new = Pop + beta .* (Leaders - Pop);

    % Controlled disturbance ("parasite" effect)
    noise = alpha .* (randn(N,D) .* repmat(ub-lb, N, 1));
    Pop_new = Pop_new + noise;

    % Project back to bounds
    Pop_new = max(Pop_new, repmat(lb,N,1));
    Pop_new = min(Pop_new, repmat(ub,N,1));
end
