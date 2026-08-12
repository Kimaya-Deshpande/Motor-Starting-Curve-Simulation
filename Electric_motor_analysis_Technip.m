% Importing motor starting current data
motor_data_with_nan = readmatrix('motor_curve_data_1000pts.csv');

% All rows containing NaN values
nan_rows = any(isnan(motor_data_with_nan), 2);
motor_data = motor_data_with_nan(~nan_rows, :);

speed_rpm = motor_data(:, 1);
torque_load = motor_data(:, 2);
TMotorUn_400V = motor_data(:, 3);
TMotor_U2_320V = motor_data(:, 4);
IMotorUn_400V = motor_data(:, 5);
IMotorU2_320V = motor_data(:, 6);

figure ('Name','Actual Starting Current');

% --- Left Y-Axis Plotting ---
yyaxis left
plot(speed_rpm, torque_load, 'LineWidth', 0.5, 'DisplayName', 'Torque Load'); hold on;
plot(speed_rpm, TMotorUn_400V, 'LineWidth', 0.5, 'DisplayName', 'TMotorUn 400V');
plot(speed_rpm, TMotor_U2_320V, 'LineWidth', 0.5, 'DisplayName', 'TMotor U2 320 V (80%)');
ylabel('Ts/Tn');

% --- Right Y-Axis Plotting ---
yyaxis right
plot(speed_rpm, IMotorUn_400V, 'LineWidth', 0.5, 'DisplayName', 'IMotorUn 400V'); hold on;
plot(speed_rpm, IMotorU2_320V, 'LineWidth', 0.5, 'DisplayName', 'IMotorU2 320V(80%)');
ylabel('Is/In');

% --- Formatting ---
xlabel('Speed (rpm)');
title('Starting Curves - Actual');
grid on;
legend('show', 'Location', 'best');

figure ('Name','Predicted Starting Current');

torque_load_parameters = polyfit(speed_rpm,torque_load,18);

torque_load_best_fit = polyval(torque_load_parameters,speed_rpm);

TMotorUn_400V_parameters = polyfit(speed_rpm,TMotorUn_400V,18);

TMotorUn_400V_best_fit = polyval(TMotorUn_400V_parameters,speed_rpm);

TMotor_U2_320V_parameters = polyfit(speed_rpm,TMotor_U2_320V,18);

TMotor_U2_320V_best_fit = polyval(TMotor_U2_320V_parameters,speed_rpm);

IMotorUn_400V_parameters = polyfit(speed_rpm,IMotorUn_400V,18);

IMotorUn_400V_best_fit = polyval(IMotorUn_400V_parameters,speed_rpm);

IMotorU2_320V_parameters = polyfit(speed_rpm,IMotorU2_320V,18);

IMotorU2_320V_best_fit = polyval(IMotorU2_320V_parameters,speed_rpm);

% --- Left Y-Axis Plotting ---
yyaxis left
plot(speed_rpm, torque_load_best_fit, 'LineWidth', 0.5, 'DisplayName', 'Torque Load'); hold on;
plot(speed_rpm, TMotorUn_400V_best_fit, 'LineWidth', 0.5, 'DisplayName', 'TMotorUn 400V');
plot(speed_rpm, TMotor_U2_320V_best_fit, 'LineWidth', 0.5, 'DisplayName', 'TMotor U2 320 V (80%)');
ylabel('Ts/Tn');

% --- Right Y-Axis Plotting ---
yyaxis right
plot(speed_rpm, IMotorUn_400V_best_fit, 'LineWidth', 0.5, 'DisplayName', 'IMotorUn 400V'); hold on;
plot(speed_rpm, IMotorU2_320V_best_fit, 'LineWidth', 0.5, 'DisplayName', 'IMotorU2 320V(80%)');
ylabel('Is/In'); % Replace with your specific label

% --- Formatting ---
xlabel('Speed (rpm)');
title('Starting Curves - Predicted');
grid on;
legend('show', 'Location', 'best');

figure('Name','Current @Soft Start')

p_400V = IMotorUn_400V_parameters;
p_320V = IMotorU2_320V_parameters;

Is_In_400V = polyval(p_400V,0);   % should be ~7.9
Is_In_320V = polyval(p_320V,0);   % should be ~6.0
Is_In_target = 4;               % target starting current

linear_extrapolation = (Is_In_target - Is_In_320V)/(Is_In_400V - Is_In_320V);
p_target = (1-linear_extrapolation)*p_320V + linear_extrapolation*p_400V;

% Plotting predicted current values with known current values at different
% voltage

V1 = 400; V2 = 320;
V_target = V2 + linear_extrapolation*(V1 - V2);   % V_target ~ 236 V

Is_In_target = polyval(p_target, speed_rpm);
plot(speed_rpm, Is_In_target)
hold on
plot(speed_rpm,IMotorUn_400V_best_fit)
hold on
plot(speed_rpm,IMotorU2_320V_best_fit)
grid on
title('Known currents and predicted current when Is/In = 4 for soft start')
xlabel('Speed in rpm')
ylabel('Is/In')
legend('Predicted current','IMotorUn 400V (100%)','IMotorU2 320V (80%)')

figure ('Name','Torque during soft start')

current_ratio = (4/6)^2; % = (I_target/I_320V)^2,s torque is directly proportional to square of current

torque_target = TMotor_U2_320V_best_fit*current_ratio;

plot(speed_rpm, torque_target)
hold on
plot(speed_rpm,TMotorUn_400V_best_fit)
hold on
plot(speed_rpm,TMotor_U2_320V_best_fit)
hold on
plot(speed_rpm,torque_load_best_fit)
grid on
title('Known torque and predicted torque when Is/In = 4 for soft start')
xlabel('Speed in rpm')
ylabel('Ts/Tn')
legend('Predicted torque','TMotorUn 400V (100%)','TMotor U2 320V (80%)','Torque Load')