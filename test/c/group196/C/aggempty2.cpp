// 1.6.214: ... a base that constructs, a union's member, elided braces, and the library's array
#include <array>
extern "C" int printf(const char *, ...);
struct L0 { }; struct L1 { int w; }; struct Im : L0, L1 { }; struct Kp { L0 e; int y, z; };
struct Ec { Ec() { printf("Ec "); } }; struct Dc : Ec, L1 { int k; }; union Un { Im i; long l; };
struct M3 { int a[2]; Kp k; Im j; }; struct M4 { L0 e; Im i; int n; };
Dc gd{{}, {1}, 2}; Un gu{{{}, {3}}}; M3 g3{1, 2, {{}, 7, 8}, {{}, {9}}}; M4 g4{{}, {{}, {4}}, 5}; std::array<Im, 2> ga{{{{}, {5}}, {{}, {6}}}};
int main() {
  Dc d{{}, {1}, 2}; Un u{{{}, {3}}}; M3 m3{1, 2, {{}, 7, 8}, {{}, {9}}}; M4 m4{{}, {{}, {4}}, 5}; std::array<Im, 2> a{{{{}, {5}}, {{}, {6}}}};
  printf("%d %d %d %d %d %d %d %d %d %d\n", gd.w, gd.k, gu.i.w, g3.k.y, g3.k.z, g3.j.w, g4.i.w, g4.n, ga[0].w, ga[1].w);
  printf("%d %d %d %d %d %d %d %d %d %d\n", d.w, d.k, u.i.w, m3.k.y, m3.k.z, m3.j.w, m4.i.w, m4.n, a[0].w, a[1].w);
}
