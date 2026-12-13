 org 100h
 ld de,info
 ld c,9
 call 5
 jp 0
info:
 db 13,10,'FigTroniX Z80   /   CP/M 2.2     4 x 8 MiB',13,10
 db 'A: SYSTEM    B: ASSEMBLY    C: BBC BASIC    D: WORK',13,10
 db 'DIR   STAT DSK:   TYPE HELLO.ASM   PIP D:=B:HELLO.ASM',13,10
 db 'Assembly: B:  then ASM HELLO   LOAD HELLO   HELLO',13,10
 db 'Zilog:    B:  then ZSM4 =ZHELLO  LINK ZHELLO   ZHELLO',13,10
 db 'Editor:   ED TEST.ASM   I to insert, Ctrl-Z then E to save.',13,10
 db 'BASIC:    C:  then BASIC   (BBC BASIC for CP/M)',13,10
 db '10 PRINT "HELLO"    then RUN    SAVE "TEST"    LOAD "TEST"',13,10
 db 'Use QUIT to leave BASIC. Type A: to return to the system drive.',13,10
 db 'Debugger serial: 115200 8N1. USB OTG: device mode, local echo off.',13,10,'$'
