
# Omnium Genomic Viewer Reference Manual
<div align="center">
<img src="GV_scheme.png" width="60%"/>
</div>

**Version:** 1.2.0

**Description:** Omnium Genomic Viewer is a cross-platform application for visualizing
and analyzing genomic data hosted in a Docker container.

------------------------------------------------------------------------

## Table of Contents

<details open>
<summary>&nbsp;</summary>

1.  [Configuration](#configuration)
2.  [File Formats](#file-formats)
3.  [Features and Usage](#features-and-usage)
4.  [Sharing sessions](#sharing-sessions)
5.  [Tutorial](#tutorial)
6.  [Limitations](#limitations)
7.  [Getting Help](#getting-help)
8.  [References and Links](#references-and-links)

</details>

------------------------------------------------------------------------

## Configuration

<details open>
<summary>&nbsp;</summary>

***Omnium Genomic Viewer*** uses a *configuration file* to load the genomic 
datasets to be visualized. This is the only required input for starting a
session. It defines which data are loaded and how they are visualized.

During [***Omnium Genomic Viewer*** installation](../README.md#installation)
a pre-filled example *configuration file*, named `OmniumGV_tutorial_config.yml`,
is saved automatically in a local folder of your choice, together with the 
tutorial data.

### Example configuration file

The example *configuration file* is reported below. Guidelines for how to fill
it are present as comments in the file itself (after the `#` mark). In addition,
all fields and features are explained in detail in the following sections.

```
# Rules for any type of data category "X" (e.g. "bw", "bed", "hic", ...)
# - X.dir A subdirectory in "data.dir" containing files listed in "X.file"
#   section. An empty string indicates we have files in the path specified
#   by "data.dir" (the root directory).
# - X.file: A single file name "file1" or a list of files
#   ["file1", "file2", ...] residing in directory "X.dir". If X.file is the
#   empty string (""), no data are loaded and X.names must be empty, too.
# - X.names: A single label "lab1" or a list of labels ["lab1", "lab2", ...]
#   with the same number of entries as listed in X.files. These are the labels
#   shown in the data tracks. Must be the empty string if X.file is empty.

# Omnium Genomic Viewer is always using "default" section.
default:

  # Root directory of all data files and subdirectories. The directory has
  # been set during installation and is mapped to this name, but subdirectories
  # can be created within "data".
  data.dir: "data"
  
  # Reference genome (choose one among: "hg19", "hg38", "T2T", "mm10", "mm39")
  ref.genome: "hg38"

  # bigWig directory
  bw.dir: "GSE212908_RAW_ATAC_bigwig"
  bw.file: ["GSM6560954_cortex_12_treat_pileup_chr5.bw",
            "GSM6560956_cortex_15_treat_pileup_chr5.bw"]
  bw.names: ["Kidney cortex 12", "Kidney cortex 15"]
  # BEDPE files section.
  bedpe.dir: "GSE212910_RAW_HiC_bedpe"
  bedpe.file: "GSM6560960_mustache_0.1_0.2_out.diffloops_in_cortex_2_chr5.bedpe"
  bedpe.names: ["HiC arches"]
  # BED files section.
  bed.dir: "GSE212908_ATAC_peaks"
  bed.file: "GSE212908_RAM012_013_015_peak_masterlist_chr5.bed"
  bed.names: ["ATAC peaks"]
  # HiC files section.
  hic.dir: "GSE212910_RAW_HiC"
  hic.file: "GSM7749626_Cortex_partitioned_donor5_DM_chr5_50000.ginteractions.tsv.short.sorted.hic"
  hic.names: ["HiC cortex"]
  # GWAS files section.
  gwas.dir: "GWAScatalog_KidneyDisease"
  gwas.file: "26831199-GCST003374-EFO_0003884.h.relocatedCol_chr5.tsv"
  gwas.names: ["GWAS CKD"]
  # Categorical BED files section.
  cat.dir: ""
  cat.file: "regulatory_elements_hg38_chr5.bed"
  cat.names: ["Regulatory Elements"]

  # File with user-defined list of coordinates - can be used for exchanging
  # views between collaborators or for keeping a personal list of regions of
  # interest.
  reg.dir: ""
  reg.file: "Example_region_table.bed"
  
    # Comments to share with collaborators reproducing this working session
  notes: "This is the <b>demo dataset</b> provided with Omnium Genomic Viewer, 
          it is limited to data on: \n\n
          - <b>chromosome 5</b>; \n
          - of the <b>human reference genome hg38</b>. \n\n
          Have fun using our app! :)"
  
```

### Configuration file format and structure

The ***Omnium Genomic Viewer's*** *configuration file* uses YAML syntax,
consisting of `key: value` pairs. All the keys present in the example file must
be preserved, but their order is not relevant. Comments are supported using `#`.

The file is parsed in R using `config::get()`, which internally relies on a YAML
parser.

The *configuration file* consists of a single `default` section. `dafault` is a
required key for the correct recognition of your *configuration file*.  Within
this section, the base directory containing all your data is specified in the
`data.dir` key. Moreover, each supported genomic [file type](#file-formats) has
its own group of keys.

Each group follows the same pattern:

- `*.dir` — subdirectory relative to `data.dir`;

- `*.file` — a single file name or a list of file names;

- `*.names` — list of sample names that will be used when displaying the
  respective tracks specified by `*.file`. This implies that the number of items
  in `*.file` and `*.names` has to be the same.

**Notes:** The `*.names` field is present for all file groups except for `reg.dir`
and `reg.file`.

Short notes or messages defined by the user can be shown at startup through the 
`notes` key.

A single occurrence of each key must always be present for each file group.
Duplicated keys are not allowed and will throw an error during parsing.

### How to correctly specify the keys' values

Specifying the values in the correct format is fundamental to ensure your files
are searched and displayed properly. The rules to fill each type of key are
explained below:

1) The `data.dir` field accepts a quoted directory name. The first subdirectory
must be `data`, but successive subdirectories can be specified
(e.g. `"data/experiment_1/replicate_1"`) in order to allow separation of
visualizations. ***Omnium Genomic Viewer*** runs within a Docker container and
therefore cannot access file outside that container. Therefore, one directory
is passed to the application, which is the `data` subdirectory of the 
directory that has been specified upon installation.

2) The `ref.genome` field accepts one of the built-in genomes available through
***Omnium Genomic Viewer***. It must be quoted and specified as one of the 
following: "hg19", "hg38", "T2T", "mm10" or "mm39". This field only accepts one
single entry and cannot be empty.


3) The `*.dir` field relative to file type groups accepts:

  - a full directory name (e.g. `"RNAseq"`), paths with subdirectories are also
    allowed (e.g. `"RNAseq/untreated"`);

  - an empty string `""` for the base directory as given by `data.dir`.

4) The `*.file` field accepts:

  - a single full file name (e.g. `"RNAseq_sample1_rep1.bed"`);

  - a list of full file names whose order will be preserved for plotting
    (e.g. `["GSM6560954_cortex_12_treat_pileup.bw", "GSM6560956_cortex_15_treat_pileup.bw"])`

  - an empty string `""` for no file. Then, the respective `*.names` field
    must also be an empty string.

5) The `*.names` field accepts:

  - a single track name;

  - a list of track names (e.g. `["sample1", "sample2", ...]`).

  - an empty string `""` for no names, but `*.file` must be empty in this
    case, too.

    Track names are displayed in the order as they appear in `*.names` next to
    the data tracks specified by `*.file` and thus define pairs of track name
    (`*.names`)/data file (`*.file`). In short, the _i_-th track specified in
    `*.file` will be named with the _i_-th item listed in `*.names`.

6) The `notes` field accepts plain text or HTML markup text.

### Error handling

After loading, the configuration is explicitly validated by
***Omnium Genomic Viewer***:

- YAML syntax errors are detected at load time;

- Required keys are checked for presence;

- Unknown or misspelled keys are rejected;

If the configuration is invalid, the application throws immediately an error.
To speed up discovery of configuration file errors, checking is done at the
very beginning, even before libraries are loaded.


### How files are discovered

If no syntax error is detected in the configuration file,
***Omnium Genomic Viewer*** constructs file paths for each file type group as 
follows:

- The base directory is taken from the `data.dir` key and must exist;

- The subdirectory defined in `*.dir` is appended (if provided) and must exist;

- Files specified in `*.file` are searched within that directory and must exist.

Errors are reported before startup of the GUI if any of the above points is not
fulfilled.

### Disabling a file type

If no data of a given type should be loaded, all corresponding fields must be
defined but left empty.

This is done by setting the two fields `*.file` and `*.names` to the empty
string, `""`. For consistency, we recommend to set `*.dir` to the empty string,
too, even though this is not needed (it just means to search for any files in
the directory given by `data.dir`). Leaving out or commenting out sections is
not supported and will result in an error during parsing.

</details>

------------------------------------------------------------------------

## File Formats

The following section will describe the file formats that can be imported in
**Omnium Genomic Viewer**, mentioning if there are specific requirements and for
which track plot they are useful.

<details open>
<summary>bigwig</summary>

### bigWig

Most of the 2D NGS datasets are stored as bigWig file format, which represents
values along the genome, such as read coverage, signal intensity, or enrichment
scores. BigWig files are indexed binary files allowing fast access of selected
portions.

The most common data types that can be loaded through a bigWig file are
ChIP-seq, CUT&Tag, ATAC-seq, RNA-seq and any genome-wide quantitative signal
dataset.

For more details on the bigWig track format see the [UCSC web
portal](https://genome.ucsc.edu/goldenpath/help/bigWig.html).

</details>

<div>
<details open>
<summary>BED</summary>

### BED

[BED files](https://www.ensembl.org/info/website/upload/bed.html) are used to
store genomic range annotations, which can be for instance ChIP-seq or
ATAC-seq peaks. BED files can contain a variable number of columns with
mandatory and optional information. For the purposes of ***Omnium Genomic Viewer***
only three fields are strictly necessary in this tab-separated file:
**chromosome name**, **start**, **end**. For example:

```
chr1  213941196  213942363
chr1  213942363  213943530
chr1  213943530  213944697
```

Make sure that your file does not have a header with column names (like `chr`,
`start`, `end`, or a comment `#`) to ensure proper reading of the file.
Always specify "chr" before the chromosome number for all the [built-in reference
genomes](#reference-genome) (i.e. "chr1", not "1" and not trailing zeroes
"chr01").
Additional columns are allowed, those will be displayed in the [*Data*
navigation tab](#data-subsetting), but are ignored for plotting.

</details>
</div>

<div>
<details open>
<summary>Categorical BED</summary>

### Categorical BED

In addition to the standard BED file, ***Omnium Genomic Viewer*** also accepts
categorical BED files which are structured like the standard BED but have an
additional required column, assigning the corresponding genomic range to a
user-defined category. In addition, categorical BED columns are named with a
header, as in the example below.  Categorical BED can be used for example to
classify peaks or functional genomic elements. For instance, several
functional element coordinates (like the ones provided for in the
[tutorial](#tutorial)) can be downloaded from [UCSC Table
Browser](https://genome.ucsc.edu/cgi-bin/hgTables). The resulting file looks
like this:

```
chr	start	end	category
chr1	155188536	155192004	h38_CpGIslands
chr1	2226773	2229734	h38_CpGIslands
chr1	36306229	36307408	h38_CpGIslands
chr1	47708822	47710847	h38_CpGIslands
chr1	53737729	53739637	h38_CpGIslands
chr1	101302963	101302972	h38_TSSpeaks
chr1	101304214	101304218	h38_TSSpeaks
```

Note that the same genomic range can belong to two different categories, in
this case the entry must be repeated two times, with a single value in the
category field. Additional columns will be ignored for plotting but are kept
in the [*Data* navigation tab](#data-subsetting).

*Categorical BED* format is highly flexible, allowing many different types of
data to be organized and visualized.

</details>
</div>

<div>
<details open>
<summary>HiC</summary>

### HiC

3D contacts files, like HiC, stored in [HiC file
format](https://genome.ucsc.edu/goldenpath/help/hic.html).  This is a binary
format allowing fast access to contact matrices and is used for displaying
chromatin conformation data in our browser. HiC files are generally large files
and can store the information at different resolutions and normalizations. It
is suggested to include a column with *KR normalization*. More on HiC
*normalization methods* can be found in the [*Normalization of Hi-C
Maps*](https://gcmapexplorer.readthedocs.io/en/latest/cmapNormalization.html)
article. Based on their availability in the source data file, 
***Omnium Genomic Viewer*** reads `.hic` files at different resolutions 
depending on the size of the requested genomic window to plot.

</details>
</div>

<div>
<details open>
<summary>BEDPE</summary>

### BEDPE

3D contacts can also be stored as arches connecting two distal genomic regions.
This type of information is stored in the [BEDPE file
format](https://bedtools.readthedocs.io/en/latest/content/general-usage.html#bedpe-format).
Normally BEDPE files are 6 columns files with *chr*, *start*, *end* fields of
the two anchor and bait regions, however optional columns can be added. In the
latter case column 7 contains an ID, the 8th column is a number representing
the score and the 9th column represents the DNA strand. A column header is
optional and will not affect the output.

An example of the minimal BEDPE file structure is reported below:

```
chrA  startA  endA  chrB  startB  endB
chr5	74050000	74060000	chr5	74640000	74650000
chr5	75350000	75360000	chr5	75670000	75680000
chr5	75740000	75750000	chr5	76150000	76160000
chr5	77560000	77570000	chr5	77960000	77970000
```

</details>
</div>


<div>
<details open>
<summary>GWAS</summary>

### GWAS

Genome Wide Association Studies (GWAS) datasets are stored in a dedicated file
format. The [GWAS Catalog](https://www.ebi.ac.uk/gwas/) database
storing this type of data has recently updated and uniformed the structure of
the deposited summary statistics file format.  These are normally stored as
gzipped .tsv files since contain huge amount of data.  To generate a
Manhattan plot with ***Omnium Genomic Viewer*** there are four required fields,
which contain information about **chromosome name**, **position**, **p-value**
and **SNP id**.  These fields must be tab-separated and named with a header as
in the example below:

```
chrom   pos         p       snp
chr1	162766673	3.1e-01	rs1000050
chr1	157285606	1.1e-02	rs1000073
chr1	94701276	4.5e-01	rs1000075
chr1	66392232	3.3e-01	rs1000085
chr1	62967045	5.3e-01	rs1000127
chr1	205536349	6.0e-01	rs1000312
```

Any number of additional fields can be optionally added with no restriction in
their name. All of the minimal required fields are always available in [GWAS
Catalog](https://www.ebi.ac.uk/gwas/) summary statistics files. It is however
recommended to check the columns headers to match the ***Omnium Genomic Viewer***
requirements. If only plots will be generated, in order to save space and
increase loading speed, we recommend to keep only the four required columns.

</details>
</div>

<div>
<details open>
<summary>bam</summary>

### BAM

The BAM file format is a binary file format used to store the results of
sequencing reads alignments. To allow graphical tools to access this type of
data the file must be indexed, therefore every `.bam` file must always be
associated to a corresponding `.bam.bai` file. For a more extensive description
of BAM files we refer to the 
[BAM Track Format](https://genome.ucsc.edu/goldenpath/help/bam.html) 
of the UCSC web portal. Sometimes publicly deposited BAM files are not indexed,
in order to index a bam file it is recommended to use 
[*Samtools index*](https://www.htslib.org/doc/samtools-index.html) function. BAM
files tend to be large files.

</details>
</div>

------------------------------------------------------------------------

## Features and Usage

In the following section the user will find a detailed description of the main
functions that are available from ***Omnium Genomic Viewer*** interface.

<div>
<details open>
<summary>Interface organization</summary>

### Interface organization

The user interface of ***Omnium Genomic Viewer*** is split into three main
areas: left and right sidebar and the central window.

<img src="GV_main_window_sections.png"
     alt="OGV overview of the interface with sections"
     width="80%">

**Left sidebar**

| Section/Button        | Function                                             |
|-----------------------|------------------------------------------------------|
| Update configuration file | Change to a different visualization project.     |
| Reference genome      | Select a reference genome from a list.               |
| Insert coordinates    | Choose chromosome to visualize from dropdown menu and|
|                       | enter start and end coordinates.                     |
| Load/edit coordinates | Load a BED format file with a list of saved genomic  |
|                       | coordinates. If present, the file specified in the   |
|                       | configuration file will be loaded as default.        |
| Go button             | Generate plot according to the selected options.     |
| Save button           | Export plot choosing among different formats:        |
|                       | SVG, PDF, PNG, JPG.                                  |


**Right sidebar**

| Section/Button       | Function                                              |
|----------------------|-------------------------------------------------------|
| Choose chromosome    | Select a chromosome to plot by hovering over the plot |
|                      | and clicking.                                         |
| Search by gene       | Search the genomic coordinates of a gene              |
| bigWig plot mode     | Choose if plotting bigWig tracks in profile or heatmap|
|                      | mode. Both plots can also be generated simultaneously.|
| Autoscale settings   | Define grouping rule for autoscaling bigWig tracks.   |
| Expand category      | Expand tracks loaded from categorical BED files to    |
|                      | avoid categories overlap.                             |
| Expand transcripts   | Alternative to gene label track, plots transcript     |
|                      | isoforms individually.                                |
| Chromosome ideogram  | If checked, shows the chromosome ideogram in the plot.|

**Central window**

| Section/Button       | Function                                              |
|----------------------|-------------------------------------------------------|
| Plot, Data, Stats    | Click to access the corresponding navigation tab and  |
|                      | related functions.                                    |
| Zoom section         | Increase/decrease genomic range in the plot.          |

</details>
</div>

<div>
<details open>
<summary>Reference genome</summary>

### Change of configuration file

The application starts with reading the pre-installed configuration file
`OmniumGV_tutorial_config.yml`, located in the `data` subdirectory of the 
directory chosen during installation. This is for convenience for first time 
users. If this file is not present, an empty configuration template is created
and stored as `data/empty_config.yml`. This can then be used as a start for 
creating new visualizations. Best practice is to rename it, as otherwise the
file is overwritten on the next startup of the program. If any other config file
is already present on the local computer, it can be loaded by pressing the
`Upload configuration file` button.

<img src="GV_upload_configuration_file.png" 
     alt="OGV button for uploading another config file." width="25%">

After the new configuration file has been read, one has to validate it
by pressing the `Validate configuration` button. Any configuration errors will
be displayed. After successful validation, the app is ready for visualization
and exploration: The text in the configuration file's `note` key is shown and if
there is a dedicated file for regions of interest (keys `reg.dir` and
`reg.file`), the first entry of this file will automatically be displayed. In
the absence of this file, an empty central window with further instructions will
be shown.

### Reference Genome

Normally, the reference genome is provided in the 
[configuration file](#configuration), so there is no need to alter this. It is
still possible to alter the reference (e.g. to compare different versions of the
same organism's genomes), which can be chosen by that drop-down menu.

<img src="GV_ref_genome.png" alt="OGV select reference genome menu" width="25%">

Changing the selected working reference genome will affect the list of
chromosomes in the *Insert coordinates* panel, the chromosome plot, the
list of available gene names and the gene annotation labels in the main plot
output. Any existing visualization will be erased and an empty central window
will be shown.

<img src="GV_ref_change_message.png" alt="OGV reference genome message" width="70%">

Upon changing the reference genome version from the interface, previously
selected coordinates are kept for convenience, unless the pre-loaded chromosome
is absent from the newly selected reference genome. In this case it is reset to
chromosome 1.

</details>
</div>

<div>
<details open>
<summary>Navigation</summary>

### Navigation

***Omnium Genomic Viewer*** offers several options to navigate across the genome.
Their usage is described in the following section.

#### Insert coordinates

One possibility to tell ***Omnium Genomic Viewer*** which coordinates you want
to plot is through the *Insert coordinates* panel. This panel allows to
manually insert coordinates to be plotted by selecting the chromosome name from
a dropdown menu, and entering the start and end coordinates in the numeric entry
fields available from the same panel followed by hitting the *Go* button.

<img src="GV_insert_coordinates.png"
     alt="OGV insert coordinates panel for genome navigation"
     width="25%">

#### Load/edit coordinates

The user can navigate across a list of previously saved coordinates by
specifying a region table BED file to be uploaded through the [configuration
file](#configuration) or by accessing local files in a running 
***Omnium Genomic Viewer*** session. The provided coordinates list file must be 
structured as a BED file with a minimum of three tab separated columns
corresponding to: chromosome, start, and end. It is recommended to have a fourth
and fifth column specifying the reference genome to which the coordinates refer
and an ID for the corresponding genomic region. Column headers should be
avoided.

An example of region table BED file is reported below:

```
chr5	177365507	177412577	hg38  SLC34A1
chr5	177372928	177499184	hg38  SLC34A1_zoomOut
```

Once the region file is uploaded, the coordinates become available in the
**Select from menu** dropdown list.

<img src="GV_load_coordinates_menu.png"
     alt="OGV load coordinates allows to choose coordinates from a saved list"
     width="30%">

A custom region table list can be created by either generating a new one or by
modifying a previously uploaded table. The *Add* and *Remove* buttons below the
selection dropdown menu perform these actions. In particular, to add a new entry
to the an existing list or to create a new one after clicking the *Add* button 
a pop-up window will appear reporting the selected coordinates and allowing the
user to assign a name to the region. The current reference genome to which the
coordinates refer is automatically added after the end coordinate field. By
clicking *Ok* the entry will be added to the list.

<img src="GV_load_coordinates_add.png"
     alt="OGV load coordinates panel for adding new coordinates to list"
     width="35%">

Similarly, if you want to remove a coordinate from the uploaded list, you can
select the entry form the dropdown list and next click the *Remove* button.
The new custom coordinates list can also be exported for later re-use, 
especially as a dedicated regions file automatically loaded during startup by
using the `reg.dir` and `reg.file` keys in the configuration file.

To restore the configuration settings of the *Load/edit coordinates* panel it is
sufficient to click the *Reset* button at the panel's bottom.

#### Choose chromosome

To visualize a whole chromosome or perform an analysis on it, at the top of the
right sidebar there is a schematized graphics of the chromosomes structures
corresponding to the selected reference genome. The plot will update every time
the user selects a different reference genome.  The *Choose chromosome* plot is
an interactive plot supporting mouse hovering. A label with the chromosome id
of the hovered region will appear below the graph. Upon clicking the
corresponding coordinates are passed to ***Omnium Genomic Viewer*** and the 
whole chromosome is plotted.

<img src="GV_choose_chrom.png"
alt="OGV choose chromosome hover and click plot"
width="30%">

#### Search by gene

If a user is interested in visualizing or analyzing the genomic region
corresponding to a specific gene, the easiest way is to retrieve its
coordinates from the *Search by gene* menu. To search for a gene of interest in
the currently selected reference genome, you can start typing the gene name in
the menu and a list with the matching entries will be displayed below. Select
the gene by clicking on its name or hitting <enter> on the keyboard. Note that
changing the reference genome after selecting a gene the coordinates will not
update automatically, but you have to search again for the gene in the menu. 
The view will automatically update.

<img src="GV_search_gene.png" alt="OGV search by gene function" width="30%">

#### Zoom and pan

The zoom panel located at the bottom of the plot navigation panel in the
central window offers an alternative way for genome navigation. This is
especially useful to investigate the flanking regions of a selected genomic
position or when narrowing down the region of interest. See also the
[Tutorial](#tutorial).

There are two ways for using the zoom panel for navigation:

- **Drag and drop bar**: above the zoom buttons there is a bar consisting of an 
  orange rectangle that matches the plotted genomic range and
  a grey flanking region. The scale below the bar represents base pairs.
  Selecting a rectangle within the orange area results in a zoom in, while
  selecting in the grey area a zoom out will be done. The maximum allowed
  zoom-in is 500 bp. 

- **Proportional zoom buttons**: Below the position bar there are buttons to
  zoom in and out 2, 5, or 10 times, respectively. The initially shown area
  will remain the center of zoomed region.
  
In addition, the two **arrow buttons** `«` and `»` at either side of the drag
and drop bar allow scrolling the window to the left or to the right by an amount
of 50% of the currently visible genomic region.

<img src="GV_zoom_bar.png" alt="OGV navigation through zoom bar" width="80%">

</details>
</div>


### Genomic View Plot

The main graphical output of the app is the genomic view plot, accessed through
the *Plot* navigation tab which is shown by default at startup. The plot is
generated using the track files specified by the user in the 
[configuration file](#configuration). ***Omnium Genomic Viewer*** handles the 
genomic data track's formats using specific functions and graphical parameters 
which are managed through custom functions utilizing the
[`plotgardener`](https://phanstiellab.github.io/plotgardener/index.html)[[1]](#ref1)
R package.

<div>
<details open>
<summary>Track specific features</summary>

#### Track-specific Features

Tracks are visualized in the central window in a fixed order. Tracks are 
furnished with mouse over information, and depending on the level of zoom,
general information (zoom far out) or details (close-up views) are provided. 

In the following sections, we describe each track type in more detail.

##### HiC 3D contact matrix

Files formatted as [HiC](#HiC) are used to plot HiC and 3D contact matrices.
***Omnium Genomic Viewer*** represents this type of data as triangular matrices.
Contact scores reflecting the probability for a contact to occur, as stored in
the input file, are displayed as a heatmap ranging from 1 to 100. The
corresponding scale bar is always reported beside the plot.

These files can be quite large and for performance reasons, 
***Omnium Genomic Viewer*** automatically sets different data resolutions based 
on the size of the genomic regions that is requested to plot.

In particular:

- for genomic ranges larger than 5 Mbp the binning resolution is 500 Kbp;

- for genomic ranges > 100 kbp and ≤ 5 Mbp the binning resolution is 100 Kbp;

- for genomic ranges > 25 kbp and ≤ 100 kbp the binning resolution is 25 Kbp;

- for genomic ranges ≥ 15 kbp and ≤ 25 kbp the binning resolution is 15 Kbp
  (this must be compatible with the input data resolution, otherwise will not
  be plotted);

- for genomic ranges < 15 kbp the 3D contact matrix will not be plotted since
  it approaches the minimal resolution allowed by the data and will not have a
  significant biological meaning.

The image below shows some examples of HiC heatmaps plotted at different
resolutions according to the genomic range.

<img src="GV_hic.png"
     alt="OGV hic tringular matrix at different resolutions"
     width="90%">

##### BigWig profile and heatmap

Files formatted as [bigWig](#bigwig) are used to plot any coverage or signal
score data like ChIP-seq, ATAC-seq, RNA-seq and many others. The most common
way in which bigWig files are plotted is as signal intensity profile plots,
however in some cases it can be useful to plot them as heatmaps.  
***Omnium Genomic viewer*** allows both visualization modes, plus it allows to 
plot the same track simultaneously as profile or heatmap.

This score information stored in bigWig files is binned. This information is
used to generate either the standard histogram-like profile plots, making use
of the `plotgardener` function
[`plotSignal()`](https://phanstiellab.github.io/plotgardener/reference/plotSignal.html),
or is color-coded in a heatmap through the `plotgardener` function
[`plotRanges()`](https://phanstiellab.github.io/plotgardener/reference/plotRanges.html).

The appropriate plot is chosen in the *Select bigwig plot mode* menu in the
right sidebar. The plot is recreated automatically afterwards.

<img src="GV_bigwig_mode.png"
     alt="OGV bigwig plot mode dropdown menu"
     width="30%">

Like the 3D contact matrix plots, also the bigWig files can be plotted using a
different bin size as a compromise between resolution and computational
expenses.

To optimize visualization performance without loosing information, both profile
plots and heatmaps are independently binned based on the size of the genomic
range selected by the user:

- for genomic ranges ≥ 200 Mbp the binning resolution is of 1 Mbp;

- for genomic ranges ≥ 50 Mbp and < 200 Mbp the binning resolution is of 500
  kbp;

- for genomic ranges ≥ 5 Mbp and < 50 Mbp the binning resolution is of 50 kbp;

- for genomic ranges ≥ 100 kbp and < 5 Mbp the binning resolution is of 5 kbp;

- for  genomic ranges < 100 kbp no binning is applied, preserving the
  resolution of the original input file.

The image below shows some examples of profile plots and heatmaps from the
same input bigWig file, plotted at different resolutions according to the
genomic range.

<img src="GV_bigwig.png"
     alt="OGV bigwig profile and heatmap plots at different resolutions"
     width="90%">

When multiple bigWig files are loaded and want to be compared, it is good
practice to keep the y-axis scale constant for all samples. However, different
sequencing techniques describe different types of data using the bigWig format.
For these reasons ***Omnium Genomic Viewer*** offers the possibility to choose
y-axis autoscaling by groups. By clicking the *Autoscale settings* button in the
right sidebar, a pop-up window will appear:

<img src="GV_autoscale_group.png"
     alt="OGV popup window for bigwig autoscale group"
     width="45%">

Groups are created by clicking the *+ Add* button and selecting the
corresponding samples.  If no grouping is required, one can check the *Set
Individual Scale* box.

By default the y-scale for bigWig files is automatically auto-scaled based on
the maximal y value over all samples and is updated every time the selected
genomic range is changes. When multiple bigWig files are loaded a different
color is automatically applied to every track. When plotted in the profile
mode the color/score scalebar is displayed on the right of the plot.


##### BED files

The [BED](#BED) file format is commonly used to store information regarding
annotation of peaks or genomic regions of interest in datasets from ChIP-seq
and ATAC-seq experiments. BED files are plotted by ***Omnium Genomic Viewer***
using the `plotgardener` function
[`plotRanges()`](https://phanstiellab.github.io/plotgardener/reference/plotRanges.html).

When multiple BED files are loaded by the user a different color is
automatically applied to every sample.  There is no customization option for
this type of track and binning is normally not necessary. However, when the
plotted range is larger than 10 Mbp, peaks are displayed as density plots to
improve readability and reduce image size.

An example of a peak file track in ***Omnium Genomic Viewer*** is shown below:

<img src="GV_bed.png"
     alt="OGV BED file track for different genomic ranges"
     width="80%">

##### BAM files

[BAM](#bam) files store information on individual sequencing reads obtained
after alignment against a reference genome.  In ***Omnium Genomic Viewer*** BAM
data are plotted using the same function as for BED files, such that the genomic
range covered by the reads is shown. The two formats are automatically detected
by ***Omnium Genomic Viewer*** and while BED files are plotted in collapsed way,
the BAM files are expanded to allow the visualization of individual reads. High
number of reads exceeding plotting space are marked with a `+` sign in the
upper-right part of the track plot.

An example of aligned reads is shown below:

<img src="GV_bam.png"
     alt="OGV example of aligned reads visualized from bam file"
     width="80%">

BAM files inspection is not among the main purposes of ***Omnium Genomic Viewer***.
Since BAM files are often very large, data are plotted as default behavior only
for highly zoomed region as is also the default behavior of the majority of
genome browsers. For these reasons BAM files are not provided as example
data in the [**Tutorial**](#tutorial), either. Nevertheless, testing this
functionality can be done by retrieving the raw data used to generate the
above image from the link reported in the 
[**References and links**](#references-and-links) section.


##### Categorical BED files

[Categorical BED](#categorical-bed) files can be used to mark genomic regions
that belong to specific categories, which can be annotated with external tools
or databases, or as user-defined data.  ***Omnium Genomic Viewer*** plots
categorical BED files through the `plotgardener` function
[`plotRanges()`](https://phanstiellab.github.io/plotgardener/reference/plotRanges.html).
To every category that is found in the input file a different color is assigned
and listed in a legend displayed to the right of the corresponding track in the
plot. By default all categories within the same track are *collapsed* in a single line.
While this compact representation is convenient, overlapping categories may be
partially or completely hidden. To address this limitation, ***Omnium Genomic Viewer***
allows users to expand categories through the *Expand categories* menu in the
right sidebar. In this menu users can select one or more categorical BED file to
expand. As a result, annotated regions that overlap in the collapsed view are
displayed on separate lines, making all features clearly visible.

<img src="GV_expand_cat.png"
     alt="OGV drop down menu to expand categories of categorical BED file"
     width="30%">

An example of *collapsed* and *expanded* categorical BED tracks is shown in the
figure below:

<img src="GV_cat_bed.png" i
     alt="OGV view of categorical BED in collapsed or expanded mode"
     width="80%">

A `+` character displayed at the top-right of the track indicates that some
information is hidden due to space constraints.

##### 3D Contact Arches

In addition to contact matrices and heatmaps, 3D contacts can also be
represented as *arches* connecting the 2D genomic positions.  This type of
representation is stored in [BEDPE](#BEDPE) files and is plotted in 
***Omnium Genomic viewer*** through the dedicated `plotgardener` function
[`plotPairsArches()`](https://phanstiellab.github.io/plotgardener/reference/plotPairsArches.html).

There is no customization option for this type of track and binning is not
necessary.

An example of a 3D contact arches track is shown below:

<img src="GV_arches.png"
     alt="OGV examples of 3D contact arches track"
     width="80%">

##### GWAS Manhattan

[GWAS summary statistics](#gwas) files are the basis for Manhattan plots.  They
are generated in ***Omnium Genomic Viewer*** through the dedicated `plotgardener`
function
[`plotManhattan()`](https://phanstiellab.github.io/plotgardener/reference/plotManhattan.html).
In this plot every SNP is represented by a dot colored by p-value.  The input
file, column `p` (representing the p-value) is automatically converted to
-log10(p-value) as reported on the y-axis scale. A dashed line indicates the
significance threshold and is by default set to 10<sup>-8</sup>.

This track cannot be customized.

An example of a Manhattan plot by ***Omnium Genomic Viewer*** is shown below:

<img src="GV_gwas_track.png"
     alt="OGV examples of Manhattan plot obtained from GWAS data"
     width="80%">

</details>
</div>

<div>
<details open>
<summary>Additional Plot options and features</summary>

#### Additional Plot options and features

##### Image Static Zoom

The `+`, `-` and `RESET` buttons in the lower right corner of the genomic view
plot allow to zoom in and out of the plot without changing the visualized
genomic coordinates.  The graphical resolution of the plot will not change by
zooming in since it is a vectorial image. The `RESET` button allows to
restore the initial plot size. The zoomed image can be panned by click-dragging.
This type of zoom is not taken into account when exporting an image. This is 
especially handy when being interested in dedicated regions for better control
of the hover information without altering the genomic window display range.

If the cumulative size of the files to plot is greater than 2 GB and the
selected range to plot larger than 500 kbp, the central window plot is rendered
as a static bitmap image for performance reasons. This is indicated by the
absence of the zoom controller. In addition, hover information is no longer
available, too.

However, in any case it will always be possible to download the image in
vectorial resolution (SVG format) using the *Save* button.

<img src="GV_static_zoom.png" alt="OGV static zoom controllers" width="80%">


#### Tracks arrangement

***Omnium Genomic Viewer*** is designed to minimize the effort required to 
generate publication-quality figures. To achieve this, the overall plot size is
fixed, and individual tracks are automatically scaled based on their format and
number. Users can still adjust essential graphical parameters, but do not need
to manually manage layout or spacing.

</details>
</div>

<div>
<details open>
<summary>Genome annotation</summary>

### Genome annotation

The lowermost part of the main plot output consists of different layers of gene
annotations. Gene annotation is available for all the reference genomes
supported by ***Omnium Genomic Viewer***.

The representation of genes and genes structures is done with the
`plotgardener` function
[`plotGenes()`](https://phanstiellab.github.io/plotgardener/reference/plotGenes.html).
It allows representation of functional elements like promoters, introns and
exons.

By default genes that are encoded on the leading and lagging DNA strand are
divided into two lines, marked as `+` and `-`.  Genes encoded on leading strand
are shown in green while lagging strand genes are plotted in light blue.

On the right sidebar it is possible to expand transcripts. So instead of genes,
the separated transcript isoforms are displayed on multiple lines.

<img src="GV_expand_transcript.png" alt="OGV checkbox to expand transcripts"
     width="25%">

The difference is shown here:

<img src="GV_gene_track.png"
     alt="OGV gene track with or without expanded transcripts"
     width="80%">

When the genomic range selected for visualization is too wide (> 10 Mbp),
individual genes are not plotted but are substituted by a density plot as shown
below:

<img src="GV_gene_density.png"
     alt="OGV gene track displayed as density plot"
     width="80%">

*Note:* The gene density visualization mode disables *Expand transcript*.

A genome label track is always shown below the genome annotation track and is
generated with the `pltgardener` function
[`annoGenomeLabel()`](https://phanstiellab.github.io/plotgardener/reference/annoGenomeLabel.html).


By default, a [Chromosome ideogram](https://phanstiellab.github.io/plotgardener/reference/plotIdeogram.html)
is shown at the bottom of the plot area. The plotting range on the chromosome is
highlighted in red. An example is shown below:

<img src="GV_chr_highlight.png" alt="OGV chromosome ideogram with highlight"
     width="80%">

The chromosome ideogram can be switched off by unchecking the *Chromosome
Ideogram* checkbox,

<img src="GV_chr_ideogram.png" alt="OGV chromosome ideogram checkbox"
     width="25%">

</details>
</div>

<div>
<details open>
<summary>Analysis Tools</summary>

### Analysis Tools

***Omnium Genomic Viewer*** provides supporting functionalities designed to 
assist researchers in analyzing data. They include data filtering and sorting
options, charts and basic analytical summaries. Users can access these features
via the *Data* and *Stats* navigation tabs located in the main central window of
the application.

#### Data subsetting

The genomic range defined by the genomic coordinates in the *Plot*  navigation
tab defines a subset of the whole dataset. Each track's data are therefore also
available as a subsetted version of the respective whole dataset, including BED,
BEDPE, categorical BED, and GWAS. Section names will be updated specifically
with the user-defined dataset labels. The application displays a preview of the
subset output limited to the first 15 rows. The complete subsetted data can be
retrieved using the dedicated *Download* buttons.

Exporting the subsetted data allows detailed inspection of genomic features
within regions of interest and enables downstream analysis or visualization
using external tools.

#### Stats analytical summaries

The *Stats* navigation tab provides a set of charts that can be generated by
the user to support data exploration and integration. Each chart is linked to 
the genomic range specified in the left sidebar. Chart are produced by pressing
the *Run* button in the corresponding section. Sample names will be updated
specifically with the user-defined dataset labels. The availability of specific
charts depends on the input data file format, as well as on the size of the
input file and the width of the selected genomic range. These constraints are
enforced to prevent excessive computational load and the generation of overly
large output. In case a plot is not generated due to file size/genomic range
restrictions, a warning message will appear.

Generally, each generated plot shows a magnification symbol on the lower right
end when being hovered (symbolized as a circle with arrow heads at the end of an
immaginary diagonal). Hovering over this symbol make a bubble labeled "Expand"
appear and clicking on the symbol enlarges the plot. (Also shown in the
following image.)

It follows a brief description of the available charts:

1. ***Peaks and arches count***: A barplot for peaks (BED files) and arches
   (BEDPE files) counts in the whole reference genome and in the user-selected
   genomic region. This is useful for looking at the relative abundance of
   peaks/arches features in the selected region compared to the entire genome.

<img src="GV_peak_count.png" alt="OGV peak and arches count barplot"
     width="60%">

2. ***Peaks and arches overlap***: An upset plot showing the intersection
   between peaks or arches (BED or BEDPE files) of different samples among
   themselves. The overlap of peaks with arches is also reported.  The absolute
   number of overlapping features and their percentage are reported in the
   plots for the entire genome and for the user selected range.

<img src="GV_upset.png" alt="OGV upset plot" width="60%">

3. ***Peaks Annotation***: A piechart showing peak annotations (calculated from
   BED files) across genomic functional regions, produced with the
   [ChIPpeakAnno](https://bioconductor.org/packages/release/bioc/vignettes/ChIPpeakAnno/inst/doc/ChIPpeakAnno.html)
   R package.  This plot is only generated for peaks in the whole genome,
   without subsetting the user-selected genomic range.

<img src="GV_peak_annotation.png"
     alt="OGV annotation of peaks using the ChIPPeakAnno package"
     width="60%">

4. ***Circos plot for 3D contacts***: A circos plot representing a circular
   visualization of the chromosome containing the user-selected genomic range.
   Several concentric circles inside the chromosome (from outer to inner) will
   represent the 3D contact density in the whole chromosome, the contact arches
   in the chromosome, in the outer section.  The inner circles show the zoom in
   of the user-selected range with 3D arches and gene names annotations. This
   is a more compacted view to evaluate contacts in their genomic context. A
   different color is automatically assigned to each chromosome.

<img src="GV_circos.png" alt="OGV circos plot of 3D contact arches" width="60%">

5. ***Categorical classification chart***: A stacked bar plot which reports
   the abundance (count and percentages) of the features in the provided 
   [Categorical BED](#categorical-bed) file for the whole genome and for the
   genomic range.

<img src="GV_cat_chart.png" alt="OGV categorical classification chart"
     width="60%">

6. ***Manhattan plot***: Two Manhattan plots are shown. One at the bottom the
   plot corresponds to the whole chromosome and a second, zoomed-in Manhattan 
   plot shows the currently chosen genomic range. Both plots highlight the 
   IDs of the significantly associated SNPs (p-value < 10<sup>-8</sup>, or
   equivalently, -log<sub>10</sub>(p-value) > 8).

<img src="GV_manhattan.png" alt="OGV manhattan plot with chromosome view"
     width="60%">

Currently, these plots cannot be exported, but the enlarged versions (see the 
beginning of this section) can be used for screenshots.

</details>
</div>

<div>
<details open>
<summary>Run and Export Functionalities</summary>

### Run and Export Functionalities

With ***Omnium Genomic Viewer*** it is possible to explore multiple datasets and
export a high quality image of the created visualization.

For all these operations there are three key buttons in the interface:

- *Go* button is used to generate or update the main genomic view plot with a
  new set of user-defined coordinates from the *Insert coordinates* box. The
  *Go* button is placed at the bottom of the left sidebar beside the *Save*
  button.

<img src="GV_go_save.png"
     alt="OGV Go and Save buttons at the bottom of the lefdt sidebar"
     width="20%">

- *Save* button: once the user is satisfied with the displayed genomic view
  plot, it can be exported in the desired file format through the *Save*
  button, which will open a pop-up window. A files can be saved in either of
  the formats: SVG, PDF, PNG, or JPG.

<img src="GV_save_window.png"
     alt="OGV save button and popup window with export formats"
     width="60%">

- *Data download* buttons: the tables with raw data subset to the user-selected
  genomic range can be exported for external use from the *Data* navigation
  tab.  Below each table overview there is a *Download* button which exports
  the file in the correct format appending to the file name the corresponding
  coordinates.

<img src="GV_gwas_table_example.png" alt="OGV export table with data subset"
     width="60%">

</details>
</div>

------------------------------------------------------------------------

## Sharing sessions

<div>
<details open>
<summary>&nbsp;</summary>

Many research projects analyzing and visualizing NGS data for hypothesis
generation also require a biological validation through complementary
experimental techniques. This might involve different researches from the same
research group or even external laboratories. Sharing views on data with
collaborators to inspect and explore loci of interest can strongly improve the
communication between researchers, spark new ideas and hyptheses in an open
discussion round.

***Omnium Genomic Viewer*** is designed to support a secure, stable and easy 
transfer of working session configuration and datasets. To reproduce a 
***Omnium Genomic Viewer*** session, collaborators need to have access to the
[configuration file](#configuration) and the data it refers to.

### Sharing session configurations

All of the session-related information, including loaded datasets and display
settings such as track order and labels, are stored in the [configuration
file](#configuration).

Therefore, once a collaborator has access to the underlying data files, sharing
a session only requires distributing

- the session configuration file;

- any user-defined region table containing custom coordinates corresponding to
  regions of interest for the collaborators. This table is generated on request
  by ***Omnium Genomic Viewer*** and is then saved to a file. We explicitly note
  that this file can be used as the regions of interest hightlight file defined
  by the keys `reg.dir` and `reg.file` in the configuration file.

With these two files a collaborator then runs ***Omnium Genomic Viewer*** and
obtains the same visualization as the originator. From this point on, further
explorations of the dataset can be started.


### Sharing (genomic) data tracks

Human genomic data may be used to identify individuals and should be considered
private data. Before sharing data with others, be aware that all legal matters
are solved and that you are allowed to share these data with your partners.

But even if datasets are not protected by law, they are frequently derived from
experiments that have not yet been published, especially when collaborators
share data to discuss new hyptheses and/or are in the process of writing up a
manuscript for publication.

Generally, we recommend to generate zip archives or tarballs with the track data
directly from the folder used by ***Omnium Genomic Viewer***, avoiding problems
when setting up the data directory on the collaborator's side. Zip archives can
be protected by passwords, tarballs can be encrypted with GnuPG using symmetric
cyphers. The data transmitter (together with the data maintainer) chooses the
proper method depending on the desired level of security. The archive is then
shared with partners using a file sharing service of their choice.

To reproduce a ***Omnium Genomic Viewer*** session, the shared data must be
placed in a directory structure that matches the organization specified in the
[configuration file](#configuration). This has already been guaranteed if the
files were archived as described above. The shared data directory can be placed
in any location on the recipient's computer, provided that it is made accessible
to ***Omnium Genomic Viewer*** (via the directory chosen during the installation
process). This allows easy session reproducibility, especially since the paths
specified in the configuration file are relative rather than absolute and can
therefore be put anywhere in the recipient's file system.

More precisely, the startup script runs docker with the 
***Omnium Genomic Viewer*** image and supplies a single data path that is then 
mapped to `/data` inside the container (via `docker` command line option `-v`).
By convention, the startup script assumes that on the host side, this data path
is called `data` and is located in the same directory as the startup script
itself. Therefore, we have two perspectives, one from the host and one from
***Omnium Genomic Viewer*** when run as a docker container (here on Linux):

```
    Host                                     Omnium Genomic Viewer
    ====                                     ==============

    (any location on the host)
    └── OGV-config.yml
    
    (any directory on the host)              / (the container's root directory)
    ├── OmniumGenomicViewer_linux.sh         └── data
    └── data                                     ├── file-01.bed
        ├── file-01.bed                          ├── file-02.bw
        ├── file-02.bw                           ├── file-03.bedpe
        ├── file-03.bedpe                        ├── file-04.tsv
        ├── file-04.tsv                          └── file-05.hic
        └── file-05.hic                          
        
```

When data are stored in a different directory than the one chosen upon
***Omnium Genomic Viewer*** installation, alternatives are as follows:

- Copy the ***Omnium Genomic Viewer*** startup script 
  (`OmniumGenomicViewer_win.bat` for Windows, `OmniumGenomicViewer_linux.sh` 
  for Linux, `docker-compose.yml` for OSX) to an empty directory and create
  directory `data` in it. Move the data files to `data` and run the startup
  script. When using the zip/tarball method from above, check if `data` is
  already a folder in the archive and if so, unzip such that the directory
  hierarchy shown above is met.

- Run ***Omnium Genomic Viewer*** directly from Docker following the 
  [Cross-platform Installer-free](../README.md#cross-platform-installer-free)
  instructions. From here you can directly specify the directory with the data
  from any position on your computer and allow ***Omnium Genomic Viewer*** to 
  access it.

The [configuration file](#configuration), here called `OGV-config.yml` can be
located anywhere on the host, but it cannot use absolute paths. Paths in the 
configuration file are relative to the `data` directory on the host. So for
example, specifying `bw.dir: my-bigwig` and `bw.file: ["file1.bw", "file2.bw"]`
means that ***Omnium Genomic Viewer*** will try to load files 
`/data/my-bigwig/file1.bw` and `/data/my-bigwig/file2.bw` in its Docker 
container. The `data` directory corresponds to the path where the startup 
script is located. This can be anywhere on the host, let's assume it is in 
`$HOME/programs/ogv`. That is, we have files 

- `$HOME/programs/ogv/data/my-bigwig/file1.bw`

- `$HOME/programs/ogv/data/my-bigwig/file2.bw`

on the host and the startup script (e.g. on Linux) must reside in 
`$HOME/programs/ogv`:

- `$HOME/programs/ogv/OmniumGenomicViewer_linux.sh`


</details>
</div>

------------------------------------------------------------------------

## Tutorial

<div>
<details open>
<summary>&nbsp;</summary>

This section contains a tutorial explaining how to use ***Omnium Genomic Viewer***
through a practical example with real data.

In this tutorial you will learn how to:

- Correctly set navigation parameters to visualize genomic tracks;

- Navigate the genome;

- Generate and interpret a plot with different genomic data tracks;

- Export a subset of the raw data;

- Evaluate data based on the stats;

- Employ the obtained information to design further experiments/analyses.

- Safely share your session with collaborators.

### Loading usage example data

The first step to run a ***Omnium Genomic Viewer*** session is to set up the
[*configuration file*](#configuration). This is used to specify which files to
upload. The data used in this tutorial are made available during 
[***Omnium Genomic Viewer*** installation](../README.md#cross-platform-installer-free) 
together with a ready-to-use configuration file. In this example we are
analyzing publicly available data from the *Human Kidney cortex* and *Chronic
Kidney Disease (CKD)* publications.

*Note:* The dataset is limited to chromosome 5 to keep the installation lean. 
The complete datasets are specified in 
[References and Links](#references-and-links) and can be downloaded from there, 
placed in the `./data` folder and visualized after updating the configuration
file with the correct file paths and labels.

<img src="GV_configuration_example.png"
     alt="OGV configuration file and data"
     width="80%">

### Biological question

In this tutorial we are going to inspect a GWA study investigating human
CKD with the aim to identify putative clinically
relevant risk loci. One way to select relevant genetic variants identified by
GWAS is by checking if they fall within genomically active genes or regulatory
elements. Therefore we are integrating GWAS with open chromatin profiling (ATAC-seq),
3D chromatin interactions (HiC) and regulatory elements annotations.

This analysis should be considered as an explorative task, potentially giving
raise to additional analytic or experimental validations.

### Genome selection, navigation and plot inspection

Upon startup, ***Omnium Genomic Viewer*** reads the configuration file and 
renders a first graphical representation of the data.

The example dataset contains the full chromosome 5, so we can visualize it by
clicking on the respective chromosome in the *Choose chromosome* interactive
graphics in the upper right sidebar.

<img src="GV_choose_chrom.png" alt="OGV interactive chromosome hover plot"
     width="25%">

Clicking on chromosome 5 passes the coordinates to the *Load/edit coordinates*
panel on the left sidebar and renders the visualization. Make sure that the
*Plot* navigation tab is selected in the main central window.

<img src="GV_navigation_tabs.png" alt="OGV navigation tabs Plot selected"
     width="20%">

<img src="GV_chr5_overview.png"
     alt="OGV overview of chromosome 5 example genomic tracks"
     width="80%"><br>**Figure 4.1:** *Chromosome 5 overview.*

In the Manhattan plot, we notice a pileup of significant SNPs close to the right
chromosome end. We want to look in more detail at this region, so we use the
*drag and drop zoom bar* at the bottom of the plot. For quick access, we have
already preloaded these coordinates as a custom coordinates list. This is
accessed via the *Load/edit Coordinates* panel in the left sidebar. By clicking on
the first entry in the list, the corresponding coordinates are updated in the 
*Insert Coordinates* panel. The visualization is rendered.

<img src="GV_region_table_example.png"
     alt="OGV coordinates selection from custom list"
     width="25%">

Feel free to play with the different zoom options (either on the location bar or
with the zoom buttons). Any visualization range can be added to the region of 
interest list by pressing the *Add* button. See
[Load/edit coordinates](#loadedit-coordinates) for details.

<img src="GV_chr5_zoom.png"
     alt="OGV zoom of chromosome 5 example genomic tracks"
     width="80%"><br>**Figure 4.2:** *Zoom-in of SLC34A1 gene locus.*

In the enlarged visualization focusing on *SLC34A1*, we note the presence of
some epigenetic features, like regulatory elements, ATAC-seq
peaks and the proximity to a 3D chromatin loop (HiC arch). The most evident
feature is the presence of an enhancer region inside of the SLC34A1 gene (marked in
green) that overlaps with significant SNPs. Enhancers located inside genes can
act in place of a typical promoters for a specific isoform initiating
transcription itself or influence splicing (Maqbool et al. 2020)[[2]](#ref2).
Despite not being a sufficient validation, if this is true for *SLC34A1* gene
we expect that the enhancer overlaps with the TSS of a shorter isoform.
With ***Omnium Genomic Viewer*** we can inspect transcript isoforms by checking
the *Expand transcripts* box in the right sidebar, which will automatically 
trigger the visualization of all isoforms.

<img src="GV_tutorial_SLC34A1_exptransc.png"
     alt="OGV expanded isoforms for SLC34A1 gene"
     width="80%"><br>**Figure 4.3:** *Expanded transcript isoforms in SLC34A1 locus.*

As we can see from the resulting plot, the hypothesis of this enhancer to work
as internal promoter is compatible with the presence of a short *SLC34A1*
isoform transcribed from there and its functionality is supported by the
overlapping with open chromatin, as reported by the ATAC-seq peaks and profile
tracks (Kidney cortex 12 and 15).

An additional feature that can be observed is the presence of a chromatin loop
(grey HiC arch) starting from the right flanking region of the visualized locus.
As before, you can use the *drag and drop zoom bar* or *zoom buttons* to extend
the visualized window until the rightmost anchor of the loop and until
additional loops on the left side of *SLC34A1* are displayed. Also in this case
we saved for you the coordinates for a quick access. To select them, click the
second entry in the *Load/edit coordinates* drop down menu.

<img src="GV_tutorial_SLC34A1_TAD.png"
     alt="OGV flanking region with TADs of SLC34A1 locus"
     width="80%"><br>**Figure 4.4:**
     *TADs and sub-TADs associated to the SLC34A1 locus.*

The resulting plot shows that the *SLC34A1* gene and the enhancer we are
evaluating (black arrow/mouse pointer in the image above) are located within the
same topologically associated domain (TAD) and between different sub-TADs (red
triangles in HiC heatmap). This observation suggests that more genes within the
TAD might be regulated by this enhancer under analysis (black arrow).

Together, the observations retrieved through the use of 
***Omnium Genomic Viewer*** suggest that the identified SNPs, by affecting a 
regulatory element, could potentially cause alterations in multiple genes inside
the locus besides *SLC34A1*. Further testing of this hypothesis is outside the 
aim of the present tutorial but serve as an example of how 
***Omnium Genomic Viewer*** can support the user in hypothesis formulation and 
experimental design.


### Download of the genomic view plot

A snapshot of the currently displayed visualization can be downloaded by pressing
the *Save* button in the bottom left sidebar. This will open a popup window offering
different file formats to save the image: SVG, PDF, PNG and JPG. See *Export
Functionalities* in the [Features and Usage](#features-and-usage) section.

<img src="GV_save_window.png"
     alt="OGV save button and popup window with export formats"
     width="60%">

### Export raw data subsets

In addition to plotting genomic tracks, ***Omnium Genomic Viewer*** offers the
possibility to investigate the input data more deeply. This is done in the
*Data* tab of the central window.

<img src="GV_navigation_tabs_data.png"
     alt="OGV navigation tabs Data selected"
     width="20%">

From here you can export the raw data, limited to the region that you selected
from the genome navigation options. In the working example the region is the
one corresponding to *SLC34A1* gene (chr5: 177365507-177412577) and this option is
useful to:

- Extract the dbSNP IDs and the alternative DNA bases in the two SNPs alleles
  from the GWAS table;

- Export the coordinates and IDs of regulatory elements category and ATAC-peaks
  that are found in the risk locus.

The tables can be inspected in the application interface preview or downloaded
from the *Download* button below each table.

<img src="GV_gwas_table_example.png" alt="OGV export table with data subset"
     width="60%">

For example, we can see that the 4 SNPs above the significance threshold have the
following IDs: rs3812035, rs6420094, rs6862195, rs7447593. (This information
can also be obtained by hovering over the respective SNPs in the Manhatton plot
in the *Plot* navigation tab or by creating a Manhattan plot in *Stats*
navigation tab. With these IDs, we can interrogate the literature and databases
for reported information on their effect on gene product integrity, CKD or other
pathologies. According to a [dbSNP](https://www.ncbi.nlm.nih.gov/snp/) search,
all the relevant SNPs have functional consequences that do not affect the coding
sequence, reinforcing the hypothesis of a potential regulatory elements-mediated
effect. Of note, the rs6420094 was already observed in association with diabetic
kidney disease (DKD) (Zhang et al 2023)[[4]](#ref4), while there is still no
report for the others.

On the other hand, having access to the exact coordinates of peaks and regulatory
elements allows to gather details on the corresponding sequence, investigate the
presence of transcription factor binding motifs or design PCR primers or gRNAs
for experimental testing.

Deepening these aspects is out of the aim of this tutorial, but provides an
example on how to exploit ***Omnium Genomic Viewer***-derived information for
further biological exploration.


### Evaluation of data (Stats tab)

***Omnium Genomic Viewer*** also offers some dataset-specific plots accessible 
from the *Stats* tab.

<img src="GV_navigation_tabs_stats.png" alt="OGV navigation tabs Stats selected"
     width="20%">

Each of these plot can be generated by clicking the *Run* button in the
corresponding section.  Since our example include all the data types associated
to a *Stats* plot you can try to generate all of them. For a detailed description
of the single plots you can refer to the *Analysis Tools* in the [Features and
Usage](#features-and-usage) section.

Here, we are going to concentrate on the aspects that are more related to our
biological question:

- The Manhattan plot shows a putative risk locus with a cluster of significantly
  associated SNPs in the right telomere proximal region of chromosome 5. A 
  zoom-in of this region is useful to visually report the dbSNP IDs of the
  significant SNPs as an alternative to the table generated in the *Data* tab.

- From the zoomed genomic screen comprising the risk locus we noticed the
  presence of several regulatory elements. The categorical classification chart
  is useful to evaluate their enrichment compared to their abundance in the
  whole genome. For instance, the locus of interest is rich in TSS peaks
  resembling gene promoters. An altered DNA sequence can have crucial effects on
  transcription regulation when occurring in regulatory regions like promoters
  or enhancers.

- The peak counts and overlap plots show that the percentage enrichment in open
  chromatin regions (ATAC-seq peaks) and 3D chromatin interactions (HiC arches),
  is comparable to that observed in the whole genome suggesting the importance of
  the epigenetic regulation of this locus, which would have been underrepresented
  in such elements otherwise.


<img src="GV_stats_example.png"
     alt="OGV example of stats plot relative to kidney data"
     width="80%">


### Biological interpretation

***Omnium Genomic Viewer*** combines interactive visual inspection of genomic 
data with basic analytical features. By enabling comparison across datasets and
conditions, the tool helps to identify patterns, trends, and regions of interest
facilitating biological interpretation and hypothesis building.

In this example we investigated public data from the human kidney cortex and
from patients with CKD to identify single nucleotide variants that may impact
renal health. Looking at the Manhattan plot from a CKD GWA study on chromosome 5,
revealed a locus of interest with significantly associated SNPs. A more detailed
investigation of this region indicates that at least 6 of the most significant
SNPs fall inside the *SLC34A1* gene. Of these, one has already been reported in
association with DKD (rs6420094 - Zhang et al 2023)[[4]](#ref4). This gene
encodes for a renal‐specific sodium–phosphate cotransporter responsible for the
readsorption of filtered sodium and phosphate and is expressed in the proximal
tubule within the renal cortex (Fearn et al.  2018)[[3]](#ref3). The clinical
relevance of *SLC34A1* is supported by recent literature reporting its
downregulation in acute kidney injury (Wilflingseder et al.)[[5]](#ref5).
However, SNP proximity is not sufficient to infer causality, thus we integrated
epigenetic data from healthy individuals to obtain further cues on functional
aspects of the locus.

These data revealed that *SLC34A1* is in an open chromatin region, as demonstrated
from the overlap with ATAC-seq profiles and annotated peaks (Kidney cortex 12
and 15, ATAC peaks tracks) which also contains several regulatory elements.
In particular, there is an overlap between the SNPs of interest and an enhancer
element (Regulatory elements track, green) which from has a localization
compatible for acting as internal promoter for a shorter *SLC34A1* isoform (see
the expanded isoform example image). Enhancer elements can potentially regulate
several targets, indeed HiC data (HiC cortex matrix and HiC archs) show that
despite the enhancer of interest is not annotated as an anchor for high
frequency contacts (HiC archs vertex) is within the same TAD or sub-TAD, being
potentially interacting with multiple other genes. Knowing this is important to
still consider other genes to be affected by the identified SNPs. Validating all
the target genes that interact with the enhancer requires specific experimental
designs, like enhancer sequence mutagenesis or CRISPRi followed by RT-qPCR or
RNAseq.

Altogether, these observations indicate that the SNPs in the *SLC34A1* locus may
alter the function of epigenetic regulatory elements, which in turn can affect
the expression of the gene. The latter hypothesis could be demonstrated upon
comparison of expression data (either RT-qPCR or RNA-seq) from individuals
affected by the SNPs with controls.


### Sharing the working session with collaborators

***Omnium Genomic Viewer*** supports session sharing, which has already been 
utilized when installing the software on your computer.

Let's assume there has been found another region that is of interest. It's 
located on chromosome 5, between 37Mbp and 43Mbp, there is a small GWAS 
pileup that does not reach significance but is worth looking at. By the end, 
we have zoomed in and aligned the view so that it's a 1,5Mbp stretch between 
38,5Mbp and 40Mbp. In the *Load/edit coordinates* box, we add this region to the
list of interest by pressing the *Add* button and give it a name such as
`DAB2-roi`. We save the new list as a file by clicking on the *Export*
button, which generates a BED file, downloaded and stored by the browser in its
download folder as `User_Defined_RegionTable.bed`.

In the simplest case, this file can be passed on to a collaborator, who then 
loads it with the *Upload* button in the *Load/edit coordinates* box. (For a 
single entry it would likely be less complicated to pass on the coordinates or
the gene name *DAB2* in an email, but for multiple, larger loci of interest this
mechanism is quite useful.)

In a slightly advanced use case, let's assume the file 
`User_Defined_RegionTable.bed` has been renamed to a more meaningful file name, 
`slc34a1-dab2-roi.bed`, which has been placed in the `data` folder used
by ***Omnium Genomic Viewer***. The region of interest entry in the config file 
`OmniumGV_tutorial_config.yml`, `reg.file` is now given by

```
  reg.file: "slc34a1-dab2-roi.bed"
```

and when running ***Omnium Genomic Viewer***, we see entry `DAB2-roi` as the
third entry in the *Load/edit coordinated* box dropdown menu *Select from menu*.
Choosing this updates the coordinates in the *Insert coordinates* box and
pressing the *Go* button will produce a visualization as it was when the menu
entry has been saved.

A more detailed explanation on how to share session configurations and data is
available in the [Sharing Session](#sharing-sessions) section of this manual.

For completeness, the directory hierarchy of `data` for this tutorial looks as
follows (does not include `slc34a1-dab2-roi.bed`):

```
data
|
│   Example_region_table.bed
│   OmniumGV_tutorial_config.yml
│   regulatory_elements_hg38_chr5.bed
│
├───GSE212908_ATAC_peaks
│       GSE212908_RAM012_013_015_peak_masterlist_chr5.bed
│
├───GSE212908_RAW_ATAC_bigwig
│       GSM6560954_cortex_12_treat_pileup_chr5.bw
│       GSM6560956_cortex_15_treat_pileup_chr5.bw
│
├───GSE212910_RAW_HiC
│       GSM7749626_Cortex_partitioned_donor5_DM_chr5_25000.ginteractions.tsv.short.sorted.hic
│
├───GSE212910_RAW_HiC_bedpe
│       GSM6560960_mustache_0.1_0.2_out.diffloops_in_cortex_2_chr5.bedpe
│
└───GWAScatalog_KidneyDisease
        26831199-GCST003374-EFO_0003884.h.relocatedCol_chr5.tsv

```

In summary, in this tutorial we have walked you through a complete exploratory
workflow —from genome navigation to data export, interpretation and sharing—
integrating genetic and epigenetic datasets to move from raw association
signals to biologically informed hypotheses, providing a practical starting
point for downstream analytical or experimental validation.

</details>
</div>

------------------------------------------------------------------------

## Limitations

<div>
<details open>
<summary>&nbsp;</summary>

While ***Omnium Genomic Viewer*** enables integrated visual exploration of
heterogeneous genomic datasets, several limitations should be considered, both
in terms of biological interpretation and technical functionality. First, the
analyses supported by the application are inherently exploratory: spatial
proximity between SNPs, regulatory elements, and genes does not establish
causality, and the tool does not perform statistical fine-mapping, variant
effect prediction, or causal inference. Regulatory interactions inferred from
HiC data are further constrained by resolution, normalization choices, and
dataset specificity, and may not capture condition- or disease-specific
chromatin states.

From a technical perspective, ***Omnium Genomic Viewer*** is primarily designed
for visualization and local data inspection rather than large-scale or fully
customizable analyses. The application does not modify, preprocess, or normalize
input files, and assumes that all datasets are already harmonized with respect
to genome build, coordinate system, and formatting. Interactive actions are
restricted to predefined navigation, filtering, and export options; users cannot
directly edit tracks, dynamically change file assignments, or execute custom
computations within the interface.

In addition, graphical customization is intentionally limited. Some visual
parameters —such as color assignment for tracks— are automatically determined by
the application and cannot be explicitly controlled by the user. Certain
graphical actions provide alternative representations (e.g. different plot
styles for a given data type), but these changes are applied globally to all
loaded files of the same format, preventing mixed visualization outputs within
a single track category. Performance and scalability further depend on
the computer rendering performance and input file size, which may limit the
number of tracks or the genomic window that can be explored smoothly in a single
session.

Finally, ***Omnium Genomic Viewer*** currently supports a restricted set of reference
genomes, with built-in annotations available for several versions of human and
mouse only. While the underlying design allows extension to additional organisms,
such support is not yet implemented in the current release.

Despite these limitations, ***Omnium Genomic Viewer*** is intended as a
hypothesis-generation platform that helps users prioritize loci, variants, and
regulatory elements, or identifying differential coverage sites, providing a
structured starting point for downstream computational analyses or targeted
experimental validation using specialized tools.

</details>
</div>

------------------------------------------------------------------------

## Getting Help

<div>
<details open>
<summary>&nbsp;</summary>

For general support questions, reporting a bug or suggesting a new feature you
can create an issue in our [Github
repository](https://github.com/EuracBiomedicalResearch/genomic_viewer).

For confidential reports, please contact [the
maintainer](mailto:sara.lago@eurac.edu) by email.

</details>
</div>

------------------------------------------------------------------------

## References and Links
<div>
<details open>
<summary>&nbsp;</summary>

### Data Availability

All data in this tutorial are publicly available from
[GEO](https://www.ncbi.nlm.nih.gov/geo/), the [GWAS
catalog](https://www.ebi.ac.uk/gwas/) and
[ENCODE](https://www.encodeproject.org/) under the following accession numbers:

- HiC (GEO GSE212910)
- ATAC-seq (GEO GSE212908)
- CKD GWAS (GWAS Catalog 26831199)
- H3K27ac bam (ENCODE ENCFF119WEO)

Regulatory elements were downloaded from [UCSC Table
Browser](https://genome.ucsc.edu/cgi-bin/hgTables).

Additional cytoband information was retrieved from:

- CHM13 (T2T): [marbl/CHM13 GitHub repo](https://github.com/marbl/CHM13)
- GRCM39 (mm29): [UCSC GoldenPath](https://hgdownload.soe.ucsc.edu/goldenPath/mm39/database/)

### Literature

*1.*<a id="ref1"></a> Kramer NE, Davis ES, Wenger CD et al. Plotgardener:
cultivating precise multi-panel figures in R. Bioinformatics 2022;38:2042–5.

*2.*<a id="ref2"></a> Maqbool MA, Pioger L, El Aabidine AZ et al. Alternative
Enhancer Usage and Targeted Polycomb Marking Hallmark Promoter Choice during T
Cell Differentiation. Cell Reports 2020;32:108048.

*3.*<a id="ref3"></a> Fearn A, Allison B, Rice SJ et al. Clinical, biochemical,
and pathophysiological analysis of SLC34A1 mutations. Physiol Rep 2018;6:e13715.

*4.*<a id="ref4"></a> Liu Y, Chen Y, Yang Q et al. Single nucleotide polymorphisms
in the GFR-related gene and the SNP-SNP interactions on the risk of diabetic
kidney disease in Chinese Han population. Acta Diabetol 2023;60:115–25.</a>

*5.*<a id="ref5"></a> Wilflingseder J, Willi M, Lee HK et al. Enhancer and
super-enhancer dynamics in repair after ischemic acute kidney injury. Nat Commun
2020;11:3383.

</details>
</div>
------------------------------------------------------------------------

