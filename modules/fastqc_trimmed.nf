process FASTQC_TRIMMED {

    label 'process_medium'
    conda "${projectDir}/envs/fastqc.yml"

    publishDir "${params.outdir}/qc/fastqc_trimmed", mode: 'copy'

    input:
    tuple val(meta), path(fq)

    output:
    tuple val(meta),
          path("${meta.sample}_trimmed_fastqc.zip"),
          path("${meta.sample}_trimmed_fastqc.html")

    script:
    """
    mkdir -p tmp

    export JAVA_TOOL_OPTIONS="-Djava.io.tmpdir=\$PWD/tmp -Djava.awt.headless=true"

    fastqc \
      --outdir . \
      --threads 1 \
      ${fq}

    mv *_fastqc.zip  ${meta.sample}_trimmed_fastqc.zip
    mv *_fastqc.html ${meta.sample}_trimmed_fastqc.html
    """
}
