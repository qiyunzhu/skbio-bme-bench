#!/bin/bash
# Calculate log likelihoods of trees using the GTDB bac120 dataset.

set -e

aln=release232/msa/gtdb_r232_bac120.faa

for key in skbio nj; do
  fasttree -wag -gamma -nome -mllen -nosupport -intree gtdb/$key.0.nwk \
    < $aln > gtdb/$key.out 2> gtdb/$key.err
  loglk=$(cat gtdb/$key.err | grep 'Gamma(20) LogLk' | cut -f4 -d' ')
  echo $key $loglk
done
