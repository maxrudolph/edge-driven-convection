function run = find_run(runs, h_km, log10_mu)
%FIND_RUN Pick one model from the cell array in runs.mat.
match = cellfun(@(r) r.h_km == h_km && r.log10_mu == log10_mu, runs);
assert(nnz(match) == 1, 'No unique run for %g km, 1e%d Pa s.', h_km, log10_mu);
run = runs{match};
end
