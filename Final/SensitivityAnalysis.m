function T = SensitivityAnalysis(run_names)
%SENSITIVITYANALYSIS  One-at-a-time sensitivity analysis around the reference run.
%
% Plan decided on 30/11/2026 (question 8 in docs/Domande_per_Carlo.md);
% reference: config with n_manning = 0.046 (decided 17/12/2026, Teoria
% §9.20; before 0.030, reference run of 01/12/2026). Every run changes ONE parameter of
% Input_folder/config_ORCO_2025.m, all the others stay at the reference
% value; no combinations. Fixed (not free parameters): bankfull_factor = 1.63,
% tau_star_critical = 0.03, Ikeda r = 0.65, flight discharge Q_upstream = 10.76.
%
% How a run is made. The config is never edited: the parameter of the run is
% written in Output_folder/05_Sensitivity/current_override.m, which the three
% scripts run right after the config (and print a warning when it exists).
% The file is deleted at the end of every run, also after an error.
%   - parameters of the pre-processing / hydraulic module (n_manning, dx,
%     glitch_tol): Preprocessing_HydraulicModule + MorphodynamicModule +
%     ModuleComparison;
%   - parameters of the morphodynamic module only: MorphodynamicModule +
%     ModuleComparison (the hydraulic outputs of the reference are reused).
% The morphodynamic-only runs come first, while Output_folder still holds the
% hydraulic module of the reference; the last run repeats the reference with
% all three scripts, so that Output_folder ends with the reference outputs and
% the reproducibility of the reference is checked (row "reference_rerun"
% against row "reference").
% Variants run without figures and diagnostics (save_figures = false,
% run_diagnostics = false) to save time; the final reference run uses the
% config as it is.
%
% Outputs (Output_folder/05_Sensitivity):
%   sensitivity_summary.csv   one row per run: metrics on all the stations
%                             (direct measurements, GNSS + ADCP) and on the
%                             multi-thread group, baseline, node solutions
%   sensitivity_nodes.csv     one row per run and bifurcation: psi, psi_hyd,
%                             type, S_b/S0, beta
%   <run name>/               log of the run and the small CSV files of
%                             ModuleComparison (groups, stations, baseline,
%                             DTM difference statistics, discharge balance)
%
% Usage (MATLAB, current folder = Final):
%   SensitivityAnalysis                 % all the runs (about 16 complete runs)
%   SensitivityAnalysis({'alpha_2'})    % only the listed runs (names below)
%                                       % (results added to the existing files;
%                                       % rows of the same runs replaced)
% Without arguments the files are rewritten and the first row ("reference")
% holds the metrics of the outputs in Output_folder before any run, which
% must be the reference run made with the config as it is (n_manning = 0.046
% since 17/12/2026): run the three scripts first.
% Theory and decisions: docs/TeoriaMetodologica_moduli_idraulico_morfodinamico.md
% (§9.4, §9.16), docs/Domande_per_Carlo.md (questions 4 and 8).

root_dir   = fileparts(mfilename('fullpath'));
output_dir = fullfile(root_dir, 'Output_folder');
sens_dir   = fullfile(output_dir, '05_Sensitivity');
if ~isfolder(sens_dir), mkdir(sens_dir); end
override_file = fullfile(sens_dir, 'current_override.m');
if isfile(override_file), delete(override_file); end   % left by an interrupted run
addpath(root_dir);

fast = 'save_figures = false;\nrun_diagnostics = false;\n';

