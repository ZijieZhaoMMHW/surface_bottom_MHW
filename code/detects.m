function [MHW,mclim,m90,mhw_ts,category_ts]=detects(temp,time,cli_start,cli_end,mhw_start,mhw_end,varargin)
%detects - MHW time series used for the surface and bottom analysis
%  [~,mclim,m90,mhw_ts]=detects(temp,time,cli_start,cli_end,mhw_start,mhw_end)
%
%  temp is longitude x latitude x day, or point x 1 x day.
%  Dates are MATLAB serial dates. The daily anomaly is NaN outside events.
%  Use isfinite(mhw_ts) for MHW days, including any intervening gap days.
%  This version of detect.m leaves the first output empty.
%  Based on m_mhw1.0 by Zhao and Marin. See NOTICE.
%
paramNames = {'Event','Threshold','WindowHalfWidth','smoothPercentileWidth','minDuration',...
    'maxGap','ClimTemp','ClimTime','percentile'};
defaults   = {'MHW',0.9,5,31,5,2,temp,time,'matlab'};
[vEvent, vThreshold,vWindowHalfWidth,vsmoothPercentileWidth,vminDuration,vmaxGap,ClimTemp,ClimTime,vpercentile]...
    = internal.stats.parseArgs(paramNames, defaults, varargin{:});

EventNames = {'MHW','MCS'};
vEvent = internal.stats.getParamVal(vEvent,EventNames,...
    '''Event''');
PercentileNames={'matlab','python'};
vpercentile=internal.stats.getParamVal(vpercentile,PercentileNames,...
    '''matlab''');

%%  "What if cli_start-window or cli_end+window exceeds the time range of data"

ahead_date=time(1)-(cli_start-vWindowHalfWidth);
after_date=cli_end+vWindowHalfWidth-time(end);
temp_clim=ClimTemp(:,:,ClimTime>=cli_start-vWindowHalfWidth & ClimTime<=cli_end+vWindowHalfWidth);

if ahead_date>0 && after_date>0
    temp_clim=cat(3,NaN(size(temp_clim,1),size(temp_clim,2),ahead_date), ...
    temp_clim,NaN(size(temp_clim,1),size(temp_clim,2),after_date));
elseif ahead_date>0 && after_date<=0
    temp_clim=cat(3,NaN(size(temp_clim,1),size(temp_clim,2),ahead_date), ...
    temp_clim);
elseif ahead_date<=0 && after_date>0
        temp_clim=cat(3, ...
            temp_clim,NaN(size(temp_clim,1),size(temp_clim,2),after_date));
else

end

temp=temp(:,:,time>=mhw_start & time<=mhw_end);

%% Calculating climatology and thresholds

date_true=datevec(cli_start-vWindowHalfWidth:cli_end+vWindowHalfWidth);
date_true=date_true(:,1:3);

date_false = date_true;
date_false(:,1) = 2012;

fake_doy = day(datetime(date_false),'dayofyear');
ind = 1:length(date_false);

mclim=NaN(size(temp,1),size(temp,2),366);
m90=NaN(size(temp,1),size(temp,2),366);

for i=1:366
    if i == 60

    else
        ind_fake=ind;
        ind_fake(fake_doy==i & ~ismember(datenum(date_true),cli_start:cli_end))=nan;
    data_thre=num2cell(temp_clim(:,:,any(ind_fake'>=(ind_fake(fake_doy == i)-vWindowHalfWidth) & ind_fake' <= (ind_fake(fake_doy ==i)+vWindowHalfWidth),2)),3);
    switch vpercentile
        case 'matlab'
            m90(:,:,i) = quantile(temp_clim(:,:,any(ind_fake'>=(ind_fake(fake_doy == i)-vWindowHalfWidth) & ind_fake' <= (ind_fake(fake_doy ==i)+vWindowHalfWidth),2)),vThreshold,3);
            mclim(:,:,i) = mean(temp_clim(:,:,any(ind_fake'>=(ind_fake(fake_doy == i)-vWindowHalfWidth) & ind_fake' <= (ind_fake(fake_doy ==i)+vWindowHalfWidth),2)),3,'omitnan');

        case 'python'

            m90(:,:,i) = cellfun(@percentile, data_thre,repmat({vThreshold},size(temp,1),size(temp,2)));
            mclim(:,:,i) = mean(temp_clim(:,:,any(ind_fake'>=(ind_fake(fake_doy == i)-vWindowHalfWidth) & ind_fake' <= (ind_fake(fake_doy ==i)+vWindowHalfWidth),2)),3,'omitnan');
    end

    end
