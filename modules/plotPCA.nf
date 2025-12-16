process PLOT_PCA {

    label 'process_low'
    conda "${projectDir}/envs/deeptools.yml"

    publishDir "${params.outdir}/deeptools/pca", mode: 'copy'

    input:
    path npz

    output:
    path "PCA.png"

    script:
    """
    plotPCA \
      -in ${npz} \
      -o PCA.png \
      --transpose
    """
}
