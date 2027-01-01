extern struct A1 { int a; };
thread_local struct B1 { int b; };
const volatile struct C1 { int c; };
__thread struct E1 { int e; };
static const struct F1 { int f; };
struct G1 { int g; } const;
__attribute__((packed)) static struct H1 { int h; };
typedef const int;
static union U1 { int u; };
static enum N1 { NA };
struct __attribute__((packed)) A2;
class __attribute__((packed)) A3;
union __attribute__((packed)) A4;
class __attribute__((packed)) A5 *pa5;
int main() { return 0; }
