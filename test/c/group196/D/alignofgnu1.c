#define AO(x) _Alignof(x)
#define ID(x) x
int q;
enum { E = AO(q) };
int a[AO(q)];
int b[ID(_Alignof(q))];
int f(int i) { return AO(i) + ID(_Alignof(i)); }
