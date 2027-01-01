// 1.6.214: a static function and a static table that only an assembly names, marked used
#include <stdio.h>
__attribute__((used)) static int handler(int x) { return x * 3; } static const int table[2] __attribute__((used)) = {7, 8};
__asm__(".text\n.globl entry\nentry:\n jmp handler\n"); int entry(int); extern const int table_alias[2]; __asm__(".set table_alias, table\n");
int main(void) { printf("%d %d\n", entry(5), table_alias[1]); return 0; }
