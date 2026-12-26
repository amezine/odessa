function net = dream7_constructor(Incidence)

% MATRIX TRANSFORMATION
M = size(Incidence,1);
N = size(Incidence,2);

if size(Incidence,3) == 1
    G = (Incidence > 0 | isnan(Incidence));
    H = (Incidence < 0 | isnan(Incidence));
    A.activation = spalloc(M,N,nnz(G));
    A.inhibition = spalloc(M,N,nnz(H));
    A.activation(Incidence > 0) = Incidence(Incidence > 0);
    A.activation(isnan(Incidence)) = 1;
    A.inhibition(Incidence < 0) = Incidence(Incidence < 0);
    A.inhibition(isnan(Incidence)) = -1;    
else
    A.activation = (Incidence(:,:,1) > 0 | isnan(Incidence(:,:,1)));
    A.inhibition = (Incidence(:,:,2) > 0 | isnan(Incidence(:,:,2)));
end

% NODE CREATION
protein = Protein('p',M);

% INTERACTION
ki    = Parameter('ki',A.inhibition);
hi    = Parameter('hi',A.inhibition);
ka    = Parameter('ka',A.activation);
ha    = Parameter('ha',A.activation);

gamma = Parameter('gamma',A.activation);

[protein.inhibition] = deal(1);
[protein.activation] = deal(0);
[iI,jI] = find(A.inhibition);
[iA,jA] = find(A.activation);

% ACTIVATION
protein(1).activation = Plus(Parameter('gamma_1'),77.92202481922,0.86101287,protein(1).activation,50);
for i = 1:length(jA)
    protein(jA(i)).activation = Plus(gamma(i),ka(i),ha(i),protein(jA(i)).activation,protein(iA(i)));
end

% INHIBITION
for i = 1:length(jI)
    protein(jI(i)).inhibition = Minus(ki(i),hi(i),protein(jI(i)).inhibition,protein(iI(i)));
    if (~any(jA == unique(jI(i))))
        protein(jI(i)).inhibition = Parameter(['gamma_' num2str(jI(i))]) * protein(jI(i)).inhibition;
    end
end

% REACTION
k     = Parameter('k',M);

for i = 1:M
    if protein(i).activation == 0
        protein(i).synthesis = Synthesis(1,protein(i).inhibition);
    else
        protein(i).synthesis = Synthesis(protein(i).activation,protein(i).inhibition);
    end
    protein(i).degradation = degradation(k(i),protein(i));
    if ~ismember(i,[jA;jI])
        protein(i).synthesis = Parameter(['gamma_' num2str(i)]) * protein(i).synthesis;
    end
end

% Particular Case
% protein(5).synthesis = Parameter('basal_6') + Parameter('gamma_5') + protein(5).synthesis;
if length(protein) > 2
protein(5).synthesis = Parameter('gamma_5') + protein(5).synthesis;
protein(11).synthesis =  Parameter('basal_11') + protein(11).synthesis;
protein(7).synthesis = Parameter('gamma_7') * protein(11).synthesis;
kpt = Parameter('kpt');
protein(3).synthesis = protein(3).synthesis - kpt * protein(3);
protein(4).synthesis = protein(4).synthesis + kpt * protein(3);
end

% NETWORK CONSTRUCTION
net.(class(protein)) = protein;

function result = Plus(gamma,kd,n,activation,p)
result = activation + gamma * (mpower(p,n) / (mpower(kd,n) + mpower(p,n)));

function result = Minus(kd,n,inhibition,p)
result = inhibition * (mpower(kd,n) / (mpower(kd,n) + mpower(p,n)));

function result = degradation(k,x)
result = k * x;

function result = Synthesis(activation,inhibition)
result = activation * inhibition;
