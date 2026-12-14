# Ho ten: Nguyen Le Quoc Nhat - MSSV: 25521316 - Lop: IT012.R11.2
# Ma nguon 2 - gio co chi so AQI cao nhat
.data
aqi:  .word  62,  58,  55,  52,  50,  57,  78, 112, 135, 128, 104,  92
      .word  85,  80,  83,  95, 118, 152, 168, 155, 131, 108,  88,  70
m1:   .asciiz "Cao nhat: "
m2:   .asciiz " luc "
m3:   .asciiz " gio\n"
.text
.globl main
main:
  la   $a0, aqi           # lan goi 1: ca ngay
  li   $a1, 24
  jal  max_hour
  add  $a0, $v0, $zero
  add  $a1, $v1, $zero
  jal  print_max
  la   $a0, aqi           # lan goi 2: 8 gio dau ngay (gio 0..7)
  li   $a1, 8
  jal  max_hour
  add  $a0, $v0, $zero
  add  $a1, $v1, $zero
  jal  print_max
  la   $a0, aqi           # lan goi 3: 12 gio cuoi ngay
  addi $a0, $a0, 48       # dia chi aqi[12] = aqi + 12 * 4
  li   $a1, 12
  jal  max_hour
  add  $a0, $v0, $zero
  add  $a1, $v1, $zero    # gio tuong doi so voi aqi[12]
  jal  print_max
  li   $v0, 10
  syscall

# max_hour: $a0 = dia chi mang, $a1 = so phan tu (>= 1)
#   tra ve $v0 = gia tri lon nhat, $v1 = chi so cua no
#   (neu co nhieu gia tri bang nhau, lay chi so nho nhat)
# thanh ghi su dung: $t0-$t3, $v0, $v1 (thu tuc la, khong can ngan xep)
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

# print_max (cho san): $a0 = chi so AQI, $a1 = gio
print_max:
  add  $t0, $a0, $zero
  li   $v0, 4
  la   $a0, m1
  syscall
  li   $v0, 1
  add  $a0, $t0, $zero
  syscall
  li   $v0, 4
  la   $a0, m2
  syscall
  li   $v0, 1
  add  $a0, $a1, $zero
  syscall
  li   $v0, 4
  la   $a0, m3
  syscall
  jr   $ra
