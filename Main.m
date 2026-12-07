clear;clc;

%%%%%%load the data%%%%%%
name = 'enron'; 
load ([name '.mat']);
if exist('train_data','var')==1
    X=[train_data;test_data]';
    G=[train_target,test_target];
    clear train_data test_data train_target test_target
end
if exist('dataset','var')==1
    X=dataset';
    G=class;
    clear dataset class
end  
if exist('data','var')==1
    X=data';
    G=target;
    clear data target
end  

%%%%%%data preprocessing%%%%%%
G(G==0) = -1;
X     = double(X);
temp_data = X; 
num_data = size(X,2);
temp_data = temp_data./repmat(sqrt(sum(temp_data.^2,1)),size(temp_data,1),1);
X = temp_data;X(isnan(X))=0;X(isinf(X))=0;
G(:,sum(X)==0)=[]; X(:,sum(X)==0)=[];

%%%%%%weak label generation%%%%%%
para = InitPara(name);
[J] = GenIncomp(G,para);
Y = G.*J;

%%%%%%model training and testing%%%%%%
[Result,Time] = UOWML(X,Y,J,G,para);