% name, chain ('MM' = morphodynamic + comparison, 'ALL' = the three scripts),
% parameter, value as text, override lines
runs = {
  % --- morphodynamic module only (hydraulic outputs of the reference) ---
  'alpha_2',            'MM',  'alpha',                '2',          'alpha = 2;';
  'alpha_6',            'MM',  'alpha',                '6',          'alpha = 6;';
  'node_width_mask',    'MM',  'node_width_source',    'mask',       'node_width_source = ''mask'';';
  'L_node_200',         'MM',  'L_node',               '200',        'L_node = 200;';
  'L_node_800',         'MM',  'L_node',               '800',        'L_node = 800;';
  'S_floor_0.10',       'MM',  'S_floor_prctile',      '0.10',       'S_floor_prctile = 0.10;';
  'choice_wider_mask',  'MM',  'node_choice_rule',     'wider_mask', 'node_choice_rule = ''wider_mask'';';
  'other_sol_104_582',  'MM',  'force_other_solution', '[104 582]',  'force_other_solution = [104 582];';
  % --- pre-processing / hydraulic module (the three scripts) ---
  % n (17/12/2026, Teoria §9.20): grains only (Strickler), Limerinos (1970),
  % Ferguson (2007) with the depth of the baseline
  'n_0.030',            'ALL', 'n_manning',            '0.030',      'n_manning = 0.030;';
  'n_0.044',            'ALL', 'n_manning',            '0.044',      'n_manning = 0.044;';
  'n_0.049',            'ALL', 'n_manning',            '0.049',      'n_manning = 0.049;';
  'dx_5',               'ALL', 'dx',                   '5',          'dx = 5;';
  'dx_20',              'ALL', 'dx',                   '20',         'dx = 20;';
  'glitch_tol_0.10',    'ALL', 'glitch_tol',           '0.10',       'glitch_tol = 0.10;';
  'glitch_tol_0.30',    'ALL', 'glitch_tol',           '0.30',       'glitch_tol = 0.30;';
  % --- reference again, config as it is: restores Output_folder ---
  'reference_rerun',    'ALL', 'reference',            '-',          '';
};

if nargin < 1
    run_names = runs(:,1)';
end
sel = find(ismember(runs(:,1), run_names));
unknown = setdiff(run_names, runs(:,1));
if ~isempty(unknown)
    error('Unknown run names: %s', strjoin(unknown, ', '));
end

summary_file = fullfile(sens_dir, 'sensitivity_summary.csv');
nodes_file   = fullfile(sens_dir, 'sensitivity_nodes.csv');

% Metrics of the outputs now in Output_folder (the reference run, if nothing
% has been changed since): row "reference"
if nargin >= 1 && isfile(summary_file) && isfile(nodes_file)
    % only some runs: keep the results already in the files, replace the
    % rows of the runs that are repeated
    % the text columns are read as text: otherwise "value" is read as a
    % number and the values that are not numbers (mask, [104 582], -) are lost
    opts_S = detectImportOptions(summary_file, 'Delimiter', ',', 'TextType', 'string');
    opts_S = setvartype(opts_S, {'run', 'chain', 'parameter', 'value', 'psi_nodes'}, 'string');
    opts_N = detectImportOptions(nodes_file, 'Delimiter', ',', 'TextType', 'string');
    opts_N = setvartype(opts_N, {'run', 'type'}, 'string');
    S = readtable(summary_file, opts_S);
    N = readtable(nodes_file, opts_N);
    S = S(~ismember(S.run, string(run_names)), :);
    N = N(~ismember(N.run, string(run_names)), :);
else
    % complete analysis: new files, first row = outputs now in Output_folder
    [S, N] = collect_metrics(output_dir, 'reference', 'NONE', 'reference', '-');
    write_results(summary_file, S, nodes_file, N);
    fprintf('Sensitivity: metrics of the current outputs saved as "reference".\n');
end

