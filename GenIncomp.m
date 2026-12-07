function [J] = GenIncomp(train_target,para)
% sr:the ratio of unsupervised examples
% mr:the ratio of missing label entries for supervised examples
     mr = para.mr;sr = para.sr;flag = para.flag;rng(0);
     J = ones(size(train_target));
     [q,n] = size(train_target);
     if sr > 0
         pi = randperm(n);
         pi = pi(1:floor(sr*n));
         J(:,pi) = 0;    
     end
     train_target = J.*train_target;
     if mr > 0 
         if flag == 'c'
             for i=1:q
                 y = train_target(i,:);
                 pos = find(y==1);
                 neg = find(y~=1);
                 pi = randperm(length(pos));
                 pi = pi(1:floor(mr*length(pos)));
                 J(i,pos(pi)) = 0;
                 ni = randperm(length(neg));
                 ni = ni(1:floor(mr*length(neg)));
                 J(i,neg(ni)) = 0;
             end
         else
            [J2]= getIncompleteTarget(train_target, mr, 0); 
            J = J.*J2;
         end
     end
end


function [J]= getIncompleteTarget(target, percent, bQuiet)
% delete the elements by the given percent
% percent: 10%, 20%, 30%, 40%, 50%
target = target';
obsTarget_index = ones(size(target));

totoalNumP = sum(sum(target == 1));
totoalNumN = sum(sum(target == -1));
totoalNum = totoalNumP + totoalNumN;
totoaldeleteNumP = 0;totoaldeleteNumN = 0;
realpercentP = 0;realpercentN = 0;
[N,~] = size(target);
realpercent = 0;
maxIteration = 50;
factor = 2;
count=0;
while realpercentP < percent || realpercentN < percent
    if maxIteration == 0
        factor = 1;
        maxIteration = 10;
        if count==1
            break;
        end
        count = count+1;
    else
        maxIteration = maxIteration - 1;
    end
    for i=1:N
        index_p = find(target(i,:)==1);index_n = find(target(i,:)==-1);
        if realpercentP < percent
            if length(index_p) >= factor % can be set to be 1 if the real missing rate can not reach the pre-set value
                deleteNum = round(1 + rand*(length(index_p)-1));
                totoaldeleteNumP = totoaldeleteNumP + deleteNum;
                realpercentP = totoaldeleteNumP/totoalNumP;
                if deleteNum > 0
                    index = index_p(randperm(length(index_p)));
                    target(i,index(1:deleteNum)) = 0;
                    obsTarget_index(i,index(1:deleteNum))=0;
                end
            end
       
        elseif realpercentN < percent
            if length(index_n) >= factor % can be set to be 1 if the real missing rate can not reach the pre-set value
                deleteNum = round(1 + rand*(length(index_n)-1));
                totoaldeleteNumN = totoaldeleteNumN + deleteNum;
                realpercentN = totoaldeleteNumN/totoalNumN;
                if realpercentP >= percent && realpercentN >= percent
                    break;
                end
                if deleteNum > 0
                    index = index_n(randperm(length(index_n)));
                    target(i,index(1:deleteNum)) = 0;
                    obsTarget_index(i,index(1:deleteNum))=0;
                end
            end
        else
            break;
        end
    end
end

if bQuiet == 0
    fprintf('\n  Totoal Number of Labeled Entities : %d\n ',totoalNum);  
    fprintf('Number of Deleted positive Labeled Entities : %d\n ',totoaldeleteNumP);
    fprintf('Number of Deleted negative Labeled Entities : %d\n ',totoaldeleteNumN); 
    fprintf('        Given percent/Real positive, negative percent : %.2f / %.4f / %.4f\n', percent,totoaldeleteNumP/totoalNumP,totoaldeleteNumN/totoalNumN);  
end
J = obsTarget_index';
end