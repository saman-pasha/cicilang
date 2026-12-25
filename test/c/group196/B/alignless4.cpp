alignas(1) int b;
struct T { alignas(2) long l; alignas(1) char c; };
alignas(1) alignas(8) int k;
void f() { alignas(2) double d; (void)d; }
