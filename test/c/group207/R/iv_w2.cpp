extern "C" int printf(const char *, ...);
namespace a1 {} namespace b1 {}
namespace c1 = a1;
namespace c1 = a1;
namespace c1 = b1;
namespace d1 = a1;
namespace d1 { int y1; }
int e1; namespace e1 = a1;
struct S1; namespace S1 = a1;
namespace f1 = a1; int f1;
namespace g1 {} namespace g1 = a1;
namespace h1 {} namespace h1 = h1;
void fn1() { namespace c1 = b1; namespace c1 = a1; int c1; }
namespace n1 { namespace c1 = b1; namespace c1 = a1; }
enum E2 : int; enum E2 : long { A2 };
enum F2 : int { }; enum F2 : long;
enum class G2; enum class G2 : long;
enum class H2 : char; enum class H2 { h1_2 };
enum class I2 : int; enum class I2 { i1_2 };
struct S2 { enum J2 : int; enum J2 : short { j1_2 }; };
namespace n2 { enum K2 : int; enum K2 : unsigned { k1_2 }; }
typedef int T2; enum L2 : T2; enum L2 : int { l1_2 };
struct K3 { int v3 = 3; static int s3; static int t3[2]; static int f3(); int g3(); static int u3; struct N3 { int w3; static int z3; }; };
int K3::s3 = v3; int K3::t3[2] = {v3, 1}; int K3::u3 = g3(); int K3::N3::z3 = w3;
int k3 = K3::v3; int j3 = sizeof(K3::v3); int *p3 = &K3::v3;
int q3 = K3::g3();
struct S4 { void g4(); static int s4; struct T4 { void h4(); }; }; enum class E4 : int; template <class T4> struct X4 { void f4(); };
namespace m4 { void S4::g4() { } int S4::s4 = 1; void S4::T4::h4() { } enum class E4 : int { a4 }; template <class T4> void X4<T4>::f4() { } void ::gg4(); }
void gg4();
enum E5 : int { a5 }; enum E5; enum F5 { b5 }; enum F5 : int; enum class G5 : long { c5 }; enum class G5; enum class H5; enum H5 : int;
namespace a6 {} namespace b6 {}
namespace c6 = a6;
namespace c6 = a6;
namespace c6 = b6;
namespace d6 = a6;
namespace d6 { int y6; }
int e6; namespace e6 = a6;
struct S6; namespace S6 = a6;
namespace f6 = a6; int f6;
namespace g6 {} namespace g6 = a6;
namespace h6 {} namespace h6 = h6;
void fn6() { namespace c6 = b6; namespace c6 = a6; int c6; }
namespace n6 { namespace c6 = b6; namespace c6 = a6; }
enum E7 : int; enum E7 : long { A7 };
enum F7 : int { }; enum F7 : long;
enum class G7; enum class G7 : long;
enum class H7 : char; enum class H7 { h1_7 };
enum class I7 : int; enum class I7 { i1_7 };
struct S7 { enum J7 : int; enum J7 : short { j1_7 }; };
namespace n7 { enum K7 : int; enum K7 : unsigned { k1_7 }; }
typedef int T7; enum L7 : T7; enum L7 : int { l1_7 };
struct K8 { int v8 = 3; static int s8; static int t8[2]; static int f8(); int g8(); static int u8; struct N8 { int w8; static int z8; }; };
int K8::s8 = v8; int K8::t8[2] = {v8, 1}; int K8::u8 = g8(); int K8::N8::z8 = w8;
int k8 = K8::v8; int j8 = sizeof(K8::v8); int *p8 = &K8::v8;
int q8 = K8::g8();
struct S9 { void g9(); static int s9; struct T9 { void h9(); }; }; enum class E9 : int; template <class T9> struct X9 { void f9(); };
namespace m9 { void S9::g9() { } int S9::s9 = 1; void S9::T9::h9() { } enum class E9 : int { a9 }; template <class T9> void X9<T9>::f9() { } void ::gg9(); }
void gg9();
enum E10 : int { a10 }; enum E10; enum F10 { b10 }; enum F10 : int; enum class G10 : long { c10 }; enum class G10; enum class H10; enum H10 : int;
int main() { return 0; }
