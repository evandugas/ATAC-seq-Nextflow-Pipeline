process FASTQC_RAW {

    tag "${meta.sample}"
    label 'process_low'

    publishDir "${params.outdir}/qc/raw", mode: 'copy'

    conda "${projectDir}/envs/fastqc.yml"

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta),
          path("${meta.sample}_fastqc.zip"),
          path("${meta.sample}_fastqc.html")

    script:
    """
    mkdir -p tmp

    export JAVA_TOOL_OPTIONS="-Djava.io.tmpdir=\$PWD/tmp -Djava.awt.headless=true"

    fastqc \
      -t ${task.cpus} \
      -o . \
      ${reads}

    # Rename FASTQC output to match sample name
    mv *_fastqc.zip  ${meta.sample}_fastqc.zip
    mv *_fastqc.html ${meta.sample}_fastqc.html
    """
}
