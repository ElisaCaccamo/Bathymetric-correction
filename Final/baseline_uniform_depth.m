function [Tgroup, Tst, info] = baseline_uniform_depth(T_hm, T_mm, S, mask_wet, R_dtm, ws_hm, Q, n_manning, out_dir, opts)
% BASELINE_UNIFORM_DEPTH  Simple baseline without the network: the whole
% river is treated as ONE channel and the same uniform-flow depth h0 is
% subtracted from the water surface in every wet pixel.
%
% WHY. The method of the paper reconstructs the bed with a network of
% segments (topology, discharge split at the bifurcations and sum at the
% confluences, node system of the morphodynamic module). The baseline uses
% the same data (raw DTM, wet-area mask, flight discharge Q, Manning n) but
% none of this: the difference between the baseline and the hydraulic module
% measures how much the network adds.
%
% HOW
%   h0 = ( Q n / (W_axis sqrt(S)) )^(3/5)        (Manning, wide rectangular section)
%   W_axis  = A_wet / L                           mean wet width of all the channels together
%   S  = - slope of the straight line fitted to the water surface z_DTM along
%        the same path (least squares)
%   bed = raw DTM - h0                       in every wet pixel (raw DTM = water surface)
% A_wet is the area of the wet-area mask at the flight (all the wet pixels,
% also those of the segments without discharge). L is the length of the valley
% axis, measured along the main path of the hydraulic network from the
% network head to the outlet (at every bifurcation the branch with the larger
% discharge): the network is used only to measure this length, not to
% compute the depth.
%
% VALIDATION. Same points, stations and statistics as compare_modules_gnss
% (residual e = DTM at the point - mean in situ elevation of the station;
% only the valid points inside the corrected area of both modules). Since the
% raw DTM at a wet point is the water surface, the residual of the baseline
% is simply e_raw - h0.
%
% OUTPUTS (out_dir)
%   GNSS_baseline_groups.csv    one row per group (reach types, all multi-thread
%                               types together, all stations,
%                               all without opts.exclude): RMSE and ME of raw
%                               DTM, baseline, HM, MM; station-bootstrap 95%
%                               intervals; paired RMSE differences raw - baseline
%                               and baseline - HM; sign test HM vs baseline
%   GNSS_baseline_stations.csv  one row per station
%   GNSS_baseline_parameters.csv  h0, W_axis, L, S, A_wet, Q, n
%
% opts (optional struct): exclude (default {'s006'}), B (default 2000),
%   tie_tol (default 0.001 m), as in compare_modules_gnss.

if nargin < 10, opts = struct(); end
if ~isfield(opts, 'exclude'), opts.exclude = {'s006'}; end
if ~isfield(opts, 'B'), opts.B = 2000; end
if ~isfield(opts, 'tie_tol'), opts.tie_tol = 0.001; end
if ~isfolder(out_dir), mkdir(out_dir); end
rng(1);

%% 1) Wet area
cell_area = abs(R_dtm.CellExtentInWorldX * R_dtm.CellExtentInWorldY);
A_wet = nnz(mask_wet) * cell_area;

%% 2) Valley axis: main path of the network, head -> outlet
ac  = ws_hm.all_centerlines;            % [ID X Y z_DTM W_mask segment_code ...]
sid = ws_hm.sections_ids;               % [ID_start ID_end] of every segment
nseg = size(sid, 1);
row_of = containers.Map(ac(:,1), 1:size(ac,1));
succ = cell(nseg, 1);                   % downstream segment(s) of every segment
for s = 1:nseg
    for p = reshape(ws_hm.predecessor{s}, 1, [])
        succ{p}(end+1) = s;
    end
end
rows = [];
s = ws_hm.network_root;
visited = false(nseg, 1);
while ~isempty(s) && ~visited(s)
    visited(s) = true;
    r1 = row_of(sid(s,1));  r2 = row_of(sid(s,2));
    if r2 >= r1, r = (r1:r2)'; else, r = (r1:-1:r2)'; end
    if any(ac(r,6) ~= ac(r1,6))         % rows of the segment not contiguous: use its code
        r = find(ac(:,6) == ac(r1,6));
        if norm(ac(r(1),2:3) - ac(r1,2:3)) > norm(ac(r(end),2:3) - ac(r1,2:3)), r = flipud(r); end
    end
    rows = [rows; r]; %#ok<AGROW>
    nxt = succ{s};
    if numel(nxt) > 1                   % bifurcation: branch with the larger discharge
        qn = arrayfun(@(k) ws_hm.Q_map(row_of(sid(k,1))), nxt);
        [~, k] = max(qn);
        nxt = nxt(k);
    end
    s = nxt;
