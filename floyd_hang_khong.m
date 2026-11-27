% Bai tap lon Dai so tuyen tinh (MT1007)
% Floyd-Warshall cho mang luoi 22 san bay Viet Nam
clear; clc; close all;

% 1. Du lieu 22 san bay
names = { ...
    'Tân Sơn Nhất', 'Nội Bài', 'Phù Cát', 'Đà Nẵng', 'Vinh', ...
    'Buôn Ma Thuột', 'Cam Ranh', 'Phú Quốc', 'Liên Khương', 'Đồng Hới', ...
    'Thọ Xuân', 'Cần Thơ', 'Cát Bi', 'Pleiku', 'Phú Bài', ...
    'Điện Biên', 'Chu Lai', 'Tuy Hòa', 'Rạch Giá', 'Cà Mau', ...
    'Côn Đảo', 'Vân Đồn'};

% Toa do [vi do, kinh do]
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

n = length(names);

% Cac tuyen bay thang khu hoi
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

% Tao ma tran ke B va ma tran khoang cach W
B = zeros(n);
W = inf(n);
for i = 1:n
    W(i, i) = 0;
end

for e = 1:size(edges, 1)
    u = edges(e, 1);
    v = edges(e, 2);
    B(u, v) = 1; B(v, u) = 1;
    d = haversine_km(coords(u,1), coords(u,2), coords(v,1), coords(v,2));
    W(u, v) = d; W(v, u) = d;
end

% 2. Chay thuat toan Floyd-Warshall
[D, P] = floyd_warshall(W);

fprintf('--- Ket qua tim duong bay ngan nhat ---\n');
test_pairs = [15, 4; 20, 16; 21, 22; 8, 18];

for k = 1:size(test_pairs, 1)
    s = test_pairs(k, 1);
    t = test_pairs(k, 2);
    path = get_path(P, s, t);
    fprintf('%s -> %s: %.1f km | Lo trinh: %s\n', ...
        names{s}, names{t}, D(s, t), strjoin(names(path), ' -> '));
end

% 3. Thong ke san bay trung chuyen (Hub)
hub_count = zeros(n, 1);
total_transit_pairs = 0;

for i = 1:n
    for j = 1:n
        if i ~= j
            p = get_path(P, i, j);
            if length(p) > 2
                total_transit_pairs = total_transit_pairs + 1;
                mid_nodes = p(2:end-1);
                for m = mid_nodes
                    hub_count(m) = hub_count(m) + 1;
                end
            end
        end
    end
end

avg_dist = sum(D, 2) / (n - 1);
[min_avg, best_center] = min(avg_dist);
[max_d, idx_max] = max(D(:));
[r_max, c_max] = ind2sub([n, n], idx_max);

fprintf('\n--- Thong ke san bay trung chuyen ---\n');
fprintf('So cap noi chuyen: %d / %d (%.1f%%)\n', ...
    total_transit_pairs, n*(n-1), 100*total_transit_pairs/(n*(n-1)));
fprintf('Khoang cach trung binh ngan nhat: %s (%.1f km)\n', ...
    names{best_center}, min_avg);
fprintf('Cap bay xa nhat: %s <-> %s (%.1f km)\n', ...
    names{r_max}, names{c_max}, max_d);

[sorted_hub, hub_idx] = sort(hub_count, 'descend');
fprintf('\nTop 5 san bay trung chuyen:\n');
for k = 1:5
    idx = hub_idx(k);
    fprintf('  %d. %-15s: %3d luot (%.1f%%)\n', ...
        k, names{idx}, sorted_hub(k), 100*sorted_hub(k)/total_transit_pairs);
end

% 4. Gia lap dong cua Tan Son Nhat
W_fault = W;
W_fault(1, :) = inf;
W_fault(:, 1) = inf;
W_fault(1, 1) = 0;

[D_fault, P_fault] = floyd_warshall(W_fault);

fprintf('\n--- Gia lap dong cua Tan Son Nhat ---\n');
isolated = {};
for i = 2:n
    other = setdiff(2:n, i);
    if all(isinf(D_fault(i, other)))
        isolated{end+1} = names{i};
    end
end
fprintf('San bay bi co lap: %s\n', strjoin(isolated, ', '));

compare_pairs = [5, 21; 8, 18];
for k = 1:size(compare_pairs, 1)
    s = compare_pairs(k, 1);
    t = compare_pairs(k, 2);
    p_old = get_path(P, s, t);
    p_new = get_path(P_fault, s, t);
    diff_km = D_fault(s, t) - D(s, t);
    fprintf('Tuyen %s -> %s:\n', names{s}, names{t});
    fprintf('  Binh thuong : %.1f km (%s)\n', D(s, t), strjoin(names(p_old), ' -> '));
    fprintf('  Khi dong TSN: %.1f km (%s) (+%.1f km / +%.1f%%)\n', ...
        D_fault(s, t), strjoin(names(p_new), ' -> '), diff_km, 100*diff_km/D(s, t));
end

% 5. Ve ban do mang luoi 22 san bay
figure('Name', 'Bản đồ mạng lưới bay Việt Nam', 'Color', 'w', 'Position', [80 80 650 720]);
ax = gca;
ax.Toolbar.Visible = 'off';
hold on; grid on;

