%ifdef CONFIG
{
  "RegData": {
    "RAX": "0x1"
  },
  "MemoryRegions": {
    "0x80000": "4096",
    "0xffffc000": "16384"
  }
}
%endif

; MOVSD uses ESI and EDI while leaving RCX unchanged.
cld
mov dword [0x80000], 0x44332211
mov rsi, 0x1_0008_0000
mov rdi, 0x2_0008_0004
mov rcx, 0x1_0000_0002
a32 movsd
cmp dword [0x80004], 0x44332211
jne .fail
cmp rsi, 0x80004
jne .fail
cmp rdi, 0x80008
jne .fail
mov r8, 0x1_0000_0002
cmp rcx, r8
jne .fail

; REP MOVSB consumes ECX and wraps the destination index at 4 GiB.
mov r8d, 0xffff_fffe
mov rsi, 0x1_0008_0000
mov rdi, 0x1_ffff_fffe
a32 rep movsb
cmp word [r8], 0x2211
jne .fail
cmp rsi, 0x80002
jne .fail
test rdi, rdi
jnz .fail
test rcx, rcx
jnz .fail

; A set direction flag steps backward by the element size.
mov rsi, 0x1_0008_0002
mov rdi, 0x2_0008_000a
mov ecx, 2
std
a32 rep movsw
cld
cmp dword [0x80008], 0x44332211
jne .fail
cmp rsi, 0x7fffe
jne .fail
cmp rdi, 0x80006
jne .fail
test rcx, rcx
jnz .fail

; ECX = 0 skips the memory accesses and leaves the registers untouched.
mov rcx, 0x1_0000_0000
mov rsi, rcx
mov rdi, rcx
a32 rep movsb
mov r8, 0x1_0000_0000
cmp rcx, r8
jne .fail
cmp rsi, r8
jne .fail
cmp rdi, r8
jne .fail

mov eax, 1
hlt

.fail:
xor eax, eax
hlt
