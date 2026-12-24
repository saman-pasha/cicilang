__attribute__((packed)) struct A { char a; int b; } x;
__attribute__((packed)) struct B { char a; int b; };
__attribute__((aligned(16), packed)) struct C { char a; int b; };
__attribute__((packed)) int y;
__attribute__((packed)) struct D;
__attribute__((packed)) enum E { E1 };
__attribute__((packed)) __attribute__((aligned(8))) union U { char c; int i; };
struct __attribute__((packed)) F { char c; int i; };
struct G { char c; int i; } __attribute__((packed));
typedef __attribute__((packed)) struct { char c; int i; } H;
static __attribute__((packed)) struct J { char c; int i; } j;
void f3(void) {
  __attribute__((packed)) struct L { char c; int i; };
  int k; __attribute__((packed)) int l;
  __attribute__((packed)) struct L m; 
  struct Q { __attribute__((packed)) struct R { char c; int i; } r; __attribute__((packed)) struct { char c; int i; }; };
  __attribute__((aligned(16), used)) struct K { char c; int i; };
}
int main(void) { return 0; }
