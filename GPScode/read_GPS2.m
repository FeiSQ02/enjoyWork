function [time,jingdu,weidu,timedate] = read_GPS2(filepath)

filelist = dir([filepath,'*.txt']);
fileNum = length(filelist);
jingdu = [];
weidu = [];
time = [];
timedate =[];
for i_file = 1:fileNum
    file = [filepath, filelist(i_file).name];
    data_temp = readcell(file,'Delimiter',' ','NumHeaderLines',1);
    jingdu_temp = cell2mat(data_temp(:,2));
    weidu_temp = cell2mat(data_temp(:,4));
    N_temp = length(weidu_temp);
    time_temp = zeros(N_temp,1);
    timedate_temp = NaT(N_temp,1);
    for n = 1:N_temp
        char1 = char(data_temp{n,8});
        char2 = char(data_temp{n,9});
        time_temp(n) = str2num([char1(3:4),char1(6:7),char1(9:10),char2(1:2),char2(4:5)]);
        timedate_temp(n) =[char1,' ' ,char2];
    end
    jingdu = [jingdu;jingdu_temp];
    weidu = [weidu;weidu_temp];
    time = [time;time_temp];
    timedate = [timedate;timedate_temp];
end