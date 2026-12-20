#!/bin/bash
F=/tmp/exam/q11/subject.txt; [ -s $F ] || exit 1
grep -q 'organizations' $F && grep -qi 'FIELDS' $F && grep -q 'countries' $F
