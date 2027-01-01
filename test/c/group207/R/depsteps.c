struct P { int a; int b __attribute__((deprecated("use a"))); int c[2]; };
struct O { int z; struct P p[2]; int d __attribute__((deprecated)); };
struct O t1[2] = { [0].p[1] = { 1, 2 }, 7,
   [1].p[0] = { .b = 3,
      .c = { 1, 2 } }, [1].z = 4 };
struct O t2 = { .p[1] = { .b = 1 }, 9 };
int t3[2][2] = { [0][1] = 4 };
int main(void) { return t1[0].z; }