hEdge = [];
for e = 1:size(edges, 1)
    u = edges(e, 1); v = edges(e, 2);
    hTmp = plot([coords(u,2), coords(v,2)], [coords(u,1), coords(v,1)], ...
        'Color', [0.80 0.85 0.92], 'LineWidth', 0.8);
    if isempty(hEdge), hEdge = hTmp; end
end

hRoute = [];
path_demo = get_path(P, 15, 4);
for k = 1:length(path_demo)-1
    u = path_demo(k); v = path_demo(k+1);
    hTmp = plot([coords(u,2), coords(v,2)], [coords(u,1), coords(v,1)], ...
        'r-', 'LineWidth', 2.8);
    if isempty(hRoute), hRoute = hTmp; end
    if k == 1
        lx = coords(u,2)*0.65 + coords(v,2)*0.35 - 0.15;
        ly = coords(u,1)*0.65 + coords(v,1)*0.35;
        text(lx, ly, sprintf('%.1f km', W(u,v)), 'Color', 'r', 'FontWeight', 'bold', ...
            'FontSize', 8.5, 'HorizontalAlignment', 'right', 'BackgroundColor', [1 1 0.92], 'Margin', 1);
    else
        lx = coords(u,2)*0.35 + coords(v,2)*0.65 + 0.15;
        ly = coords(u,1)*0.35 + coords(v,1)*0.65;
        text(lx, ly, sprintf('%.1f km', W(u,v)), 'Color', 'r', 'FontWeight', 'bold', ...
            'FontSize', 8.5, 'HorizontalAlignment', 'left', 'BackgroundColor', [1 1 0.92], 'Margin', 1);
    end
end

hubs_main = [1, 2, 4];
other_nodes = setdiff(1:n, hubs_main);
scatter(coords(other_nodes, 2), coords(other_nodes, 1), 55, [0 0.45 0.74], 'filled', 'MarkerEdgeColor', 'k');
scatter(coords(hubs_main, 2), coords(hubs_main, 1), 110, [0.93 0.49 0.19], 'filled', 'MarkerEdgeColor', 'k');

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
    if i == 21, dx = -0.15; dy = 0.0;   align = 'right'; end
    text(coords(i,2) + dx, coords(i,1) + dy, sprintf('%d. %s', i, names{i}), ...
        'FontSize', 8, 'HorizontalAlignment', align);
end

daspect([1 cosd(15) 1]);
xlim([101.5 112.0]); ylim([7.8 22.4]);
xlabel('Kinh độ (°E)'); ylabel('Vĩ độ (°N)');
title('Mạng lưới 22 sân bay VN & Lộ trình Phú Bài \rightarrow Đà Nẵng');
legend([hEdge, hRoute], {'Tuyến bay trực tiếp', 'Lộ trình tối ưu'}, 'Location', 'southeast');
hold off;
% 6. Ve bieu do thong ke Hub
figure('Name', 'Thống kê sân bay trung chuyển', 'Color', 'w', 'Position', [760 200 620 420]);
top_k = 7;
vals = sorted_hub(1:top_k);
lbls = names(hub_idx(1:top_k));
b = bar(vals, 'FaceColor', [0.15 0.45 0.75]);
set(gca, 'XTick', 1:top_k, 'XTickLabel', lbls, 'FontSize', 10);
xtickangle(25);
ylabel('Số lượt làm sân bay trung gian');
title('Thống kê các sân bay trung chuyển (Hub) từ ma trận truy vết P');
grid on;

for k = 1:top_k
    text(k, vals(k) + max(vals)*0.02, sprintf('%d (%.1f%%)', vals(k), 100*vals(k)/total_transit_pairs), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
end

% Cac ham phu
function d = haversine_km(lat1, lon1, lat2, lon2)
    R = 6371;
    phi1 = deg2rad(lat1);
    phi2 = deg2rad(lat2);
    dphi = deg2rad(lat2 - lat1);
    dlam = deg2rad(lon2 - lon1);
    a = sin(dphi/2)^2 + cos(phi1)*cos(phi2)*sin(dlam/2)^2;
    c = 2 * atan2(sqrt(a), sqrt(1 - a));
    d = R * c;
end

function [D, P] = floyd_warshall(W)
    n = size(W, 1);
    D = W;
    P = zeros(n);
    for i = 1:n
        for j = 1:n
            if i == j
                P(i, j) = i;
            elseif ~isinf(W(i, j))
                P(i, j) = j;
            end
        end
    end
    for k = 1:n
        for i = 1:n
            for j = 1:n
                if D(i, k) + D(k, j) < D(i, j)
                    D(i, j) = D(i, k) + D(k, j);
                    P(i, j) = P(i, k);
                end
            end
        end
    end
end

function path = get_path(P, i, j)
    if P(i, j) == 0
        path = [];
        return;
    end
    path = i;
    curr = i;
    steps = 0;
    n = size(P, 1);
    while curr ~= j && steps <= n
        curr = P(curr, j);
        path(end+1) = curr;
        steps = steps + 1;
    end
end