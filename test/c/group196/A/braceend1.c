/* A statement that a list's `}' ends and no `;' before its block's `}' (1.6.218): each was `could not read this item' */
struct s { int a, b; };
struct s f1(void) { return (struct s){ 1, 2 } }
struct s f2(int w) { return (struct s){ .a = w, .b = 3 } }
int f3(void) { struct s v = { 1, 2 } }
int f4(int *p) { __asm__("" : "+m"(*p)) }
int f5(int *p) { __asm__ volatile("nop") *p = 0; return _Alignof(struct s) }
int main(void) { return f3() }
