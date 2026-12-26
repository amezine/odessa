function setup()
% SETUP Add the archive to the Matlab path, for this session only
%
% Syntax
%   setup
%
% Description
%   Run savepath afterwards to keep the folders for the next sessions.

here = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(here, 'extern')));
addpath(genpath(fullfile(here, 'src')));

end
