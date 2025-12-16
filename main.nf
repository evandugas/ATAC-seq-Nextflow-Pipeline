nextflow.enable.dsl = 2

include { DOWNLOAD_SRA }        from './modules/download_sra.nf'
include { FASTQC_RAW }          from './modules/fastqc_raw.nf'
include { TRIM_READS }          from './modules/trimmomatic_se.nf'
include { FASTQC_TRIMMED }      from './modules/fastqc_trimmed.nf'
include { BOWTIE2_BUILD }       from './modules/bowtie2_build.nf'
include { BOWTIE2_ALIGN_SE }    from './modules/bowtie2_se.nf'
include { REMOVE_MITO }         from './modules/remove_mito.nf'
include { REMOVE_DUPES }        from './modules/remove_dupes.nf'
include { SAMTOOLS_INDEX }      from './modules/samtools_index.nf'
include { SAMTOOLS_FLAGSTAT }   from './modules/samtools_flagstat.nf'
include { BAM_COVERAGE }        from './modules/bamCoverage.nf'
include { MULTIBIGWIG_SUMMARY } from './modules/multiBigwigSummary.nf'
include { PLOT_PCA }            from './modules/plotPCA.nf'
include { MACS2_CALLPEAK }      from './modules/macs2_callpeak.nf'
include { MULTIQC }             from './modules/multiqc.nf'
include { RUN_DIFFBIND }        from './modules/run_diffbind.nf'
include { HOMER_ANNOTATE_PEAKS } from './modules/homer_annotate_peaks.nf'
include { HOMER_FIND_MOTIFS }    from './modules/homer_find_motifs.nf'
include { TSS_ENRICHMENT }    from './modules/tss_enrichment.nf'
include { FRAGMENT_SIZE }    from './modules/fragment_size.nf'
include { CALC_FRIP } from './modules/calc_frip.nf'


workflow {

    /*
     * 1) Parse samplesheet (metadata only)
     */
    sra_ch = Channel
        .fromPath(params.samplesheet)
        .splitCsv(header: true)
        .map { row ->
            def meta = [
                sample    : row.sample,
                condition : row.condition,
                replicate : row.replicate,
                id        : row.sample
            ]
            tuple(meta, row.sra)
        }

    /*
     * 2) Build Bowtie2 index
     */
    genome_ch = Channel.fromPath(params.genome_fa)
    index_out = BOWTIE2_BUILD(genome_ch)

    /*
     * 3) Download FASTQ + QC
     */
    fastq_ch      = DOWNLOAD_SRA(sra_ch)
    fastqc_raw_ch = FASTQC_RAW(fastq_ch)

    /*
     * 4) Trim + QC
     */
    trimmed_ch = TRIM_READS(fastq_ch)
    trimmed_simple_ch = trimmed_ch.map { meta, fq -> tuple(meta, fq) }
    fastqc_trimmed_ch = FASTQC_TRIMMED(trimmed_simple_ch)

    /*
     * 5) Align
     */
    aligned_input_ch = trimmed_simple_ch.combine(index_out.index)
    aligned_ch = BOWTIE2_ALIGN_SE(aligned_input_ch)

    /*
     * 6) Remove mitochondrial reads
     */
    filtered_ch = REMOVE_MITO(aligned_ch)

    /*
     * 7) Remove duplicates + index
     */
    dedup_raw_ch = REMOVE_DUPES(filtered_ch)
    dedup_ch     = SAMTOOLS_INDEX(dedup_raw_ch)

    /*
     * Alignment stats
     */
    flagstat_ch = SAMTOOLS_FLAGSTAT(
        dedup_ch.map { meta, bam, bai -> tuple(meta, bam) }
    )

    /*
     * bigWig + PCA QC
     */
    bw_ch = BAM_COVERAGE(dedup_ch)
    bw_list_ch = bw_ch.map { meta, bw -> bw }.collect()
    summary_ch = MULTIBIGWIG_SUMMARY(bw_list_ch)
    PLOT_PCA(summary_ch)

    /*
     * 8) Peak calling (MACS2)
     */
    peaks_ch = MACS2_CALLPEAK(
        dedup_ch.map { meta, bam, bai -> tuple(meta, bam) }
    )

    /*
     * 9) DiffBind 
     */
    diffbind_trigger_ch = peaks_ch
        .map { true }
        .collect()

    RUN_DIFFBIND(
        params.samplesheet,
        diffbind_trigger_ch
    )

    /*
     * 10) HOMER: Annotation + Motifs
     */

    // Collect DiffBind DAR BED files
    diffbind_dars_ch = Channel.fromPath(
        "${params.outdir}/diffbind/diffbind_DARs_*_higher.bed"
    )

    // Annotate DARs
    HOMER_ANNOTATE_PEAKS(diffbind_dars_ch)

    // Motif enrichment on DARs
    HOMER_FIND_MOTIFS(diffbind_dars_ch)


    /*
     * 11) MultiQC
     */
    qc_files_ch = fastqc_raw_ch
        .map { meta, zip, html -> [zip, html] }
        .flatten()
        .mix(
            fastqc_trimmed_ch
                .map { meta, zip, html -> [zip, html] }
                .flatten()
        )
        .mix(flagstat_ch.map { meta, txt -> txt })
        .collect()

    MULTIQC(qc_files_ch)

    /*
     * 12) Fragment size
     */
    FRAGMENT_SIZE(dedup_ch)

    bw_list_ch = bw_ch.map { meta, bw -> bw }.collect()
    tss_bed_ch = Channel.fromPath(params.tss_bed)

    /*
     * 13) TSS Enrichment
     */
    TSS_ENRICHMENT(bw_list_ch, tss_bed_ch)

    /*
     * 14) FRiP
     */
    CALC_FRIP(
    dedup_ch
    )

}
