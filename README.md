<!DOCTYPE html>
<html>
  <head>
  </head>
  <body>
      <h1> A New Level Set Technique for Improved Dirichlet Eigenvalue Minimizers </h1>
      <h2> Overview </h2>
      <p>  
      The programs provided in this work are designed to produce computational minimzers for the Dirichlet eigenvalue problem under a volume constraint (|Ω|=1). 
      To store information on regions, the evolution algorithm utilizes a custom level set prcoedure with a level set function mroe natural to the geometry of the problem. Optimization is then performed using a regularized objectve function that provides resilience in the face of non-simple eigenvalues. Auxillary algorithms are also implemented to find optimal disjoint unions of minimizers. To reproduce the results in part or in full, consult the instructions at the bottom of this page.
      </p>
      <h2> User Guide </h2>
      <h4> Candidate</h4>
      <p>
        This is the most important class from the perspective of an end-user interested in analyzing the results. It contains several convenient functions 
        that simplify the inquiry process. The following is a summary of the main functions intended for direct use.
        More detailed information and source code are available in the file itself.  
        <table>
          <tr>
            <th>Function</th>
            <th>Use</th>
          </tr>
          <tr>
            <td>saveFor</td>
            <td>Saves the given Candidate object as a minimzer for the kth eigenvalue. Optionally provide the output file name.</td>
          </tr>
          <tr>
            <td>view</td>
            <td>Plots the kth minimzer and provides relevant information. Optionally include a specific file to view.</td>
          </tr>
          <tr>
            <td>condense</td>
            <td>Selects a primary minimizer out of Candidates in the folder for the kth eigenvalue.</td>
          </tr>
          <tr>
            <td>clean</td>
            <td>Deletes all but the primary Candidate in the folder for the kth eigenvalue.</td>
          </tr>
          <tr>
            <td>disjointOptimize</td>
            <td>
              Creates and saves a Candidate minimzer for the kth eigenvalue which is the optimal disjoint union 
              of previous minimzers for the minimization of the kth eigenvalue. For best results, primary Candidates should be populated for all
              previous minimizers before running for the kth eigenvalue.
            </td>
          </tr>
          <tr>
            <td>refine</td>
            <td>Starts the evolution process for the kth eigenvalue (with optionally a specific p-parameterization) using its current primary minmizer as initial geometry.</td>
          </tr>
          <tr>
            <td>startFrom</td>
            <td>
              Starts the evolution process for the kth eigenvalue (with optionally a specific p-parameterization) using another minimizer as its initial geometry. 
            </td>
          </tr>
          <tr>
            <td>startFromImg</td>
            <td>
              Starts the evolution process for the kth eigenvalue using an input image as initial geometry. 
              This image must grayscaled and use black (0) as the interior of the region.
              This function allows users to draw their own regions and thereby easily test hypotheses.
            </td>
          </tr>
          <tr>
            <td>plotZeroSet</td>
            <td>
              Plots the zero sets of the eigenfunctions for the primary cantidate minimizer of a (k,p) pair. 
            </td>
          </tr>
          <tr>
            <td>plotCoeffecients</td>
            <td>
              Creates plots showing how the eigenfunction weights in the derivative of the p-parmaterized function behave across minimizers for a given range of p for all selections of k. Note that these minimizers must be computed first using the steps detailed below. 
            </td>
          </tr>
          <tr>
            <td>etc.</td>
            <td>
              There are more functions in this class that enable further algorithms and tests, but they are not expected to be of importance to the end-user. 
            </td>
          </tr>
        </table>
      </p>
      <h4>LSFEvolutionDriver</h4>
      <p>
        The driver serves as the launchad from where the user may execute arbitrary jobs. 
        The evolution process and program architecture have been designed to promote parallelization of tasks and thus reduce execution time.
      </p>
      <h4> LaplaceLSF</h4>
      <p>
        This class contains all of the internal code for the dynamic level set used in the evolution process. 
        Instead of the traditional signed distance function, this level set is based on the solution to  ∆u = 1 
        on the region of interest with Dirichlet boundary conditions.
      </p>
      <h4> LaplaceLSFEvolution </h4>
      <p>
        This class is the runtime for the evolution process. Input parameters determine whether the runtime is for 
        manual iteration and closely observing results, or for batch processing of candidates.
      </p>
      <h4> Remaining Files </h4>
      <p>
        The remaining files are either helper functions that are not directly associated with a specific algorithm or vestigial files from early experimentation. The latter remain in the repository for educational and archival purposes. 
      </p>
        <h2>Steps to Reproduce Results</h2>
    <p>
      To start, download and unzip the repository.
      <h3> Short Demo </h3>
      For a quick visualization of an evolution process, set Hmax=.06 in defaultGenMesh() in LaplaceLSFEvolution.m. This will make each iteration run quickly enough to watch in real-time. Then, to start the evolution, run Cantidate.startFrom(2,Cantidate.load(1),[],10,150). This command will visualize, 10 iterations at a time, how a disk (which is the known minimizer of eigenvalue k=1) deforms into a union of identical disks (the known minimizer of eigenvalue k=2). Changing the arguments will let you view any other evolution process as well. Each arugment is defined within the code.
      <br> 
      <br>
      Any time an evolution process ends, the computed region is stored based on what the target objective function was (dependent on (k,p)). Running the Cantidate.condense() function on a (k,p) pair will sort through these saved regions and select the optimal one as the "primary" object. This is the region that will be used by default if one then runs Cantidate.view(), Cantidate.load(), etc on a (k,p) pair.
      <h3> Full Replication </h3>
      If one wishes to compute many minimizers at once, the "LSFEvolutionDriver.m" script is the typical entry point. It features fragments of scripts used to minimizers in parallel, of course without visualization. In order to compute minimizers to the volume constrained Dirichlet eigenvalues using this script, set
      <ul>
        <li>kRange to the list of desired inidices, e.g. kRange = 3:30. Note that since k=1:2 are known analytically, their minimizers are already stored.</li>
        <li>pRange to the number of attempts to try with a random perturbation of a disk</li>
      </ul>
      Then, run the script. If the program seems to be taking too much time to run, increase the Hmax value within the defaultGenMesh() function in LaplaceLSFEvolution.m. Once the script finishes, initial approxomations to the minimizers will have been saved. These can be further refined by using either 
    <ul>
      <li>the refineRange() function for preset parameters and status updates</li>
      <li>the Cantidate.refine() function for direct control over parameters</li>
    </ul>
    Be warned that using refineRange() with the inbuilt values is effective, but may take several hours to complete. The results for this paper were computed on a laptop with a Ryzen 7 5800H CPU and 16GB of RAM. Increasing the mesh sizes listed in the function will reduce this time, but may not produce the same quality of results.
    <br>
    <br>
    For computing minimizers to the p-parameterized objective function, the process is similar. Still within the "LSFEvolutionDriver.m" script,
    <ul>
      <li>use (k,[],p) as arguments instead of just (k) to the LaplaceLSFEvolution constructor in the main loop  </li>
      <li>set pRange to the desired p values, e.g. pRange = [1:60,80:20:1000,1050:50:3000,3100:100:10000] </li>
    </ul>
    Then, run the script. Refinement can procede similarly to before, but p must be provided as an additional argument where applicable.
    <br>
    <br>
    Guiding comments have been placed in the scripts to make this process more clear.
    </p>
  </body>
</html>