for s = sel(:)'
    name = runs{s,1}; chain = runs{s,2};
    run_dir = fullfile(sens_dir, name);
    if ~isfolder(run_dir), mkdir(run_dir); end
    if ~strcmp(name, 'reference_rerun')       % the reference runs with the config as it is
        fid = fopen(override_file, 'w');
        fprintf(fid, '%% Written by SensitivityAnalysis.m (run %s); deleted at the end of the run\n%s%s\n', ...
            name, sprintf(fast), runs{s,5});
        fclose(fid);
    end
    cleaner = onCleanup(@() delete_if_exists(override_file));

    diary_file = fullfile(run_dir, 'log.txt');
    if isfile(diary_file), delete(diary_file); end
    diary(diary_file);
    fprintf('\n===== Sensitivity run %s: %s = %s (%s) =====\n', name, runs{s,3}, runs{s,4}, chain);
    t0 = tic;
    ok = true;
    try
        if strcmp(chain, 'ALL')
            run_isolated('Preprocessing_HydraulicModule');
        end
        run_isolated('MorphodynamicModule');
        run_isolated('ModuleComparison');
    catch err
        ok = false;
        fprintf(2, 'Sensitivity run %s FAILED: %s\n', name, err.message);
    end
    fprintf('Run %s: %.1f min\n', name, toc(t0) / 60);
    diary off;
    clear cleaner      % deletes the override file
    delete_if_exists(override_file);

    if ok
        copy_outputs(output_dir, run_dir);
        [row, nodes] = collect_metrics(output_dir, name, chain, runs{s,3}, runs{s,4});
        S = stack_rows(S, row);
        N = [N; nodes]; %#ok<AGROW>
    else
        S = stack_rows(S, empty_row(name, chain, runs{s,3}, runs{s,4}));
        if strcmp(chain, 'ALL') || strcmp(name, 'reference_rerun')
            warning(['Run %s failed: Output_folder may no longer hold the reference. ' ...
                     'Run SensitivityAnalysis({''reference_rerun''}) before any other use.'], name);
        end
    end
    write_results(summary_file, S, nodes_file, N);   % after every run: partial results are kept
end

T = S;
fprintf('\nSensitivity analysis: summary in %s\n', summary_file);
end

%% ------------------------------------------------------------------------
function run_isolated(script_name)
% Runs a script in the workspace of this function: its "clear" does not
% touch the workspace of SensitivityAnalysis.
run(script_name);
end

function delete_if_exists(f)
if isfile(f), delete(f); end
end

function copy_outputs(output_dir, run_dir)
cmp = fullfile(output_dir, '04_Validation', 'ModuleComparison');
files = {'GNSS_module_comparison_groups.csv', 'GNSS_module_comparison_stations.csv', ...
         'GNSS_baseline_groups.csv', 'GNSS_baseline_stations.csv', 'GNSS_baseline_parameters.csv', ...
         'DTM_difference_MM_minus_HM_stats.csv', 'discharge_balance_nodes.csv', ...
         'discharge_balance_segments.csv', 'GNSS_stations_reach_class.csv'};
for k = 1:numel(files)
    f = fullfile(cmp, files{k});
    if isfile(f), copyfile(f, run_dir); end
end
end

function row = empty_row(name, chain, par, val)
row = table(string(name), string(chain), string(par), string(val), 0, ...
    'VariableNames', {'run', 'chain', 'parameter', 'value', 'ok'});
end

function [row, nodes] = collect_metrics(output_dir, name, chain, par, val)
% Metrics of the outputs in Output_folder (see the header of this file)
cmp = fullfile(output_dir, '04_Validation', 'ModuleComparison');
G  = readtable(fullfile(cmp, 'GNSS_module_comparison_groups.csv'), 'TextType', 'string');
B  = readtable(fullfile(cmp, 'GNSS_baseline_groups.csv'), 'TextType', 'string');
P  = readtable(fullfile(cmp, 'GNSS_baseline_parameters.csv'));
D  = readtable(fullfile(cmp, 'DTM_difference_MM_minus_HM_stats.csv'));

row = empty_row(name, chain, par, val);
row.ok = 1;
groups = {'all stations', 'all'; 'multi-thread (all types)', 'mt'; 'other multi-thread', 'omt'; 'below bifurcation', 'bif'};
for k = 1:size(groups, 1)
    g = G(G.group == groups{k,1}, :);
    b = B(B.group == groups{k,1}, :);
    t = groups{k,2};
    if isempty(g) || isempty(b), continue, end
    row.(['N_st_' t])          = g.N_stations;
    row.(['RMSE_raw_' t])      = g.RMSE_raw;
    row.(['RMSE_HM_' t])       = g.RMSE_HM;
    row.(['RMSE_MM_' t])       = g.RMSE_MM;
    row.(['RMSE_base_' t])     = b.RMSE_baseline;
    row.(['ME_HM_' t])         = g.ME_HM;
    row.(['ME_MM_' t])         = g.ME_MM;
    row.(['ME_base_' t])       = b.ME_baseline;
    row.(['dRMSE_MM_HM_' t])   = g.dRMSE_MM_HM;
    row.(['dRMSE_MM_HM_lo_' t])= g.dRMSE_lo;
    row.(['dRMSE_MM_HM_hi_' t])= g.dRMSE_hi;
    row.(['n_MM_better_' t])   = g.n_MM_better;
    row.(['n_HM_better_' t])   = g.n_HM_better;
    row.(['p_sign_' t])        = g.p_sign_test;
    row.(['dRMSE_base_HM_' t])    = b.dRMSE_baseline_HM;
    row.(['dRMSE_base_HM_lo_' t]) = b.dRMSE_baseline_HM_lo;
    row.(['dRMSE_base_HM_hi_' t]) = b.dRMSE_baseline_HM_hi;
