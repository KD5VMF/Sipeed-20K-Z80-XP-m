; FigTroniX CP/M 2.2 62K system. 64 KiB physical, BIOS occupies F200-FFFF.
ccp equ 0dc00h
bdos equ 0e406h
bios equ 0f200h
 org bios
 jp cold
 jp warm
 jp const
 jp conin
 jp conout
 jp conout
 jp conout
 jp conin
 jp home
 jp select
 jp settrk
 jp setsec
 jp setdma
 jp read
 jp write
 jp listst
 jp sectran
cold:
 di
 ld sp,0fff0h
 xor a
 ld (3),a
 ld (4),a
 ; Allow a host to reopen CDC after FPGA configuration. No host required.
 ld d,10
settle:
 ld bc,0
tick:
 dec bc
 ld a,b
 or c
 jr nz,tick
 dec d
 jr nz,settle
 call green
 ld hl,clearansi
 call nextesc
 ld hl,banner
 call print
 ; Cold only. Test all 48 KiB before CP/M owns transient RAM.
 ld b,0
 call sweep
 ld b,255
 call sweep
 ld hl,ramok
 call print
 jr reload
warm:
 di
 ld sp,0fff0h
reload:
 in a,(14)
 or a
 jr z,loadsys
 jp m,failure
 jr reload
loadsys:
 ld bc,0
 call select
 call home
 ld hl,ccp
 ld bc,4
more:
 push bc
 push hl
 call setsec
 pop bc
 push bc
 call setdma
 call read
 pop hl
 pop bc
 or a
 jr nz,failure
 ld de,128
 add hl,de
 inc c
 ld a,c
 cp 48
 jr nz,more
 ld a,0c3h
 ld (0),a
 ld (5),a
 ld hl,bios+3
 ld (1),hl
 ld hl,bdos
 ld (6),hl
 ld bc,80h
 call setdma
 ld a,(firstboot)
 or a
 jr z,enter
 xor a
 ld (firstboot),a
 call green
 ld hl,ready
 call print
enter:
 ld a,(4)
 ld c,a
 jp ccp
failure:
 ld hl,err
 call print
 halt
 jr failure
print:
 ld a,(hl)
 or a
 ret z
 ld c,a
 call conout
 inc hl
 jr print
const:
 in a,(0)
 and 1
 neg
 ret
conin:
 call const
 or a
 jr z,conin
 in a,(1)
 and 7fh
 ; Late terminal connection: refresh the palette on Enter without erasing.
 cp 13
 jr nz,plainkey
 push hl
 call green
 pop hl
 ld a,13
 ret
plainkey:
 cp 7fh
 ret nz
 ld a,8
 ret
conout:
 in a,(0)
 and 2
 jr z,conout
 ld a,c
 out (1),a
 ret
listst:
 ld a,255
 ret
home:
 ld bc,0
settrk:
 ld a,c
 out (11),a
 ld a,b
 out (12),a
 ret
setsec:
 ld a,c
 out (13),a
 ret
setdma:
 ld (dma),bc
 ret
sectran:
 ld h,b
 ld l,c
 ret
select:
 ld hl,0
 ld a,c
 cp 4
 ret nc
 out (10),a
 add a,a
 add a,a
 add a,a
 add a,a
 ld l,a
 ld de,dpht
 add hl,de
 ret
waitio:
 out (14),a
poll:
 in a,(14)
 cp 1
 jr z,poll
 or a
 ret z
 ld a,1
 or a
 ret
read:
 ld a,1
 call waitio
 ret nz
 ld hl,(dma)
 ld bc,800fh
 inir
 xor a
 ret
write:
 ; Read all 512 bytes, replace one 128-byte record and commit immediately.
 ld a,1
 call waitio
 ret nz
 ld hl,(dma)
 ld bc,800fh
 otir
 ld a,2
 jp waitio
; Fill the entire region before checking to catch address aliasing.
sweep:
 ld hl,1000h
fillram:
 ld a,h
 xor l
 xor b
 ld (hl),a
 inc hl
 ld a,h
 cp 0d0h
 jr nz,fillram
 ld hl,1000h
verifyram:
 ld a,h
 xor l
 xor b
 cp (hl)
 jr nz,badram
 inc hl
 ld a,l
 or a
 jr nz,verifyram
 ld a,h
 and 0fh
 jr nz,verifyram
 ld c,'#'
 call conout
 ld a,h
 cp 0d0h
 jr nz,verifyram
 ret
badram:
 ld hl,ramerr
 call print
 halt
 jr badram
; ANSI 16-colour fallback, then exact HDMI foreground #24ff52 on black.
; Set it again before the prompt for terminals that open during POST.
green:
 ld hl,palette
nextesc:
 ld a,(hl)
 or a
 ret z
escwait:
 in a,(0)
 and 2
 jr z,escwait
 ld a,(hl)
 out (2),a
 inc hl
 jr nextesc
clearansi: db 27,'[2J',27,'[H',0
palette: db 27,'[0;92;40m',27,'[38;2;36;255;82m',27,'[48;2;0;0;0m',0
firstboot: db 1
banner:
 db 13,10,'  +--------------------------------------------------------------+',13,10
 db '  |  FigTroniX Z80                           System BIOS   1.1   |',13,10
 db '  +--------------------------------------------------------------+',13,10,13,10
 db '  Processor      TV80 Z80 compatible     6.75 MHz',13,10
 db '  Memory         64 KiB on chip',13,10
 db '  Display        HDMI  80 x 25           Green monochrome',13,10
 db '  Console        USB serial              115200 8N1',13,10,13,10
 db '  Testing RAM    [',0
ramok:
 db ']  48 KiB checked  (1000h-CFFFh)',13,10
 db '  Booting        CP/M 2.2 from MicroSD ...',13,10,0
ready:
 db '  Drives         A system    B assembly    C BASIC    D work',13,10
 db '  --------------------------------------------------------------',13,10
 db '  HELP for commands     TYPE A:LAB.TXT for the test lab',13,10,13,10,0
ramerr: db '] FAILED - RAM mismatch. Boot stopped.',13,10,0
err: db 13,10,'SD error - check CP/M media and reset.',13,10,0
dma: dw 80h
dpht:
 dw 0,0,0,0,dirbuf,dpb,0,alv
 dw 0,0,0,0,dirbuf,dpb,0,alv+256
 dw 0,0,0,0,dirbuf,dpb,0,alv+512
 dw 0,0,0,0,dirbuf,dpb,0,alv+768
dpb:
 dw 128
 db 5,31,1
 dw 2043,511
 db 0f0h,0
 dw 0,1
dirbuf: ds 128
alv: ds 1024
