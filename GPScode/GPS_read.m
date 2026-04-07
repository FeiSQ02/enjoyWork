clear;clc;
file = "20260316-0401.txt";
filepath = '设备坐标\';
disp('读取GPS数据1')
[time1,jingdu1,weidu1,timedate1] = read_GPS1(file);
disp('读取GPS数据2')
[time2,jingdu2,weidu2,timedate2] = read_GPS2(filepath);
%%
disp('绘制航线');
timestart = 2603220942;
timelast  = 2603221925;
index_temp = find(time1>timestart);
index_temp2 = find(time1(index_temp)<timelast);
index1 = index_temp(index_temp2);
index_temp = find(time2>timestart);
index_temp2 = find(time2(index_temp)<timelast);
index2 = index_temp(index_temp2);
figure;
plot(weidu2(index2),jingdu2(index2),'LineWidth',2);hold on;
plot(jingdu1(index1),weidu1(index1),'LineWidth',2);hold on;
x1=weidu2(index2);y1=jingdu2(index2);
x2=jingdu1(index1);y2=weidu1(index1);
plot(x1(1),y1(1),'ko','HandleVisibility','off',MarkerSize=8);hold on;
plot(x1(end),y1(end),'k*','HandleVisibility','off',MarkerSize=8);hold on;
plot(x2(1),y2(1),'ko','HandleVisibility','off',MarkerSize=8);hold on;
plot(x2(end),y2(end),'k*','HandleVisibility','off',MarkerSize=8);hold on;

hLegend = legend;
hLegend.Units = 'normalized';
pos = hLegend.Position; % [left, bottom, width, height]
text('Units','normalized','Position',[pos(1)+0.15, pos(2), 0] ...
    ,'String','o 起始 * 结束','HorizontalAlignment','center',...
    'EdgeColor','none','FontSize',9);
legend('智海','勘2');
xlabel('经度')
ylabel('纬度')
