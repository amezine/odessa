function net = dream6_constructor2(Incidence)

[M,N] = size(Incidence);
assert(M == N,'Odessa:hill','The constructor need a squared matrix as argument')

A = Incidence > 0 | isnan(Incidence);
I = Incidence < 0 | isnan(Incidence);
A(A) = Incidence(A);
I(I) = Incidence(I);

% Node creation
mrna    = MRna(...
    'r',M,...
    'description','Messenger RNA Concentration',...
    'inhibition',Ones(M,1,'Function'),...
    'activation',Zeros(M,1,'Function'),...
    'reaction',Zeros(M,1,'Reaction'));
protein = Protein(...
    'p',M,...
    'description','Protein Concentration',...
    'reaction',Zeros(M,1));

% Interaction
gamma = Parameter('gamma',M,'description','Promotor Strengh');
ki    = Parameter('ki'   ,I,'description','Disociation Constant of an Inhibition');
ni    = Parameter('ni'   ,I,'description','Hill Coefficient of an Inhibition');
ka    = Parameter('ka'   ,A,'description','Disociation Constant of an Activation');
na    = Parameter('na'   ,A,'description','Hill Coefficient of an Activation');
rho   = Parameter('rho'  ,M,'description','Repressor Strengh');
k     = Parameter('k'      ,'description','Protein Degradation Rate');

[iI,jI] = find(I);
[iA,jA] = find(A);

% Activation
activator = [mrna(jA).activation];
activated = protein(iA);
for i = 1:length(jA)
    activate(ka(i),na(i),activator(i),activated(i));
end

% Inhibition
inhibitor = [mrna(jI).inhibition];
inhibited = protein(iI);
for i = 1:length(jI)
    inhibate(ki(i),ni(i),inhibitor(i),inhibited(i));
end

% Reaction
ko = Input('ko',M,'value',0,'min',0,'max',1);
kd = Input('kd',M,'value',0,'min',0,'max',1);
oe = Input('oe',M,'value',0,'min',0,'max',1);

for i = 1:M
    if strcmp(mrna(i).activation,'0')
        mrna(i).addReaction((1-ko(i))*transcription(gamma(i),1,mrna(i).inhibition),'name','synthesis');
    else
        mrna(i).addReaction((1-ko(i))*transcription(gamma(i),mrna(i).activation,mrna(i).inhibition),'name','synthesis');
    end
    mrna(i).addReaction(-(1+kd(i)) * mrna(i),'name','degradation');
    protein(i).addReaction((1+oe(i)) * (1-ko(i))*translation(rho(i),mrna(i)),'name','synthesis');
    protein(i).addReaction(degradation(k,protein(i)),'name','degradation');
end

% NETWORK CONSTRUCTION
net.(class(mrna)) = mrna;
net.(class(protein)) = protein;

function activate(kd,n,activation,p)
temp1 = p^n;
temp2 = kd^n;
temp2 + temp1;
temp1 / temp2;
activation + temp1;
delete([temp1 temp2]);

function inhibate(kd,n,inhibition,p)
temp1 = kd^n;
temp2 = p^n;
temp2 + temp1;
temp1 / temp2;
inhibition * temp1;
delete([temp1 temp2]);

function result = degradation(k,x)
result = -k * x;

function result = translation(rho,p)
result = rho * p;

function result = transcription(gamma,activation,inhibition)
result = gamma * activation * inhibition;
