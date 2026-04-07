function [time,jingdu,weidu,timedate] = read_GPS1(file)
data1 = readcell(file,'Delimiter',',','NumHeaderLines',1);
N = length(data1(:,1));
time = zeros(N,1);
jingdu = zeros(N,1);
weidu = zeros(N,1);
timedate = NaT(N,1);
for n = 1:N
    timedate(n) = data1{n,1};
    time_temp = data1{n,1};
    time(n) = str2num(datestr(time_temp,'YYmmddHHMM'));
    char_temp = data1{n,2};
    jingdu(n) = str2num(char_temp(1:3))+str2num(char_temp(5:end-1))/60;
    char_temp = data1{n,3};
    weidu(n) = str2num(char_temp(1:2))+str2num(char_temp(4:end-1))/60;
    
end