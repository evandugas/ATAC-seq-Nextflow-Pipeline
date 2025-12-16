process CALC_FRIP {

    tag "${meta.sample}"
    label 'process_medium'

    conda "${projectDir}/envs/bedtools.yml"

    publishDir "${params.outdir}/qc/frip", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    path "${meta.sample}_frip.tsv"

    script:
    """
    set -euo pipefail

    SAMPLE="${meta.sample}"
    PEAKS="${params.outdir}/peaks/\$SAMPLE"_peaks.narrowPeak

    if [[ ! -f "\$PEAKS" ]]; then
        echo "ERROR: Peak file not found for \$SAMPLE"
        exit 1
    fi

    TOTAL_READS=\$(samtools view -c ${bam})
    READS_IN_PEAKS=\$(bedtools intersect -u -abam ${bam} -b \$PEAKS | samtools view -c -)

    FRIP=\$(awk -v a="\$READS_IN_PEAKS" -v b="\$TOTAL_READS" 'BEGIN {print a/b}')

    echo -e "sample\\ttotal_reads\\treads_in_peaks\\tFRiP" > ${meta.sample}_frip.tsv
    echo -e "\$SAMPLE\\t\$TOTAL_READS\\t\$READS_IN_PEAKS\\t\$FRIP" >> ${meta.sample}_frip.tsv
    """
}
