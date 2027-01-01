#include <stdio.h>
#define SS(...) #__VA_ARGS__
#define XX(...) SS(__VA_ARGS__)
int main(void) {
#define EMPTY()
#define DEFER(id) id EMPTY()
#define OBSTRUCT(...) __VA_ARGS__ DEFER(EMPTY)()
#define EXPAND(...) __VA_ARGS__
#define EVAL(...)  EVAL1(EVAL1(EVAL1(__VA_ARGS__)))
#define EVAL1(...) EVAL2(EVAL2(EVAL2(__VA_ARGS__)))
#define EVAL2(...) EVAL3(EVAL3(EVAL3(__VA_ARGS__)))
#define EVAL3(...) __VA_ARGS__
#define CAT(a, ...) PRIMITIVE_CAT(a, __VA_ARGS__)
#define PRIMITIVE_CAT(a, ...) a ## __VA_ARGS__
#define INC(x) PRIMITIVE_CAT(INC_, x)
#define INC_0 1
#define INC_1 2
#define INC_2 3
#define INC_3 4
#define DEC(x) PRIMITIVE_CAT(DEC_, x)
#define DEC_0 0
#define DEC_1 0
#define DEC_2 1
#define DEC_3 2
#define DEC_4 3
#define CHECK_N(x, n, ...) n
#define CHECK(...) CHECK_N(__VA_ARGS__, 0,)
#define PROBE(x) x, 1,
#define NOT(x) CHECK(PRIMITIVE_CAT(NOT_, x))
#define NOT_0 PROBE(~)
#define COMPL(b) PRIMITIVE_CAT(COMPL_, b)
#define COMPL_0 1
#define COMPL_1 0
#define BOOL(x) COMPL(NOT(x))
#define IIF(c) PRIMITIVE_CAT(IIF_, c)
#define IIF_0(t, ...) __VA_ARGS__
#define IIF_1(t, ...) t
#define IF(c) IIF(BOOL(c))
#define EAT(...)
#define WHEN(c) IF(c)(EXPAND, EAT)
#define REPEAT(count, macro, ...) WHEN(count) ( OBSTRUCT(REPEAT_INDIRECT) () ( DEC(count), macro, __VA_ARGS__ ) OBSTRUCT(macro) ( DEC(count), __VA_ARGS__ ) )
#define REPEAT_INDIRECT() REPEAT
#define M(i, _) i
  puts(XX(EVAL(REPEAT(4, M, ~))));
#define x 3
#define f(a) f(x * (a))
#undef x
#define x 2
#define g f
#define z z[0]
#define h g(~
#define m(a) a(w)
#define w 0,1
#define t(a) a
#define p() int
#define q(x) x
#define r(x,y) x ## y
#define str(x) # x
  puts(XX(f(y+1) + f(f(z)) % t(t(g)(0) + t)(1);));
  puts(XX(p() i[q()] = { q(1), r(2,3), r(4,), r(,5), r(,) }));
  puts(XX(char c[2][6] = { str(hello), str() }));
#define FF(a) a FF
  puts(XX(FF(1)(2)(3)));
  puts(XX(t(FF(1))(2)(3)));
#define GG(a) [a] G2 P (a)
#define G2() GG
#define P ()
  puts(XX(GG(1) t(GG(1)) t(t(GG(1))) t(t(t(GG(2))))));
#define NIL(xxx) xxx
#define G_0(arg) NIL(G_1)(arg)
#define G_1(arg) NIL(arg)
  puts(XX(G_0(42)));
#define AA BB
#define BB AA x
  puts(XX(AA BB t(AA) t(BB) t(t(AA) BB)));
#define LP (
#define RP )
#define k(x) <x>
  puts(XX(k LP 1 RP t(k LP 1 RP) t(t(k LP 1 RP))));
#define foo() bar
  puts(XX(foo()() t(foo)() t(foo()()) t(t(foo)())));
#define cat2(a,b) a##b
#define xcat(a,b) cat2(a,b)
  puts(XX(xcat(AA,BB) cat2(A,A) t(cat2(A,A)) xcat(t(A),t(A))));
#define V(a, ...) a, ##__VA_ARGS__ ; a , ## __VA_ARGS__
  puts(XX(V(1) V(1,) V(1, 2) V(1,2) V( 1 , 2 , 3 ) V()));
#define W(...) f0(a, ##__VA_ARGS__)
  puts(XX(W() W( ) W(1) W(1,2)));
#define Y(a, r...) a, ##r
  puts(XX(Y(1) Y(1,) Y(1, 2)));
  return 0; }
