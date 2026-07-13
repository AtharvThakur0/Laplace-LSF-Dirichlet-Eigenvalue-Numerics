% clutter deletion
close all;

% Grid Size for Initial Geometry
n = 512;

% Setting up meshgrid so that we can use an 
% expression to generate the initial geometry
[X,Y] = meshgrid(1:n);
X = (X - n/2)*(2/n);
Y = (n/2 - Y) * (2/n);

% Disjoint union of disks, if you want to test them as a starting point.
% Or, just use Cantidate.startFrom(2, ...)
% A = min(cat(3,[sqrt((X-.3).^2 + (Y-.3).^2) - .32],[sqrt((X+.3).^2 + (Y+.3).^2) - .32]),[],3);
% A = X.^2+Y.^2 - 1/pi;

% hyperparameters, change as you see fit
displayMeshPer = Inf;
maxIterations = 150;
oscillationFrequencyRange = 1:3;

% If target is kth eigenvalue, these are mere loop indiices
% If target is p-parameterized objective function, these are the selections of p
pRange = [1:2];

% Below is the pRange used to generate the graphs featured in the paper
% the spacing between each selection of p gets wider as p increases
% because the observed impact of increases in p diminish as p -> \Infty 
% pRange = [1:60,80:20:1000,1050:50:3000,3100:100:10000];


% Which eigenvalue indicies to find minimizers for 
kRange = [3:20];


parfor i=1:(numel(kRange))
    k = kRange(i);
    for j = 1:numel(pRange)
        p = pRange(j);
        
        disp(append("On k=",num2str(k), ", p=",num2str(p)));
        
        
        % Below are sample spot refinement blocks left in as an example. 
        % You can modify and reuse them as you see fit to perform similar refinement.
        % Always use the attempt() wrapper to prevent errors from crashing the
        % parallel for loop.
        %{
        attempt(@() Cantidate.startFrom(k,Cantidate.load(k),p,Inf,15));
    
        if ((p <= 40 || p == 60) && k~=17)
            attempt(@() Cantidate.refine(k,p,Inf,5,.3,false,.005));
        end
        continue;
        
        
        c =Cantidate.load(k);
        if (c.Eigenvalues(k) - c.Eigenvalues(k-1) > .001)
            attempt(@() Cantidate.refine(k,[],Inf,40,.5,.0125,.2,5));
            % attempt(@() Cantidate.startFrom(k,Cantidate.load(k-1),[],Inf,70))
            continue
        end
        %}
        
        
        % random selection, in case you want to just let it run
        % k = eigenvalueRange(randperm(numel(eigenvalueRange),1));
        
        % create perturbation of a disk
        w = oscillationFrequencyRange(randperm(numel(oscillationFrequencyRange),1));
        r0 = rand() * (sqrt(1/pi)-1/2) + 1/2;
        a = sqrt(2/pi - 2*r0^2);
    
        A = X.^2 + Y.^2 - (r0+a*sin(w*atan2(Y,X))).^2;
        
        
        % Pick one of the two constructors below depending on if you are interested in
        % minimizing the p-norm of eigenvalues 1:k, 
        % or the kth eigenvalue itself

        % runtime = LaplaceLSFEvolution(k,[],p);
        runtime = LaplaceLSFEvolution(k);
    
        
        runtime.setGeometryViaLSFMatrix(A);    
    
    
        try
            runtime.start(displayMeshPer, maxIterations, c);
        catch E
            disp(E);
        end
    
        runtime.delete();
        
    end
end

for i=1:numel(kRange)
    k = kRange(i);
    Cantidate.condense(k);
    Cantidate.clean(k);
    Cantidate.disjointOptimize(k);
    parfor j = 1:numel(pRange)
        p = pRange(j);
        % Cantidate.disjointOptimizePNorm(k,p);
        Cantidate.condense(k,Cantidate.getPRoot(p));
        Cantidate.clean(k,Cantidate.getPRoot(p));
        Cantidate.disjointOptimize(k);
    end
end


function refineRange(kRange)
    parfor j=1:numel(kRange)
    
        % Try the below parameters first. 
        % The uncommented lines can be used after on more powerful machines

        % meshSizes = [.01,.008,.0075,.006,.005,.006,.0075,.008,.009];
        % alphaMults = [.25,.2,.2,.15,.1,.1,.1,.1,.1];
        % iterCount = zeros(1,numel(meshSizes)) + 10;

        meshSizes = [.0025,.004,.005];
        alphaMults = [.25,.25,.25];
        iterCount = [10,5,5];
        k = kRange(j);
        coriginal = Cantidate.load(k);
        for i=1:numel(meshSizes)
            disp(append("On k=",num2str(k),", hmax=",num2str(meshSizes(i))));
            c =Cantidate.load(k);
            iters = iterCount(i);
            attempt(@() Cantidate.refine(k,[],Inf,iters,alphaMults(i),false,meshSizes(i),[],[],2*10^3));
            c2 = Cantidate.load(k);
            disp("Eigenvalue delta");
            disp(c2.Eigenvalues(1:k) - c.Eigenvalues(1:k));
            disp("J delta");
            disp(c2.J - c.J);
        end
        disp("Net delta for ");
        disp(num2str(k));
        cend = Cantidate.load(k);
        disp("Eigenvalues delta:");
        disp(cend.Eigenvalues(1:k) - coriginal.Eigenvalues(1:k));
        disp("J delta");
        disp(cend.J - coriginal.J);
    end
end
