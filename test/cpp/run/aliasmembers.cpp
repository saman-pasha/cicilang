// GCC'S ALIAS OF A MEMBER FUNCTION'S ITANIUM NAME (1.6.131; GCC's manual, Common Function Attributes, `alias'; 1.6.58's rule of
// the program's functions, objects and statics): of a member function that is not static -- its `const' the `K' of the nested
// name --, of a nested class's members and its static data member, of a namespace's class's, and of a static member function
// and a static data member of a class that is not the unit's first. One that is not static was `alias must point to a defined
// variable or function', and a static one of a later class too, where clang++ builds them
#include <cstdio>
namespace q { struct P { int v; int both(int a, const char *s) const { return v + a + s[0]; } void set(int n) { v = n; } }; }
struct S {
    int v;
    int get() const { return v + 1; }
    int add(int a, long b) { return v + a + (int)b; }
    struct In { static int two() { return 2; } int k; int kk() const { return k * 2; } static int deep; };
};
int S::In::deep = 3;
struct T2 { static int k; static int three(int x) { return 3 * x; } };
int T2::k = 8;
int use() {
    S s = { 4 };
    S::In i = { 5 };
    q::P p = { 1 };
    p.set(2);
    return s.get() + S::In::two() + i.kk() + s.add(1, 2) + p.both(1, "a") + T2::three(1);
}
extern "C" int c_get(const S *) __attribute__((alias("_ZNK1S3getEv")));
extern "C" int c_add(S *, int, long) __attribute__((alias("_ZN1S3addEil")));
extern "C" int c_two() __attribute__((alias("_ZN1S2In3twoEv")));
extern "C" int c_kk(const S::In *) __attribute__((alias("_ZNK1S2In2kkEv")));
extern "C" int c_both(const q::P *, int, const char *) __attribute__((alias("_ZNK1q1P4bothEiPKc")));
extern "C" void c_set(q::P *, int) __attribute__((alias("_ZN1q1P3setEi")));
extern "C" int c_three(int) __attribute__((alias("_ZN2T25threeEi")));
extern int c_k __attribute__((alias("_ZN2T21kE")));
extern int c_deep __attribute__((alias("_ZN1S2In4deepE")));
int main() {
    S s = { 9 };
    S::In i = { 7 };
    q::P p = { 0 };
    c_set(&p, 5);
    c_k += 1;
    c_deep += 1;
    std::printf("%d %d %d %d %d ", use(), c_get(&s), c_add(&s, 1, 2), c_two(), c_kk(&i));
    std::printf("%d %d %d %d\n", c_both(&p, 1, "b"), c_three(4), T2::k, S::In::deep);
    return 0;
}
