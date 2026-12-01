clear;
clc;
close all;


%1. Physical Parameters

Nx = 61;
Ny = 41;

dx = 1e-3;
dy = 1e-3;

rho = 1.68e-8;
t = 35e-6;

Rs = rho/t;

fprintf('Sheet Resistance = %.8f ohm/square\n', Rs);

%2. Grid Discretization

N = Nx*Ny;

node = @(r,c) sub2ind([Ny,Nx],r,c);

[Rh,Rc] = ndgrid(1:Ny,1:Nx-1);

uH = node(Rh,Rc);
vH = node(Rh,Rc+1);

[Vr,Vc] = ndgrid(1:Ny-1,1:Nx);

uV = node(Vr,Vc);
vV = node(Vr+1,Vc);

u = [uH(:);uV(:)];
v = [vH(:);vV(:)];

nH = numel(uH);
nV = numel(uV);

%3. Branch Resistances

Rh = Rs*(dx/dy);
Rv = Rs*(dy/dx);

R = [Rh*ones(nH,1);
     Rv*ones(nV,1)];

G = 1./R;

fprintf('Total Nodes = %d\n', N);
fprintf('Total Branches = %d\n', numel(u));

%4. Nodal Admittance Matrix
Y = sparse(N,N);

Y = Y + sparse(u,u,G,N,N);
Y = Y + sparse(v,v,G,N,N);

Y = Y - sparse(u,v,G,N,N);
Y = Y - sparse(v,u,G,N,N);

%5. Current Injection and Extraction

source = node(round(Ny/2),2);

sink = node(round(Ny/2),Nx-1);

I = zeros(N,1);

I(source) = 1;
I(sink) = -1;

%6. Applying Reference Ground

ground = sink;
keep = true(N,1);
keep(ground) = false;
Yred = Y(keep,keep);
Ired = I(keep);

%7.Solving the Nodal Equations

V = zeros(N,1);
V(keep) = Yred\Ired;
fprintf('\nSource Voltage = %.10f V\n',V(source));

%8. Calculation of Branch Currents

Ie = (V(u)-V(v))./R;

%9. Validation of KCL

net_current = accumarray([u;v], ...
                         [Ie;-Ie], ...
                         [N,1]);

residual = net_current-I;
max_KCL_error = max(abs(residual));
fprintf('\nMaximum KCL Error = %.12e A\n',max_KCL_error);

%10. Calculation of Current Density

Jh = Ie(1:nH)/(t*dy);
Jv = Ie(nH+1:end)/(t*dx);

Jx_sum = accumarray([u(1:nH);v(1:nH)], ...
                    [Jh;Jh], ...
                    [N,1]);

Jy_sum = accumarray([u(nH+1:end);v(nH+1:end)], ...
                    [Jv;Jv], ...
                    [N,1]);

count_x = accumarray([u(1:nH);v(1:nH)], ...
                     ones(2*nH,1),[N,1]);

count_y = accumarray([u(nH+1:end);v(nH+1:end)], ...
                     ones(2*nV,1),[N,1]);

Jx = Jx_sum./max(count_x,1);
Jy = Jy_sum./max(count_y,1);
Jmag = sqrt(Jx.^2+Jy.^2);

Vmap = reshape(V,Ny,Nx);
Jx_map = reshape(Jx,Ny,Nx);
Jy_map = reshape(Jy,Ny,Nx);
Jmag_map = reshape(Jmag,Ny,Nx);

%11. Current Density Heatmap

x = (0:Nx-1)*dx*1000;
y = (0:Ny-1)*dy*1000;

figure;
imagesc(x,y,log10(Jmag_map+1e-12));
set(gca,'YDir','normal');
axis equal tight;
colorbar;
xlabel('X position (mm)');
ylabel('Y position (mm)');
title('DC Ground Plane: Log Current Density (A/m^2)');
colormap turbo;

%12. Current Vector Field

[X,Ygrid] = meshgrid(x,y);
figure;
imagesc(x,y,log10(Jmag_map+1e-12));
set(gca,'YDir','normal');
axis equal tight;
hold on;
step = 3;

quiver(X(1:step:end,1:step:end), ...
       Ygrid(1:step:end,1:step:end), ...
       Jx_map(1:step:end,1:step:end), ...
       Jy_map(1:step:end,1:step:end), ...
       'k');

xlabel('X position (mm)');
ylabel('Y position (mm)');
title('Ground Plane Current Density Vector Field');
colorbar;
colormap turbo;

%13. Voltage Distribution

figure;
imagesc(x,y,Vmap);
set(gca,'YDir','normal');
axis equal tight;
colorbar;
xlabel('X position (mm)');
ylabel('Y position (mm)');
title('DC Ground Plane Voltage (V)');

%14. Summary
fprintf('\n SUMMARY \n');
fprintf('Copper thickness: %.2f um\n',t*1e6);
fprintf('Grid dimensions: %d x %d\n',Nx,Ny);
fprintf('Total nodes: %d\n',N);
fprintf('Total branches: %d\n',numel(u));
fprintf('Injected current: %.4f A\n',I(source));
fprintf('Extracted current: %.4f A\n',-I(sink));
fprintf('Source voltage: %.10f V\n',V(source));
fprintf('Maximum KCL error: %.12e A\n',max_KCL_error);
fprintf('Simulation completed.\n');