end
% Dealing with Feb29
m90(:,:,60) = mean(m90(:,:,[59 61]),3,'omitnan');
mclim(:,:,60) = mean(mclim(:,:,[59 61]),3,'omitnan');

% Does running averages of threshold and clim..
if vsmoothPercentileWidth>0
m90long=smoothdata(cat(3,m90,m90,m90),3,'movmean',vsmoothPercentileWidth);
m90=m90long(:,:,367:367+365);
mclimlong=smoothdata(cat(3,mclim,mclim,mclim),3,'movmean',vsmoothPercentileWidth);
mclim=mclimlong(:,:,367:367+365);
end

[x_size,y_size]=deal(size(m90,1),size(m90,2));


date_mhw=datevec(mhw_start:mhw_end);
date_mhw(:,1)=2000;
indextocal = day(datetime(date_mhw),'dayofyear');

ts=str2double(string(datestr(mhw_start:mhw_end,'YYYYmmdd')));

mhw_ts=NaN(x_size,y_size,length(ts));
category_ts=NaN(x_size,y_size,length(ts));

MHW=[];

%% Detecting MHW/MCS in each grid

switch vEvent
    case 'MHW'

        for i=1:x_size
            for j=1:y_size

                mhw_ts(i,j,isnan(squeeze(temp(i,j,:))))=nan;

                if sum(isnan(squeeze(temp(i,j,:))))~=size(temp,3)

                    maysum=zeros(size(temp,3),1);

                    maysum(squeeze(temp(i,j,:))>=squeeze(m90(i,j,indextocal)))=1;

                    trigger=0;
                    potential_event=[];

                    for n=1:size(maysum,1)
                        if trigger==0 && maysum(n)==1
                            start_here=n;
                            trigger=1;
                        elseif trigger==1 && maysum(n)==0
                            end_here=n-1;
                            trigger=0;
                            potential_event=[potential_event;[start_here end_here]];
                        elseif n==size(maysum,1) && trigger==1 && maysum(n)==1
                            trigger=0;
                            end_here=n;
                            potential_event=[potential_event;[start_here end_here]];
                        end
                    end

                    if ~isempty(potential_event)

                        potential_event=potential_event((potential_event(:,2)-potential_event(:,1)+1)>=vminDuration,:);

                        if ~isempty(potential_event)

                            gaps=(potential_event(2:end,1) - potential_event(1:(end-1),2) - 1);

                            while min(gaps)<=vmaxGap
                                %                                  gaps=(potential_event(2:end,1) - potential_event(1:(end-1),2) - 1);

                                potential_event(find(gaps<=vmaxGap),2)=potential_event(find(gaps<=vmaxGap)+1,2);
                                loc_should_del=(find(gaps<=vmaxGap)+1);
                                loc_should_del=loc_should_del(~ismember(loc_should_del,find(gaps<=vmaxGap)));
                                potential_event(loc_should_del,:)=[];
                                gaps=(potential_event(2:end,1) - potential_event(1:(end-1),2) - 1);
                            end


                            for le=1:size(potential_event,1)
                                event_here=potential_event(le,:);
