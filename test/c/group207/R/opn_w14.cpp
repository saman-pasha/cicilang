extern "C" int printf(const char *, ...);
int go1() { int *p = new int[]; return 0; }
struct V2 { int k, j; };
int go2() { V2 *p = new V2[]{{1, 2, 3}}; int *q = new int[]{1.5}; delete[] p; delete[] q; return 0; }
int go3() { char *c = new char[2]{"abc"}; delete[] c; char *d = new char[4]("abcd"); delete[] d; char (*e)[2] = new char[2][2]{"ab", "c"}; delete[] e; char f[3] = "abc"; return 0; }
struct V4 { int k, j; };
int go4() { V4 *p = new V4[2]{1, 2, 3, 4, 5}; return 0; }
int go5() { int *p = new int[2]{1, 2, 3}; return 0; }
int go6() { int *p = new int[2](1, 2, 3); int (*q)[2] = new int[1][2]{{1, 2}, {3}}; return 0; }
struct C7 { C7(int); };
int go7() { C7 *p = new C7[2]{1, 2, 3}; return 0; }
struct V8 { int k, j; };
int go8() { V8 *p = new V8[2]{{1, 2}, {3, 4}, {5}}; V8 *q = new V8[1]{{1, 2, 3}}; return 0; }
int main() { return 0; }
