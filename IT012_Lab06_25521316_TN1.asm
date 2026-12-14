# Ho ten: Nguyen Le Quoc Nhat - MSSV: 25521316 - Lop: IT012.R11.2
# Ma nguon 1 - phan loai mot chi so AQI
.data
prompt: .asciiz "Nhap chi so AQI (0-500): "
err:    .asciiz "Chi so khong hop le\n"
msg:    .asciiz "Muc "
dash:   .asciiz " - "
nl:     .asciiz "\n"
n1:     .asciiz "Tot"
n2:     .asciiz "Trung binh"
n3:     .asciiz "Kem"
n4:     .asciiz "Xau"
n5:     .asciiz "Rat xau"
n6:     .asciiz "Nguy hai"
        .align 2
names:  .word n1, n2, n3, n4, n5, n6   # bang dia chi ten muc
.text
.globl main
main:
input:
  li   $v0, 4
  la   $a0, prompt
  syscall
  li   $v0, 5             # doc chi so AQI
  syscall
  add  $s0, $v0, $zero    # $s0 = chi so AQI
  bltz $s0, bad_input     # AQI < 0 -> khong hop le
  slti $t0, $s0, 501      # AQI <= 500 ?
  bne  $t0, $zero, valid_input
bad_input:
  li   $v0, 4
  la   $a0, err           # in "Chi so khong hop le"
  syscall
  j    input              # hoi lai
valid_input:
  add  $a0, $s0, $zero
  jal  aqi_level
  add  $s1, $v0, $zero    # $s1 = muc (1..6)
  li   $v0, 4
  la   $a0, msg
  syscall
  li   $v0, 1
  add  $a0, $s1, $zero
  syscall
  li   $v0, 4
  la   $a0, dash
  syscall
  addi $t0, $s1, -1       # chi so = muc - 1
  sll  $t0, $t0, 2        # do doi = chi so * 4
  la   $t1, names
  add  $t1, $t1, $t0      # dia chi names[muc - 1]
  lw   $a0, 0($t1)        # dia chi chuoi ten muc
  li   $v0, 4
  syscall                 # in ten muc
  li   $v0, 4
  la   $a0, nl
  syscall
  li   $v0, 10
  syscall

# aqi_level: $a0 = chi so AQI (0..500), tra ve $v0 = muc (1..6)
# thanh ghi su dung: $t0, $v0 (thu tuc la, khong can ngan xep)
aqi_level:
  li   $v0, 1             # muc 1 (Tot) neu AQI <= 50
  slti $t0, $a0, 51       # AQI <= 50 ?
  bne  $t0, $zero, al_end
  addi $v0, $v0, 1        # muc 2
  slti $t0, $a0, 101      # AQI <= 100 ?
  bne  $t0, $zero, al_end
  addi $v0, $v0, 1        # muc 3
  slti $t0, $a0, 151      # AQI <= 150 ?
  bne  $t0, $zero, al_end
  addi $v0, $v0, 1        # muc 4
  slti $t0, $a0, 201      # AQI <= 200 ?
  bne  $t0, $zero, al_end
  addi $v0, $v0, 1        # muc 5
  slti $t0, $a0, 301      # AQI <= 300 ?
  bne  $t0, $zero, al_end
  addi $v0, $v0, 1        # muc 6 (AQI > 300)
al_end:
  jr   $ra
