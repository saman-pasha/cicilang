extern "C" int printf(const char *, ...);
struct A { int a = 1; int b = a + 1; }; struct B : A { int c = b * 2; }; struct D { A x; int y[3]; struct { int u, w; } z; };
B gb{{4}, 8}; D gd{{1}, {3}, {4}}; A gz[2] = {{5}, {6, 7}}; int main() { static D sd{{9}}; printf("%d %d %d %d\n", gb.b, gd.x.b, gz[0].b, sd.x.b); }
