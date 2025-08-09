% GMOA-MO Non-dominated Sorting with Constraint Domination
% Developed by: Dr. Hamed Nozari (2025)

function [fronts, rank] = gmoa_sort(Objs, CV)
    % Constraint-domination rule:
    % - Feasible dominates infeasible
    % - If both feasible: Pareto domination (minimization)
    % - If both infeasible: lower CV dominates

    N = size(Objs,1);
    domCount = zeros(N,1);
    S = cell(N,1);
    rank = zeros(N,1);

    for i = 1:N
        Si = [];
        for j = 1:N
            if i == j, continue; end
            d_ij = dominates(Objs(i,:), CV(i), Objs(j,:), CV(j));
            d_ji = dominates(Objs(j,:), CV(j), Objs(i,:), CV(i));
            if d_ij && ~d_ji
                Si = [Si j]; %#ok<AGROW>
            elseif d_ji && ~d_ij
                domCount(i) = domCount(i) + 1;
            end
        end
        S{i} = Si;
    end

    fronts = {};
    F = find(domCount == 0);
    rank(F) = 1;
    k = 1;
    while ~isempty(F)
        fronts{k} = F; %#ok<AGROW>
        Q = [];
        for i = F'
            for j = S{i}
                domCount(j) = domCount(j) - 1;
                if domCount(j) == 0
                    rank(j) = k + 1;
                    Q = [Q; j]; %#ok<AGROW>
                end
            end
        end
        k = k + 1;
        F = Q;
    end
end

% --- helpers ---
function tf = dominates(fi, cvi, fj, cvj)
    tol = 1e-12;
    fi_feas = cvi <= tol;
    fj_feas = cvj <= tol;

    if fi_feas && ~fj_feas
        tf = true;  return
    elseif ~fi_feas && fj_feas
        tf = false; return
    elseif ~fi_feas && ~fj_feas
        tf = (cvi < cvj - tol); % smaller total constraint violation dominates
        return
    else
        % Both feasible: Pareto domination (minimization)
        le = all(fi <= fj + tol);
        lt = any(fi <  fj - tol);
        tf = le && lt;
    end
end
