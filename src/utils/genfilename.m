function filename = genfilename(candidat)
% GENFILENAME Construct a free file name from a given candidate
%
% Syntax
%   filename = genfilename
%   filename = genfilename(candidat)
%
% Description
%   filename = genfilename return a valid filename
%
%   filename = genfilename(candidat) returns a free file name filename
%   constructed from the string candidat.
%
% Input Argument
%   candidat | char | full file name
%
% See also
%   genvarname

persistent overwrite

if isempty(overwrite)
    if ispref('Odessa','Overwrite')
        overwrite = getpref('Odessa','Overwrite');
    else
        overwrite = false;
        addpref('Odessa','Overwrite',overwrite);
    end
end

if nargin == 0
    candidat = [pwd filesep];
end

% parse candidate name
[path, filename, extension] = fileparts(candidat);

if isempty(path)
    path = pwd;
end

% list file in the folder with the same extension
if isempty(extension)
    scope = '*';
else
    scope = ['*' extension];
end
if overwrite
    listfile = '';
else
    if ismac
        content = dir(fullfile(path,scope));
        if isempty(content)
            listfile = '';
        else
            listfile = ls(fullfile(path,scope));
        end
    else
        listfile = ls(fullfile(path,scope));
    end
    [~,listfile] = cellfun(@fileparts,cellstr(listfile),'UniformOutput',false);
end
% create free filename
filename = fullfile(path,[genvarname(filename, listfile) extension]);

end
