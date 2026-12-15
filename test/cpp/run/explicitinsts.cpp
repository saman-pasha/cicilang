// explicit instantiation definitions (1.6.148; [temp.explicit]): a function template's by its template-id, by an empty one and
// by the declarator alone, a class template's, which makes each member function that the template defines, the constructor
// and the destructor among them, and its static data member, and one member's of each kind -- a member function of two
// overloads, a constructor and a static data member; asm labels name the symbols, `weak_odr' in the unit, that clang++ gives
// them, so the members that no call names are there at the link, and a member's leaves its overloads of other parameters
// unmade; a declaration of the template before its definition
#include <cstdio>
template <class T> T twice(T x);
template <class T> T twice(T x) { return x + x; }
template int twice<int>(int);
template double twice(double);
template <class T> T thrice(T x) { return x * 3; }
template long thrice<>(long);
template <class T> struct Box { T v; static int count; Box(T x) : v(x) { ++count; } ~Box() { --count; } T get() const { return v; } T dbl() const { return v + v; } T add(T k) const { return v + k; } T add(T k, T j) const { return v + k + j; } };
template <class T> int Box<T>::count = 0;
template struct Box<long>;
template int Box<int>::add(int, int) const;
template Box<short>::Box(short);
template int Box<char>::count;
template <class T> struct Two { T v; T add(T k, T j) const { return v + k + j; } T add(const char *s) const { return v + s; } };
template int Two<int>::add(int, int) const;
extern "C" int c_twice_i(int) __asm__("_Z5twiceIiET_S0_");
extern "C" double c_twice_d(double) __asm__("_Z5twiceIdET_S0_");
extern "C" long c_thrice_l(long) __asm__("_Z6thriceIlET_S0_");
extern "C" void c_box_l(void *, long) __asm__("_ZN3BoxIlEC1El");
extern "C" void c_box_l_dtor(void *) __asm__("_ZN3BoxIlED1Ev");
extern "C" long c_box_l_dbl(const void *) __asm__("_ZNK3BoxIlE3dblEv");
extern "C" long c_box_l_add(const void *, long) __asm__("_ZNK3BoxIlE3addEl");
extern "C" int c_box_l_count __asm__("_ZN3BoxIlE5countE");
extern "C" int c_box_i_add(const void *, int, int) __asm__("_ZNK3BoxIiE3addEii");
extern "C" void c_box_s(void *, short) __asm__("_ZN3BoxIsEC1Es");
extern "C" int c_box_c_count __asm__("_ZN3BoxIcE5countE");
extern "C" int c_two_add(const void *, int, int) __asm__("_ZNK3TwoIiE3addEii");
int main() {
    std::printf("%d %.1f %ld\n", c_twice_i(4), c_twice_d(1.25), c_thrice_l(5));
    long cell[1]; c_box_l(cell, 9);
    std::printf("%ld %ld %d\n", c_box_l_dbl(cell), c_box_l_add(cell, 3), c_box_l_count);
    c_box_l_dtor(cell);
    int ic[1] = {10}; short sc[1]; c_box_s(sc, 6); c_box_c_count += 4;
    std::printf("%d %d %d %d %d %d\n", c_box_l_count, c_box_i_add(ic, 1, 2), (int)sc[0], c_box_c_count, Box<char>::count, c_two_add(ic, 3, 4));
    { Box<long> b(2); Box<int> i(1); std::printf("%ld %d %d %d\n", b.get(), i.add(4, 5), Box<long>::count, Box<int>::count); }
    return 0;
}
