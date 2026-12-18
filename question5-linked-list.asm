# Question 5: Linked list in MIPS assembly
# Computer Organization course, Open University of Israel
#
# A singly linked list of student grades. Each node is two words:
#   word 0: grade (0-100)
#   word 1: pointer to the next node (0 = end of list)
#
# Procedures:
#   print_all_grades  - prints all grades in list order
#   calculate_average - returns the integer average and the number
#                       of students below the average

        .data
node1:  .word 85, node4         # grade = 85, next = node4
node2:  .word 72, node7         # grade = 72, next = node7
node3:  .word 93, node5         # grade = 93, next = node5
node4:  .word 68, node2         # grade = 68, next = node2
node5:  .word 77, node6         # grade = 77, next = node6
node6:  .word 91, 0             # grade = 91, next = NULL
node7:  .word 84, node3         # grade = 84, next = node3
head:   .word node1             # pointer to first node

space:      .asciiz " "
newline:    .asciiz "\n"
msg_avg:    .asciiz "Average: "
msg_below:  .asciiz "Students below average: "

        .text
        .globl main

main:
        lw      $a0, head
        jal     print_all_grades
        sw      $v0, head

        li      $v0, 4
        la      $a0, newline
        syscall

        lw      $a0, head
        jal     calculate_average

        move    $s0, $v0        # average
        move    $s1, $v1        # count below average

        li      $v0, 4
        la      $a0, msg_avg
        syscall
        li      $v0, 1
        move    $a0, $s0
        syscall
        li      $v0, 4
        la      $a0, newline
        syscall

        li      $v0, 4
        la      $a0, msg_below
        syscall
        li      $v0, 1
        move    $a0, $s1
        syscall

        li      $v0, 10
        syscall

# ---------------------------------------------------------------
# print_all_grades
#   Input:  $a0 = pointer to head of list
#   Output: $v0 = pointer to head of list (unchanged)
#   Prints every grade in list order, separated by spaces.
# ---------------------------------------------------------------
print_all_grades:
        move    $t0, $a0        # current node
        move    $t1, $a0        # save head to return unchanged

print_loop:
        beq     $t0, $zero, print_done
        lw      $a0, 0($t0)     # grade
        li      $v0, 1
        syscall
        li      $v0, 4
        la      $a0, space
        syscall
        lw      $t0, 4($t0)     # next node
        j       print_loop

print_done:
        move    $v0, $t1        # return head unchanged
        jr      $ra

# ---------------------------------------------------------------
# calculate_average
#   Input:  $a0 = pointer to head of list
#   Output: $v0 = integer average of all grades
#           $v1 = number of students with grade below the average
# ---------------------------------------------------------------
calculate_average:
        move    $t0, $a0        # current node
        li      $t1, 0          # sum
        li      $t2, 0          # count

sum_loop:
        beq     $t0, $zero, sum_done
        lw      $t3, 0($t0)     # grade
        add     $t1, $t1, $t3
        addi    $t2, $t2, 1
        lw      $t0, 4($t0)     # next node
        j       sum_loop

sum_done:
        div     $t1, $t2
        mflo    $t4             # average

        move    $t0, $a0        # restart from head
        li      $t5, 0          # count below average

below_loop:
        beq     $t0, $zero, below_done
        lw      $t3, 0($t0)     # grade
        bge     $t3, $t4, not_below
        addi    $t5, $t5, 1
not_below:
        lw      $t0, 4($t0)     # next node
        j       below_loop

below_done:
        move    $v0, $t4
        move    $v1, $t5
        jr      $ra
