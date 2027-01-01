#define ID(x) x
#define RET(x) return x
#define RV return
#define R3 return 3
void f1(void) { RET(1); }
void f2(void) { RV 3; }
int f3(void) { RV; }
void f4(void) { R3; }
void f5(void) { ID(return 3); }
void f6(void) { ID(R3); }
