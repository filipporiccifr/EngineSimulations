%% DAY 1 - Slider-crank kinematics and ideal cycles (KTM 690 LC4)
%  Engine simulation study - Filippo Ricci
%
%  Structure:
%    1) Engine parameters: KTM 690 LC4 single-cylinder spark-ignition engine
%    2) Kinematics: V(theta), dV/dtheta, piston speed + checks + animation
%    3) Ideal Otto cycle (main case), with Diesel and dual cycles for comparison
%    4) Ideal vs real engine: what the air-standard cycle leaves out
%    5) Efficiency as a function of compression ratio
%    6) Exercises
%
%  Notation:  rho   = compression ratio  V1/V2
%             tau   = cut-off ratio      V3/V2   (Diesel and dual cycles only)
%             alpha = pressure ratio     p3/p2   (constant-volume part of dual cycle)
%
%  Each block ends with CHECKS: if "<<< ERROR" appears, something needs to be
%  understood (in the code or in the theory). Run one section at a time
%  with Ctrl+Enter. Requires MATLAB R2019b or later (tiledlayout).

clear; clc; close all;

check = @(name, val, ref, tol) fprintf('%-42s %12.5g  (expected %12.5g)  %s\n', ...
    name, val, ref, passfail(abs(val-ref) <= tol*max(abs(ref),1)));

%% 1) ENGINE PARAMETERS - KTM 690 LC4 (693 cm^3 version) ------------------
% Sources: KTM technical specifications (690 SMC R / Enduro R: 692.7 cm^3,
% 79 PS, 73 Nm) and 690 Duke data (105 x 80 mm, 12.6:1, 54 kW @ 8000 rpm).
% The connecting rod length is not published: 140 mm is an ESTIMATE
% (typical l/a = 3.5 for a motorcycle single).
B    = 0.105;     % bore [m]
S    = 0.080;     % stroke [m]
l    = 0.140;     % connecting rod length [m]  (estimate)
rho  = 12.6;      % compression ratio [-]
rpm  = 8000;      % engine speed at max power [rev/min]

% Published performance (used in section 4 for comparison)
T_real = 73;      % max torque [Nm]
P_real = 54e3;    % max power [W] at 8000 rpm

a   = S/2;                    % crank radius [m]
Ap  = pi*B^2/4;               % piston area [m^2]
Vd  = Ap*S;                   % displaced volume [m^3]
Vc  = Vd/(rho-1);             % clearance volume (at TDC) [m^3]
lam = a/l;                    % crank radius / rod length ratio [-]
w   = rpm*2*pi/60;            % angular speed [rad/s]

fprintf('Displacement = %.1f cm^3, Vc = %.2f cm^3, lambda = a/l = %.3f\n\n', ...
        Vd*1e6, Vc*1e6, lam);

%% 2) SLIDER-CRANK KINEMATICS ---------------------------------------------
% theta = 0 at TDC (top dead centre), in radians
th = linspace(0, 4*pi, 7201);          % 4-stroke cycle = 720 degrees

% Piston displacement from TDC:  x = a + l - (a cos th + sqrt(l^2 - a^2 sin^2 th))
x  = a + l - (a*cos(th) + sqrt(l^2 - a^2*sin(th).^2));
V  = Vc + Ap*x;

% Analytical derivative (derive it by hand!):
dVdth = Ap*a*sin(th).*(1 + a*cos(th)./sqrt(l^2 - a^2*sin(th).^2));

% Numerical derivative for comparison
dVdth_num = gradient(V, th);

% Piston speed [m/s] = dx/dt = (dx/dth)*w
up = dVdth/Ap*w;
cm = 2*S*rpm/60;                       % mean piston speed [m/s]

disp('--- KINEMATICS CHECKS ---');
check('V at TDC = Vc [cm^3]',            V(1)*1e6,            Vc*1e6,       1e-9);
check('V at BDC = Vc+Vd [cm^3]',         V(1801)*1e6,         (Vc+Vd)*1e6,  1e-9);
check('max |dV/dth analyt - numer| / max', ...
      max(abs(dVdth(2:end-1) - dVdth_num(2:end-1)))/max(abs(dVdth)), 0, 1e-4);
