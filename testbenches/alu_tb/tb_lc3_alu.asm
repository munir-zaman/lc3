add r1, r1, #10
add r2, r2, #-3
add r3, r1, r2
not r2, r2
add r2, r2, #1
and r4, r2, r1
st r1, #0
st r2, #1
st r3, #2
st r4, #3
brnzp #-1
