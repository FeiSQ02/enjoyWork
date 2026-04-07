clear; clc; close all;

ProjectName='passive';

%% 1. 解析大船数据 (big.txt)
disp('正在读取大船数据...');
fid_big = fopen([ProjectName,'(big).txt'], 'r');
% 格式: ID Lat N Lon E ... Date Time
% 示例: L1770779880 19.405946 N 111.373931 E -1 8.740000 2026-02-11 11:18:00
C = textscan(fid_big, '%s %f %s %f %s %f %f %s %s');
fclose(fid_big);
big_lat = C{2};  % 纬度(十进制度)
big_lon = C{4};  % 经度(十进制度)
% 拼接日期和时间并转换为 datetime 类型
big_time_str = strcat(C{8}, {' '}, C{9});
big_time = datetime(big_time_str, 'InputFormat', 'yyyy-MM-dd HH:mm:ss');
% 将大船数据存入时间表 (timetable)
big_tt = timetable(big_time, big_lat, big_lon, 'VariableNames', {'Lat_Big', 'Lon_Big'});
%% 2. 解析小船数据 (little.txt)
disp('正在读取小船数据...');
lines = readlines([ProjectName,'(lit).txt']);
lines = lines(lines ~= ""); % 移除可能存在的空行
num_lines = length(lines);
little_time = NaT(num_lines, 1);
little_lat = zeros(num_lines, 1);
little_lon = zeros(num_lines, 1);
for i = 1:num_lines
    cols = split(lines(i), ',');
    % 时间 (第1列) - 包含毫秒
    little_time(i) = datetime(cols{1}, 'InputFormat', 'yyyy-MM-dd HH:mm:ss.SSS');
    % 经度 (第2列) - 格式如: 111°35.41824866E (度°分E)
    lon_str = cols{2};
    tok_lon = regexp(lon_str, '(\d+)°([\d.]+)[EW]', 'tokens');
    if ~isempty(tok_lon)
        deg = str2double(tok_lon{1}{1});
        min_val = str2double(tok_lon{1}{2}); % 注意：这里用 min_val，避免覆盖自带 min 函数
        little_lon(i) = deg + min_val / 60;  % 转换为十进制度
    end
    % 纬度 (第3列) - 格式如:  19°43.26439005N (度°分N)
    lat_str = cols{3};
    tok_lat = regexp(lat_str, '(\d+)°([\d.]+)[NS]', 'tokens');
    if ~isempty(tok_lat)
        deg = str2double(tok_lat{1}{1});
        min_val = str2double(tok_lat{1}{2});
        little_lat(i) = deg + min_val / 60;  % 转换为十进制度
    end
end
% 将小船数据存入时间表 (timetable)
little_tt = timetable(little_time, little_lat, little_lon, 'VariableNames', {'Lat_Little', 'Lon_Little'});
%% 3. 数据对齐 (按时间)
disp('正在根据时间戳对齐数据...');
% 使用 innerjoin，只有大船和小船在同一个时刻都有记录时才会保留
sync_tt = innerjoin(big_tt, little_tt);
%% 4. 计算球面距离 (Haversine 公式)
disp('正在计算距离...');
R = 6371.0; % 地球平均半径，单位为 km
% 转换为弧度
lat1 = deg2rad(sync_tt.Lat_Big);
lon1 = deg2rad(sync_tt.Lon_Big);
lat2 = deg2rad(sync_tt.Lat_Little);
lon2 = deg2rad(sync_tt.Lon_Little);
% 差值
dlat = lat2 - lat1;
dlon = lon2 - lon1;
% Haversine 公式计算
a = sin(dlat./2).^2 + cos(lat1) .* cos(lat2) .* sin(dlon./2).^2;
c = 2 * atan2(sqrt(a), sqrt(1-a));
distance_km = R * c;
% 将距离合并到对齐的时间表中
sync_tt.Distance_km = distance_km;
%% 5. 绘制距离随时间变化的曲线
figure('Name', '两船距离变化', 'Color', 'w');
plot(sync_tt.Properties.RowTimes, sync_tt.Distance_km, 'LineWidth', 2.0);
xlabel('时间');
ylabel('距离(km)');
ax = gca;
ax.YAxis.Exponent = 0; % 防止Y轴使用科学计数法