% (end points excluded: there gradient uses less accurate one-sided differences)
check('mean |u_p| = c_m [m/s]',          trapz(th,abs(up))/(4*pi), cm,  1e-3);
fprintf('Max piston speed = %.2f m/s at %.1f deg after TDC\n\n', ...
        max(up), rad2deg(th(find(up==max(up),1))));

% --- Figure: mechanism animation (left) + V and u_p with moving cursor (right)
animate = true;     % false -> static figure only
nLoops  = 2;        % number of 720-deg cycles to play
step    = 20;       % samples per frame (th spacing = 0.1 deg -> 2 deg/frame)

fig = figure('Name','Kinematics','Position',[80 80 1150 620]);
tl  = tiledlayout(fig, 2, 3, 'TileSpacing','compact', 'Padding','compact');

% Mechanism geometry [mm]. Crank axis at the origin, cylinder axis vertical,
% theta measured clockwise from TDC. Crank pin at (a sin th, a cos th),
% piston pin at height y_pin = a cos th + sqrt(l^2 - a^2 sin^2 th) = a + l - x.
mm    = 1e3;
hTop  = 0.6*B;                  % piston pin -> crown distance [m]
hSk   = 0.35*B;                 % piston pin -> skirt bottom distance [m]
hc    = Vc/Ap;                  % equivalent clearance height [m]
yHead = a + l + hTop + hc;      % cylinder head (lower face) [m]
yWall = l - a - hSk;            % lowest point reached by the skirt [m]
strokeName = {'Intake','Compression','Expansion','Exhaust'};
strokeCol  = [0.75 0.88 1.00; 1.00 0.85 0.60; 1.00 0.55 0.45; 0.80 0.80 0.80];

axM = nexttile(tl, 1, [2 1]); hold(axM,'on'); axis(axM,'equal'); box(axM,'on');
pc = linspace(0, 2*pi, 100);
plot(axM, a*cos(pc)*mm, a*sin(pc)*mm, ':', 'Color',[0.5 0.5 0.5]);           % crank-pin path
plot(axM, [-1 -1]*B/2*mm, [yWall yHead]*mm, 'k', 'LineWidth',2);              % liner
plot(axM, [ 1  1]*B/2*mm, [yWall yHead]*mm, 'k', 'LineWidth',2);
patch(axM, [-1 1 1 -1]*(B/2+0.006)*mm, [yHead yHead yHead+0.012 yHead+0.012]*mm, ...
      [0.4 0.4 0.4], 'EdgeColor','k');                                       % head
yline(axM, (l+a+hTop)*mm, '--', 'TDC', 'Color',[0.4 0.4 0.4], 'LabelHorizontalAlignment','left');
yline(axM, (l-a+hTop)*mm, '--', 'BDC', 'Color',[0.4 0.4 0.4], 'LabelHorizontalAlignment','left');
hGas    = patch(axM, nan(1,4), nan(1,4), strokeCol(1,:), 'EdgeColor','none');
hPiston = patch(axM, nan(1,4), nan(1,4), [0.65 0.70 0.78], 'EdgeColor','k', 'LineWidth',1.2);
hRod    = plot(axM, nan, nan, '-', 'Color',[0.2 0.35 0.7], 'LineWidth',5);
hCrank  = plot(axM, nan, nan, '-', 'Color',[0.15 0.15 0.15], 'LineWidth',7);
hJoints = plot(axM, nan, nan, 'o', 'MarkerSize',7, 'MarkerFaceColor','w', 'MarkerEdgeColor','k');
plot(axM, 0, 0, 'o', 'MarkerSize',10, 'MarkerFaceColor','k', 'MarkerEdgeColor','k');  % main bearing
xlim(axM, [-1 1]*(B/2+0.02)*mm);  ylim(axM, [-a-0.015, yHead+0.02]*mm);
xlabel(axM,'[mm]'); ylabel(axM,'[mm]');

