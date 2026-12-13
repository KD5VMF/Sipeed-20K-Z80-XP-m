10 REM Rule 90 - Sierpinski triangle, two alternating rows
20 DIM A%(42,1)
30 A%(21,0)=1:N%=0
40 PRINT "CRYSTAL / RULE 90 ["
50 FOR Y%=0 TO 19
60 R%=Y% MOD 2:S%=1-R%:L$=""
70 FOR X%=1 TO 41
80 V%=A%(X%,R%):N%=N%+V%
90 L$=L$+MID$(" #",1+V%,1)
100 A%(X%,S%)=A%(X%-1,R%) EOR A%(X%+1,R%)
110 NEXT X%
120 PRINT L$
130 NEXT Y%
140 PRINT "] LIT CELLS ";N%
150 IF N%=99 THEN PRINT "PASS" ELSE PRINT "FAIL"
