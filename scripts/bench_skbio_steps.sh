#!/bin/bash
# Benchmark parallel BME algorithm in scikit-bio.

set -e

# Bind threads to specific physical cores.
export OMP_PLACES=cores

# Bind worker threads to cores physically close to the parent thread.
export OMP_PROC_BIND=close

# Note: Command `numactl -N 0 -m 0` pins the program to the CPU cores and
# memory of the first socket in a multi-socket system. It is not necessary
# for single-socket systems.

indir=dm  # adjust as needed
outdir=skbio

samples=(10000 20000 50000)
seeds=(0 1 2 3 4)
threads=(1 4 8 16 32)

mkdir -p $outdir
for sample in ${samples[@]}; do
  for seed in ${seeds[@]}; do
    infile=$indir/$sample.$seed.phy.gz
    for thread in ${threads[@]}; do
      numactl -N 0 -m 0 python run.py $infile $thread >> $outdir/steps.tsv
    done
  done
done