end
xy = ac(rows, 2:3);
dist = [0; cumsum(hypot(diff(xy(:,1)), diff(xy(:,2))))];
z = ac(rows, 4);
okz = isfinite(z);
p = polyfit(dist(okz), z(okz), 1);
L = dist(end);
S_axis = -p(1);
if ~(S_axis > 0)
    error('baseline_uniform_depth: the water surface along the valley axis does not slope downstream (S = %.3g).', S_axis);
end

%% 3) Uniform depth
W_axis = A_wet / L;
h0 = (Q * n_manning / (W_axis * sqrt(S_axis)))^(3/5);
info = table(h0, W_axis, L, S_axis, A_wet, Q, n_manning, numel(unique(ac(rows,6))), ...
    'VariableNames', {'h0_m','W_axis_m','L_m','S','A_wet_m2','Q_m3s','n_manning','n_segments_on_axis'});
fprintf('\nSimple baseline (no network): A_wet = %.0f m2, L = %.0f m, W_axis = A_wet/L = %.1f m, S = %.2e, h0 = %.3f m\n', ...
    A_wet, L, W_axis, S_axis, h0);
writetable(info, fullfile(out_dir, 'GNSS_baseline_parameters.csv'));

%% 4) Residuals at the validation points (same points as compare_modules_gnss)
name_hm = T_hm.PointName;  if ~iscell(name_hm), name_hm = cellstr(name_hm); end
name_mm = T_mm.PointName;  if ~iscell(name_mm), name_mm = cellstr(name_mm); end
st_hm   = T_hm.Station;    if ~iscell(st_hm),   st_hm   = cellstr(st_hm);   end
[tf, loc] = ismember(name_hm, name_mm);
ok = tf & logical(T_hm.valid) & logical(T_hm.inside_corrected_area);
loc(~tf) = 1;
ok = ok & logical(T_mm.valid(loc)) & logical(T_mm.inside_corrected_area(loc));
e_raw  = T_hm.res_orig;
e_base = e_raw - h0;               % raw DTM = water surface at a wet point
e_hm   = T_hm.res_corr;
e_mm   = nan(size(e_hm));
e_mm(tf) = T_mm.res_corr(loc(tf));

stations = S.Station;  if ~iscell(stations), stations = cellstr(stations); end
cls = S.reach_class;   if ~iscell(cls), cls = cellstr(cls); end
ns = numel(stations);
n  = zeros(ns,1);
SS = zeros(ns,4);   % [raw baseline HM MM]
SM = zeros(ns,4);
for k = 1:ns
    sel = ok & strcmp(st_hm, stations{k});
    E = [e_raw(sel), e_base(sel), e_hm(sel), e_mm(sel)];
    n(k) = nnz(sel);
    SS(k,:) = sum(E.^2, 1);
    SM(k,:) = sum(E, 1);
end
rmse_st = sqrt(SS ./ n);
me_st   = SM ./ n;
d_st    = rmse_st(:,2) - rmse_st(:,3);          % RMSE baseline - HM at the station [m]
closer  = repmat({'tie'}, ns, 1);
closer(d_st >  opts.tie_tol) = {'HM'};
closer(d_st < -opts.tie_tol) = {'baseline'};
Tst = table(stations, cls, n, me_st(:,1), me_st(:,2), me_st(:,3), rmse_st(:,1), rmse_st(:,2), rmse_st(:,3), ...
    100 * d_st, closer, 'VariableNames', {'Station','reach_class','n_points','ME_raw','ME_baseline','ME_HM', ...
    'RMSE_raw','RMSE_baseline','RMSE_HM','dRMSE_baseline_HM_cm','closer'});

%% 5) Groups with station (cluster) bootstrap, as in compare_modules_gnss
class_order = {'single channel','below bifurcation','below confluence','other multi-thread','no flow'};
class_order = class_order(ismember(class_order, cls));
excl = ismember(stations, opts.exclude);
gname = {};  gsel = {};
for c = 1:numel(class_order)
    gname{end+1} = class_order{c};  gsel{end+1} = strcmp(cls, class_order{c}); %#ok<AGROW>
