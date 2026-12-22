#!/bin/bash
ps -eo comm=,%cpu= --sort=-%cpu --no-headers | head -5 | \
    jq -R -s -c 'split("\n") |
      map(select(test("[^[:space:]]")) |
        capture("^[[:space:]]*(?<name>.*[^[:space:]])[[:space:]]+(?<val>[0-9]+([.][0-9]+)?)$") |
        {name: .name, val: .val})'