axV = nexttile(tl, 2, [1 2]);
plot(axV, rad2deg(th), V*1e6, 'LineWidth',1.5); grid(axV,'on'); hold(axV,'on');
xlabel(axV,'\theta [deg]'); ylabel(axV,'V [cm^3]'); title(axV,'Cylinder volume');
xlim(axV,[0 720]); xticks(axV,0:90:720);
cV = xline(axV, 0, 'k:');
mV = plot(axV, nan, nan, 'o', 'MarkerSize',7, 'MarkerFaceColor','r', 'MarkerEdgeColor','k');

axU = nexttile(tl, 5, [1 2]);
plot(axU, rad2deg(th), up, 'LineWidth',1.5); hold(axU,'on');
plot(axU, rad2deg(th), a*w*sin(th), '--');   % pure harmonic motion (infinite rod)
grid(axU,'on'); xlim(axU,[0 720]); xticks(axU,0:90:720);
xlabel(axU,'\theta [deg]'); ylabel(axU,'u_p [m/s]'); title(axU,'Piston speed');
cU = xline(axU, 0, 'k:');
mU = plot(axU, nan, nan, 'o', 'MarkerSize',7, 'MarkerFaceColor','r', 'MarkerEdgeColor','k');
legend(axU, 'actual rod','infinite rod (harmonic)', 'AutoUpdate','off');

frames = 1:step:numel(th)-1;
if ~animate, frames = 1; nLoops = 1; end
for loop = 1:nLoops
    for k = frames
        if ~isgraphics(fig), break; end            % figure closed -> stop
        t  = th(k);
        xC = a*sin(t);  yC = a*cos(t);             % crank pin
        yP = a + l - x(k);                         % piston pin (x = 0)
        yCrown = yP + hTop;
        iS = floor(mod(t, 4*pi)/pi) + 1;           % stroke index 1..4

        set(hGas,    'XData',[-1 1 1 -1]*B/2*mm, 'YData',[yCrown yCrown yHead yHead]*mm, ...
                     'FaceColor',strokeCol(iS,:));
        set(hPiston, 'XData',[-1 1 1 -1]*B/2*mm, 'YData',[yP-hSk yP-hSk yCrown yCrown]*mm);
        set(hRod,    'XData',[xC 0]*mm,  'YData',[yC yP]*mm);
        set(hCrank,  'XData',[0 xC]*mm,  'YData',[0 yC]*mm);
        set(hJoints, 'XData',[xC 0]*mm,  'YData',[yC yP]*mm);
        title(axM, sprintf('\\theta = %3.0f deg  -  %s', rad2deg(t), strokeName{iS}));

        d = rad2deg(t);
        cV.Value = d;  set(mV, 'XData',d, 'YData',V(k)*1e6);
        cU.Value = d;  set(mU, 'XData',d, 'YData',up(k));

        drawnow limitrate;  pause(0.01);
    end
    if ~isgraphics(fig), break; end
end

%% 3) IDEAL OTTO CYCLE + DIESEL AND DUAL CYCLES FOR COMPARISON ------------
% Working fluid: air, constant specific heats ("air-standard" assumption)
R   = 287;    g = 1.4;
cv  = R/(g-1);  cp = g*cv;

p1 = 1e5;  T1 = 320;               % state 1: start of compression (WOT, warm charge)
V1 = Vc + Vd;  V2 = Vc;
m  = p1*V1/(R*T1);                 % trapped mass [kg] (residual gas neglected)

% Heat input from the fuel: gasoline, stoichiometric mixture
AFRst  = 14.7;                     % stoichiometric air/fuel ratio [-]
lambda = 1.0;                      % excess air ratio [-] (1 = stoichiometric)
LHV    = 43.4e6;                   % lower heating value of gasoline [J/kg]
mf     = m/(lambda*AFRst);         % fuel mass per cycle [kg]
Qin    = mf*LHV;                   % heat input per cycle [J] -> same for all cycles

% 1->2 isentropic compression (common to all cycles)
p2 = p1*rho^g;   T2 = T1*rho^(g-1);

N = 4000;
Vcomp = linspace(V1, V2, N);  pcomp = p1*(V1./Vcomp).^g;
Wcomp = trapz(Vcomp, pcomp);       % negative (work done ON the gas)

