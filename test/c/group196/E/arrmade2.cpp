extern "C" int printf(const char *, ...);
struct D { int k; D(int i) : k(i) { printf("+%d ", k); } ~D() { printf("-%d ", k); } }; typedef D D2[2]; using I3 = int[3];
int main() { D2 *p = nullptr; (void)p; const D (&r)[2] = D2{1, 2}; printf("r%d ", r[1].k); int n = I3{4, 5, 6}[1]; printf("%d ", n); int m = (D2{7, 8})[1].k; printf("m%d ", m); auto &&q = I3{1, 2, 3}; printf("%zu ", sizeof q); D2{9, 10}; printf("end "); }
