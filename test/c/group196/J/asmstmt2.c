// ... and the statements that are right (1.6.218): each part empty or not, the qualifiers, the labels of a goto, a label in a declaration, and a function's name before it
extern int printf(const char *, ...);
int named(int) __asm__("asmstmt2_named"); int named(int k) { return k + 1; }
__asm__("");
int g(int x) { __asm__ __volatile__("" : [r] "+r"(x) : : "memory", "cc"); __asm__("nop" ::: "cc"); __asm__("" :: "r"(x)); __asm__ inline(""); __asm__ volatile inline("" : "+r"(x)); if (x) __asm__(""); else __asm__("nop"); for (int i = 0; i < 2; i++) __asm__(""); return x; }
int h(int x) { __asm__ goto("" :::: l, m); __asm__ goto("" :: "r"(x) : "cc" : l); l: m: return x; }
int main(void) { register int r __asm__("ebx") = 4; __asm__("" : "+r"(r)); extern int named2(int) __asm__("asmstmt2_named"); printf("%d %d %d %d %d\n", g(3), h(5), named(6), named2(7), r); return 0; }