end
row.h0 = P.h0_m;
row.P95_abs_MM_HM = D.P95_abs;

% Node solutions (workspaces of the two modules)
tag = '2025';
hm = load(fullfile(output_dir, '02_HydraulicModule', sprintf('HM_workspace_%s.mat', tag)), 'all_centerlines', 'bif_info');
mm = load(fullfile(output_dir, '03_MorphodynamicModule', sprintf('MM_workspace_%s.mat', tag)), ...
    'psi_all', 'psi_hyd_all', 'bif_type_all', 'Sb_all', 'S_node_all', 'beta_all', 'bif_nsol_all');
type_names = {'fallback', 'balanced', 'asymmetric', 'branch without discharge'};
nb = size(hm.bif_info, 1);
node = zeros(nb,1); psi = NaN(nb,1); psi_hyd = NaN(nb,1); Sb_S0 = NaN(nb,1); beta = NaN(nb,1); nsol = NaN(nb,1);
type = strings(nb,1);
for b = 1:nb
    node(b) = hm.bif_info{b,1};
    im = find(hm.all_centerlines(:,1) == node(b), 1);
    psi(b) = mm.psi_all(im);  psi_hyd(b) = mm.psi_hyd_all(im);
    Sb_S0(b) = mm.Sb_all(im) / mm.S_node_all(im);
    beta(b) = mm.beta_all(im); nsol(b) = mm.bif_nsol_all(im);
    if isfinite(mm.bif_type_all(im)), type(b) = type_names{mm.bif_type_all(im) + 1}; else, type(b) = "not computed"; end
end
nodes = table(repmat(string(name), nb, 1), node, type, psi, psi_hyd, Sb_S0, beta, nsol, ...
    'VariableNames', {'run', 'node', 'type', 'psi', 'psi_hyd', 'Sb_over_S0', 'beta', 'n_solutions'});
row.n_asymmetric = sum(type == "asymmetric");
row.n_balanced   = sum(type == "balanced");
ok = type == "asymmetric" | type == "balanced";
if any(ok)
    row.Sb_S0_min = min(Sb_S0(ok));
    row.Sb_S0_max = max(Sb_S0(ok));
else
    row.Sb_S0_min = NaN;  row.Sb_S0_max = NaN;
end
row.psi_nodes = string(strjoin(arrayfun(@(k) sprintf('%d:%.2f', node(k), psi(k)), find(ok)', 'UniformOutput', false), ' '));
end

function write_results(summary_file, S, nodes_file, N)
writetable(S, summary_file);
writetable(N, nodes_file);
end

function T = stack_rows(A, B)
% Vertical concatenation of two tables with possibly different columns (a
% failed run has only the first columns): the missing ones are filled with
% NaN (numbers) or "" (text)
vars = unique([A.Properties.VariableNames, B.Properties.VariableNames], 'stable');
A = add_missing(A, B, vars); B = add_missing(B, A, vars);
T = [A(:, vars); B(:, vars)];
end

function T = add_missing(T, other, vars)
for k = 1:numel(vars)
    v = vars{k};
    if ~ismember(v, T.Properties.VariableNames)
        if isstring(other.(v))
            T.(v) = strings(height(T), 1);
        else
            T.(v) = NaN(height(T), 1);
        end
    end
end
end