% --- OTTO (main case): heat added at constant volume
T3o = T2 + Qin/(m*cv);   p3o = p2*T3o/T2;
Vexp_o = linspace(V2, V1, N);  pexp_o = p3o*(V2./Vexp_o).^g;
W_o   = Wcomp + trapz(Vexp_o, pexp_o);
eta_o = W_o/Qin;
eta_o_th = 1 - 1/rho^(g-1);

% --- DIESEL (comparison): heat added at constant pressure, cut-off ratio tau
tau  = 1 + Qin/(m*cp*T2);                     % from Qin = m cp (T3 - T2), T3/T2 = tau
V3d  = tau*V2;   p3d = p2;
Vexp_d = linspace(V3d, V1, N);  pexp_d = p3d*(V3d./Vexp_d).^g;
W_d   = Wcomp + p2*(V3d-V2) + trapz(Vexp_d, pexp_d);
eta_d = W_d/Qin;
eta_d_th = 1 - (tau^g - 1)/(g*(tau-1)*rho^(g-1));

% --- DUAL / SABATHE (comparison): part at constant volume (alpha), part at constant pressure (tau_s)
alpha = 1.5;                                  % pressure ratio at constant volume
Q_v   = m*cv*T2*(alpha-1);                    % heat added at constant volume
T2b   = alpha*T2;  p2b = alpha*p2;
tau_s = 1 + (Qin - Q_v)/(m*cp*T2b);           % the rest at constant pressure
V3s   = tau_s*V2;
Vexp_s = linspace(V3s, V1, N);  pexp_s = p2b*(V3s./Vexp_s).^g;
W_s   = Wcomp + p2b*(V3s-V2) + trapz(Vexp_s, pexp_s);
eta_s = W_s/Qin;
eta_s_th = 1 - (alpha*tau_s^g - 1)/(rho^(g-1)*((alpha-1) + g*alpha*(tau_s-1)));

IMEP = [W_o W_s W_d]/Vd/1e5;                  % [bar]
pmax = [p3o p2b p2]/1e5;                      % [bar]
Tmax = [T3o tau_s*T2b tau*T2];                % [K]

disp('--- IDEAL CYCLE CHECKS (numerical work vs closed form) ---');
check('eta Otto',   eta_o, eta_o_th, 5e-3);
check('eta Dual',   eta_s, eta_s_th, 5e-3);
check('eta Diesel', eta_d, eta_d_th, 5e-3);
check('eta Otto @ rho=12.6 (reference)', 1-1/12.6^0.4, 0.6370, 1e-3);
check('energy balance: Qin - Qout - W_o [J]', ...
      Qin - m*cv*(T3o/rho^(g-1) - T1) - W_o, 0, 1e-2);

fprintf('\nTrapped mass = %.3g g, fuel = %.1f mg, Qin = %.0f J\n', m*1e3, mf*1e6, Qin);
fprintf('Diesel cut-off ratio tau = %.2f, dual tau_s = %.2f\n\n', tau, tau_s);
fprintf('%-18s %8s %10s %10s %9s\n','Cycle','eta [%]','IMEP [bar]','pmax [bar]','Tmax [K]');
names = {'Otto (main)','Dual (comparison)','Diesel (compar.)'};  eta = [eta_o eta_s eta_d];
for k = 1:3
    fprintf('%-18s %8.1f %10.2f %10.1f %9.0f\n', names{k}, 100*eta(k), IMEP(k), pmax(k), Tmax(k));
end

% p-V diagrams (linear and log-log)
cyc = @(Vc_, pc_, Ve_, pe_) deal([Vc_ Ve_ Vc_(1)], [pc_ pe_ pc_(1)]);
[Vo,Po]  = cyc(Vcomp, pcomp, Vexp_o, pexp_o);
[Vs,Ps]  = cyc(Vcomp, pcomp, [V2 Vexp_s], [p2b pexp_s]);
[Vdd,Pd] = cyc(Vcomp, pcomp, [V2 Vexp_d], [p2 pexp_d]);

