# Ho ten: Nguyen Le Quoc Nhat - MSSV: 25521316 - Lop: IT012.R11.2
# Du lieu rieng: D = 6 -> aqi[D+8] = aqi[14] = 165 + 15*6 = 255
# Ma nguon 3 - bao cao cuoi ngay (du lieu va main)
.data
aqi:    .word  62,  58,  55,  52,  50,  57,  78, 112, 135, 128, 104,  92
        .word  85,  80, 255,  95, 118, 152, 168, 155, 131, 108,  88,  70
cnt:    .word  0, 0, 0, 0, 0, 0      # so gio cua muc 1..6
n1:     .asciiz "Tot"
n2:     .asciiz "Trung binh"
n3:     .asciiz "Kem"
n4:     .asciiz "Xau"
n5:     .asciiz "Rat xau"
n6:     .asciiz "Nguy hai"
colon:  .asciiz ": "
hrs:    .asciiz " gio\n"
mbad:   .asciiz "Tu muc Kem tro len: "
m1:     .asciiz "Cao nhat: "
m2:     .asciiz " luc "
        .align 2
names:  .word  n1, n2, n3, n4, n5, n6
.text
.globl main
main:
  li   $s0, 111           # hai gia tri dung de kiem tra
  li   $s1, 222
  la   $a0, aqi
  li   $a1, 24
  la   $a2, cnt
  jal  day_report
  add  $s2, $v0, $zero    # so gio tu muc Kem tro len
  la   $a0, cnt
  jal  print_counts
  li   $v0, 4
  la   $a0, mbad
  syscall
  li   $v0, 1
  add  $a0, $s2, $zero
  syscall
  li   $v0, 4
  la   $a0, hrs
  syscall
  la   $a0, aqi
  li   $a1, 24
  jal  max_hour
  add  $s3, $v0, $zero    # AQI cao nhat
  add  $s4, $v1, $zero    # gio cao nhat
  li   $v0, 4
  la   $a0, m1
  syscall
  li   $v0, 1
  add  $a0, $s3, $zero
  syscall
  li   $v0, 4
  la   $a0, m2
  syscall
  li   $v0, 1
  add  $a0, $s4, $zero
  syscall
  li   $v0, 4
  la   $a0, hrs
  syscall
  li   $v0, 10
  syscall

# Ma nguon 4 -- cac thu tuc (dat sau Ma nguon 3)
# day_report: $a0 = dia chi mang aqi, $a1 = so gio,
#   $a2 = dia chi mang cnt; voi moi gio co muc k thi
#   cnt[k-1] tang 1; tra ve $v0 = so gio co muc >= 3
# thanh ghi su dung: $s0-$s4 (cat/khoi phuc trong khung), $t0-$t3, $v0
day_report:
  addi $sp, $sp, -24      # cap phat khung 6 tu
  sw   $ra, 20($sp)
  sw   $s0, 16($sp)
  sw   $s1, 12($sp)
  sw   $s2, 8($sp)
  sw   $s3, 4($sp)
  sw   $s4, 0($sp)
  add  $s0, $a0, $zero    # $s0 = dia chi aqi
  add  $s1, $a1, $zero    # $s1 = n (so gio)
  add  $s2, $a2, $zero    # $s2 = dia chi cnt
  li   $s3, 0             # i = 0
  li   $s4, 0             # dem = 0
dr_loop:
  beq  $s3, $s1, dr_done  # i == n thi thoat
  sll  $t0, $s3, 2        # $t0 = i * 4
  add  $t0, $t0, $s0      # dia chi aqi[i]
  lw   $a0, 0($t0)        # $a0 = aqi[i]
  jal  aqi_level          # $v0 = muc (1..6)
  addi $t1, $v0, -1       # chi so = muc - 1
  sll  $t1, $t1, 2        # do doi = chi so * 4
  add  $t1, $t1, $s2      # dia chi cnt[muc - 1]
  lw   $t2, 0($t1)        # doc
  addi $t2, $t2, 1        # sua
  sw   $t2, 0($t1)        # ghi
  slti $t3, $v0, 3        # muc < 3 ?
  bne  $t3, $zero, dr_next
  addi $s4, $s4, 1        # dem = dem + 1
dr_next:
  addi $s3, $s3, 1        # i = i + 1
  j    dr_loop
dr_done:
  add  $v0, $s4, $zero    # tra ve dem
  lw   $s4, 0($sp)
  lw   $s3, 4($sp)
  lw   $s2, 8($sp)
  lw   $s1, 12($sp)
  lw   $s0, 16($sp)
  lw   $ra, 20($sp)
  addi $sp, $sp, 24       # giai phong khung
  jr   $ra

# aqi_level: $a0 = chi so AQI (0..500), tra ve $v0 = muc (1..6)
#   thanh ghi su dung: $t0, $v0 (thu tuc la, khong can ngan xep)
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

# max_hour: $a0 = dia chi mang, $a1 = so phan tu (>= 1)
#   tra ve $v0 = gia tri lon nhat, $v1 = chi so cua no
#   thanh ghi su dung: $t0-$t3, $v0, $v1 (thu tuc la, khong can ngan xep)
max_hour:
  lw   $v0, 0($a0)        # max = a[0]
  li   $v1, 0             # chi so cua max = 0
  li   $t0, 1             # i = 1
mh_loop:
  beq  $t0, $a1, mh_end   # i == n thi xong
  sll  $t1, $t0, 2        # $t1 = i * 4
  add  $t1, $t1, $a0      # dia chi a[i]
  lw   $t2, 0($t1)        # $t2 = a[i]
  slt  $t3, $v0, $t2      # max < a[i] ?
  beq  $t3, $zero, mh_next
  add  $v0, $t2, $zero    # max moi
  add  $v1, $t0, $zero    # chi so moi
mh_next:
  addi $t0, $t0, 1
  j    mh_loop
mh_end:
  jr   $ra

# print_counts (cho san): $a0 = dia chi mang cnt
print_counts:
  add  $t0, $a0, $zero    # con tro vao cnt
  la   $t1, names         # con tro vao bang ten muc
  li   $t2, 6             # so muc con lai
pc_loop:
  beq  $t2, $zero, pc_done
  li   $v0, 4
  lw   $a0, 0($t1)        # ten muc
  syscall
  la   $a0, colon
  syscall
  li   $v0, 1
  lw   $a0, 0($t0)        # so gio cua muc
  syscall
  li   $v0, 4
  la   $a0, hrs
  syscall
  addi $t0, $t0, 4
  addi $t1, $t1, 4
  addi $t2, $t2, -1
  j    pc_loop
pc_done:
  jr   $ra
