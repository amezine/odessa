function setup_octave()
% SETUP_OCTAVE Add the standalone Octave scripts and extern/ekfukf to the path.

here = fileparts(mfilename('fullpath'));
repo_root = fileparts(here);

addpath(here);
addpath(fullfile(repo_root, 'extern', 'ekfukf'));

end