figure('Name','Ideal cycles');
subplot(1,2,1);
plot(Vo*1e6,Po/1e5,'LineWidth',2); hold on;
plot(Vs*1e6,Ps/1e5,'--', Vdd*1e6,Pd/1e5,':', 'LineWidth',1.5); grid on;
xlabel('V [cm^3]'); ylabel('p [bar]'); title('p-V at equal Q_{in}, \rho = 12.6');
legend('Otto','Dual','Diesel');
subplot(1,2,2);
loglog(Vo*1e6,Po/1e5,'LineWidth',2); hold on;
loglog(Vs*1e6,Ps/1e5,'--', Vdd*1e6,Pd/1e5,':', 'LineWidth',1.5); grid on;
xlabel('V [cm^3]'); ylabel('p [bar]'); title('log p - log V (isentropes = lines, slope -\gamma)');

%% 4) IDEAL OTTO vs REAL KTM 690 -----------------------------------------
% 4-stroke: one power stroke every 2 revolutions
P_ideal   = W_o*rpm/60/2;                     % ideal indicated power [W]
BMEP_real = 4*pi*T_real/Vd/1e5;               % real BMEP at max torque [bar]
BMEP_Pmax = P_real/(Vd*rpm/60/2)/1e5;         % real BMEP at max power [bar]

fprintf('\n--- IDEAL OTTO vs REAL ENGINE ---\n');
fprintf('Ideal IMEP              = %5.1f bar\n', IMEP(1));
fprintf('Real BMEP @ max torque  = %5.1f bar  (73 Nm)\n', BMEP_real);
fprintf('Real BMEP @ max power   = %5.1f bar  (54 kW @ %d rpm)\n', BMEP_Pmax, rpm);
fprintf('Ideal power @ %d rpm  = %5.1f kW  vs real %4.1f kW  -> ratio %.2f\n', ...
        rpm, P_ideal/1e3, P_real/1e3, P_real/P_ideal);
fprintf('Ideal Tmax = %.0f K, pmax = %.0f bar: physically unrealistic (see E4)\n\n', ...
        T3o, p3o/1e5);

%% 5) EFFICIENCY VS COMPRESSION RATIO -------------------------------------
rhov = 6:0.5:24;
figure('Name','Efficiency vs compression ratio');
plot(rhov, 1-1./rhov.^(g-1), 'LineWidth',2); hold on;
for tv = [1.5 2 3]
    plot(rhov, 1-(tv^g-1)./(g*(tv-1)*rhov.^(g-1)), '--', 'LineWidth',1.2);
end
xline(rho,':','KTM 690 LC4'); xline(18,':','typical diesel');
grid on; xlabel('\rho [-]'); ylabel('\eta_{ideal} [-]');
legend('Otto','Diesel \tau=1.5','Diesel \tau=2','Diesel \tau=3','Location','southeast');
title('Ideal efficiency');

%% 6) EXERCISES -----------------------------------------------------------
% E1. Set l (rod length) to 10 m: the two u_p curves should overlap. Why?
%     Where is the maximum of u_p with the actual rod? (Before 90 deg: why?)
% E2. Derive dV/dtheta by hand and check that it matches the one in the code.
% E3. Derive eta_Otto = 1 - 1/rho^(g-1) by hand.
%     Hint: Qin = m cv (T3-T2), Qout = m cv (T4-T1), T4 = T3/rho^(g-1).
%     Why does it NOT depend on Qin (i.e. on the load)?
% E4. Section 4: the ideal cycle predicts far more power than the real engine.
%     List the losses the air-standard cycle ignores (gas properties and
%     dissociation at 5000 K, heat transfer, finite combustion duration,
%     pumping work, friction, volumetric efficiency < 1) and estimate which
%     ones matter most. Days 2-3 will quantify them.
% E5. Knock limit: why does a gasoline engine stop at rho = 12-13 while a
%     diesel runs at 16-22? Compare the cycles at EQUAL PEAK PRESSURE
%     (e.g. 80 bar): fix p3, solve for rho of each cycle (fzero), compute eta.
%     Which cycle wins now?
% E6. Change lambda between 0.8 and 1.3. How do eta_Otto and IMEP change?
%     Why do real SI engines run slightly rich (lambda = 0.85-0.9) at full load?
% E7. Set g = 1.3 (hot gas, cv increasing with T): how much does eta drop?
%     This is the first step towards the fuel-air cycle and the real model.

function s = passfail(ok)
    if ok, s = 'OK'; else, s = '<<< ERROR'; end
end
