#ifndef AS1_H
#define AS1_H
#define ATTR_CONST() __attribute__((__const__))
#define ATTR_PURE() __attribute__((pure))
#define ASSUME(e) __builtin_assume(!!(e))
typedef unsigned long VALUE;
ATTR_CONST()
static inline _Bool k1(VALUE v) { return v & 1; }
ATTR_PURE()
static inline _Bool k2(VALUE v) { return v & 2; }
static inline _Bool k3(VALUE v) { return v & 2; }
__attribute__((const)) int k4(VALUE v);
static inline int use(VALUE v) { ASSUME(k1(v)); ASSUME(k2(v)); ASSUME(k4(v)); return 1; }
static inline int use3(VALUE v) { ASSUME(k3(v)); return 1; }
struct __attribute__((aligned(8))) B { VALUE f; const VALUE klass; };
#endif
