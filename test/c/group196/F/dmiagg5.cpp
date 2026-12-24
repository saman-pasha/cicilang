extern "C" int printf(const char *, ...);
struct A { int a = 1; int b = a + 1; }; struct B : A { int c = b * 2; }; struct D { A x; int y[3]; struct { int u, w; } z; };
int main() { D d{{1, 2}, {3}, {4}}; D d2 = {1, 2, 3, 4, 5, 6, 7}; D d3 = {{5}}; printf("%d %d %d\n", d.x.b, d2.z.w, d3.x.b); }
