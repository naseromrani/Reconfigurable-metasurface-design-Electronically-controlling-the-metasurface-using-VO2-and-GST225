% This script is written on behalf of metasurface configuration through
% translating the existing unitcells within the previously created CST file

clc; clear; close all;

%% =========== cst invokes =======================================================================
cst = actxserver('CSTStudio.application');
fileName = 'FullStructure.cst';
fileDir = 'D:\My_Projects\C-Shape\Simulation Files';
mws = invoke(cst,'Openfile',strcat(fileDir, '\', fileDir));


invoke(mws, 'Rebuild');
units = invoke(mws,'Units');
invoke(units,'Geometry','um');
invoke(units,'Frequency','THz');
invoke(units,'Voltage','V');
invoke(units,'Resistance','Ohm');
invoke(units,'Inductance','H');
invoke(units,'TemperatureUnit','Kelvin');
invoke(units,'Time','ns');
invoke(units,'Current','A');
invoke(units,'Conductance','Siemens');
invoke(units,'Capacitance','F');
solver = invoke(mws,'Solver');
invoke(solver,'FrequencyRange',2,6);
mesh = invoke(mws, 'Mesh' );
invoke(mesh,'MeshType','PBA');
invoke(mesh, 'SetCreator', 'High Frequency');
    
%% ========== parameters =================================================================

nn = 2^2;% 2bit phase
mm = 2^3;% 3bit amplitude
dx = 25;% unit cell dimension in um
dy = dx;
A = load('D:\My_projects\C-Shape\Simulation Files\ACmn.mat');
Ph = load('D:\My_projects\C-Shape\Simulation Files\Phimn.mat');
[Nx,Ny] = size(A.AC);

%% ========== calculations ===============================================================
% Full-wave results
amplitudes = [0.089625, 0.17925, 0.268875, 0.3585, 0.448125, 0.53775, 0.627375, 0.717];
phases = [0, pi/2, pi, 3*pi/2];

for n=1:Nx
    for m=1:Ny
        i = 0;
        for amp_idx = 1:numel(amplitudes)
           if A.AC(m,n) ==  amplitudes(amp_idx)
                for ph_idx = 1:numel(phases)
                    if Ph.phimn(m,n)== phases(amp_idx)
                       i =+ 1; 
                    end
                end
           end 
        end
        if m*n~=1
            transform = invoke(mws, 'Transform');
            component = invoke(mws,'Component');
            invoke(transform, 'Reset');
            invoke(transform, 'Name', ['component', num2str(i)]);
            invoke(transform, 'Vector', num2str((m-1)*dx), num2str((n-1)*(-dy)), '0');
            invoke(transform, 'UsePickedPoints','False');
            invoke(transform, 'InvertPickedPoints','False');
            invoke(transform, 'MultipleObjects','True');
            invoke(transform, 'GroupObjects', 'False');
            invoke(transform, 'Repetitions', '1');
            invoke(transform, 'MultipleSelection','False');
            invoke(component, 'New', ['component', num2str(i), num2str(m), '-', num2str(n)]);
            invoke(transform, 'Destination',['component', num2str(i), num2str(m), '-', num2str(n)]);
            invoke(transform, 'Material', '');
            invoke(transform, 'Transform','Shape','Translate');
            release(transform)
        end
    end
end
for j = 2:mm*nn
   component = invoke(mws,'Component');
   invoke(component,'Delete', ['component', num2str(j)]);
end


