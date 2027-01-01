// the program's constructors, destructors, operators and conversion functions by clang++'s Itanium names (1.6.147):
// specials_helper.cpp, built by clang++, and specials_main.cpp, built by cicilang++, each define a part of Q's members
// and call the other's; R's constructor and its implicit copy and destructor in the helper call Q's base-object ones
// (C2, D2), which the main unit's are aliases of; VB's table is the helper's, its key function there, and its deleting
// destructor (D0) the main unit's
#include <cstdio>
struct Q {
  int v;
  Q(int k);                            // the helper's
  Q(const Q &o);                       // the main unit's
  ~Q();                                // the main unit's
  Q &operator+=(const Q &o);           // the helper's
  int operator()(int k) const;         // the main unit's
  operator int() const;                // the helper's
  bool operator==(const Q &o) const;   // the main unit's
  Q operator-() const;                 // the helper's
};
Q operator+(const Q &a, const Q &b);   // the main unit's
Q operator-(const Q &a, const Q &b);   // the helper's
Q operator""_q(unsigned long long k);  // the main unit's
struct R : Q { int w; R(int k, int m); };
struct VB { int n; VB(int k) : n(k) {} virtual int f() const; virtual ~VB(); };   // f first: the key function, and the table, the helper's
extern int q_live;
int helper_run(int x);
