% GMOA-MO Evaluation
% Developed by: Dr. Hamed Nozari (2025)

function [Objs, CV] = gmoa_eval(Pop, fun, nonlcon)
    N = size(Pop,1);

    % Probe K
    fk = fun(Pop(1,:));
    K  = numel(fk);

    Objs = zeros(N, K);
    CV   = zeros(N, 1);

    for i = 1:N
        f = fun(Pop(i,:));
        Objs(i,:) = f(:)';

        if isempty(nonlcon)
            CV(i) = 0;
        else
            [c, ceq] = nonlcon(Pop(i,:));
            c   = c(:);
            ceq = ceq(:);

            tol = 1e-8;
            CV(i) = sum(max(c,0)) + sum(max(abs(ceq)-tol,0));
        end
    end
end
