/* an enumeration of no name in a conversion's words, by its place and its scopes (1.6.196) */
namespace N { enum { big = 300, small = 1 }; signed char inn = big; void f() { signed char c = big; } struct B0 {}; }
enum { gig = 301 };
struct Q : public N::B0 { enum { inn = 302 }; void f() { signed char q = inn; } };
namespace { enum { an = 303 }; }
extern "C" { enum { ex = 304 }; }
void f() {
  enum { loc = 305 };
  signed char a = loc;
  signed char c = an;
  signed char d = ex;
  signed char e = N::big;
  signed char g = gig;
  signed char h = Q::inn;
  signed char i = gig + 1;
  unsigned char k = N::big;
  char m = (int)gig;
}
enum E { e1 };
namespace N { E bad = big; }
struct Q2 { enum { inn = 302 }; enum Nm { nn = 303 }; void f() { signed char q = inn; signed char r = nn; int x = inn; } };
void f2() { enum { loc = 305 }; enum Z { zz = 306 }; signed char a = loc; signed char b = zz; }
