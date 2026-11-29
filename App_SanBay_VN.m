function App_SanBay_VN
    % 1. Du lieu 22 san bay
    names = { ...
        'Tân Sơn Nhất', 'Nội Bài', 'Phù Cát', 'Đà Nẵng', 'Vinh', ...
        'Buôn Ma Thuột', 'Cam Ranh', 'Phú Quốc', 'Liên Khương', 'Đồng Hới', ...
        'Thọ Xuân', 'Cần Thơ', 'Cát Bi', 'Pleiku', 'Phú Bài', ...
        'Điện Biên', 'Chu Lai', 'Tuy Hòa', 'Rạch Giá', 'Cà Mau', ...
        'Côn Đảo', 'Vân Đồn'};

    coords = [ ...
        10.8154171, 106.6615030;
        21.2133981, 105.7959466;
        13.9536850, 109.0458761;
        16.0569855, 108.1999623;
        18.7275635, 105.6661334;
        12.6645898, 108.1150159;
        11.9980834, 109.2164235;
        10.1628279, 103.9954383;
        11.7506000, 108.3736000;
        17.5122680, 106.5870092;
        19.9011867, 105.4652684;
        10.0804884, 105.7096027;
        20.8186237, 106.7204420;
        14.0067674, 108.0035146;
        16.3972086, 107.7009870;
        21.4010829, 103.0037859;
        15.4146359, 108.7016491;
        13.0498782, 109.3414293;
         9.9601982, 105.1319119;
         9.1759682, 105.1731226;
         8.7312604, 106.6260937;
        21.1203111, 107.4135029];

    edges = [ ...
        1 2; 1 3; 1 4; 1 5; 1 6; 1 7; 1 8; 1 9; 1 10; 1 11; 1 13; 1 14; 1 15; 1 16; 1 17; 1 18; 1 19; 1 20; 1 21; 1 22; ...
        2 3; 2 4; 2 5; 2 6; 2 7; 2 8; 2 9; 2 10; 2 11; 2 12; 2 14; 2 15; 2 16; 2 17; 2 18; 2 21; ...
        3 13; ...
        4 5; 4 6; 4 7; 4 8; 4 9; 4 11; 4 12; 4 13; 4 14; 4 22; ...
        5 6; 5 8; 5 9; 5 12; 5 14; ...
        6 11; 6 17; ...
        7 11; 7 13; 7 15; ...
        8 9; 8 11; 8 13; 8 15; ...
        9 11; 9 12; 9 13; 9 15; ...
        11 12; ...
        12 21];

    n = length(names);
    W_base = inf(n);
    for i = 1:n, W_base(i,i) = 0; end
    for e = 1:size(edges, 1)
        u = edges(e,1); v = edges(e,2);
        d = haversine_km(coords(u,1), coords(u,2), coords(v,1), coords(v,2));
        W_base(u,v) = d; W_base(v,u) = d;
    end
    [D_base, P_base] = floyd_warshall(W_base);

    % 2. Tao giao dien
    fig = uifigure('Name', 'Floyd-Warshall: Mạng lưới 22 sân bay Việt Nam', ...
        'Position', [60 50 1120 680], 'Color', [0.97 0.98 1]);

    uilabel(fig, 'Text', 'Đi từ sân bay:', 'FontWeight', 'bold', 'Position', [20 635 100 22]);
    ddStart = uidropdown(fig, 'Items', names, 'Value', 'Phú Bài', 'Position', [115 633 160 26]);

    uilabel(fig, 'Text', 'Đến sân bay:', 'FontWeight', 'bold', 'Position', [295 635 90 22]);
    ddEnd = uidropdown(fig, 'Items', names, 'Value', 'Đà Nẵng', 'Position', [385 633 160 26]);

    uilabel(fig, 'Text', 'Giả lập đóng cửa:', 'FontWeight', 'bold', 'Position', [565 635 115 22]);
    ddFault = uidropdown(fig, 'Items', [{'Không có'}, names], 'Value', 'Không có', 'Position', [680 633 155 26]);

    uibutton(fig, 'Text', 'Tìm đường bay tối ưu', 'BackgroundColor', [0 0.45 0.74], ...
        'FontColor', 'w', 'FontWeight', 'bold', 'Position', [855 628 240 36], ...
        'ButtonPushedFcn', @(~,~) updateView());

    uilabel(fig, 'Text', 'KẾT QUẢ & PHÂN TÍCH LỘ TRÌNH', 'FontWeight', 'bold', ...
        'FontColor', [0 0.3 0.6], 'Position', [20 595 300 22]);
    txtLog = uitextarea(fig, 'Position', [20 20 380 570], 'Editable', 'off', ...
        'FontName', 'Consolas', 'FontSize', 11);

    tg = uitabgroup(fig, 'Position', [420 20 680 595]);
    tabMap = uitab(tg, 'Title', 'Bản đồ lộ trình bay');
    tabHub = uitab(tg, 'Title', 'Thống kê sân bay trung chuyển (Hub)');

    axMap = uiaxes(tabMap, 'Position', [15 15 645 535]);
    axBar = uiaxes(tabHub, 'Position', [25 35 630 500]);

    updateView();

    % 3. Cap nhat ket qua va do thi
    function updateView()
        s = find(strcmp(names, ddStart.Value), 1);
        t = find(strcmp(names, ddEnd.Value), 1);
        faultIdx = find(strcmp(names, ddFault.Value), 1);
        if isempty(faultIdx), faultIdx = 0; end

        W = W_base;
        if faultIdx > 0
            W(faultIdx, :) = inf;
            W(:, faultIdx) = inf;
            W(faultIdx, faultIdx) = 0;
            [D, P] = floyd_warshall(W);
        else
            D = D_base; P = P_base;
        end

        path = get_path(P, s, t);
        if s == faultIdx || t == faultIdx
            path = [];
        end

        % Hien thi ket qua
        lines = {};
        lines{end+1} = sprintf('XUẤT PHÁT : %d. %s', s, names{s});
        lines{end+1} = sprintf('ĐIỂM ĐẾN  : %d. %s', t, names{t});
        lines{end+1} = sprintf('SỰ CỐ     : %s', ddFault.Value);
        lines{end+1} = '-----------------------------------------';

        if isempty(path)
            lines{end+1} = 'KẾT QUẢ: KHÔNG CÓ ĐƯỜNG BAY KHẢ DỤNG!';
            if faultIdx > 0
                lines{end+1} = sprintf('(Do sân bay %s đang đóng cửa)', names{faultIdx});
            end
        elseif s == t
            lines{end+1} = 'KẾT QUẢ: Điểm đi trùng điểm đến (0.0 km).';
        else
            lines{end+1} = sprintf('TỔNG QUÃNG ĐƯỜNG: %.1f km', D(s, t));
            lines{end+1} = sprintf('SỐ CHẶNG BAY    : %d chặng', length(path)-1);
            lines{end+1} = 'LỘ TRÌNH TỐI ƯU :';
            lines{end+1} = ['  ', strjoin(names(path), ' -> ')];
            lines{end+1} = '';
            lines{end+1} = 'CHI TIẾT TỪNG CHẶNG:';
            for k = 1:length(path)-1
                u = path(k); v = path(k+1);
                lines{end+1} = sprintf('  Chặng %d: %s -> %s (%.1f km)', ...
                    k, names{u}, names{v}, W(u, v));
            end

            if faultIdx > 0 && ~isinf(D_base(s,t))
                diff_km = D(s,t) - D_base(s,t);
                lines{end+1} = '';
                lines{end+1} = 'SO VỚI BÌNH THƯỜNG:';
                if abs(diff_km) < 1e-6
                    lines{end+1} = '  Không bị ảnh hưởng (+0.0 km).';
                else
                    p_old = get_path(P_base, s, t);
                    lines{end+1} = sprintf('  Lộ trình cũ: %s (%.1f km)', ...
                        strjoin(names(p_old), ' -> '), D_base(s,t));
                    lines{end+1} = sprintf('  Tăng thêm  : +%.1f km (+%.1f%%)', ...
                        diff_km, 100*diff_km/D_base(s,t));
                end
            end
        end

        [hub_count, total_transit] = count_hubs(P, n);
        [sorted_hub, hub_idx] = sort(hub_count, 'descend');
        lines{end+1} = '';
        lines{end+1} = '=========================================';
        lines{end+1} = 'TOP 5 SÂN BAY TRUNG CHUYỂN (HUB):';
        for k = 1:5
            idx = hub_idx(k);
            pct = 0;
            if total_transit > 0, pct = 100*sorted_hub(k)/total_transit; end
            lines{end+1} = sprintf('  %d. %-14s: %3d lượt (%.1f%%)', ...
                k, names{idx}, sorted_hub(k), pct);
        end
        txtLog.Value = lines;

        % Ve ban do
        cla(axMap);
        hold(axMap, 'on'); grid(axMap, 'on');

        hEdge = [];
        for e = 1:size(edges, 1)
            u = edges(e,1); v = edges(e,2);
            if u == faultIdx || v == faultIdx, continue; end
            hTmp = plot(axMap, [coords(u,2), coords(v,2)], [coords(u,1), coords(v,1)], ...
                'Color', [0.82 0.86 0.93], 'LineWidth', 0.8);
            if isempty(hEdge), hEdge = hTmp; end
        end

        hRoute = [];
        if length(path) > 1
            for k = 1:length(path)-1
                u = path(k); v = path(k+1);
                hTmp = plot(axMap, [coords(u,2), coords(v,2)], [coords(u,1), coords(v,1)], ...
                    'r-', 'LineWidth', 2.8);
                if isempty(hRoute), hRoute = hTmp; end
                mid_lon = (coords(u,2) + coords(v,2)) / 2;
                mid_lat = (coords(u,1) + coords(v,1)) / 2;
                text(axMap, mid_lon - 0.18, mid_lat + 0.08, sprintf('%.1f km', W(u,v)), ...
                    'Color', 'r', 'FontWeight', 'bold', 'FontSize', 8.5, ...
                    'HorizontalAlignment', 'right', 'BackgroundColor', [1 1 0.92], 'Margin', 1);
            end
        end

        hubs_main = [1, 2, 4];
        other_nodes = setdiff(1:n, [hubs_main, faultIdx]);
        hubs_active = setdiff(hubs_main, faultIdx);

        scatter(axMap, coords(other_nodes,2), coords(other_nodes,1), 50, [0 0.45 0.74], 'filled', 'MarkerEdgeColor', 'k');
        scatter(axMap, coords(hubs_active,2), coords(hubs_active,1), 100, [0.93 0.49 0.19], 'filled', 'MarkerEdgeColor', 'k');
        if faultIdx > 0
            scatter(axMap, coords(faultIdx,2), coords(faultIdx,1), 120, 'k', 'x', 'LineWidth', 2.5);
        end
        if length(path) >= 1
            scatter(axMap, coords(path([1 end]),2), coords(path([1 end]),1), 110, 'r', 'filled', 'MarkerEdgeColor', 'k');
        end

        for i = 1:n
            dx = 0.15; dy = 0.03; align = 'left';
            if ismember(i, [8, 10, 11, 5, 14, 6, 15, 9])
                dx = -0.15; align = 'right';
            end
            if i == 19, dx = -0.10; dy = -0.22; align = 'right'; end
            if i == 20, dx = 0.15;  dy = -0.12; align = 'left';  end
            if i == 12, dx = 0.15;  dy = -0.08; align = 'left';  end
            if i == 13, dx = 0.15;  dy = -0.18; align = 'left';  end
            if i == 15, dx = -0.15; dy = 0.15;  align = 'right'; end
            if i == 16, dx = 0.16;  dy = 0.0;   align = 'left';  end

            text(axMap, coords(i,2) + dx, coords(i,1) + dy, sprintf('%d. %s', i, names{i}), ...
                'FontSize', 8, 'HorizontalAlignment', align);
        end

        daspect(axMap, [1 cosd(15) 1]);
        xlim(axMap, [101.5 112.0]); ylim(axMap, [7.8 22.4]);
        xlabel(axMap, 'Kinh độ (°E)'); ylabel(axMap, 'Vĩ độ (°N)');

        if isempty(path)
            title(axMap, sprintf('Lộ trình: %s \\rightarrow %s (Không khả dụng)', names{s}, names{t}), 'FontSize', 10.5);
        else
            title(axMap, sprintf('Lộ trình: %s \\rightarrow %s (%.1f km)', names{s}, names{t}, D(s,t)), 'FontSize', 10.5);
        end

        if ~isempty(hRoute)
            legend(axMap, [hEdge, hRoute], {'Tuyến bay trực tiếp', 'Lộ trình tối ưu'}, 'Location', 'southeast');
        else
            legend(axMap, hEdge, {'Tuyến bay trực tiếp'}, 'Location', 'southeast');
        end
        hold(axMap, 'off');

        % Ve bieu do Hub
        cla(axBar);
        top_k = 7;
        vals = sorted_hub(1:top_k);
        lbls = names(hub_idx(1:top_k));
        bar(axBar, vals, 'FaceColor', [0.15 0.45 0.75]);
        axBar.XTick = 1:top_k;
        axBar.XTickLabel = lbls;
        xtickangle(axBar, 25);
        ylim(axBar, [0, max([vals; 10]) * 1.18]);
        ylabel(axBar, 'Số lượt làm sân bay trung gian');
        title(axBar, 'Top 7 sân bay trung chuyển (từ ma trận truy vết P)', 'FontSize', 11);
        grid(axBar, 'on');

        for k = 1:top_k
            pct = 0;
            if total_transit > 0, pct = 100*vals(k)/total_transit; end
            text(axBar, k, vals(k) + max([vals; 10])*0.035, sprintf('%d (%.1f%%)', vals(k), pct), ...
                'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
        end
    end
end

% Cac ham tinh toan
function d = haversine_km(lat1, lon1, lat2, lon2)
    R = 6371;
    phi1 = deg2rad(lat1); phi2 = deg2rad(lat2);
    dphi = deg2rad(lat2 - lat1); dlam = deg2rad(lon2 - lon1);
    a = sin(dphi/2)^2 + cos(phi1)*cos(phi2)*sin(dlam/2)^2;
    d = R * 2 * atan2(sqrt(a), sqrt(1 - a));
end

function [D, P] = floyd_warshall(W)
    n = size(W, 1); D = W; P = zeros(n);
    for i = 1:n
        for j = 1:n
            if i == j, P(i,j) = i;
            elseif ~isinf(W(i,j)), P(i,j) = j;
            end
        end
    end
    for k = 1:n
        for i = 1:n
            for j = 1:n
                if D(i,k) + D(k,j) < D(i,j) - 1e-9
                    D(i,j) = D(i,k) + D(k,j);
                    P(i,j) = P(i,k);
                end
            end
        end
    end
end

function path = get_path(P, i, j)
    if P(i,j) == 0, path = []; return; end
    path = i; curr = i; steps = 0; n = size(P, 1);
    while curr ~= j && steps <= n
        curr = P(curr, j);
        path(end+1) = curr;
        steps = steps + 1;
    end
end

function [hub_count, total_transit] = count_hubs(P, n)
    hub_count = zeros(n, 1); total_transit = 0;
    for i = 1:n
        for j = 1:n
            if i ~= j
                p = get_path(P, i, j);
                if length(p) > 2
                    total_transit = total_transit + 1;
                    for m = p(2:end-1)
                        hub_count(m) = hub_count(m) + 1;
                    end
                end
            end
        end
    end
end