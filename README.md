# IRFinder module

#### Performs differential intron retention analysis using DESeq2 ([<span style="color:blue">code</span>](https://github.com/RitchieLabIGH/IRFinder), [<span style="color:blue">paper</span>](https://genomebiology.biomedcentral.com/articles/10.1186/s13059-021-02515-8))

<span style="color:red">**At least 3 replicates are required**</span> for differential intron retention analysis.
##### **Module Input:**

1) BAM file per sample

2)  A "groups" file which contains sample information. **Requirements:** 
  * Tab or comma separated (TSV, CSV) with a header.
  * **sample_name** and **group** columns are required.
  * Each sample_name must appear as a column in the header of the counts file.
  * Additional columns can be included which contain metadata about each sample.
  * Values in **sample_name** column cannot contain spaces.

3) A "comparison" file which specifies which groups to compare in DE analysis. **Requirements**:  
  * Tab or comma separated (TSV, CSV) with a header.
  * column names are exactly:
  
   | controls | treats | names | 
