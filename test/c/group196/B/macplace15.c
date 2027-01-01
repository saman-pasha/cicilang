#define ID(x) x
#define CALL(f) f(1)
#define AT(a, i) a[i]
#define SET(a, b) a = b
#define INC(a) a++
#define ADDA(a) a += 1
#define THREE 3
#define P(x) (x)
struct S { int a; } s; const int k = 1; int arr[3]; int *p; double d;
int f1(int i) { return CALL(i); }
int f2(int i) { return ID(i)(1); }
int f3(int i) { return AT(i, 2); }
int f4(int i) { return AT(arr, d); }
int f5(int i) { return arr[ID(d)]; }
int f6(int i) { return ID(i)[2]; }
int f7(int i) { SET(k, 2); SET(3, i); return 0; }
int f8(int i) { INC(k); return 0; }
int f14(int i) { INC(3); return 0; }
int f15(int i) { ADDA(k); return 0; }
int f16(int i) { ADDA(3); return 0; }
int f9(int i) { THREE = i; return 0; }
int f17(int i) { SET(arr, p); return 0; }
int f10(int i) { INC(s); return 0; }
int f11(int i) { SET(s, i); return 0; }
struct S f12(int i) { return P(i); }
int f13(int i) { struct S t = P(i); return t.a; }
