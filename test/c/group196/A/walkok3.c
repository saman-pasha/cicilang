/* ... C's more (1.6.218): a cast after `>', a typedef of typeof, C23's constexpr before a tag, a label's attribute, an asm with a qualifier and one with operands, each in a function
   whose last `;' is lost */
typedef int T;
struct In { int b; };
int f1(int q, int h) { int k = (int)(q > (T)h); return k }
int f2(double m) { typedef __typeof__(m) M; M v = m; return (int)v }
int f3(void) { constexpr struct In li = { .b = 40 }; return li.b }
int f4(int n) { if (n) goto out; return 1; out: __attribute__((unused)) return n * 2 }
int f5(int *p) { __asm__ volatile("" : "+m"(*p)); return 0 }
int f6(void) { constexpr struct In li = { 40 } }
int f7(void) { constexpr int k = 3 }
int main(void) { return f1(1, 2) }
