disp("Analyzing data");

data = parquetread("../data/raw/data.parquet");
v = data.voltage;

% Summary statistics, for the paper to cite
results.n_samples = numel(v);
results.mean_voltage = mean(v);
results.std_voltage = std(v);
results.max_voltage = max(v);
mkdir("../results");
fid = fopen("../results/stats.json", "w");
fprintf(fid, "%s\n", jsonencode(results, PrettyPrint=true));
fclose(fid);

% Samples in each voltage range, as CSV and as a LaTeX table
edges = 0:0.25:1;
counts = histcounts(v, edges)';
range = compose("%.2f--%.2f", edges(1:end-1)', edges(2:end)');
summary = table(range, counts, 100 * counts / numel(v), ...
    VariableNames=["range", "count", "percent"]);
mkdir("../tables");
writetable(summary, "../tables/summary.csv");
fid = fopen("../tables/summary.tex", "w");
fprintf(fid, "\\begin{tabular}{lrr}\n\\hline\n");
fprintf(fid, "Voltage range & Samples & Percent \\\\\n\\hline\n");
for i = 1:height(summary)
    fprintf(fid, "%s & %d & %.1f \\\\\n", summary.range(i), ...
        summary.count(i), summary.percent(i));
end
fprintf(fid, "\\hline\n\\end{tabular}\n");
fclose(fid);
