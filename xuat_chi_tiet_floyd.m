% Xuat 4 ma tran 22x22 va theo doi cap nhat Floyd-Warshall
clear; clc; close all;

% 1. Khoi tao du lieu 22 san bay
names = { ...
    'Tân Sơn Nhất', 'Nội Bài', 'Phù Cát', 'Đà Nẵng', 'Vinh', ...
    'Buôn Ma Thuột', 'Cam Ranh', 'Phú Quốc', 'Liên Khương', 'Đồng Hới', ...
    'Thọ Xuân', 'Cần Thơ', 'Cát Bi', 'Pleiku', 'Phú Bài', ...
    'Điện Biên', 'Chu Lai', 'Tuy Hòa', 'Rạch Giá', 'Cà Mau', ...
    'Côn Đảo', 'Vân Đồn'};

coords = [ ...
    10.8154171, 106.6615030;  21.2133981, 105.7959466;  13.9536850, 109.0458761;
    16.0569855, 108.1999623;  18.7275635, 105.6661334;  12.6645898, 108.1150159;
    11.9980834, 109.2164235;  10.1628279, 103.9954383;  11.7506000, 108.3736000;
    17.5122680, 106.5870092;  19.9011867, 105.4652684;  10.0804884, 105.7096027;
    20.8186237, 106.7204420;  14.0067674, 108.0035146;  16.3972086, 107.7009870;
    21.4010829, 103.0037859;  15.4146359, 108.7016491;  13.0498782, 109.3414293;
     9.9601982, 105.1319119;   9.1759682, 105.1731226;   8.7312604, 106.6260937;
    21.1203111, 107.4135029];

edges = [ ...
    1 2; 1 3; 1 4; 1 5; 1 6; 1 7; 1 8; 1 9; 1 10; 1 11; 1 13; 1 14; 1 15; 1 16; 1 17; 1 18; 1 19; 1 20; 1 21; 1 22; ...
    2 3; 2 4; 2 5; 2 6; 2 7; 2 8; 2 9; 2 10; 2 11; 2 12; 2 14; 2 15; 2 16; 2 17; 2 18; 2 21; ...
    3 13; 4 5; 4 6; 4 7; 4 8; 4 9; 4 11; 4 12; 4 13; 4 14; 4 22; ...
    5 6; 5 8; 5 9; 5 12; 5 14; 6 11; 6 17; 7 11; 7 13; 7 15; ...
    8 9; 8 11; 8 13; 8 15; 9 11; 9 12; 9 13; 9 15; 11 12; 12 21];

n = length(names);
B = zeros(n);
W = inf(n);
for i = 1:n, W(i,i) = 0; end
for e = 1:size(edges, 1)
    u = edges(e,1); v = edges(e,2);
    B(u,v) = 1; B(v,u) = 1;
    d = haversine_km(coords(u,1), coords(u,2), coords(v,1), coords(v,2));
    W(u,v) = d; W(v,u) = d;
end

% 2. Chay Floyd-Warshall va ghi nhan cap nhat
D = W;
P = zeros(n);
for i = 1:n
    for j = 1:n
        if i == j, P(i,j) = i;
        elseif ~isinf(W(i,j)), P(i,j) = j;
        end
    end
end

updates_per_k = zeros(n, 1);
total_updates = 0;

fprintf('--- Cap nhat cap Phu Bai (15) -> Da Nang (4) ---\n');
fprintf('k = 0: D(15,4) = Inf, P(15,4) = 0\n');
log_12_20 = {'k = 0: D(12,20) = Inf, P(12,20) = 0'};

for k = 1:n
    for i = 1:n
        for j = 1:n
            if D(i,k) + D(k,j) < D(i,j) - 1e-9
                old_val = D(i,j);
                D(i,j) = D(i,k) + D(k,j);
                P(i,j) = P(i,k);
                updates_per_k(k) = updates_per_k(k) + 1;
                total_updates = total_updates + 1;

                if i == 15 && j == 4
                    fprintf('k = %2d (%s): %.1f + %.1f = %.1f < %.1f -> D(15,4) = %.1f, P(15,4) = %d\n', ...
                        k, names{k}, D(i,k), D(k,j), D(i,j), old_val, D(i,j), P(i,j));
                end
                if i == 12 && j == 20
                    log_12_20{end+1} = sprintf('k = %2d (%s): %.1f + %.1f = %.1f < %.1f -> D(12,20) = %.1f, P(12,20) = %d', ...
                        k, names{k}, D(i,k), D(k,j), D(i,j), old_val, D(i,j), P(i,j));
                end
            end
        end
    end
end

fprintf('\n--- Cap nhat cap Can Tho (12) -> Ca Mau (20) ---\n');
for m = 1:length(log_12_20), fprintf('%s\n', log_12_20{m}); end

fprintf('\n--- Thong ke so lan cap nhat ---\n');
fprintf('Tong so phep so sanh (22^3): %d\n', n^3);
fprintf('Tong so lan cap nhat: %d\n', total_updates);
fprintf('Cap nhat k=1..5: TSN=%d, NB=%d, Phu Cat=%d, DN=%d, Vinh=%d\n', ...
    updates_per_k(1), updates_per_k(2), updates_per_k(3), updates_per_k(4), updates_per_k(5));

