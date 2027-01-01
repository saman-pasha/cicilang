// references to a class bound to a value of another class (1.6.152; [dcl.init.ref]/5.4.1): through the value's conversion
// function, to its base, and through the class's converting constructor, whose temporary lives as long as the reference
extern "C" int printf(const char *, ...);
struct S { int v; };
struct T { int w; operator S() const { return S{w * 2}; } };
struct U : S { int x; };
struct V { int y; };
struct W { int z; W(const V &v) : z(v.y + 1) {} ~W() { printf("drop %d\n", z); } };
int main() {
  T t{4}; U u; u.v = 6; V v{8};
  {
    S &&a = t; const S &b = t; const S &d = u; W &&e = v; const W &f = v;
    printf("%d %d %d %d %d\n", a.v, b.v, d.v, e.z, f.z);
  }
  printf("end\n");
  return 0;
}
