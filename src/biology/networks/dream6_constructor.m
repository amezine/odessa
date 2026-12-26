function net = dream6_constructor(Incidence)

[M,N] = size(Incidence);
assert(M == N,'Odessa:dream6_constructor','The constructor need a squared matrix as argument')

A = Incidence > 0 | isnan(Incidence);
I = Incidence < 0 | isnan(Incidence);
A(A) = Incidence(A);
I(I) = Incidence(I);

% NODE CREATION
mrna    = MRna(...
    'r',M,...
    'inhibition' ,Ones([M 1],'Function'),...
    'activation' ,Zeros([M 1],'Function'),...
    'reaction'   ,Zeros([M 1],'Reaction'));
protein = Protein(...
    'p',M,...
    'description','Protein Concentration',...
    'reaction',Zeros([M 1],'Reaction'));

% INTERACTION
gamma = Parameter('gamma',M,'description','Promotor Strengh');
ki    = Parameter('ki'   ,I,'description','Disociation Constant of an Inhibition');
ni    = Parameter('ni'   ,I,'description','Hill Coefficient of an Inhibition');
ka    = Parameter('ka'   ,A,'description','Disociation Constant of an Activation');
na    = Parameter('na'   ,A,'description','Hill Coefficient of an Activation');
rho   = Parameter('rho'  ,M,'description','Repressor Strengh');
k     = Parameter('k'      ,'description','Protein Degradation Rate');

[iI,jI] = find(I);
[iA,jA] = find(A);

% ACTIVATION
activated = [mrna(jA).activation];
activator = protein(iA);
for i = 1:length(jA)
    activate(ka(i),na(i),activated(i),activator(i));
end

% INHIBITION
inhibited = [mrna(jI).inhibition];
inhibitor = protein(iI);
for i = 1:length(jI)
    inhibate(ki(i),ni(i),inhibited(i),inhibitor(i));
end

for i = 1:M
    if strcmp(mrna(i).activation,'0')
        mrna(i).addReaction(transcription(gamma(i),1,mrna(i).inhibition),'name','synthesis');
    else
        mrna(i).addReaction(transcription(gamma(i),mrna(i).activation,mrna(i).inhibition),'name','synthesis');
    end
    mrna(i).addReaction(-mrna(i),'name','degradation');
    protein(i).addReaction(translation(rho(i),mrna(i)),'name','synthesis');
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
