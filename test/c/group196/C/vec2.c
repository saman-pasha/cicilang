typedef int T; enum E { A }; union U { int a; };
_Bool b1 __attribute__((vector_size(16)));
enum E e1 __attribute__((vector_size(16)));
_Complex float c1 __attribute__((vector_size(16)));
T *t1 __attribute__((vector_size(16)));
union U u1 __attribute__((vector_size(16)));
void ff(int x) { int l __attribute__((vector_size(x))); int k __attribute__((vector_size(7))); int *q __attribute__((vector_size(16))); }
struct S { int *m __attribute__((vector_size(16))); int j __attribute__((vector_size(0))); };
int gg(int *p __attribute__((vector_size(16))));
typedef int X1 __attribute__((ext_vector_type(0)));
typedef int *X2 __attribute__((ext_vector_type(4)));
typedef int X3 __attribute__((ext_vector_type(-4)));
int X4 __attribute__((ext_vector_type(4)));
typedef int X5 __attribute__((vector_size(1ull << 62)));
typedef struct U2 { int a; } X6 __attribute__((ext_vector_type(4)));
__attribute__((vector_size(16))) void vv(void);
__attribute__((vector_size(16))) enum E ee;
