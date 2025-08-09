% GMOA-MO Crowding Distance
% Developed by: Dr. Hamed Nozari (2025)

function crowd = gmoa_crowding(Objs, fronts)
    N = size(Objs,1);
    K = size(Objs,2);
    crowd = zeros(N,1);

    for f = 1:numel(fronts)
        idx = fronts{f};
        if numel(idx) == 0, continue; end
        Fobjs = Objs(idx,:);

        % Normalize per objective within the front to mitigate scaling
        mins = min(Fobjs,[],1);
        maxs = max(Fobjs,[],1);
        span = max(maxs - mins, eps);
        Fz = (Fobjs - mins)./span;

        cd = zeros(numel(idx),1);
        for k = 1:K
            [~, ord] = sort(Fz(:,k), 'ascend');
            cd(ord(1))   = inf;
            cd(ord(end)) = inf;
            for p = 2:numel(idx)-1
                cd(ord(p)) = cd(ord(p)) + (Fz(ord(p+1),k) - Fz(ord(p-1),k));
            end
        end
        crowd(idx) = cd;
    end
end
