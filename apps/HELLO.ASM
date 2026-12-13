        ORG     100H
        LXI     D,MSG
        MVI     C,9
        CALL    5
        JMP     0
MSG:    DB      'Hello from FigTroniX ASM!',13,10,'$'
        END
