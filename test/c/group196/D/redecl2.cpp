// C++'s members declared twice (1.6.196; [class.mem.general]/5, [over.load])
struct S1 { enum { A, B, A }; typedef int T; typedef long T; };
struct S2 { typedef int T; int T; int a; void a(); };
struct S3 { void a(); int a; void b(); void b(); };
struct S4 { void a(int); int a(int); struct N { }; struct N { }; };
struct S5 { S5(); S5(); ~S5(); ~S5(); };
struct S6 { void a() { } void a(); static void s(); void s(); };
struct S7 { operator int(); operator int(); void operator=(int); void operator=(int); };
struct S8 { template <class T> void a(T); template <class T> void a(T); };
template <class T> struct S9 { void a(T); void a(T); };
struct S10 { typedef int N; struct N { }; enum E { A1 }; int A1; };
int last() { return zz; }
