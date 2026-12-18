# =====================================================================
# Question 4 (35%): String processing in MIPS assembly
# Student: Ido Nevo Bunker
# Computer Organization course, Open University of Israel
#
# Description: For each string, words starting with a vowel are
# converted to lowercase, words starting with a consonant are
# converted to uppercase, numbers and separators are left
# unchanged. The processed string is printed, followed by the
# number of words that started with a vowel.
#
# Registers:
#   $s0 - pointer to the start of the current string (in .data)
#   $s1 - count of words that started with a vowel
#   $s2 - pointer into the table of string addresses
#   $s3 - number of strings to process
#   $s4 - index of the current string
#   $t0 - scan pointer inside the string (p)
#   $t1 - current character (*p)
#   $t2 - in-word flag (0 = outside a word, 1 = inside a word)
#   $t3 - word type flag (0 = vowel word, 1 = consonant word)
#   $t4, $t5, $t6 - helper registers for comparisons/conversion
# =====================================================================

        .data
str1:   .asciiz "HeLLo 123 wOrLD\n UnDeR 456 OffiCe abc\n789 InSiDe"
str2:   .asciiz ""
str3:   .asciiz "\n 12345 "
str4:   .asciiz "apple Banana 99 echo\nIgloo"

strings_table:
        .word str1, str2, str3, str4
num_strings:
        .word 4

msg_count:   .asciiz "\nNumber of words starting with a vowel: "
msg_newline: .asciiz "\n"

        .text
        .globl main

main:
        la      $s2, strings_table      # pointer to string table
        lw      $s3, num_strings        # number of strings
        li      $s4, 0                  # current string index

loop_strings:
        beq     $s4, $s3, exit_program

        lw      $s0, 0($s2)             # address of current string
        move    $t0, $s0                # p = str
        li      $s1, 0                  # vowel_words_count = 0
        li      $t2, 0                  # in_word = 0
        li      $t3, 0                  # is_consonant_word = 0

scan_loop:
        lb      $t1, 0($t0)             # current character
        beqz    $t1, end_scan           # null terminator: done

        # Separators: space (0x20) and newline (0x0A)
        li      $t4, 0x20
        beq     $t1, $t4, separator
        li      $t4, 0x0A
        beq     $t1, $t4, separator

        # Digits (0x30-0x39): unchanged, not part of a word
        li      $t4, 0x30
        blt     $t1, $t4, check_letter
        li      $t4, 0x39
        bgt     $t1, $t4, check_letter
        li      $t2, 0                  # digit ends any word
        j       next_char

check_letter:
        # Letters: A-Z (0x41-0x5A), a-z (0x61-0x7A)
        li      $t4, 0x41
        blt     $t1, $t4, separator     # other chars act as separators
        li      $t4, 0x5A
        ble     $t1, $t4, is_letter
        li      $t4, 0x61
        blt     $t1, $t4, separator
        li      $t4, 0x7A
        bgt     $t1, $t4, separator

is_letter:
        bnez    $t2, convert_letter     # already inside a word

        # First letter of a new word: decide its type
        li      $t2, 1                  # in_word = 1
        li      $t3, 1                  # assume consonant word

        # Vowels: a(0x61) A(0x41) e(0x65) E(0x45)
        #         i(0x69) I(0x49) o(0x6F) O(0x4F) u(0x75) U(0x55)
        li      $t4, 0x61
        beq     $t1, $t4, vowel_word
        li      $t4, 0x41
        beq     $t1, $t4, vowel_word
        li      $t4, 0x65
        beq     $t1, $t4, vowel_word
        li      $t4, 0x45
        beq     $t1, $t4, vowel_word
        li      $t4, 0x69
        beq     $t1, $t4, vowel_word
        li      $t4, 0x49
        beq     $t1, $t4, vowel_word
        li      $t4, 0x6F
        beq     $t1, $t4, vowel_word
        li      $t4, 0x4F
        beq     $t1, $t4, vowel_word
        li      $t4, 0x75
        beq     $t1, $t4, vowel_word
        li      $t4, 0x55
        beq     $t1, $t4, vowel_word
        j       convert_letter

vowel_word:
        li      $t3, 0                  # vowel word -> lowercase
        addi    $s1, $s1, 1             # count it

convert_letter:
        bnez    $t3, to_upper

        # To lowercase: if 'A'-'Z', add 0x20
        li      $t4, 0x41
        blt     $t1, $t4, next_char
        li      $t4, 0x5A
        bgt     $t1, $t4, next_char
        addi    $t1, $t1, 0x20
        sb      $t1, 0($t0)
        j       next_char

to_upper:
        # To uppercase: if 'a'-'z', subtract 0x20
        li      $t4, 0x61
        blt     $t1, $t4, next_char
        li      $t4, 0x7A
        bgt     $t1, $t4, next_char
        addi    $t1, $t1, -0x20
        sb      $t1, 0($t0)
        j       next_char

separator:
        li      $t2, 0                  # outside a word

next_char:
        addi    $t0, $t0, 1             # p++
        j       scan_loop

end_scan:
        # Print the processed string
        li      $v0, 4
        move    $a0, $s0
        syscall

        # Print the vowel-word count
        li      $v0, 4
        la      $a0, msg_count
        syscall
        li      $v0, 1
        move    $a0, $s1
        syscall
        li      $v0, 4
        la      $a0, msg_newline
        syscall

        addi    $s2, $s2, 4             # next string in table
        addi    $s4, $s4, 1
        j       loop_strings

exit_program:
        li      $v0, 10
        syscall
