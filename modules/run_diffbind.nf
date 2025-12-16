process RUN_DIFFBIND {

    tag "diffbind"
    label 'process_medium'

    conda "${projectDir}/envs/diffbind.yml"
    publishDir "${params.outdir}/diffbind", mode: 'copy'

    input:
    path samplesheet
    val trigger

    output:
    path "diffbind_results_p0.01.tsv"
    path "diffbind_DARs_Mx1Cre_higher.bed"
    path "diffbind_DARs_floxed_higher.bed"

    script:
    """
    Rscript ${projectDir}/analysis/run_diffbind.R \
        --samplesheet ${samplesheet} \
        --outdir ${params.outdir}

    cp ${params.outdir}/diffbind/diffbind_results_p0.01.tsv .
    cp ${params.outdir}/diffbind/diffbind_DARs_Mx1Cre_higher.bed .
    cp ${params.outdir}/diffbind/diffbind_DARs_floxed_higher.bed .
    """
}
