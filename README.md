# Surface and bottom marine heatwaves across global marine ecoregions

Here we provide the MATLAB codes used to compare surface and bottom marine heatwaves (MHWs) in 229 marine ecoregions during 1993–2025.

## [code](code)

- `prepare_domain.m`, `read_month.m` - Select GLORYS grid cells shallower than 400 m in each marine ecoregion and read daily temperature and mixed layer depth (MLD).
- `detects.m`, `detect_mhw.m` - Detect surface and bottom MHWs separately using the 1993–2022 climatology. The detector is adapted from [m_mhw](https://github.com/ZijieZhaoMMHW/m_mhw1.0).
- `mean_and_trend.m`, `annual_linear_trend.m` - Calculate the means and linear trends of frequency, maximum intensity, duration, cumulative intensity and MHW days.
- `mhw_overlap.m` - Identify surface-only, bottom-only and concurrent MHW days.
- `run_region.m`, `combine_regions.m`, `area_mean.m` - Process individual ecoregions, combine the results and relate surface–bottom differences to mean MLD divided by bottom depth.
- `prepare_glodap.m`, `match_glodap.m`, `cruise_bootstrap.py` - Compare GLORYS with GLODAPv3. The Python script retains the original NumPy sampling sequence for the 2,000 cruise bootstrap replicates.
- `prepare_maps.m`, `draw_figures.m` - Plot Figs. 1–5 and Figs. S1–S4.
- `example_used.m`, `check_paper.m` - Run the overlap and trend examples and check the global results.

## [sh](sh)

- `config.sh`, `upload.sh` - Set the paths and upload the codes to Gadi.
- `submit.sh`, `run.sh` - Submit and run the PBS jobs.

## An example of using `mhw_overlap.m`

Here we use two bottom MHWs, one crossing 1 January and the other occurring in the absence of a surface MHW. No data files are required. Run the following from the repository folder.

```matlab
addpath('code','-begin')
time=datenum(1999,1,1):datenum(2000,12,31);
surface=nan(1,numel(time));
bottom=surface;
surface(363:367)=[1 2 3 2 1];
bottom(365:370)=[1 2 3 4 3 2];
bottom(501:505)=2;

[days,fraction,R,missed]=mhw_overlap(surface,bottom)
[mean_metric,annual_metric,trend,p,n_year]=mean_and_trend(bottom,time);
```

The first three columns of `days` give 2 surface-only days, 8 bottom-only days and 3 concurrent days. Of the 8 bottom-only days, 5 belong to an event with no surface overlap and 3 to an event with partial overlap. Here R is 8/5 (bottom-only days divided by surface MHW days). The fraction of bottom MHW days without a surface MHW is 8/11.

Each event counts once in the long-term mean frequency (2 events in 2 years). The first event contributes to annual frequency and event characteristics in both years. Only the days falling in each year count towards annual MHW days. We use MATLAB's `regress` with an intercept and calendar year as the only predictor. Each fit uses at least three years with finite values and retains the spacing between years. For constant series we set the slope to zero and the p value to one.

## Data and requirements

The analysis uses MATLAB with the Mapping, Image Processing, and Statistics and Machine Learning Toolboxes. The figures use [M_Map](https://www.eoas.ubc.ca/~rich/map.html) and nclCM. Add both plotting libraries to the MATLAB path. The bootstrap uses Python 3 with NumPy and SciPy.

Use [GLORYS12V1](https://doi.org/10.48670/moi-00021), the Marine Ecoregions of the World (MEOW) polygons and the [GLODAPv3 merged file](https://www.ncei.noaa.gov/data/oceans/ncei/ocads/data/0315582/GLODAPv3_Merged_Master_File.mat). Data are not included. Keep the shapefile sidecars together. The monthly files follow the same layout for January 1993 through December 2025.

```text
data/
    MEOW-TNC/meow_ecos.shp
    GLO-MFC_001_030_mask_bathy.nc
    GLORYS_surfaceT/1993/GLORYS12_surfaceT_daily_199301.nc
    GLORYS_bottomT/1993/GLORYS12_bottomT_daily_199301.nc
    GLORYS_mlotst/1993/GLORYS12_mlotst_daily_199301.nc
    GLODAPv3_Merged_Master_File.mat
```

Use daily thetao at the first model level (0.494 m), bottomT and mlotst on the native longitude–latitude grid. The surface file retains the depth coordinate. The bathymetry file supplies deptho in metres.

## Running the analysis

```matlab
addpath('code','-begin')
root='data';
out='outputs';
bathy=fullfile(root,'GLO-MFC_001_030_mask_bathy.nc');
prepare_domain(fullfile(root,'MEOW-TNC','meow_ecos.shp'),bathy,out)

% One small ecoregion
run_region(20169,root,bathy,out)

% The remaining ecoregions can also be processed in parallel on Gadi
codes=readmatrix(fullfile(out,'regions.txt'));
for i=1:numel(codes)
    if codes(i)~=20169
        run_region(codes(i),root,bathy,out)
    end
end
combine_regions(out)
check_paper(out)
prepare_maps(out,bathy)
draw_figures(out,{'Fig1','Fig2','Fig3','Fig4','Fig5','FigS1','FigS2','FigS4'})
```

The regional files contain the grid-cell means, trends per decade, nominal p values, numbers of years, daily counts and relative MLD. The combined results are saved in `cells.mat` and `summary.mat`. Means use cosine latitude weights. Spatial correlations use unweighted grid cells. Fig. 5g averages within-ecoregion correlations by area. The 720,261 shallow cells include 719,782 with complete temperature series at both depths.

For Fig. S3, run the following in MATLAB, with Python available on the system path.

```matlab
prepare_glodap(fullfile(root,'GLODAPv3_Merged_Master_File.mat'),bathy,out);
match_glodap(root,out)
status=system('python3 code/cruise_bootstrap.py outputs');
assert(status==0)
draw_figures(out,'FigS3')
```

To check an existing copy of the study archive, use `load_archive(archive,'archive_check')` followed by `check_paper('archive_check',fullfile(archive,'plotting','ERC_plot.mat'))`. The archive contains the original grid metrics, overlap counts and coverage records. The optional test `check_daily(fullfile(archive,'inputs','test_20169'))` compares daily series and annual statistics for three grid cells.

## Running on Gadi

Set BASE to a directory on Gadi before running `bash sh/upload.sh`. Set PROJECT, STORAGE, DATA, OUT and the MATLAB licence module in `sh/config.sh` or the shell on Gadi. Use absolute paths on the cluster. Check each stage has finished before submitting the next one. The regional jobs are independent.

```bash
bash sh/submit.sh prepare
# After prepare, check the job list and submit one job per ecoregion
bash sh/submit.sh all --dry-run
bash sh/submit.sh all
# After all regional jobs finish
bash sh/submit.sh combine
# After combine
bash sh/submit.sh maps
```

Use `bash sh/submit.sh 20169` for one ecoregion or `bash sh/submit.sh glodap` for the temperature comparison after domain preparation. For local plotting use MATLAB with `-nodisplay`. The PNG files are saved at 300 dpi in the figures subfolder.