fprintf('\n--- Truy vet P: Can Tho (12) -> Ca Mau (20) ---\n');
curr = 12; target = 20; step = 1;
while curr ~= target
    nxt = P(curr, target);
    fprintf('Buoc %d: P(%d, %d) = %d (%s -> %s: %.1f km)\n', ...
        step, curr, target, nxt, names{curr}, names{nxt}, W(curr, nxt));
    curr = nxt; step = step + 1;
end
fprintf('Tong khoang cach D(12,20) = %.1f km\n', D(12,20));

% 3. Xuat 4 ma tran ra file PNG
export_matrix_png(B, 'B', 'Ma trận kề B (22x22) của mạng lưới 22 sân bay (Ô xanh: Chuyến bay thẳng)', 'matran_B.png', W);
export_matrix_png(W, 'W', 'Ma trận trọng số khoảng cách ban đầu W (22x22, đơn vị: km)', 'matran_W.png', W);
export_matrix_png(D, 'D', 'Ma trận khoảng cách ngắn nhất D sau thuật toán Floyd-Warshall (Ô vàng: Chuyến tối ưu)', 'matran_D.png', W);
export_matrix_png(P, 'P', 'Ma trận truy vết đỉnh kế tiếp P (22x22) (Ô xanh nhạt: Chuyến qua trung gian)', 'matran_P.png', W);

fprintf('\nDa luu 4 file: matran_B.png, matran_W.png, matran_D.png, matran_P.png\n');

% Cac ham phu
function d = haversine_km(lat1, lon1, lat2, lon2)
    R = 6371;
    phi1 = deg2rad(lat1); phi2 = deg2rad(lat2);
    dphi = deg2rad(lat2 - lat1); dlam = deg2rad(lon2 - lon1);
    a = sin(dphi/2)^2 + cos(phi1)*cos(phi2)*sin(dlam/2)^2;
    d = R * 2 * atan2(sqrt(a), sqrt(1 - a));
end

function export_matrix_png(M, mode, title_str, filename, W_ref)
    n = size(M, 1);
    if ismember(mode, {'W', 'D'})
        fig = figure('Color', 'w', 'Position', [40 60 1320 680]);
        fs = 6.8;
    else
        fig = figure('Color', 'w', 'Position', [100 60 880 760]);
        fs = 8.5;
    end
    ax = axes(fig, 'Position', [0.04 0.03 0.94 0.87]);
    C = ones(n, n, 3);

    for i = 1:n
        for j = 1:n
            if strcmp(mode, 'B')
                if M(i,j) == 1, C(i,j,:) = [0.78 0.93 0.80]; end
            elseif strcmp(mode, 'W')
                if i == j, C(i,j,:) = [0.85 0.92 1.00];
                elseif isinf(M(i,j)), C(i,j,:) = [0.95 0.95 0.95];
                else, C(i,j,:) = [0.88 0.96 0.89];
                end
            elseif strcmp(mode, 'D')
                if i == j, C(i,j,:) = [0.85 0.92 1.00];
                elseif isinf(W_ref(i,j)) && ~isinf(M(i,j)), C(i,j,:) = [1.00 0.96 0.82];
                elseif M(i,j) < W_ref(i,j) - 1e-6, C(i,j,:) = [1.00 0.88 0.85];
                else, C(i,j,:) = [0.90 0.97 0.91];
                end
            elseif strcmp(mode, 'P')
                if i == j, C(i,j,:) = [0.90 0.90 0.90];
                elseif M(i,j) ~= j, C(i,j,:) = [0.85 0.94 1.00];
                end
            end
        end
    end

    image(ax, C);
    hold(ax, 'on');
    xlim(ax, [0.5 n+0.5]); ylim(ax, [0.5 n+0.5]);
    set(ax, 'XAxisLocation', 'top', 'XTick', 1:n, 'YTick', 1:n, ...
        'FontSize', 8.5, 'FontWeight', 'bold', 'TickLength', [0 0]);

    for g = 0.5:1:n+0.5
        plot(ax, [0.5 n+0.5], [g g], 'Color', [0.75 0.75 0.75], 'LineWidth', 0.5);
        plot(ax, [g g], [0.5 n+0.5], 'Color', [0.75 0.75 0.75], 'LineWidth', 0.5);
    end

    for i = 1:n
        for j = 1:n
            txtColor = [0.1 0.1 0.1];
            fw = 'normal';
            if strcmp(mode, 'B') || strcmp(mode, 'P')
                str = sprintf('%d', M(i,j));
                if (strcmp(mode,'B') && M(i,j)==1) || (strcmp(mode,'P') && i~=j && M(i,j)~=j)
                    fw = 'bold';
                end
                if strcmp(mode,'B') && M(i,j)==0, txtColor = [0.6 0.6 0.6]; end
            else
                if isinf(M(i,j))
                    str = 'Inf'; txtColor = [0.65 0.65 0.65];
                elseif i == j
                    str = '0'; fw = 'bold';
                else
                    str = sprintf('%.1f', M(i,j));
                end
            end
            text(ax, j, i, str, 'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'middle', 'FontSize', fs, ...
                'Color', txtColor, 'FontWeight', fw);
        end
    end

    title(ax, title_str, 'FontSize', 11, 'FontWeight', 'bold');
    hold(ax, 'off');
    exportgraphics(fig, filename, 'Resolution', 250);
end