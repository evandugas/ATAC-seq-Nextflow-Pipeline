process TSS_ENRICHMENT {

    label 'process_medium'

    conda "${projectDir}/envs/deeptools.yml"
    publishDir "${params.outdir}/qc/tss", mode: 'copy'

    input:
    path bw_list
    path tss_bed

    output:
    path "*.png"
    path "*.gz"

    script:
    """
    computeMatrix reference-point \
      -S ${bw_list} \
      -R ${tss_bed} \
      --referencePoint TSS \
      -b 2000 -a 2000 \
      --skipZeros \
      -o TSS_matrix.gz

    plotProfile \
      -m TSS_matrix.gz \
      -out TSS_enrichment_profile.png \
      --plotTitle "ATAC-seq signal around TSS"
    """
}
