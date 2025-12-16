process MULTIBIGWIG_SUMMARY {

    label 'process_medium'

    conda "${projectDir}/envs/deeptools.yml"

    publishDir "${params.outdir}/deeptools/qc", mode: 'copy'

    input:
    path(bigwigs)

    output:
    path("summary.npz")

    script:
    """
    multiBigwigSummary bins \
        -b $bigwigs \
        --binSize 10000 \
        --numberOfProcessors ${task.cpus} \
        -o summary.npz
    """
}
