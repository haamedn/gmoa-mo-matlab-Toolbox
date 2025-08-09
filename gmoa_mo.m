% GMOA-MO (Multi-Objective Greedy Man Optimization Algorithm)
% Developed by: Dr. Hamed Nozari (2025)
% Minimal MATLAB implementation for constrained multi-objective optimization.
% All objectives are assumed to be minimized.

function [F, Pop, info] = gmoa_mo(fun, nvars, lb, ub, nonlcon, opts)

    if nargin < 6, opts = struct; end
    if nargin < 5 || isempty(nonlcon), nonlcon = []; end

    % Defaults
    if ~isfield(opts,'MaxIter'),   opts.MaxIter = 200;  end
    if ~isfield(opts,'PopSize'),   opts.PopSize = 80;   end
    if ~isfield(opts,'Seed'),      opts.Seed   = [];    end
    if ~isfield(opts,'Display'),   opts.Display= 'iter';end

    if ~isempty(opts.Seed), rng(opts.Seed,'twister'); end

    % Broadcast bounds
    lb = lb(:)'; ub = ub(:)';
    if numel(lb)==1, lb = repmat(lb,1,nvars); end
    if numel(ub)==1, ub = repmat(ub,1,nvars); end

    % Init population (uniform within bounds)
    Pop = repmat(lb, opts.PopSize, 1) + rand(opts.PopSize, nvars).*repmat(ub-lb, opts.PopSize,1);

    % Initial evaluation
    [Objs, CV] = gmoa_eval(Pop, fun, nonlcon);
    [fronts, ~] = gmoa_sort(Objs, CV);
    crowd = gmoa_crowding(Objs, fronts); %#ok<NASGU>

    % Report structure (front-1 snapshot)
    F = struct('solutions', Pop(fronts{1},:), 'objs', Objs(fronts{1},:), 'cv', CV(fronts{1}));

    t0 = tic;
    for it = 1:opts.MaxIter
        % GMOA update: greedy pull toward leaders + controlled disturbance
        Pop_new = gmoa_update(Pop, Objs, CV, lb, ub, it, opts.MaxIter);

        % Evaluate offspring
        [Objs_new, CV_new] = gmoa_eval(Pop_new, fun, nonlcon);

        % Elitist environmental selection
        Pop_all  = [Pop;  Pop_new];
        Objs_all = [Objs; Objs_new];
        CV_all   = [CV;   CV_new];

        [fronts_all, ~] = gmoa_sort(Objs_all, CV_all);
        crowd_all = gmoa_crowding(Objs_all, fronts_all);

        next = [];
        for f = 1:numel(fronts_all)
            idx = fronts_all{f};
            if numel(next) + numel(idx) <= opts.PopSize
                next = [next; idx]; %#ok<AGROW>
            else
                remain = opts.PopSize - numel(next);
                [~, ord] = sort(crowd_all(idx),'descend');
                next = [next; idx(ord(1:remain))];
                break;
            end
        end

        Pop  = Pop_all(next,:);
        Objs = Objs_all(next,:);
        CV   = CV_all(next);

        % Front-1 for reporting
        [fronts, ~] = gmoa_sort(Objs, CV);
        F.solutions = Pop(fronts{1},:);
        F.objs      = Objs(fronts{1},:);
        F.cv        = CV(fronts{1});

        if strcmpi(opts.Display,'iter')
            fprintf('Iter %4d | F1 size: %3d | mean CV: %.3e\n', it, numel(fronts{1}), mean(CV));
        end
    end

    info.time    = toc(t0);
    info.lastPop = Pop;
end
