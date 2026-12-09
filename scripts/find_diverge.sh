#!/bin/bash
# Identify the divergence points between scikit-bio and FastME trees.

set -e

key=1k

while read i; do
  res=$(python utils/find_diverge.py $key/$i.skbio.nwk $key/$i.fastme.nwk $key/$i.phy.gz)
  echo $i$'\t'"$res" >> diverge.tsv
done < <(awk '$3 != "0.0" {print NR - 1}' $key.tsv)
