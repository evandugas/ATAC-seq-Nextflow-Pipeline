process MULTIQC {

    label 'process_medium'
    conda "${projectDir}/envs/multiqc.yml"

    publishDir "${params.outdir}/qc/multiqc", mode: 'copy'

    input:
    path(qc_files)

    output:
    path("multiqc_report.html")

    script:
    """
    multiqc .
    """
}