%                                 endtime=ts(event_here(2));
%                                 starttime=ts(event_here(1));
                                mcl=squeeze(mclim(i,j,indextocal(event_here(1):event_here(2))));
                                mth=squeeze(m90(i,j,indextocal(event_here(1):event_here(2))));
                                mrow=squeeze(temp(i,j,event_here(1):event_here(2)));
                                manom=mrow-mcl;
                                mca=mth-mcl;
                                mhw_ts(i,j,event_here(1):event_here(2))=manom;
                                category_ts(i,j,event_here(1):event_here(2))=nanmax(floor(manom./mca));

                            end
                        end
                    end
                end
            end
        end

    case 'MCS'

        for i=1:x_size
            for j=1:y_size

                mhw_ts(i,j,isnan(squeeze(temp(i,j,:))))=nan;

                if sum(isnan(squeeze(temp(i,j,:))))~=size(temp,3)

                    maysum=zeros(size(temp,3),1);

                    maysum(squeeze(temp(i,j,:))<=squeeze(m90(i,j,indextocal)))=1;

                    trigger=0;
                    potential_event=[];

                    for n=1:size(maysum,1)
                        if trigger==0 && maysum(n)==1
                            start_here=n;
                            trigger=1;
                        elseif trigger==1 && maysum(n)==0
                            end_here=n-1;
                            trigger=0;
                            potential_event=[potential_event;[start_here end_here]];
                        elseif n==size(maysum,1) && trigger==1 && maysum(n)==1
                            trigger=0;
                            end_here=n;
                            potential_event=[potential_event;[start_here end_here]];
                        end
                    end

                    if ~isempty(potential_event)

                        potential_event=potential_event((potential_event(:,2)-potential_event(:,1)+1)>=vminDuration,:);

                        if ~isempty(potential_event)

                            gaps=(potential_event(2:end,1) - potential_event(1:(end-1),2) - 1);

                            while min(gaps)<=vmaxGap
                                %                                  gaps=(potential_event(2:end,1) - potential_event(1:(end-1),2) - 1);

                                potential_event(find(gaps<=vmaxGap),2)=potential_event(find(gaps<=vmaxGap)+1,2);
                                loc_should_del=(find(gaps<=vmaxGap)+1);
                                loc_should_del=loc_should_del(~ismember(loc_should_del,find(gaps<=vmaxGap)));
                                potential_event(loc_should_del,:)=[];
                                gaps=(potential_event(2:end,1) - potential_event(1:(end-1),2) - 1);
                            end

                            mhwstart=NaN(size(potential_event,1),1);
                            mhwend=NaN(size(potential_event,1),1);
                            mduration=NaN(size(potential_event,1),1);
                            mhwint_max=NaN(size(potential_event,1),1);
                            mhwint_mean=NaN(size(potential_event,1),1);
                            mhwint_var=NaN(size(potential_event,1),1);
                            mhwint_cum=NaN(size(potential_event,1),1);
                            mhwcategory=NaN(size(potential_event,1),1);

                            for le=1:size(potential_event,1)
                                event_here=potential_event(le,:);
                                endtime=ts(event_here(2));
                                starttime=ts(event_here(1));
                                mcl=squeeze(mclim(i,j,indextocal(event_here(1):event_here(2))));
                                mth=squeeze(m90(i,j,indextocal(event_here(1):event_here(2))));
                                mrow=squeeze(temp(i,j,event_here(1):event_here(2)));
                                manom=mrow-mcl;
                                mca=mth-mcl;
                                mhw_ts(i,j,event_here(1):event_here(2))=manom;

                                [maxanom,~]=nanmin(squeeze(manom));

                                mhwint_max(le)=...
                                    maxanom;
                                mhwint_mean(le)=...
                                    mean(manom);
                                mhwint_var(le)=...
                                    std(manom);
                                mhwint_cum(le)=...
                                    sum(manom);
                                mhwstart(le)=starttime;
                                mhwend(le)=endtime;
                                mduration(le)=event_here(2)-event_here(1)+1;
                                mhwcategory(le)=nanmax(floor(manom./mca));
                                %category_ts(i,j,event_here(1):event_here(2))=nanmax(floor(manom./mca));
                            end


                        end
                    end
                end
            end
        end
end

%category_ts(category_ts>4)=4;
    %'variablenames',{'mhw_onset','mhw_end','mhw_dur','int_max','int_mean','int_var','int_cum','xloc','yloc','category'});

function p=percentile(data,thre)
if nansum(isnan(data))~=length(data)
    data=data(~isnan(data));
    pos=1+(length(data)-1)*thre;
    p=interp1((1:length(data))',sort(data(:)),pos);
else
    p=nan;
end