end
% all the multi-thread types together (below a bifurcation, below a
% confluence, other multi-thread): main group for the MM - HM comparison
% (decision 30/11/2026). In the single channel the two modules have the same
% discharge and bed by construction; the four types are only descriptive.
in_mt = ~ismember(cls, {'single channel','no flow'});
if any(in_mt)
    gname{end+1} = 'multi-thread (all types)';  gsel{end+1} = in_mt;
    if any(in_mt & excl)
        gname{end+1} = ['multi-thread (all types) without ' strjoin(opts.exclude(:)', ', ')];
        gsel{end+1}  = in_mt & ~excl;
    end
end
gname{end+1} = 'all stations';  gsel{end+1} = true(ns,1);
if any(excl)
    gname{end+1} = ['all without ' strjoin(opts.exclude(:)', ', ')];
    gsel{end+1}  = ~excl;
end
vn = {'N_stations','N_points','RMSE_raw','RMSE_baseline','RMSE_HM','RMSE_MM','ME_raw','ME_baseline','ME_HM','ME_MM', ...
      'RMSE_baseline_lo','RMSE_baseline_hi','ME_baseline_lo','ME_baseline_hi', ...
      'dRMSE_raw_baseline','dRMSE_raw_baseline_lo','dRMSE_raw_baseline_hi', ...
      'dRMSE_baseline_HM','dRMSE_baseline_HM_lo','dRMSE_baseline_HM_hi', ...
      'n_HM_better','n_baseline_better','n_ties','p_sign_test'};
q = @(v) [prctile_simple(v, 2.5), prctile_simple(v, 97.5)];
ng = numel(gname);
R = nan(ng, numel(vn));
for g = 1:ng
    idx = find(gsel{g});  m = numel(idx);
    rm = sqrt(sum(SS(idx,:), 1) / sum(n(idx)));
    me = sum(SM(idx,:), 1) / sum(n(idx));
    rb = nan(opts.B, 4);  mb = nan(opts.B, 4);
    for b = 1:opts.B
        j = idx(randi(m, m, 1));
        rb(b,:) = sqrt(sum(SS(j,:), 1) / sum(n(j)));
        mb(b,:) = sum(SM(j,:), 1) / sum(n(j));
    end
    k_hm = nnz(d_st(idx) >  opts.tie_tol);
    k_bl = nnz(d_st(idx) < -opts.tie_tol);
    R(g,:) = [m, sum(n(idx)), rm, me, q(rb(:,2)), q(mb(:,2)), ...
              rm(1) - rm(2), q(rb(:,1) - rb(:,2)), ...      % RMSE reduction of the baseline vs raw DTM
              rm(2) - rm(3), q(rb(:,2) - rb(:,3)), ...      % > 0: HM better than the baseline
              k_hm, k_bl, m - k_hm - k_bl, sign_test(k_hm, k_bl)];
end
Tgroup = array2table(R, 'VariableNames', vn);
Tgroup.group = gname(:);

fprintf('Comparison raw / simple baseline / hydraulic (HM) / morphodynamic (MM), 95%% station-bootstrap intervals\n');
fprintf('%-38s %3s %4s | %-6s | %-28s | %-6s | %-6s | %-24s | %-24s | %s\n', 'group', 'st', 'pts', 'raw', ...
    'baseline [interval] ME', 'HM', 'MM', 'raw - baseline', 'baseline - HM', 'closer: HM / baseline / ties, sign test');
for g = 1:ng
    r = R(g,:);
    fprintf('%-38s %3d %4d | %.2f | %.2f [%.2f-%.2f] ME %+.2f | %.2f | %.2f | %+.3f [%+.3f, %+.3f] | %+.3f [%+.3f, %+.3f] | %d / %d / %d  p=%.2g\n', ...
        gname{g}, r(1), r(2), r(3), r(4), r(11), r(12), r(8), r(5), r(6), r(15), r(16), r(17), r(18), r(19), r(20), ...
        r(21), r(22), r(23), r(24));
end
fprintf(['RMSE in m. raw - baseline > 0: the baseline improves the raw DTM. baseline - HM > 0: the hydraulic module ' ...
    'is better than the baseline. Ties: |dRMSE| <= %.1f mm at a station.\n'], 1000 * opts.tie_tol);

writetable(Tgroup, fullfile(out_dir, 'GNSS_baseline_groups.csv'));
writetable(Tst, fullfile(out_dir, 'GNSS_baseline_stations.csv'));
end

%% ------------------------------------------------------------------------
function v = prctile_simple(x, p)
% Percentile without the Statistics Toolbox (linear interpolation).
x = sort(x(isfinite(x)));
if isempty(x), v = NaN; return; end
pos = 1 + (numel(x) - 1) * p / 100;
lo = floor(pos);  hi = ceil(pos);
v = x(lo) + (pos - lo) * (x(hi) - x(lo));
end

function p = sign_test(k1, k2)
% Two-sided exact sign test (ties already excluded).
nn = k1 + k2;
if nn == 0, p = NaN; return; end
k = min(k1, k2);
i = 0:k;
logc = gammaln(nn + 1) - gammaln(i + 1) - gammaln(nn - i + 1) - nn * log(2);
p = min(1, 2 * sum(exp(logc)));
end
