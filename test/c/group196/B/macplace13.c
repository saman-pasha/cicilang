#define ID(x) x
#define RET(x) return x
#define N 5
void f1(void) { RET(N); }
void f2(int i) { RET(i); }
void f3(int i) { ID(ID(return i)); }
void f4(int i) { ID(RET(i)); }
int f5(void) { ID(return); }
int f6(void) { ID(ID(return)); }
