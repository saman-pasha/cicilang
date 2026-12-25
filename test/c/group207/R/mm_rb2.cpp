namespace n { struct S { int a; }; template <class T> struct V { T t; }; enum E { x }; typedef int I; }
volatile n::S vs; const n::S &r3 = vs;
volatile int vi; const int &r4 = vi; struct T { int k; }; volatile T vt; const T &r5 = vt; volatile const T vct = {1}; T &r6 = vct; const T &r7 = vct;
void f() { const n::S &r3 = vs; const int &r4 = vi; const T &r5 = vt; T &r6 = vct; const T &r7 = vct; }
