function net = hill(Incidence)
% HILL Construct differential equation from an incidence matrix

[M,N] = size(Incidence);
assert(M == N,'Odessa:hill','The matrix must be square')

A = Incidence > 0 | isnan(Incidence);
I = Incidence < 0 | isnan(Incidence);
A(A) = Incidence(A);
I(I) = Incidence(I);

% Node creation
mrna    = MRna('r',M ,...
    'description' ,'Messenger RNA Concentration',...
    'inhibition'  ,Ones(M,1,'Function')         ,...
    'activation'  ,Zeros(M,1,'Function')        ,...
    'reaction'    ,Zeros(M,1,'Reaction'));

protein = Protein('p',M,...
    'description'    ,'Protein Concentration'   ,...
    'reaction'       ,Zeros(M,1));

% Parameter Definition 
gamma = Parameter('gamma',A,'description','Promotor Strengh');
ki    = Parameter('ki'   ,I,'description','Disociation Constant of an Inhibition');
ni    = Parameter('ni'   ,I,'description','Hill Coefficient of an Inhibition');
ka    = Parameter('ka'   ,A,'description','Disociation Constant of an Activation');
na    = Parameter('na'   ,A,'description','Hill Coefficient of an Activation');
rho   = Parameter('rho'  ,M,'description','Repressor Strengh');
basal = Parameter('basal',M);
kr    = Parameter('kr'   ,M,'description','MRna Degradation Rate');
kp    = Parameter('kp'   ,M,'description','Protein Degradation Rate');

[iI,jI] = find(I);
[iA,jA] = find(A);

% Activation
activator = [mrna(jA).activation];
activated = protein(iA);
for i = 1:length(jA)
    activate(ka(i),gamma(i),na(i),activator(i),activated(i));
end

% INHIBITION
inhibitor = [mrna(jI).inhibition];
inhibited = protein(iI);
for i = 1:length(jI)
    inhibate(ki(i),ni(i),inhibitor(i),inhibited(i));
end

for i = 1:M
    mrna(i).addReaction(transcription(basal(i),mrna(i).activation,mrna(i).inhibition),'name','synthesis');
    mrna(i).addReaction(degradation(kr(i),mrna(i)),'name','degradation');
    protein(i).addReaction(translation(rho(i),mrna(i)),'name','synthesis');
    protein(i).addReaction(degradation(kp(i),protein(i)),'name','degradation');
end

% NETWORK CONSTRUCTION
net.(class(mrna)) = mrna;
net.(class(protein)) = protein;


function activate(kd,gamma,n,activation,p)
temp1 = p^n;
temp2 = kd^n;
temp2 + temp1;
temp1 / temp2;
temp1 * gamma;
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

function result = transcription(basal,activation,inhibition)
result = (basal + activation) * inhibition;
