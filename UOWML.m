function [ResultAll,time] = UOWML(X,Y,J,G,para)
%X:d*T Y,G:q*T Y,G:{1,-1}
    start = tic;[d,T] = size(X);q = size(Y,1);
    para.pos_num = max(round(0.05*T*para.c/q),para.pos_num); 
    para.neg_num = max(round(para.pos_num/para.ratio),para.neg_num);
    para.Suv_size =  round(0.05*T/(1-para.mr));
    para.Semi_size = round(0.05*T);
   
    dist = constructW(X',para);
    dist(isinf(dist)) = 0;
    dist(isnan(dist)) = 0; 
    
    num = para.num;
    Cnt = zeros(1,T); DisIdx = cell(q,2);
    BuffIdx = []; SemiIdx = []; ZeroIdx = [];
    H_t = zeros(q,d); W_t = zeros(q,d);
    
    for t = 1:T  
        X = sparse(X);
        xt = X(:,t); yt = Y(:,t); NZ_idx = find(xt~=0);    
        Outputs(:,t) = W_t(:,NZ_idx)*xt(NZ_idx);
        
        Grad = CalcGrad(xt,yt,t,X,Y,J,[BuffIdx SemiIdx],W_t,para,dist);
        H_t(:,NZ_idx) = H_t(:,NZ_idx) + Grad(:,NZ_idx); 
        W_t = - 1/sqrt(t)*H_t;
        [Cnt,ZeroIdx,DisIdx,BuffIdx,SemiIdx] = UpdateWindow(yt,t,Y,Cnt,ZeroIdx,DisIdx,BuffIdx,SemiIdx,para);
    end
    
    G(G==-1) = 0;
    Outputs = Outputs(:,num+1:end);
    [~,yt_hat] = find_k_max_each_column(Outputs, round(para.c));
  
    ResultAll = EvaluationAll(yt_hat,Outputs,G(:,num+1:end));
    time = toc(start);
end

function Grad = CalcGrad(xt,yt,t,X,Y,J,BuffIdx,W,para,dist)
    %p_t,disp_t:1*q xt:d*1 W_t:(q+1)*d
    [q,d] = size(W); 
    k = para.k; alpha = para.alpha; beta = para.beta; gamma = para.gamma;
    Grad = zeros(q,d); n = length(BuffIdx); 
    Jt = J(:,t);t1 = 0;t2 = 0;t3 = 0;
    if t > para.num && beta > 0 
        realIdx = intersect(find(dist(t,:)~=0),BuffIdx);
        for i = 1:length(realIdx)%
            try
            s_ti = dist(t,realIdx(i)); xi = X(:,realIdx(i)); yi = Y(:,realIdx(i));
            A = sparse(eye(q)-diag(J(:,realIdx(i))));
            t1 = t1 + beta*s_ti; 
            t2 = t2 + beta*s_ti*A*W*(xi*xi'-xi*xt'-xt*xi');
            t3 = t3 + beta*s_ti*yi;
            catch ME
                disp(t);
            end
        end
    end
    a = sum(double(yt==1));b = sum(double(yt==-1));
    Itp = yt;Itn = yt;Itp(yt==-1)=0;Itn(yt==1)=0;Itn(yt==-1)=1;
    B =  a*Itn - b*Itp;
    Grad = (diag(Jt)+ t1*eye(q))*W*xt*xt'+ t2 + gamma*W + (alpha*B - t3 - yt)*xt';
    if sum(sum(isnan(Grad)))>0
        disp(t);
    end
end

function [Cnt,ZeroIdx,DisIdx,BuffIdx,SemiIdx] = UpdateWindow(yt,t,Y,Cnt,ZeroIdx,DisIdx,BuffIdx,SemiIdx,para)
    pos_num = para.pos_num;neg_num = para.neg_num;
    Semi_size = para.Semi_size;
    Suv_size = para.Suv_size;
    q = size(Y,1);
    if all(yt==0)
        SemiIdx = [SemiIdx t];
        if length(SemiIdx) > Semi_size
            SemiIdx = SemiIdx(end-Semi_size+1:end);
        end
        return;
    end
    BuffIdx = [BuffIdx t]; 
    for j = 1:length(yt)
        if yt(j) == 1
            DisIdx{j,1} = [DisIdx{j,1} t];
            Cnt(t) = Cnt(t) + 1;
            try
            if length(DisIdx{j,1}) == pos_num + 1
                Cnt(DisIdx{j,1}(1)) = Cnt(DisIdx{j,1}(1)) - 1;
                if Cnt(DisIdx{j,1}(1)) == 0
                    ZeroIdx = [ZeroIdx DisIdx{j,1}(1)];      
                end
                DisIdx{j,1}(1) = [];
            end
            catch ME
                disp(j);
            end
        elseif yt(j) == -1
            DisIdx{j,2} = [DisIdx{j,2} t];%neg_window update
            Cnt(t) = Cnt(t) + 1;
            try
            if length(DisIdx{j,2}) == neg_num + 1
                Cnt(DisIdx{j,2}(1)) = Cnt(DisIdx{j,2}(1)) - 1;
                if Cnt(DisIdx{j,2}(1)) == 0
                    ZeroIdx = [ZeroIdx DisIdx{j,2}(1)];             
                end
                DisIdx{j,2}(1) = [];
            end
            catch ME
                disp(j);
            end         
        end
    end
     if length(BuffIdx) > Suv_size
         if ~isempty(ZeroIdx)
             BuffIdx(BuffIdx==ZeroIdx(1)) = [];
             ZeroIdx(1) = [];
         else
             delIdx = BuffIdx(1);
             yd = Y(:,delIdx);
             for j = 1:q
                 if yd == 1
                     DisIdx{j,1}(DisIdx{j,1}==delIdx)=[];
                 elseif yd == -1
                     DisIdx{j,2}(DisIdx{j,2}==delIdx)=[];                       
                 end
             end
             Cnt(delIdx) = 0;
             BuffIdx(1) = [];
         end
     end
end


