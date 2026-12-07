function [modelparameter] = InitPara(name)

    modelparameter.alpha = 2^-4;
    modelparameter.beta = 2^-1;
    modelparameter.gamma = 0;
    modelparameter.k = 20;
    modelparameter.ratio = 2/3;
    modelparameter.thr = -0.2;
    modelparameter.c = 2.88;
    modelparameter.pos_num = 4;
    modelparameter.neg_num = 6;
    modelparameter.num = 200;
    modelparameter.mr = 0.5;
    modelparameter.sr = 0.5;
    modelparameter.flag = 'r';%{'r','c'}  
    modelparameter.NeighborMode = 'KNN';
    modelparameter.WeightMode = 'HeatKernel'; 
 
   
    if nargin > 0
        switch name
            case 'science'
                 modelparameter.c = 1.45;
            case 'arts'
                 modelparameter.c = 1.46;
            case 'recreation'
                 modelparameter.c = 1.42;
            case 'enron' 
                 modelparameter.c = 3.38;
            case 'medical' 
                 modelparameter.c = 1.25;       
            case 'social' 
                 modelparameter.c = 1.28;
            case 'rcv1subset5_top944' 
                 modelparameter.c = 2.88;
            case 'rcv1subset1_top944' 
                 modelparameter.c = 2.88;
            case 'music_emotion' 
                 modelparameter.c = 2.42;
            case 'music_style' 
                 modelparameter.c = 1.44;
            case 'mirflickr'
                 modelparameter.c = 1.77;
            case 'mediamill'
                 modelparameter.c = 4.38;
            case 'languagelog'
                 modelparameter.c = 1.18;
            case 'health'
                 modelparameter.c = 1.66;   
            case 'education'
                 modelparameter.c = 1.46;
            case 'corel16k001'
                 modelparameter.c = 1.18;
            case 'core15k'
                 modelparameter.c = 3.52;
            case 'bibtex'
                 modelparameter.c = 2.40;
            case 'tmc2007'
                 modelparameter.c = 2.22;
            case 'imdb' 
                 modelparameter.c = 2.00;
            case 'bookmarks' 
                 modelparameter.c = 2.03;
            case 'eurlex-sm' 
                 modelparameter.c = 2.21;
            otherwise
                 modelparameter.c = 1.46;
        end
    end
end

