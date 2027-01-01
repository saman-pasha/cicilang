inline int g() { return 1; }
inline int g() { return 2; }
struct S { int a; };
struct S { int b; };
int v = 1;
int v = 2;
extern int w;
extern long w;
int h(int);
long h(int);
enum En { x1 };
enum En { x2 };
int ov(int) { return 1; }
int ov(long) { return 1; }
int ov(int) { return 2; }
int kk;
int kk();
namespace n { int nf() { return 1; } int nf() { return 2; } }
int main() { int a; int a; { int b; char b; } return g(); }
