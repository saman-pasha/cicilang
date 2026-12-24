extern "C" int printf(const char *, ...);
int v = 3, w = 8;
namespace outer { int v = 1; namespace inner { int v = 2; int w = 7; int get() { return v + outer::v; } } int use() { using inner::v; return v; } int use2() { using namespace inner; return w; } int use3() { int a = v; using inner::v; a = a * 10 + v; { int v = 6; a = a * 10 + v; } return a; }
 struct S { int m() { using inner::v; return v; } }; }
int use4() { using outer::v; using outer::inner::w; return v * 10 + w; }
int main() { using outer::inner::v; printf("%d %d %d %d %d %d %d\n", outer::use(), outer::use2(), outer::use3(), outer::S().m(), use4(), v, ::v); }
