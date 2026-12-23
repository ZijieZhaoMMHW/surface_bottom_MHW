function check_paper(folder,reference)
%check_paper - Check global statistics and optional archived figure data
a=load(fullfile(folder,'summary.mat'));
assert(a.n_complete==719782 && a.n_missed==719780 && numel(a.codes)==229)
assert(max(abs(a.J(end,:)-[33.16374 38.02442 28.81184 21.93032 16.09410 .68000]))<1e-5)
assert(abs(a.missed(end)-61.09569)<1e-5 && abs(a.area_R_gt_one-14.51553)<1e-5)
assert(isequal(a.S3(:,1)',[719753 643841 492175]))
assert(isequal(a.S2(:,2)',[719782 718324 1458]))
assert(nnz(a.H(:,1)<0 & a.H(:,2)<.05)==221)
assert(all(abs(sum(a.D(:,1:3),2)-100)<1e-8))
if nargin>1
    b=load(reference);
    for key={'codes','A','L','R','K','P','D','J','H','rh'}
        x=double(a.(key{1})); y=double(b.(key{1}));
        if isvector(x), x=x(:); y=y(:); end
        assert(isequal(size(x),size(y)) && isequal(isfinite(x),isfinite(y)),key{1})
        err=max(abs(x(:)-y(:)),[],'omitnan');
        fprintf('%s max error %.3g\n',key{1},err)
        assert(err<1e-8)
    end
end
disp('Paper checks passed')
end
