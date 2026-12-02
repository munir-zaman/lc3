add r0, r0, #10
add r1, r1, #0	
add r2, r2, #1	
add r6, r6, #0	
str r1, r6, #0
add r3, r2, #0
add r2, r2, r1
and r1, r1, #0 
add r1, r3, #0 
add r6, r6, #1 
add r0, r0, #-1 
brp #-8
brnzp #-1
